# Pinned native release baselines

This directory contains **pinned copies** of the Taiyin native library for the
platforms distributed by this release. Bundling them makes installed Dart
packages self-contained; users do not need to locate a separate Taiyin shared
library.

## Current baseline

| | |
|---|---|
| Published source ref | public Taiyin tag `v1.3.0` |
| Version | 1.3.0 |
| C ABI | 11 |
| Build | modular core (astronomy + Chinese calendar + Ganzhi) |
| Platforms | macOS arm64, Linux x64, Windows x64 |

This is the modular `taiyin` target built with
`TAIYIN_BUILD_MODULAR_C_API=ON`. BaZi and Ziwei are pinned separately in their
own packages. The core carries no external ephemeris-data dependency. The
Windows build additionally uses the bundled MinGW-w64 compiler runtime DLLs
listed below.

This table describes the published package. Source-checkout copies may be
older; release assembly must stage the artifacts from the successful
`Native integration` run for the release commit before publishing.

## Replacing the baseline

The bundled files are:

```text
libtaiyin.dylib   macOS arm64
libtaiyin.so      Linux x64
taiyin.dll        Windows x64
```

The Windows distribution also keeps the MinGW-w64 compiler runtime DLLs beside
`taiyin.dll`, so users do not need a GCC installation. Their GPLv3, GCC
Runtime Library Exception, and winpthreads license notices are retained under
`licenses/`.

The native license and attribution for the pinned modules are in
[`licenses/taiyin/`](licenses/taiyin/). The stage tool replaces those files
with the ones from the new native build; it does not change the binding's
package-level `LICENSE` or `NOTICE`.

When the native baseline changes, download the three artifacts produced by the
`Native integration` workflow and stage them from the repository root:

```sh
dart run tool/stage_native_artifacts.dart /path/to/downloaded-artifacts
```

Update the "Current baseline" table above with the new native source ref, version,
ABI, and build, then update the tests to match any new behavior. Because a
binary diff is opaque, the table is the record of what this file is — do not
swap the file without updating it.

### Custom evaluator companion

The native integration workflow also builds the Dart callback companion
(`libtaiyin_dart_callbacks.dylib`, `libtaiyin_dart_callbacks.so`, or
`taiyin_dart_callbacks.dll`). This is used only when registering Dart-backed
evaluators. The package loads it from this directory on bundled platforms.
For a custom platform build, configure the repository's `native/` CMake
project with `DART_SDK` and `TAIYIN_INCLUDE_DIR`, then set
`TAIYIN_DART_CALLBACK_LIBRARY_PATH` to the built library.

## Testing against the baseline

- `dart test` defaults to the pinned copy matching the current platform and
  architecture.
- Set `TAIYIN_TEST_LIBRARY` to test against a freshly built library instead.
- Extension suites load the pinned module from the corresponding package.
