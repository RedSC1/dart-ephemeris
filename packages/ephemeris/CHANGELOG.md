## 1.6.0

- Use Taiyin C++ 1.6.0 (C ABI 11), including local-midnight TT comparisons and an optional `utcBoundaryEndJd` for fixed-offset lunar calendars.
- Adopt the updated future ΔT forecast and preserve fractional-day precision in distant new moon searches.
- Add leap-second-preserving UtcDateTime conversions and HamburgPlanet IDs for explicit TKC1 loading.

## 1.4.1

- Build against Taiyin C++ 1.4.1 (C ABI 11): solar eclipse map geometry,
  future ΔT prediction and UTC civil calendar day-boundary fixes.

## 1.4.0

- Ship Taiyin C++ 1.4.0 (C ABI 11), including updated eclipse and ephemeris evaluation.
- Expose lunar tidal acceleration and Delta-T selection, extra astrology options,
  and precise local eclipse visibility.

## 1.3.0

- Use a stable Dart FFI bridge for custom evaluators. Worker isolates still
  get synchronous results without the experimental shared-data VM flag.
- License the original Dart binding and documentation under Apache-2.0.
  Ship the matching Taiyin 1.3.0 native build and its separate native and
  third-party notices.
- Build and test against public Taiyin C++ `v1.3.0` (C ABI 11).
- Add Equal MC, Vehlow, Sripati, Meridian, True Revati, True Pushya and
  True Mula to the native astrology API. Add sidereal house cusps,
  geometric placement, per-call Koch approximation warnings, and custom
  TT-reference ayanamsha registration without callbacks.
- The new astrology APIs are Dart Native only.

## 1.1.0

- Rebuild native modules against Taiyin `v1.1.0` (compatible C ABI 11).
- Keep Web support experimental and partial; applications deploy the matching
  Emscripten JS/Wasm assets explicitly. Native `open()` remains unchanged.

- Add a unified async `Ephemeris.initialize` without changing native `open`.
- Add owned OPM2/SPK/BSP/TKC1/TKE1 `Uint8List` registration with `addSourceBytes`
  on native/Web, plus EOP/TLL1 byte loading and TSC1/TSF1 star-catalog bytes.
- Introduce an opt-in, partial C++ Wasm backend for single/batch positions and
  states, typed errors/flags, context lifecycle, and selected configuration.
- Keep pure result/configuration models independent of FFI; add native and real
  browser comparison tools for Dart2JS and Dart2Wasm. See the Web guide for limits.
- Share the public position facade through a typed backend boundary. Native
  FFI and Wasm memory handling stay internal; position calls and result shapes
  are unchanged.
- Share the star-catalog facade through the same typed backend pattern; native
  filesystem methods remain available and unchanged.
- Share time conversion and reverse-solver logic across native/Web, preserving
  strict EOP errors, explicit estimation and leap-second representation checks.
- Add the typed Chinese-calendar backend and shared facade: three calendar
  modes, both day-boundary policies, conversion, year tables, term searches,
  month lengths, four pillars and owner-driven cleanup. Native signatures and
  extension-host behavior are unchanged.
- Add shared eclipse and solar-time facades with Web adapters for all 39
  eclipse operations and nonlinear apparent-solar-time conversion.
- Expose the optional BaZi/Ziwei packages through the same initialized Wasm
  instance; retain native public signatures and borrowed-calendar ownership.

## 1.0.0

- First stable release, retaining the APIs and numerical algorithms validated
  in 1.0.0-rc.3.
- Build native libraries against Taiyin `v1.0.0` (C ABI 11).
- Document the 1.x compatibility policy, supported platforms, and native
  package assembly requirements.

## 1.0.0-rc.3

- Rebuild native libraries against Taiyin `v1.0.0-rc.3` (compatible C ABI 11).
- Use model-consistent long-term precession, obliquity, sidereal-time, and
  topocentric observer transforms throughout the native core.
- No Dart API changes.

## 1.0.0-rc.2

- Rebuild native libraries against Taiyin `v1.0.0-rc.2` (compatible C ABI 11).
- Include precision-correct SPK record selection near fractional segment
  boundaries and refreshed 1962–2025 Delta-T control points from IERS C04.
- No Dart API changes.

## 1.0.0-rc.1

- Document the new date-oriented BaZi/Ziwei chart factories and explicit
  chart-clock policies exposed by the optional packages.
- Rebuild native libraries against Taiyin `v1.0.0-rc.1` (compatible C ABI 11).

## 1.0.0-beta.10

- Rebuild native libraries against Taiyin beta.12 (compatible C ABI 11).
- Release alongside the optional BaZi Shen Sha catalog API.

## 1.0.0-beta.9

- Build all native modules from Taiyin `v1.0.0-beta.11`, C ABI 11.
- Require ABI 11; rebuild all native modules together, without mixing older
  bundled libraries. Optional Ziwei now exposes explicit UT1 chart-clock APIs.

## 1.0.0-beta.8

- Build native modules from Taiyin `v1.0.0-beta.10`.
- Reduce solar-eclipse cone-search overhead without changing the public API
  or physical model; preserve the original near-tangent evaluation path.

## 1.0.0-beta.7

- Update the native source baseline to Taiyin `v1.0.0-beta.9`.
- Expose the additive Ziwei placement/casting C ABI to the optional extension.

## 1.0.0-beta.6

- Update the native source baseline to Taiyin 1.0.0-beta.8.
- Bind the Ziwei add/remove JSON option-module C ABI used by the optional
  Ziwei package.

## 1.0.0-beta.5

- Bundle and automatically load the regenerated lite TSC1 fixed-star catalog.
  It contains 2,057 stars and 12,242 aliases, including every HIP star used by
  Stellarium's Chinese and western-zodiac line figures.
- Allow applications to disable all packaged runtime data, including the lite
  catalog, with `RuntimeOptions(loadPackagedData: false)`.
- Update the native source baseline to Taiyin 1.0.0-beta.6.

## 1.0.0-beta.4

- Update the bundled native baseline to Taiyin 1.0.0-beta.5.
- Allow solar apparent calculations with Shapiro delay enabled to skip the
  Sun's excluded self-deflector instead of failing on singular geometry.

## 1.0.0-beta.3

- Separate the fixed civil-clock UTC offset from a mean-solar meridian used
  to assign new moons and solar terms to calendar days.
- Make local/instant convenience conversions independent of EOP when a local
  astronomical calendar uses a meridian day boundary.

## 1.0.0-beta.2

- Update the bundled native baseline to Taiyin 1.0.0-beta.4 and C ABI 10.
- Add the historical-China, standard-China, and locally reconstructed
  astronomical Chinese-calendar modes.
- Canonicalize exact integer-hour chart clocks only at Chinese-metaphysics
  boundaries while leaving general astronomy time conversions unchanged.

## 1.0.0-beta.1

- Promote the package line to beta after stabilizing the split native-module,
  isolate-concurrency, result-flag, and time-conversion APIs.
- Update the bundled native baseline to Taiyin 1.0.0-beta.3, including the
  smoothed early Delta-T transition.
- Document the separately downloadable full-range DE441 OPM2 data release.

## 1.0.0-alpha.2

- Add `DateTime.toUtcJulianDate()` and
  `utcJulianDateFromUnixMicroseconds()` as central epoch-based adapters.
- Add readable Julian-date aliases and local-calendar time conversion helpers.
- Report missing/out-of-range EOP and unavailable leap-second data with
  `EarthOrientationDataError` and `LeapSecondDataError`.
- Add automatic TAI/TT/UT1/TDB-to-UTC and UTC/TAI/TT/TDB-to-UT1 conversion
  helpers, plus UT1 and UTC calendar-formatting helpers for event results.
- Reject inserted leap seconds reached from TAI, TT, or TDB when they cannot be
  represented by `UtcJulianDate`; resolve the indistinguishable UT1 coordinate
  to the following midnight. Keep historical TT/TDB-to-UT1 fallback
  independent of UTC leap-second coverage.

## 1.0.0-alpha.1

- Require Taiyin C ABI 9 and regenerate the native FFI bindings.
- Return `OperationResult<T>` named records from native calculations, exposing
  call-scoped `ResultFlags` without relying on mutable last-call state.
- Add typed native exception subclasses while preserving result flags and
  diagnostics on failures.
- Add high-level BaZi and Ziwei result records with aggregated calendar,
  time-scale, and extension flags.
- Align worker-isolate ownership with the core architecture through
  `Ephemeris.attach().createContext()`; attaching never reinitializes the
  process-wide runtime.
- Update the pinned modular native libraries to Taiyin 1.0.0-beta.1.
- Split the pinned native distribution into core, BaZi, and Ziwei modules;
  extension packages now load their own module lazily.
- Remove BaZi/Ziwei from the core capability enum; extension availability is
  determined by loading the corresponding package-owned native module.
- Add concurrent multi-isolate BaZi and Ziwei integration tests.
- Cover positions, event search, eclipses, and Chinese-calendar conversion in
  one concurrent worker-isolate regression, and document the ownership matrix.
