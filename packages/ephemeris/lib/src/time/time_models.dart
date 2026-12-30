import 'astro_date_time.dart';
import 'julian_date.dart';
import 'time_scale.dart';

/// Gregorian UTC label; leap validity is checked on conversion to TAI/TT.
///
/// The constructor excludes Gregorian 1582-10-05 through 1582-10-14,
/// which [AstroDateTime] cannot represent in [calendarParts].
final class UtcDateTime {
  final int mjd;
  final int nanosOfDay;
  UtcDateTime(this.mjd, this.nanosOfDay) {
    RangeError.checkValueInInterval(mjd, -678575, 2973483, 'mjd');
    // Gregorian 1582-10-15 is MJD -100840; the previous ten labels were skipped.
    const firstGregorianMjd = -100840;
    if (mjd >= firstGregorianMjd - 10 && mjd < firstGregorianMjd) {
      throw RangeError.value(
        mjd,
        'mjd',
        'Date lies in the 1582 calendar reform gap',
      );
    }
    RangeError.checkValueInInterval(
      nanosOfDay,
      0,
      86401000000000 - 1,
      'nanosOfDay',
    );
  }
  factory UtcDateTime.fromCalendar(AstroDateTime a) {
    final date = DateTime.utc(a.year, a.month, a.day);
    if (date.day != a.day) throw ArgumentError('Invalid Gregorian UTC date');
    return UtcDateTime(
      date.millisecondsSinceEpoch ~/ 86400000 + 40587,
      (a.hour * 3600 + a.minute * 60 + a.second) * 1000000000 + a.nanosecond,
    );
  }
  AstroDateTime calendarParts() {
    final date = DateTime.fromMillisecondsSinceEpoch(
      (mjd - 40587) * 86400000,
      isUtc: true,
    );
    final sec = nanosOfDay ~/ 1000000000;
    final minute = sec == 86400 ? 1439 : sec ~/ 60;
    return AstroDateTime(
      date.year,
      date.month,
      date.day,
      minute ~/ 60,
      minute % 60,
      sec - minute * 60,
      nanosOfDay % 1000000000,
    );
  }
}

enum TdbModel {
  fastPeriodic(0),
  sofaFull(1);

  const TdbModel(this.id);
  final int id;
}

enum DeltaTModel {
  estimatedDefault(0),
  estimatedDe441(1);

  const DeltaTModel(this.id);
  final int id;
}

enum EphemerisFamily {
  unknown(0),
  de200(200),
  de245(245),
  de403(403),
  de404(404),
  de405(405),
  de406(406),
  de421(421),
  de422(422),
  de430(430),
  de431(431),
  de440(440),
  de441(441),
  de442(442);

  const EphemerisFamily(this.id);
  final int id;
}

/// Historical Delta-T tidal acceleration convention.
enum LunarTidalAccelerationMode {
  fromEphemerisFamily(0),
  unadjusted(1),
  explicit(2);

  const LunarTidalAccelerationMode(this.id);
  final int id;
}

/// Built-in tidal acceleration presets. Custom IDs start at 1000.
enum LunarTidalAccelerationModel {
  de200(200),
  de245(245),
  de403(403),
  de404(404),
  de405(405),
  de406(406),
  de421(421),
  de422(422),
  de430(430),
  de431(431),
  de441(441);

  const LunarTidalAccelerationModel(this.id);
  final int id;
}

enum TimeScaleRoute {
  none(0),
  preciseUtcEop(1),
  estimatedDeltaT(2),
  unknown(-1);

  const TimeScaleRoute(this.id);
  final int id;

  static TimeScaleRoute fromId(int id) {
    return values.where((value) => value.id == id).firstOrNull ?? unknown;
  }
}

enum TimeScaleFallbackReason {
  none(0),
  missingEopTable(1),
  eopOutOfRange(2),
  leapSecondUnavailable(3),
  unknown(-1);

  const TimeScaleFallbackReason(this.id);
  final int id;

  static TimeScaleFallbackReason fromId(int id) {
    return values.where((value) => value.id == id).firstOrNull ?? unknown;
  }
}

enum TimeScaleDiagnosticFlag {
  usedLeapSeconds(1 << 0),
  usedEop(1 << 1),
  usedDeltaTModel(1 << 2);

  const TimeScaleDiagnosticFlag(this.mask);
  final int mask;
}

final class PreciseTimeScales {
  const PreciseTimeScales({
    required this.utc,
    required this.tai,
    required this.tt,
    required this.ut1,
    required this.tdb,
    required this.taiMinusUtcSeconds,
    required this.dut1Seconds,
    required this.deltaTSeconds,
  });

  final JulianDate<UtcScale> utc;
  final JulianDate<TaiScale> tai;
  final JulianDate<TtScale> tt;
  final JulianDate<Ut1Scale> ut1;
  final JulianDate<TdbScale> tdb;
  final double taiMinusUtcSeconds;
  final double dut1Seconds;
  final double deltaTSeconds;
}

final class EstimatedTimeScales {
  const EstimatedTimeScales({
    required this.ut1,
    required this.tt,
    required this.tdb,
    required this.deltaTSeconds,
  });

  final JulianDate<Ut1Scale> ut1;
  final JulianDate<TtScale> tt;
  final JulianDate<TdbScale> tdb;
  final double deltaTSeconds;
}

final class TimeScaleDiagnostic {
  TimeScaleDiagnostic({
    required this.route,
    required this.rawRouteId,
    required this.fallbackReason,
    required this.rawFallbackReasonId,
    required Set<TimeScaleDiagnosticFlag> flags,
    required this.tdbModelId,
    required this.deltaTModelId,
    required this.ephemerisFamilyId,
    required this.taiMinusUtcSeconds,
    required this.dut1Seconds,
    required this.deltaTSeconds,
  }) : flags = Set.unmodifiable(flags);

  final TimeScaleRoute route;
  final int rawRouteId;
  final TimeScaleFallbackReason fallbackReason;
  final int rawFallbackReasonId;
  final Set<TimeScaleDiagnosticFlag> flags;
  final int tdbModelId;
  final int deltaTModelId;
  final int ephemerisFamilyId;
  final double taiMinusUtcSeconds;
  final double dut1Seconds;
  final double deltaTSeconds;
}

final class TimeScaleResult<T> {
  const TimeScaleResult({required this.value, required this.diagnostic});

  final T value;
  final TimeScaleDiagnostic diagnostic;
}
