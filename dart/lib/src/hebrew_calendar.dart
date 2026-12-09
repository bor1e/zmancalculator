import 'types.dart';

const int _msPerDay = 86400000;
const int _unixEpochRd = 719163;
const int _hebrewEpochRd = -1373428;

const Map<HebrewMonth, String> _hebrewMonthNames = {
  HebrewMonth.nisan: 'Nisan',
  HebrewMonth.iyar: 'Iyar',
  HebrewMonth.sivan: 'Sivan',
  HebrewMonth.tammuz: 'Tammuz',
  HebrewMonth.av: 'Av',
  HebrewMonth.elul: 'Elul',
  HebrewMonth.tishrei: 'Tishrei',
  HebrewMonth.cheshvan: 'Cheshvan',
  HebrewMonth.kislev: 'Kislev',
  HebrewMonth.tevet: 'Tevet',
  HebrewMonth.shevat: 'Shevat',
  HebrewMonth.adar: 'Adar',
  HebrewMonth.adarII: 'Adar II',
};

const List<HebrewMonth> _nonLeapOrder = [
  HebrewMonth.tishrei,
  HebrewMonth.cheshvan,
  HebrewMonth.kislev,
  HebrewMonth.tevet,
  HebrewMonth.shevat,
  HebrewMonth.adar,
  HebrewMonth.nisan,
  HebrewMonth.iyar,
  HebrewMonth.sivan,
  HebrewMonth.tammuz,
  HebrewMonth.av,
  HebrewMonth.elul,
];

const List<HebrewMonth> _leapOrder = [
  HebrewMonth.tishrei,
  HebrewMonth.cheshvan,
  HebrewMonth.kislev,
  HebrewMonth.tevet,
  HebrewMonth.shevat,
  HebrewMonth.adar,
  HebrewMonth.adarII,
  HebrewMonth.nisan,
  HebrewMonth.iyar,
  HebrewMonth.sivan,
  HebrewMonth.tammuz,
  HebrewMonth.av,
  HebrewMonth.elul,
];

bool isHebrewLeapYear(int year) => ((7 * year + 1) % 19) < 7;

int hebrewCalendarElapsedDays(int year) {
  final months = ((235 * year - 234) / 19).floor();
  final parts = 204 + 793 * (months % 1080);
  final hours = 5 + 12 * months + 793 * (months ~/ 1080) + (parts ~/ 1080);
  var day = 1 + 29 * months + (hours ~/ 24);
  final conjParts = 1080 * (hours % 24) + (parts % 1080);

  if (conjParts >= 19440 ||
      (!isHebrewLeapYear(year) && day % 7 == 2 && conjParts >= 9924) ||
      (isHebrewLeapYear(year - 1) && day % 7 == 1 && conjParts >= 16789)) {
    day += 1;
  }

  if (day % 7 == 0 || day % 7 == 3 || day % 7 == 5) {
    day += 1;
  }

  return day;
}

int roshHashanahRd(int year) => _hebrewEpochRd + hebrewCalendarElapsedDays(year);

int hebrewYearDays(int year) =>
    hebrewCalendarElapsedDays(year + 1) - hebrewCalendarElapsedDays(year);

int hebrewMonthDays(int year, HebrewMonth month) => switch (month) {
      HebrewMonth.nisan ||
      HebrewMonth.sivan ||
      HebrewMonth.av ||
      HebrewMonth.tishrei ||
      HebrewMonth.shevat => 30,
      HebrewMonth.iyar ||
      HebrewMonth.tammuz ||
      HebrewMonth.elul ||
      HebrewMonth.tevet ||
      HebrewMonth.adarII => 29,
      HebrewMonth.cheshvan => hebrewYearDays(year) % 10 == 5 ? 30 : 29,
      HebrewMonth.kislev => hebrewYearDays(year) % 10 == 3 ? 29 : 30,
      HebrewMonth.adar => isHebrewLeapYear(year) ? 30 : 29,
    };

int gregorianToRd(CalendarDate date) =>
    (DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch / _msPerDay)
        .floor() +
    _unixEpochRd;

/// Return day of week for a Gregorian CalendarDate (0 = Sunday .. 6 = Saturday).
int dayOfWeek(CalendarDate date) =>
    DateTime.utc(date.year, date.month, date.day).weekday % 7;

int hebrewToRd(int year, HebrewMonth month, int day) {
  final leap = isHebrewLeapYear(year);
  if (month == HebrewMonth.adarII && !leap) {
    throw RangeError('Hebrew year $year is not a leap year and has no Adar II');
  }
  final maxDay = hebrewMonthDays(year, month);
  if (day < 1 || day > maxDay) {
    throw RangeError('Invalid Hebrew day $day for month ${month.name} in year $year');
  }

  var rd = roshHashanahRd(year);
  final order = leap ? _leapOrder : _nonLeapOrder;
  for (final m in order) {
    if (m == month) {
      return rd + day - 1;
    }
    rd += hebrewMonthDays(year, m);
  }
  throw RangeError('Unsupported Hebrew month: $month');
}

HebrewDate gregorianToHebrew(CalendarDate date) {
  final rd = gregorianToRd(date);
  var year = ((rd - _hebrewEpochRd) / 365.2468).floor() + 1;
  while (roshHashanahRd(year + 1) <= rd) {
    year += 1;
  }
  while (roshHashanahRd(year) > rd) {
    year -= 1;
  }

  final leap = isHebrewLeapYear(year);
  final order = leap ? _leapOrder : _nonLeapOrder;
  var remaining = rd - roshHashanahRd(year);

  for (final month in order) {
    final length = hebrewMonthDays(year, month);
    if (remaining < length) {
      final monthName =
          month == HebrewMonth.adar && leap ? 'Adar I' : _hebrewMonthNames[month]!;
      return HebrewDate(
        year: year,
        month: month,
        day: remaining + 1,
        monthName: monthName,
        isLeapYear: leap,
      );
    }
    remaining -= length;
  }

  throw StateError('Failed to resolve Hebrew date for $date');
}
