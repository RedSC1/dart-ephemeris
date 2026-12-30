// C++ 1.6.0 exposes this constructor in C ABI 11 but not in its Web bridge.
// Keep the original four-slot entry point unchanged for default calendars.
#include "taiyin/c/taiyin.h"
#include "transport_internal.h"
#include <emscripten/emscripten.h>

extern "C" EMSCRIPTEN_KEEPALIVE
int taiyin_web_calendar_create_with_utc_boundary_end_jd(
    const taiyin_context* astronomy, const double* in, double* out) try {
    taiyin_chinese_calendar_config config;
    taiyin_chinese_calendar_config_init(&config);
    config.mode = web_integer<int32_t>(in[0]);
    config.day_boundary_mode = web_integer<int32_t>(in[1]);
    config.utc_offset_minutes = web_integer<int32_t>(in[2]);
    config.calendar_meridian_deg = in[3];
    taiyin_chinese_calendar_context* calendar = nullptr;
    const auto result = taiyin_chinese_calendar_context_create_with_utc_boundary_end_jd(
        astronomy, &config, in[4], &calendar);
    out[0] = taiyin_call_result_flags(result);
    out[1] = static_cast<double>(reinterpret_cast<uintptr_t>(calendar));
    return taiyin_call_result_status(result);
} catch (const std::invalid_argument&) {
    out[0] = out[1] = 0;
    return TAIYIN_ERROR_INVALID_ARGUMENT;
}
