// SPDX-License-Identifier: Apache-2.0
#include <condition_variable>
#include <cstdint>
#include <mutex>
#include <new>

#include "dart_api_dl.h"
#include "taiyin/c/astrology.h"
#include "taiyin/c/position.h"

#if defined(_WIN32)
#define BRIDGE_EXPORT extern "C" __declspec(dllexport)
#else
#define BRIDGE_EXPORT extern "C" __attribute__((visibility("default")))
#endif

namespace {

constexpr int32_t internal_error = -3;
enum Kind : int32_t { position, state, ayanamsha, houses };

// Keep this layout in sync with _DartCallbackRequest in Dart. The worker
// retains ownership of all arguments until the owner has returned its result.
struct Request {
    int32_t kind;
    int32_t target_id;
    uint64_t flags;
    const void* first;
    const void* second;
    void* output;
    void* diagnostic;
    void* completion;
};

using LocalCallback = int32_t (TAIYIN_C_CALL *)(Request*);
struct Registration {
    Dart_Isolate owner;
    Dart_Port_DL port;
    LocalCallback local;
};

struct Completion {
    std::mutex mutex;
    std::condition_variable ready;
    bool done = false;
    int32_t result = internal_error;
};

std::once_flag dart_api_once;
bool dart_api_ready = false;

int32_t dispatch(void* data, Request request) {
    if (!data) return internal_error;
    const auto& registration = *static_cast<const Registration*>(data);
    if (Dart_CurrentIsolate_DL() == registration.owner) {
        return registration.local(&request);
    }

    Completion completion;
    request.completion = &completion;
    Dart_CObject message{};
    message.type = Dart_CObject_kInt64;
    static_assert(sizeof(intptr_t) <= sizeof(int64_t), "Dart address does not fit");
    message.value.as_int64 = static_cast<int64_t>(reinterpret_cast<intptr_t>(&request));

    std::unique_lock<std::mutex> lock(completion.mutex);
    if (!Dart_PostCObject_DL(registration.port, &message)) return internal_error;
    completion.ready.wait(lock, [&] { return completion.done; });
    return completion.result;
}

}  // namespace

BRIDGE_EXPORT int32_t TAIYIN_C_CALL taiyin_dart_callbacks_abi() {
    return 1;
}

BRIDGE_EXPORT void* TAIYIN_C_CALL taiyin_dart_callback_create(
    void* dart_api, int64_t port, LocalCallback local
) {
    std::call_once(dart_api_once, [dart_api] {
        dart_api_ready = Dart_InitializeApiDL(dart_api) == 0
            && Dart_CurrentIsolate_DL != nullptr && Dart_PostCObject_DL != nullptr;
    });
    if (!dart_api_ready || !local) return nullptr;
    const auto owner = Dart_CurrentIsolate_DL();
    if (!owner) return nullptr;
    return new (std::nothrow) Registration{owner, port, local};
}

BRIDGE_EXPORT void TAIYIN_C_CALL taiyin_dart_callback_destroy(void* registration) {
    delete static_cast<Registration*>(registration);
}

BRIDGE_EXPORT void TAIYIN_C_CALL taiyin_dart_callback_complete(Request* request, int32_t result) {
    auto& completion = *static_cast<Completion*>(request->completion);
    std::lock_guard<std::mutex> lock(completion.mutex);
    completion.result = result;
    completion.done = true;
    // Notify under the lock: the worker may destroy Completion immediately
    // after waking and reacquiring the mutex.
    completion.ready.notify_one();
}

BRIDGE_EXPORT taiyin_status TAIYIN_C_CALL taiyin_dart_position_callback(
    const taiyin_context*, int32_t target, const taiyin_split_julian_date* tdb,
    const taiyin_split_julian_date* tt, uint32_t flags, double* out,
    taiyin_ephemeris_diagnostic* diagnostic, void* data
) {
    return dispatch(data, {position, target, flags, tdb, tt, out, diagnostic, nullptr});
}

BRIDGE_EXPORT taiyin_status TAIYIN_C_CALL taiyin_dart_state_callback(
    const taiyin_context*, int32_t target, const taiyin_split_julian_date* tdb,
    const taiyin_split_julian_date* tt, uint32_t flags, taiyin_cartesian_state* out,
    taiyin_ephemeris_diagnostic* diagnostic, void* data
) {
    return dispatch(data, {state, target, flags, tdb, tt, out, diagnostic, nullptr});
}

BRIDGE_EXPORT taiyin_status TAIYIN_C_CALL taiyin_dart_ayanamsha_callback(
    const taiyin_context*, const taiyin_split_julian_date* tt, uint64_t flags,
    double* out, void* data
) {
    return dispatch(data, {ayanamsha, 0, flags, tt, nullptr, out, nullptr, nullptr});
}

BRIDGE_EXPORT taiyin_bool TAIYIN_C_CALL taiyin_dart_houses_callback(
    const taiyin_house_system_dispatch_data* input, double* out, void* data
) {
    return dispatch(data, {houses, 0, 0, input, nullptr, out, nullptr, nullptr}) == 1;
}
