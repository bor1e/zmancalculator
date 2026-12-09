import 'astronomy.dart';
import 'format.dart';
import 'rounding.dart';
import 'types.dart';

const int defaultCandleLightingMinutes = 18;
const int _msPerMinute = 60000;
const int _twelveHoursMs = 12 * 60 * _msPerMinute;

class PresetCities {
  static const nuremberg = ZmanLocation(
    name: 'Nuremberg, Germany',
    latitude: 49.4521,
    longitude: 11.0767,
    timezone: 'Europe/Berlin',
    candleLightingMinutes: 18,
  );
  static const berlin = ZmanLocation(
    name: 'Berlin, Germany',
    latitude: 52.5167,
    longitude: 13.41,
    timezone: 'Europe/Berlin',
    candleLightingMinutes: 18,
  );
  static const vienna = ZmanLocation(
    name: 'Vienna, Austria',
    latitude: 48.2082,
    longitude: 16.3738,
    timezone: 'Europe/Vienna',
    candleLightingMinutes: 18,
  );
  static const munich = ZmanLocation(
    name: 'Munich, Germany',
    latitude: 48.1351,
    longitude: 11.582,
    timezone: 'Europe/Berlin',
    candleLightingMinutes: 18,
  );
  static const frankfurt = ZmanLocation(
    name: 'Frankfurt, Germany',
    latitude: 50.1109,
    longitude: 8.6821,
    timezone: 'Europe/Berlin',
    candleLightingMinutes: 18,
  );
  static const zurich = ZmanLocation(
    name: 'Zurich, Switzerland',
    latitude: 47.3769,
    longitude: 8.5417,
    timezone: 'Europe/Zurich',
    candleLightingMinutes: 18,
  );
  static const jerusalem = ZmanLocation(
    name: 'Jerusalem, Israel',
    latitude: 31.7683,
    longitude: 35.2137,
    timezone: 'Asia/Jerusalem',
    candleLightingMinutes: 40,
  );
  static const newYork = ZmanLocation(
    name: 'New York, NY',
    latitude: 40.7128,
    longitude: -74.006,
    timezone: 'America/New_York',
    candleLightingMinutes: 18,
  );
}

ResolvedLocation _resolveLocation(ZmanLocation location, ZmanimOptions? options) {
  validateCoordinates(location.latitude, location.longitude);
  assertValidTimezone(location.timezone);
  final minutes =
      options?.candleLightingMinutes ??
      location.candleLightingMinutes ??
      defaultCandleLightingMinutes;
  if (minutes < 0) {
    throw RangeError('candleLightingMinutes must be non-negative, got $minutes');
  }
  return ResolvedLocation(
    name:
        location.name ??
        '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
    latitude: location.latitude,
    longitude: location.longitude,
    timezone: location.timezone,
    candleLightingMinutes: minutes,
  );
}

DateTime? _addOffsetMs(DateTime? base, int? offsetMs) {
  if (base == null || offsetMs == null) return null;
  return DateTime.fromMillisecondsSinceEpoch(
    base.millisecondsSinceEpoch + offsetMs,
    isUtc: true,
  );
}

DateTime? _midpoint(DateTime? start, DateTime? end) {
  if (start == null || end == null) return null;
  return DateTime.fromMillisecondsSinceEpoch(
    ((start.millisecondsSinceEpoch + end.millisecondsSinceEpoch) / 2).round(),
    isUtc: true,
  );
}

ZmanimResult calculateZmanim(
  Object dateInput,
  ZmanLocation location, {
  ZmanimOptions? options,
}) {
  final resolved = _resolveLocation(location, options);
  final calendarDate = resolveCalendarDate(dateInput, resolved.timezone);
  final lat = resolved.latitude;
  final lon = resolved.longitude;

  final hanetz = solarEventUtc(calendarDate, lat, lon, 0.833, true);
  final shkiah = solarEventUtc(calendarDate, lat, lon, 0.833, false);
  final hanetzAmiti = solarEventUtc(calendarDate, lat, lon, 1.583, true);
  final shkiahAmitis = solarEventUtc(calendarDate, lat, lon, 1.583, false);

  final shaahZmanitMs = (hanetzAmiti != null && shkiahAmitis != null)
      ? ((shkiahAmitis.millisecondsSinceEpoch - hanetzAmiti.millisecondsSinceEpoch) / 12.0)
            .round()
      : null;

  final chatzotHayom = _addOffsetMs(
    hanetzAmiti,
    shaahZmanitMs != null ? 6 * shaahZmanitMs : null,
  );

  var alotHashachar = solarEventUtc(calendarDate, lat, lon, 16.9, true);
  var alotUsedMidnightFallback = false;
  if (alotHashachar == null && chatzotHayom != null) {
    alotHashachar = DateTime.fromMillisecondsSinceEpoch(
      chatzotHayom.millisecondsSinceEpoch - _twelveHoursMs,
      isUtc: true,
    );
    alotUsedMidnightFallback = true;
  }

  final misheyakir = solarEventUtc(calendarDate, lat, lon, 10.2, true);
  final tzeitHakochavim = solarEventUtc(calendarDate, lat, lon, 6.0, false);
  final shabbatEnds = solarEventUtc(calendarDate, lat, lon, 8.5, false);

  final nextDay = addDaysToCalendarDate(calendarDate, 1);
  final nextHanetzAmiti = solarEventUtc(nextDay, lat, lon, 1.583, true);

  final exact = ZmanimExactTimes(
    alotHashachar: alotHashachar,
    misheyakir: misheyakir,
    hanetz: hanetz,
    hanetzAmiti: hanetzAmiti,
    sofZmanShema: _addOffsetMs(hanetzAmiti, shaahZmanitMs != null ? 3 * shaahZmanitMs : null),
    sofZmanTefillah: _addOffsetMs(hanetzAmiti, shaahZmanitMs != null ? 4 * shaahZmanitMs : null),
    sofZmanBiurChametz: _addOffsetMs(hanetzAmiti, shaahZmanitMs != null ? 5 * shaahZmanitMs : null),
    chatzotHayom: chatzotHayom,
    minchahGedolah: _addOffsetMs(
      hanetzAmiti,
      shaahZmanitMs != null ? (6.5 * shaahZmanitMs).round() : null,
    ),
    minchahKetanah: _addOffsetMs(
      shkiahAmitis,
      shaahZmanitMs != null ? (-2.5 * shaahZmanitMs).round() : null,
    ),
    plagHaminchah: _addOffsetMs(
      shkiahAmitis,
      shaahZmanitMs != null ? (-1.25 * shaahZmanitMs).round() : null,
    ),
    candleLighting: _addOffsetMs(shkiah, -resolved.candleLightingMinutes * _msPerMinute),
    shkiah: shkiah,
    shkiahAmitis: shkiahAmitis,
    tzeitHakochavim: tzeitHakochavim,
    shabbatEnds: shabbatEnds,
    chatzotHalailah: _midpoint(shkiahAmitis, nextHanetzAmiti),
  );

  final rounded = ZmanimTimes(
    alotHashachar: roundToMinute(exact.alotHashachar, chabadRoundingRules[ZmanKey.alotHashachar]!),
    misheyakir: roundToMinute(exact.misheyakir, chabadRoundingRules[ZmanKey.misheyakir]!),
    hanetz: roundToMinute(exact.hanetz, chabadRoundingRules[ZmanKey.hanetz]!),
    sofZmanShema: roundToMinute(exact.sofZmanShema, chabadRoundingRules[ZmanKey.sofZmanShema]!),
    sofZmanTefillah: roundToMinute(exact.sofZmanTefillah, chabadRoundingRules[ZmanKey.sofZmanTefillah]!),
    sofZmanBiurChametz: roundToMinute(exact.sofZmanBiurChametz, chabadRoundingRules[ZmanKey.sofZmanBiurChametz]!),
    chatzotHayom: roundToMinute(exact.chatzotHayom, chabadRoundingRules[ZmanKey.chatzotHayom]!),
    minchahGedolah: roundToMinute(exact.minchahGedolah, chabadRoundingRules[ZmanKey.minchahGedolah]!),
    minchahKetanah: roundToMinute(exact.minchahKetanah, chabadRoundingRules[ZmanKey.minchahKetanah]!),
    plagHaminchah: roundToMinute(exact.plagHaminchah, chabadRoundingRules[ZmanKey.plagHaminchah]!),
    candleLighting: roundToMinute(exact.candleLighting, chabadRoundingRules[ZmanKey.candleLighting]!),
    shkiah: roundToMinute(exact.shkiah, chabadRoundingRules[ZmanKey.shkiah]!),
    tzeitHakochavim: roundToMinute(exact.tzeitHakochavim, chabadRoundingRules[ZmanKey.tzeitHakochavim]!),
    shabbatEnds: roundToMinute(exact.shabbatEnds, chabadRoundingRules[ZmanKey.shabbatEnds]!),
    chatzotHalailah: roundToMinute(exact.chatzotHalailah, chabadRoundingRules[ZmanKey.chatzotHalailah]!),
  );

  return ZmanimResult(
    date: calendarDate,
    location: resolved,
    exact: exact,
    rounded: rounded,
    shaahZmanitMs: shaahZmanitMs,
    alotUsedMidnightFallback: alotUsedMidnightFallback,
  );
}

CandleLightingResult calculateCandleLighting(
  Object dateInput,
  ZmanLocation location, {
  ZmanimOptions? options,
}) {
  final zmanim = calculateZmanim(dateInput, location, options: options);
  final tz = zmanim.location.timezone;

  return CandleLightingResult(
    date: zmanim.date,
    location: zmanim.location,
    offsetMinutes: zmanim.location.candleLightingMinutes,
    candleLighting: zmanim.rounded.candleLighting,
    candleLightingExact: zmanim.exact.candleLighting,
    shkiah: zmanim.rounded.shkiah,
    shkiahExact: zmanim.exact.shkiah,
    shabbatEnds: zmanim.rounded.shabbatEnds,
    shabbatEndsExact: zmanim.exact.shabbatEnds,
    plagHaminchah: zmanim.rounded.plagHaminchah,
    formatted: CandleLightingFormatted(
      candleLighting12h: formatTime12h(zmanim.rounded.candleLighting, tz),
      candleLighting24h: formatTime24h(zmanim.rounded.candleLighting, tz),
      shkiah12h: formatTime12h(zmanim.rounded.shkiah, tz),
      shkiah24h: formatTime24h(zmanim.rounded.shkiah, tz),
      shabbatEnds12h: formatTime12h(zmanim.rounded.shabbatEnds, tz),
      shabbatEnds24h: formatTime24h(zmanim.rounded.shabbatEnds, tz),
    ),
  );
}
