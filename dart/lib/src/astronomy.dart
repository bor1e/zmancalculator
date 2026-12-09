import 'dart:math' as math;

import 'types.dart';

const double _degToRad = math.pi / 180.0;
const double _radToDeg = 180.0 / math.pi;
const double _msPerMinute = 60000.0;

double _toRadians(double deg) => deg * _degToRad;
double _toDegrees(double rad) => rad * _radToDeg;

double _normalizeDegrees(double deg) {
  final mod = deg % 360.0;
  return mod < 0 ? mod + 360.0 : mod;
}

void validateCoordinates(double latitude, double longitude) {
  if (!latitude.isFinite || latitude < -90.0 || latitude > 90.0) {
    throw RangeError('Latitude must be between -90 and 90, got $latitude');
  }
  if (!longitude.isFinite || longitude < -180.0 || longitude > 180.0) {
    throw RangeError('Longitude must be between -180 and 180, got $longitude');
  }
}

double julianDay(int year, int month, int day) {
  var y = year;
  var m = month;
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final a = (y / 100.0).floor();
  final b = 2 - a + (a / 4.0).floor();
  return (365.25 * (y + 4716)).floorToDouble() +
      (30.6001 * (m + 1)).floorToDouble() +
      day +
      b -
      1524.5;
}

({double declinationDeg, double equationOfTimeMin}) solarDeclinationAndEot(
  double jd,
) {
  final t = (jd - 2451545.0) / 36525.0;
  final l0 = _normalizeDegrees(280.46646 + t * (36000.76983 + 0.0003032 * t));
  final m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
  final mRad = _toRadians(m);
  final e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);

  final eqCenter =
      math.sin(mRad) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
          math.sin(2 * mRad) * (0.019993 - 0.000101 * t) +
          math.sin(3 * mRad) * 0.000289;
  final sunTrueLong = l0 + eqCenter;
  final omegaRad = _toRadians(125.04 - 1934.136 * t);
  final lambdaApp = sunTrueLong - 0.00569 - 0.00478 * math.sin(omegaRad);

  final meanObliq =
      23.0 +
          (26.0 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60.0) /
              60.0;
  final obliqRad = _toRadians(meanObliq + 0.00256 * math.cos(omegaRad));

  final declinationDeg = _toDegrees(
    math.asin(math.sin(obliqRad) * math.sin(_toRadians(lambdaApp))),
  );

  final y = math.pow(math.tan(obliqRad / 2.0), 2).toDouble();
  final l0Rad = _toRadians(l0);
  final equationOfTimeMin = 4.0 *
      _toDegrees(
        y * math.sin(2 * l0Rad) -
            2 * e * math.sin(mRad) +
            4 * e * y * math.sin(mRad) * math.cos(2 * l0Rad) -
            0.5 * y * y * math.sin(4 * l0Rad) -
            1.25 * e * e * math.sin(2 * mRad),
      );

  return (declinationDeg: declinationDeg, equationOfTimeMin: equationOfTimeMin);
}

CalendarDate addDaysToCalendarDate(CalendarDate date, int deltaDays) {
  final shifted = DateTime.utc(date.year, date.month, date.day + deltaDays);
  return CalendarDate(
    year: shifted.year,
    month: shifted.month,
    day: shifted.day,
  );
}

DateTime? solarEventUtc(
  CalendarDate date,
  double latitude,
  double longitude,
  double depressionDeg,
  bool isSunrise,
) {
  validateCoordinates(latitude, longitude);
  final jd0 = julianDay(date.year, date.month, date.day);
  var tMin = (isSunrise ? 360.0 : 1080.0) - 4.0 * longitude;
  final zenithRad = _toRadians(90.0 + depressionDeg);
  final latRad = _toRadians(latitude);
  final cosLat = math.cos(latRad);
  final tanLat = math.tan(latRad);

  for (var i = 0; i < 5; i++) {
    final solar = solarDeclinationAndEot(jd0 + tMin / 1440.0);
    final declRad = _toRadians(solar.declinationDeg);
    final denom = cosLat * math.cos(declRad);
    if (denom == 0.0) {
      return null;
    }
    final cosHa = math.cos(zenithRad) / denom - tanLat * math.tan(declRad);
    if (cosHa > 1.0 || cosHa < -1.0) {
      return null;
    }
    final haDeg = _toDegrees(math.acos(cosHa));
    tMin =
        720.0 -
        4.0 * (longitude + (isSunrise ? haDeg : -haDeg)) -
        solar.equationOfTimeMin;
  }

  final dayStartMs = DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch;
  return DateTime.fromMillisecondsSinceEpoch(
    (dayStartMs + tMin * _msPerMinute).round(),
    isUtc: true,
  );
}
