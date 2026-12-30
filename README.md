# dart-ephemeris ("Taiyin")

Astronomy and Chinese calendar tools for Dart and Flutter, backed by the
[Taiyin Ephemeris](https://github.com/RedSC1/taiyin-ephemeris) C++ engine.
**Start offline on desktop:** calculate positions, find eclipses, and convert
Chinese lunar dates without downloading ephemeris files. Load original
NASA/JPL BSP/SPK or compressed OPM2 data when you need precision ephemerides.

## Quick start on Dart Native

```sh
dart pub add ephemeris
```

Save this as `bin/quick_start.dart` and run `dart run bin/quick_start.dart`.
It needs no external ephemeris files on the supported desktops. Greatest
eclipse was on April 8 in UT1, already April 9 in China.

```dart
import 'package:ephemeris/ephemeris.dart' as eph;

void main() {
  final context = eph.Ephemeris.open().createContext();
  try {
    // 2024-01-01, 00:00 UT1.
    final start = eph.Ut1JulianDate.fromDouble(2460310.5);
    final mars = context.position.atUt1(eph.Body.mars, start).value;
    final eclipse = context.eclipses.nextSolarAtUt1(start).value;
    final lunar = context.chineseCalendar
        .fromSolar(const eph.SolarDate(year: 2024, month: 4, day: 9))
        .value;

    print('Mars longitude: ${mars.coordinates.first.toStringAsFixed(2)}°');
    final maximum = eclipse.maximum!.toDouble();
    print('Next solar eclipse: JD(UT1) ${maximum.toStringAsFixed(3)}');
    final lunarDate = '${lunar.year}-${lunar.month}-${lunar.day}';
    print('Chinese lunar date (April 9 in China): $lunarDate');
  } finally {
    context.close();
  }
}
```

```text
Mars longitude: 267.31°
Next solar eclipse: JD(UT1) 2460409.262
Chinese lunar date (April 9 in China): 2024-3-1
```

### What you can build

- **Sky and eclipse tools:** planet and fixed-star positions, rise/set,
  twilight, lunar phases, and global or local eclipses.
- **Calendars and charts:** Chinese lunar dates, solar terms, Ganzhi, house
  cusps, and sidereal positions. Install [BaZi](packages/ephemeris_bazi/) or
  [Ziwei Doushu](packages/ephemeris_ziwei/) separately when you need them.
- **Native applications:** typed Julian dates distinguish UT1 from other time
  scales, result records carry calculation flags, and worker isolates can use
  their own contexts.

### What ships, and how accurate is it?

| Planetary source | Major-body coverage | How to get it | Measured angular error |
| --- | --- | --- | --- |
| [Built-in semi-analytical model](https://github.com/RedSC1/taiyin-ephemeris/blob/v1.6.0/docs/semi_analytic_ephemeris.md) | Approx. astronomical years −6000 to +10000 | Default when no precision files are loaded | In 1600–2200 vs DE441: **0.0132–0.0364″ RMS** for Mercury through Neptune (heliocentric), **0.129″ RMS** for the Moon (geocentric) |
| [DE442 OPM2](https://github.com/RedSC1/taiyin-ephemeris/blob/v1.6.0/docs/ephemeris_data_packages.md#bundled-de442-validation) | Approx. 1550–2650 | Separate download | Sampled maximum vs original DE442: **0.000368″** geocentric, **0.000201″** heliocentric |
| [Full-range DE441 OPM2](https://github.com/RedSC1/taiyin-ephemeris/releases/tag/opm2-de441-full-v2) | Approx. 13,200 BCE to 17,191 CE | Separate download | [Sampled maximum](https://github.com/RedSC1/taiyin-ephemeris/blob/v1.6.0/docs/ephemeris_data_packages.md#full-range-validation-against-de441) vs original DE441: **0.000379″** geocentric |
| Original JPL BSP/SPK | Depends on the kernel | Supply a kernel | Evaluated directly; no OPM2 compression step |

These are geometric direction metrics, not accuracy bounds for final
apparent positions or eclipse times. The semi-analytical row reports RMS on a
modern grid; the OPM2 rows report sampled maxima over their product ranges.
They are not a same-grid benchmark. See the [accuracy notes](packages/ephemeris/doc/accuracy-and-data.md)
for body-specific and long-range results.

### Built-in houses and fixed stars

- **House cusps:** Release 1.1.0 includes Whole Sign, Equal, Porphyry,
  Placidus, Koch, Regiomontanus, Campanus, Alcabitius, Polich/Page, and Morinus.
  Version 1.3.0 adds Equal MC, Vehlow, Sripati, and Meridian (**14 total**).
- **Astrology in 1.3.0:** [sidereal house cusps](https://github.com/RedSC1/taiyin-ephemeris/blob/v1.6.0/docs/astrology_houses.md#sidereal-house-cusps)
  and **nine built-in ayanamshas**, including Lahiri, Fagan/Bradley, True Chitra,
  True Revati, True Pushya, and True Mula.
  [Geometric house placement](https://github.com/RedSC1/taiyin-ephemeris/blob/v1.6.0/docs/astrology_houses.md#geometric-house-placement)
  is available for **eight** systems, separately from longitude-only placement.
  Morinus uses its equatorial grid without the target’s ecliptic latitude.
- **[Lite fixed-star catalog](packages/ephemeris/README.md#fixed-stars):** **2,057 entries, 12,242 aliases**, about
  **0.56 MB**. Loaded automatically on Dart Native. It includes every HIP star used
  in Stellarium’s Chinese and twelve Western zodiac line figures, with names
  such as `角宿一` and `织女一`.

Native libraries are bundled for macOS arm64, Linux x64, and Windows x64.
The [experimental Web backend](packages/ephemeris/doc/web-backend.md) needs separately deployed JS/Wasm assets
and does not yet expose fixed-star calculations or Western astrology.

Version **1.6.0** uses matching Taiyin C++ 1.6.0 native libraries (C ABI 11).
The new sidereal house cusps, geometric house placements, and ayanamsha APIs
are Dart Native only.
See the [compatibility policy](packages/ephemeris/doc/index.md#compatibility-policy).

## More examples

The snippets below assume you have an open `context` like the one above.

### Solar and lunar eclipses

```dart
final searchStart =
    eph.Ut1JulianDate.fromDouble(2460310.5);

final solar = context.eclipses.nextSolarAtUt1(searchStart);
final lunar = context.eclipses.nextLunarAtUt1(searchStart);

print('Next solar eclipse: ${solar.value.kinds}');
print('Next lunar eclipse: ${lunar.value.kinds}');
final solarMaximum = solar.value.maximum;
if (solarMaximum != null) {
  print('Maximum UTC: ${context.time.utcCalendarFromUt1(solarMaximum).value}');
}
print('Execution flags: ${(solar.flags | lunar.flags).values}');
```

The eclipse service also supports contact times, local circumstances, global
routes and map products, and observer-specific visibility.

### Chinese calendar and Ganzhi

```dart
final instantUtc =
    DateTime.parse('2003-03-13T14:15:00+08:00').toUtcJulianDate();
final localTime = eph.AstroDateTime(2003, 3, 13, 14, 15); // UTC+08:00
final lunarDate = context.chineseCalendar.fromLocal(localTime);
final pillars = context.chineseCalendar.fourPillarsInstant(instantUtc);

print('Lunar date: ${lunarDate.value}');
print('Four pillars: ${pillars.value}');
print('Day NaYin: ${context.ganzhi.nayinElement(pillars.value.day)}');
```

The Chinese calendar and Ganzhi APIs are part of the core `ephemeris` package;
they do not require an extension package. The calendar context derives the UTC
instant from its configured fixed UTC offset when given a local wall clock.
A separately selected mean-solar meridian changes only the calendar day to
which new moons and solar terms belong. Alternatively, Dart's built-in `DateTime` can be converted
once with `toUtcJulianDate()`; its timezone identifies the physical instant,
while the calendar context still controls the fixed clock and day boundary.
Callers should not subtract the offset a second time.

## Astrology

Sidereal positions, ayanamsha models, house systems, precession, nutation, and
lunar points are included in the core package:

```dart
final instantUt1 = eph.Ut1JulianDate.fromDouble(2460409.25);
context.configuration.setObserverLocation(
  const eph.ObserverLocation(
    longitudeDegrees: 118.582,
    latitudeDegrees: 37.449,
  ),
);

final sun = context.astrology.siderealPositionAtUt1(
  eph.Body.sun,
  instantUt1,
  ayanamsha: eph.Ayanamsha.lahiri,
);
final houses = context.astrology.housesAtUt1(
  instantUt1,
  system: eph.HouseSystem.porphyry,
);

print('Sidereal Sun: ${sun.value.siderealLongitudeRadians} rad');
print('Ascendant: ${houses.value.ascendantRadians} rad');
print('House cusps: ${houses.value.cuspLongitudesRadians}');
```

## BaZi extension

Install and import the optional package:

```sh
dart pub add ephemeris_bazi
```

```dart
import 'package:ephemeris_bazi/ephemeris_bazi.dart';

final bazi = context.bazi;
final result = bazi.calculateLocal(
  eph.AstroDateTime(2003, 3, 13, 14, 15),
  gender: BaziGender.male,
);
final fromDay = bazi.calculateSolarDay(
  const eph.SolarDate(year: 2003, month: 3, day: 13),
  hour: 14,
  minute: 15,
  gender: BaziGender.male,
);

print('Four pillars: ${result.value.pillars}');
print('Qi-Yun start: ${result.value.qiyun.startCivilTime}');
print('Visible Ten Gods: ${result.value.chart.visibleTenGods}');
```

The cached BaZi context uses the calculation context's default Chinese-calendar
policy. `createBazi(calendar: ...)` can bind another calendar created by the
same `EphemerisContext`.
Use `BaziClock(mode: BaziClockMode.meanSolar/apparentSolar, ...)` when the
chart should use local mean or apparent ("true") solar time. Results keep the
physical `instantUtc`, original civil `clockTime`, and effective `chartTime`
separate.

## Ziwei Doushu extension

```sh
dart pub add ephemeris_ziwei
```

```dart
import 'package:ephemeris_ziwei/ephemeris_ziwei.dart';

final ziwei = context.ziwei;
final chartResult = ziwei.calculateLocal(
  eph.AstroDateTime(2003, 3, 13, 14, 15),
  gender: ZiweiGender.male,
);
final chart = chartResult.value;
try {
  final life = chart.palace(ZiweiPalace.life);
  print('Bureau: ${chart.anchors.bureau}');
  print('Life-palace stars: ${life.stars.map((star) => star.key)}');
} finally {
  chart.close();
}
```

The extension includes natal charts, independent TOML rule selections,
brightness and transformation overlays, decade-through-hour flow layers,
early/late Rat-hour navigation, and finite birth-time reverse lookup.
`calculateSolarDay()` and `calculateLunarDay()` accept a day plus explicit
clock fields; all high-level factories accept `ZiweiClock` for fixed-offset,
mean-solar, or apparent-solar chart time.

## Accuracy and ephemeris data

Taiyin supports its OPM2 compressed ephemeris format, NASA/JPL BSP/SPK kernels,
TKC1/Kepler fallback files, and a built-in semi-analytical route. Applications
can register files or directories with `Ephemeris.addSourcePath()`; the AUTO
router selects a compatible route from the loaded catalog.

For a typical major-body OPM2 product, the compression/reconstruction
difference from its source DE441 or DE442 ephemeris is on the order of
**0.001 arcsec**. This is a state-compression metric, not a blanket guarantee
for final apparent, topocentric, eclipse-contact, or historical-calendar
results. Those also depend on the selected source, coverage, time scales,
observer model, and requested corrections.

The current Dart packages bundle the native runtime, not a full planetary
OPM2/SPK archive. Without external data, the runtime can use its built-in
semi-analytical fallback over its declared interval. For precision work, load
an appropriate OPM2 product or an original NASA/JPL BSP/SPK kernel.

The separately downloadable
[full-range DE441 OPM2 data release](https://github.com/RedSC1/taiyin-ephemeris/releases/tag/opm2-de441-full-v2)
covers approximately 13,200 BCE through 17,191 CE. It is intentionally not
bundled in the Dart packages; applications can register its extracted
directory with `Ephemeris.addSourcePath()`.

See the core package's [accuracy and data notes](packages/ephemeris/doc/accuracy-and-data.md)
for scope, limitations, and route-selection guidance.

## Native loading and concurrency

Call `Ephemeris.open()` once in the main isolate to initialize the process-wide
runtime. Worker isolates use `Ephemeris.attach()` and create their own
`EphemerisContext`. Do not send native-backed Dart objects between isolates.

The base package owns `libtaiyin`; BaZi and Ziwei ship their own matching
`libtaiyin_bazi` and `libtaiyin_ziwei` modules. Environment-variable and
explicit-path overrides remain available for development and unsupported
platforms.

## Documentation

- [Documentation index](packages/ephemeris/doc/index.md)
- [Getting started](packages/ephemeris/doc/getting-started.md)
- [Time scales and Chinese-calendar policies](packages/ephemeris/doc/time-and-calendar.md)
- [Ephemeris data and route selection](packages/ephemeris/doc/data-and-routing.md)
- [Custom targets, houses, ayanamsha, and calculation models](packages/ephemeris/doc/customization.md)
- [Contexts, isolates, and ownership](packages/ephemeris/doc/contexts-and-isolates.md)
- [Positions, events, eclipses, and astrology](packages/ephemeris/doc/astronomy-workflows.md)
- [Accuracy and ephemeris data](packages/ephemeris/doc/accuracy-and-data.md)
- [Custom callback lifecycle](packages/ephemeris/doc/custom-target-lifecycle.md)
- [BaZi guide](packages/ephemeris_bazi/doc/guide.md)
- [Ziwei Doushu guide](packages/ephemeris_ziwei/doc/guide.md)

The public `///` comments generate the package API reference on pub.dev.

## Development

```sh
dart pub get
dart analyze packages
dart test packages/ephemeris/test
dart test packages/ephemeris_bazi/test
dart test packages/ephemeris_ziwei/test
```

Integration tests that require DE441 use the native source checkout's
`tests/data/de441-600y` fixture, with a legacy-path fallback for the currently
pinned core. Set `TAIYIN_OPM2_DATA_DIR` to override the path. The fixture is
not bundled in the Dart package.

Pull requests run formatting, analysis, and dartdoc generation. The complete
macOS/Linux/Windows native integration matrix runs only through a manual
`workflow_dispatch` or a `v*` release tag.

Optional stress matrices stay out of the ordinary test run:

```sh
TAIYIN_BAZI_STRESS_CASES=10000 \
  dart test packages/ephemeris_bazi/test/bazi_stress_test.dart
TAIYIN_ZIWEI_STRESS_CASES=10000 \
  dart test packages/ephemeris_ziwei/test/ziwei_oracle_test.dart
```

Version 1.1.0's partial experimental Web backend is documented in the
[support matrix](packages/ephemeris/doc/web-backend.md);
it is not a claim that every native service or callback already works on Web.

## Chinese calendar day boundary

For a fixed offset, `utcBoundaryEndJd` is a UTC Julian date. The first local
midnight at or after it starts UT1-based days, with the same offset. Omit it
for the core default or use `double.infinity` to keep UTC. Custom ΔT does not move the
cutoff. Pre-1972 dates and mean-solar meridians still use UT1. This does not
change general time conversions. Rebuild Web assets with `tool/build_web_backend.dart` for explicit cutoffs.

```dart
final config = const ChineseCalendarConfig.localAstronomicalUtcOffset(
  480, utcBoundaryEndJd: 2792453,
);
```

## Leap seconds and Hamburg hypothetical planets

`UtcDateTime(57753, 86400500000000)` denotes 2016-12-31 23:59:60.5 UTC
(MJD and nanoseconds of day). Convert to TT with `ctx.time.utcDateTimeToTt(label).value` and back with
`ctx.time.ttToUtcDateTime(tt).value`. TAI has matching methods. Physical conversions validate against
the leap table starting in 1972; they do not estimate leap labels via UT1.
Because `calendarParts()` returns an `AstroDateTime`, the constructor rejects
1582-10-05 through 1582-10-14 (the calendar reform gap) with a `RangeError`.

Download the optional [eight-orbit catalog](https://github.com/RedSC1/taiyin-ephemeris/tree/v1.6.0/extras/hamburg-neely) and call
`runtime.addSourceBytes("hamburg-neely.tkc1", bytes)` before creating a context.
Use `HamburgPlanet.cupido` and the other preset IDs. Only the catalog is
needed for heliocentric geometric positions. For geocentric apparent
positions also load a JPL DE BSP covering Sun and Earth and retain AUTO routing.


## License

The original Dart bindings and documentation are licensed under
[Apache-2.0](LICENSE). Each package ships its own `NOTICE` and keeps the
license and attribution for its bundled native library under
`lib/native/licenses/taiyin/`. Third-party material and data retain their
original terms.
