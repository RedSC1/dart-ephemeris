## 1.6.0

- Require the 1.6.0 core and use the matching Taiyin 1.6.0 calendar behavior.

## 1.4.1

- Use ephemeris 1.4.1 and matching Taiyin C++ 1.4.1 BaZi modules.

## 1.4.0

- Require ephemeris 1.4.0 and use the matching Taiyin C++ 1.4.0 BaZi module.

## 1.3.0

- License the original Dart binding and documentation under Apache-2.0.
  Ship the matching Taiyin 1.3.0 native build and its separate native and
  third-party notices.

## 1.1.0

- Require `ephemeris ^1.1.0` and rebuild the native module from Taiyin `v1.1.0`.

- Share the public calculation pipelines between native and Web, preserving
  chart clocks, calendar binding, result flags and errors.
- Add Web adapters for chart/flow/Qi-Yun/Si-Ling calculations and custom
  Shen Sha catalogs, including callback lifetime and reentry guards.

## 1.0.0

- First stable release with `ephemeris ^1.0.0` and Taiyin C++ `v1.0.0`.
- Preserve rc3 behavior, including custom Shen Sha catalogs and chart clocks.
- Refresh compatibility and native-build documentation.

## 1.0.0-rc.3

- Require `ephemeris` RC 3 and rebuild against Taiyin `v1.0.0-rc.3`.
- No BaZi API changes.

## 1.0.0-rc.2

- Require `ephemeris` RC 2 and rebuild against Taiyin `v1.0.0-rc.2`.
- No BaZi API changes.

## 1.0.0-rc.1

- Add `calculateSolarDay` and `calculateLunarDay` convenience factories.
- Add fixed-offset, mean-solar, and apparent-solar `BaziClock` policies.
- Distinguish physical `instantUtc`, original civil `clockTime`, and effective
  `chartTime`; retain `localTime` as a deprecated compatibility getter.
- Require `ephemeris` RC 1 and build against Taiyin `v1.0.0-rc.1`.

## 1.0.0-beta.10

- Add immutable Shen Sha catalogs, custom callback modules, selections, and
  standalone evaluation contexts. Built-in rules cannot be overwritten.
- Add explicit disposal, callback lifetime/reentry safeguards, and separate
  core-library and BaZi-library overrides.
- Require ephemeris beta.10 and bundle Taiyin beta.12 with the new C functions.

## 1.0.0-beta.9

- Build against Taiyin `v1.0.0-beta.11`, C ABI 11, and ephemeris beta.9.
- No BaZi API changes.

## 1.0.0-beta.8

- Keep in lockstep with ephemeris beta.8 and Taiyin `v1.0.0-beta.10`.
- No BaZi API changes.

## 1.0.0-beta.7

- Keep the extension in lockstep with ephemeris 1.0.0-beta.7 and native
  Taiyin `v1.0.0-beta.9`. No BaZi API changes.

## 1.0.0-beta.6

- Keep the extension release in lockstep with `ephemeris` 1.0.0-beta.6 and
  Taiyin 1.0.0-beta.8.

## 1.0.0-beta.5

- Keep the extension release in lockstep with `ephemeris` 1.0.0-beta.5 and
  Taiyin 1.0.0-beta.6.

## 1.0.0-beta.4

- Rebuild the bundled BaZi module against Taiyin 1.0.0-beta.5 and avoid
  unsupported internal-visibility attributes in MinGW builds.

## 1.0.0-beta.3

- Keep `calculateLocal` and `calculateInstant` on the configured fixed civil
  clock when the attached calendar uses a separate mean-solar day boundary.

## 1.0.0-beta.2

- Update the bundled BaZi module to Taiyin 1.0.0-beta.4 and C ABI 10.
- Use the core's canonicalized virtual chart clock at exact integer-hour
  boundaries without changing the physical UTC instant.

## 1.0.0-beta.1

- Promote the extension to beta in lockstep with `ephemeris`.
- Update the bundled BaZi native module to Taiyin 1.0.0-beta.3.

## 1.0.0-alpha.2

- Route `calculateLocal` and `calculateInstant` through the bound Chinese
  calendar context, including mean-solar-meridian conversion and propagated
  time-scale result flags.

## 1.0.0-alpha.1

- Require the ABI-9 `ephemeris` package.
- Add `calculateLocal` and `calculateInstant` complete-chart entry points.
- Return call-scoped result flags from Qi-Yun and Renyuan Siling operations.
- Ship and lazily load a separate `libtaiyin_bazi` native module.
- Add a four-worker isolate concurrency test.
