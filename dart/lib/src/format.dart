import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'types.dart';

bool _tzInitialized = false;
final RegExp _isoDateRe = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

void _ensureTimeZones() {
  if (!_tzInitialized) {
    tzdata.initializeTimeZones();
    _tzInitialized = true;
  }
}

tz.Location assertValidTimezone(String timezone) {
  if (timezone.isEmpty) {
    throw ArgumentError('Location timezone must be a non-empty IANA timezone string');
  }
  _ensureTimeZones();
  return tz.getLocation(timezone);
}

CalendarDate _assertValidCalendarDate(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1 || day > 31) {
    throw RangeError('Invalid calendar date: $year-$month-$day');
  }
  final probe = DateTime.utc(year, month, day);
  if (probe.year != year || probe.month != month || probe.day != day) {
    throw RangeError('Non-existent calendar date: $year-$month-$day');
  }
  return CalendarDate(year: year, month: month, day: day);
}

/// Normalize a CalendarDate, 'YYYY-MM-DD' String, or DateTime (interpreted in `timezone`)
/// into a validated CalendarDate.
CalendarDate resolveCalendarDate(Object input, String timezone) {
  final loc = assertValidTimezone(timezone);

  if (input is CalendarDate) {
    return _assertValidCalendarDate(input.year, input.month, input.day);
  }
  if (input is String) {
    final match = _isoDateRe.firstMatch(input.trim());
    if (match == null) {
      throw ArgumentError('Expected YYYY-MM-DD date string, got "$input"');
    }
    return _assertValidCalendarDate(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }
  if (input is DateTime) {
    final local = tz.TZDateTime.from(input.toUtc(), loc);
    return _assertValidCalendarDate(local.year, local.month, local.day);
  }
  throw ArgumentError('Unsupported date input: ${input.runtimeType}');
}

String formatTime12h(DateTime? date, String timezone) {
  if (date == null) return 'N/A';
  final loc = assertValidTimezone(timezone);
  final local = tz.TZDateTime.from(date.toUtc(), loc);
  final hour24 = local.hour;
  final ampm = hour24 < 12 ? 'AM' : 'PM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$hour12:${local.minute.toString().padLeft(2, '0')} $ampm';
}

String formatTime24h(
  DateTime? date,
  String timezone, {
  bool includeSeconds = false,
}) {
  if (date == null) return 'N/A';
  final loc = assertValidTimezone(timezone);
  final local = tz.TZDateTime.from(date.toUtc(), loc);
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  if (!includeSeconds) return '$hh:$mm';
  final ss = local.second.toString().padLeft(2, '0');
  return '$hh:$mm:$ss';
}

String formatDurationMmSs(int? ms) {
  if (ms == null) return 'N/A';
  final totalSeconds = (ms / 1000.0).round();
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')} min.';
}
