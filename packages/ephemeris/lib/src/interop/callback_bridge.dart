// SPDX-License-Identifier: Apache-2.0
part of '../taiyin.dart';

// Keep this layout in sync with Request in native/callback_bridge.cpp.
final class _DartCallbackRequest extends Struct {
  @Int32()
  external int kind;

  @Int32()
  external int targetId;

  @Uint64()
  external int flags;

  external Pointer<Void> first;
  external Pointer<Void> second;
  external Pointer<Void> output;
  external Pointer<Void> diagnostic;
  external Pointer<Void> completion;
}

typedef _LocalEvaluator = Int32 Function(Pointer<_DartCallbackRequest>);
typedef _DartEvaluator = int Function(Pointer<_DartCallbackRequest>);

final class _CallbackBridge {
  _CallbackBridge(this.library) {
    final version = library.lookupFunction<Int32 Function(), int Function()>(
      'taiyin_dart_callbacks_abi',
    )();
    if (version != 1) {
      throw UnsupportedError(
        'Unsupported Taiyin Dart callback bridge ABI: $version',
      );
    }
  }

  static final instance = _CallbackBridge(_open());
  final DynamicLibrary library;

  late final create = library
      .lookupFunction<
        Pointer<Void> Function(
          Pointer<Void>,
          Int64,
          Pointer<NativeFunction<_LocalEvaluator>>,
        ),
        Pointer<Void> Function(
          Pointer<Void>,
          int,
          Pointer<NativeFunction<_LocalEvaluator>>,
        )
      >('taiyin_dart_callback_create');

  late final destroy = library
      .lookupFunction<
        Void Function(Pointer<Void>),
        void Function(Pointer<Void>)
      >('taiyin_dart_callback_destroy');

  late final complete = library
      .lookupFunction<
        Void Function(Pointer<_DartCallbackRequest>, Int32),
        void Function(Pointer<_DartCallbackRequest>, int)
      >('taiyin_dart_callback_complete');

  static DynamicLibrary _open() {
    final configured =
        Platform.environment['TAIYIN_DART_CALLBACK_LIBRARY_PATH'];
    if (configured != null) return DynamicLibrary.open(configured);
    if (Platform.isIOS) {
      final library = DynamicLibrary.process();
      if (library.providesSymbol('taiyin_dart_callbacks_abi')) return library;
    }
    final name = Platform.isWindows
        ? 'taiyin_dart_callbacks.dll'
        : Platform.isMacOS
        ? 'libtaiyin_dart_callbacks.dylib'
        : 'libtaiyin_dart_callbacks.so';
    if (_supportsBundledNativeAbi()) {
      final uri = Isolate.resolvePackageUriSync(
        Uri.parse('package:ephemeris/native/$name'),
      );
      if (uri != null && uri.scheme == 'file') {
        final file = File.fromUri(uri);
        if (file.existsSync()) {
          if (Platform.isWindows) _preloadBundledWindowsRuntimes(file.parent);
          return DynamicLibrary.open(file.path);
        }
      }
    }
    try {
      return DynamicLibrary.open(name);
    } on ArgumentError {
      throw UnsupportedError(
        'Dart custom evaluators require the Taiyin callback bridge '
        '($name). Provide it with TAIYIN_DART_CALLBACK_LIBRARY_PATH '
        'or place it on the native library search path.',
      );
    }
  }
}

final class _CallbackRegistration {
  _CallbackRegistration._(this._bridge, this.userData, this._local, this._port);

  factory _CallbackRegistration(_DartEvaluator evaluate) {
    final bridge = _CallbackBridge.instance;
    const failure = _taiyinErrorInternal;

    int dispatch(Pointer<_DartCallbackRequest> request) {
      try {
        return evaluate(request);
      } catch (_) {
        return failure;
      }
    }

    final local = NativeCallable<_LocalEvaluator>.isolateLocal(
      dispatch,
      exceptionalReturn: failure,
    );
    final port = RawReceivePort();
    try {
      port.handler = (int address) {
        final request = Pointer<_DartCallbackRequest>.fromAddress(address);
        final status = dispatch(request);
        // The waiting thread can free the request as soon as complete returns.
        bridge.complete(request, status);
      };
      final data = bridge.create(
        NativeApi.initializeApiDLData,
        port.sendPort.nativePort,
        local.nativeFunction,
      );
      if (data == nullptr) {
        throw UnsupportedError(
          'Could not initialize the Taiyin Dart callback bridge.',
        );
      }
      return _CallbackRegistration._(bridge, data, local, port);
    } catch (_) {
      port.close();
      local.close();
      rethrow;
    }
  }

  final _CallbackBridge _bridge;
  final Pointer<Void> userData;
  final NativeCallable<_LocalEvaluator> _local;
  final RawReceivePort _port;

  Pointer<NativeFunction<T>> pointer<T extends Function>(String symbol) =>
      _bridge.library.lookup<NativeFunction<T>>(symbol);

  // Call only after the native registration was removed with no active calls.
  void close() {
    _bridge.destroy(userData);
    _port.close();
    _local.close();
  }
}
