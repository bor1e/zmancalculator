import {
  addDaysToCalendarDate,
  solarEventUtc,
  validateCoordinates,
} from "./astronomy.js";
import { assertValidTimezone, formatTime12h, formatTime24h, resolveCalendarDate } from "./format.js";
import { CHABAD_ROUNDING_RULES, roundToMinute } from "./rounding.js";
import type {
  CandleLightingResult,
  DateInput,
  Location,
  ResolvedLocation,
  ZmanimExactTimes,
  ZmanimOptions,
  ZmanimResult,
  ZmanimRoundedTimes,
  ZmanKey,
} from "./types.js";

export const DEFAULT_CANDLE_LIGHTING_MINUTES = 18;

const MS_PER_MINUTE = 60_000;
const TWELVE_HOURS_MS = 12 * 60 * MS_PER_MINUTE;

/** Preset cities verified against Chabad.org. */
export const PRESET_CITIES = {
  nuremberg: {
    name: "Nuremberg, Germany",
    latitude: 49.4521,
    longitude: 11.0767,
    timezone: "Europe/Berlin",
    candleLightingMinutes: 18,
  },
  berlin: {
    name: "Berlin, Germany",
    latitude: 52.5167,
    longitude: 13.41,
    timezone: "Europe/Berlin",
    candleLightingMinutes: 18,
  },
  vienna: {
    name: "Vienna, Austria",
    latitude: 48.2082,
    longitude: 16.3738,
    timezone: "Europe/Vienna",
    candleLightingMinutes: 18,
  },
  munich: {
    name: "Munich, Germany",
    latitude: 48.1351,
    longitude: 11.582,
    timezone: "Europe/Berlin",
    candleLightingMinutes: 18,
  },
  frankfurt: {
    name: "Frankfurt, Germany",
    latitude: 50.1109,
    longitude: 8.6821,
    timezone: "Europe/Berlin",
    candleLightingMinutes: 18,
  },
  zurich: {
    name: "Zurich, Switzerland",
    latitude: 47.3769,
    longitude: 8.5417,
    timezone: "Europe/Zurich",
    candleLightingMinutes: 18,
  },
  jerusalem: {
    name: "Jerusalem, Israel",
    latitude: 31.7683,
    longitude: 35.2137,
    timezone: "Asia/Jerusalem",
    candleLightingMinutes: 40,
  },
  newYork: {
    name: "New York, NY",
    latitude: 40.7128,
    longitude: -74.006,
    timezone: "America/New_York",
    candleLightingMinutes: 18,
  },
} as const satisfies Record<string, Location>;

function resolveLocation(location: Location, options?: ZmanimOptions): ResolvedLocation {
  validateCoordinates(location.latitude, location.longitude);
  assertValidTimezone(location.timezone);
  const candleLightingMinutes =
    options?.candleLightingMinutes ??
    location.candleLightingMinutes ??
    DEFAULT_CANDLE_LIGHTING_MINUTES;

  if (!Number.isFinite(candleLightingMinutes) || candleLightingMinutes < 0) {
    throw new RangeError(
      `candleLightingMinutes must be a non-negative number, got ${candleLightingMinutes}`,
    );
  }

  return {
    name: location.name ?? `${location.latitude.toFixed(4)}, ${location.longitude.toFixed(4)}`,
    latitude: location.latitude,
    longitude: location.longitude,
    timezone: location.timezone,
    candleLightingMinutes,
  };
}

function addOffsetMs(base: Date | null, offsetMs: number | null): Date | null {
  if (base === null || offsetMs === null) {
    return null;
  }
  return new Date(base.getTime() + offsetMs);
}

function midpoint(start: Date | null, end: Date | null): Date | null {
  if (start === null || end === null) {
    return null;
  }
  return new Date((start.getTime() + end.getTime()) / 2);
}

function applyRounding(exact: ZmanimExactTimes): ZmanimRoundedTimes {
  const keys = Object.keys(CHABAD_ROUNDING_RULES) as ZmanKey[];
  const entries = keys.map((key) => [key, roundToMinute(exact[key], CHABAD_ROUNDING_RULES[key])]);
  return Object.fromEntries(entries) as ZmanimRoundedTimes;
}

/** Calculate full Chabad.org (Alter Rebbe / Baal HaTanya) zmanim for a date and location. */
export function calculateZmanim(
  dateInput: DateInput,
  location: Location,
  options?: ZmanimOptions,
): ZmanimResult {
  const resolvedLocation = resolveLocation(location, options);
  const calendarDate = resolveCalendarDate(dateInput, resolvedLocation.timezone);
  const { latitude, longitude, candleLightingMinutes } = resolvedLocation;

  const hanetz = solarEventUtc(calendarDate, latitude, longitude, 0.833, true);
  const shkiah = solarEventUtc(calendarDate, latitude, longitude, 0.833, false);
  const hanetzAmiti = solarEventUtc(calendarDate, latitude, longitude, 1.583, true);
  const shkiahAmitis = solarEventUtc(calendarDate, latitude, longitude, 1.583, false);

  const shaahZmanitMs =
    hanetzAmiti !== null && shkiahAmitis !== null
      ? (shkiahAmitis.getTime() - hanetzAmiti.getTime()) / 12
      : null;

  const chatzotHayom =
    hanetzAmiti !== null && shaahZmanitMs !== null
      ? addOffsetMs(hanetzAmiti, 6 * shaahZmanitMs)
      : null;

  let alotHashachar = solarEventUtc(calendarDate, latitude, longitude, 16.9, true);
  let alotUsedMidnightFallback = false;
  if (alotHashachar === null && chatzotHayom !== null) {
    // At high latitudes in summer when the sun stays above -16.9°, Alot falls back to
    // solar midnight (12 hours before Chatzot Hayom).
    alotHashachar = new Date(chatzotHayom.getTime() - TWELVE_HOURS_MS);
    alotUsedMidnightFallback = true;
  }

  const misheyakir = solarEventUtc(calendarDate, latitude, longitude, 10.2, true);
  const tzeitHakochavim = solarEventUtc(calendarDate, latitude, longitude, 6.0, false);
  const shabbatEnds = solarEventUtc(calendarDate, latitude, longitude, 8.5, false);

  const nextDay = addDaysToCalendarDate(calendarDate, 1);
  const nextHanetzAmiti = solarEventUtc(nextDay, latitude, longitude, 1.583, true);

  const exact: ZmanimExactTimes = {
    alotHashachar,
    misheyakir,
    hanetz,
    hanetzAmiti,
    sofZmanShema: addOffsetMs(hanetzAmiti, shaahZmanitMs !== null ? 3 * shaahZmanitMs : null),
    sofZmanTefillah: addOffsetMs(hanetzAmiti, shaahZmanitMs !== null ? 4 * shaahZmanitMs : null),
    sofZmanBiurChametz: addOffsetMs(hanetzAmiti, shaahZmanitMs !== null ? 5 * shaahZmanitMs : null),
    chatzotHayom,
    minchahGedolah: addOffsetMs(hanetzAmiti, shaahZmanitMs !== null ? 6.5 * shaahZmanitMs : null),
    minchahKetanah: addOffsetMs(shkiahAmitis, shaahZmanitMs !== null ? -2.5 * shaahZmanitMs : null),
    plagHaminchah: addOffsetMs(shkiahAmitis, shaahZmanitMs !== null ? -1.25 * shaahZmanitMs : null),
    candleLighting: addOffsetMs(shkiah, -candleLightingMinutes * MS_PER_MINUTE),
    shkiah,
    shkiahAmitis,
    tzeitHakochavim,
    shabbatEnds,
    chatzotHalailah: midpoint(shkiahAmitis, nextHanetzAmiti),
  };

  return {
    date: calendarDate,
    location: resolvedLocation,
    exact,
    rounded: applyRounding(exact),
    shaahZmanitMs,
    alotUsedMidnightFallback,
  };
}

/**
 * Calculate Shabbat / Yom Tov candle-lighting, sunset (shkiah), and nightfall (havdalah 8.5°)
 * with pre-formatted 12h and 24h strings in the location's timezone.
 */
export function calculateCandleLighting(
  dateInput: DateInput,
  location: Location,
  options?: ZmanimOptions,
): CandleLightingResult {
  const zmanim = calculateZmanim(dateInput, location, options);
  const tz = zmanim.location.timezone;

  return {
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
    formatted: {
      candleLighting12h: formatTime12h(zmanim.rounded.candleLighting, tz),
      candleLighting24h: formatTime24h(zmanim.rounded.candleLighting, tz),
      shkiah12h: formatTime12h(zmanim.rounded.shkiah, tz),
      shkiah24h: formatTime24h(zmanim.rounded.shkiah, tz),
      shabbatEnds12h: formatTime12h(zmanim.rounded.shabbatEnds, tz),
      shabbatEnds24h: formatTime24h(zmanim.rounded.shabbatEnds, tz),
    },
  };
}
