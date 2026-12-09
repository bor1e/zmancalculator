import type { CalendarDate } from "./types.js";

const DEG_TO_RAD = Math.PI / 180;
const RAD_TO_DEG = 180 / Math.PI;
const MS_PER_MINUTE = 60_000;

function toRadians(deg: number): number {
  return deg * DEG_TO_RAD;
}

function toDegrees(rad: number): number {
  return rad * RAD_TO_DEG;
}

function normalizeDegrees(deg: number): number {
  const mod = deg % 360;
  return mod < 0 ? mod + 360 : mod;
}

/** Validate geographic coordinates before solving solar hour angles. */
export function validateCoordinates(latitude: number, longitude: number): void {
  if (!Number.isFinite(latitude) || latitude < -90 || latitude > 90) {
    throw new RangeError(`Latitude must be between -90 and 90, got ${latitude}`);
  }
  if (!Number.isFinite(longitude) || longitude < -180 || longitude > 180) {
    throw new RangeError(`Longitude must be between -180 and 180, got ${longitude}`);
  }
}

/** Compute Julian Day at 00:00 UTC for a Gregorian calendar date (Jean Meeus). */
export function julianDay(year: number, month: number, day: number): number {
  let y = year;
  let m = month;
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  const a = Math.floor(y / 100);
  const b = 2 - a + Math.floor(a / 4);
  return Math.floor(365.25 * (y + 4716)) + Math.floor(30.6001 * (m + 1)) + day + b - 1524.5;
}

/** Return solar declination (degrees) and equation of time (minutes) for a Julian Day. */
export function solarDeclinationAndEot(jd: number): {
  readonly declinationDeg: number;
  readonly equationOfTimeMin: number;
} {
  const t = (jd - 2451545.0) / 36525.0;
  const l0 = normalizeDegrees(280.46646 + t * (36000.76983 + 0.0003032 * t));
  const m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
  const mRad = toRadians(m);
  const e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);

  const eqCenter =
    Math.sin(mRad) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
    Math.sin(2 * mRad) * (0.019993 - 0.000101 * t) +
    Math.sin(3 * mRad) * 0.000289;
  const sunTrueLong = l0 + eqCenter;
  const omegaRad = toRadians(125.04 - 1934.136 * t);
  const lambdaApp = sunTrueLong - 0.00569 - 0.00478 * Math.sin(omegaRad);

  const meanObliq =
    23 + (26 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60) / 60;
  const obliqRad = toRadians(meanObliq + 0.00256 * Math.cos(omegaRad));

  const declinationDeg = toDegrees(
    Math.asin(Math.sin(obliqRad) * Math.sin(toRadians(lambdaApp))),
  );

  const y = Math.tan(obliqRad / 2) ** 2;
  const l0Rad = toRadians(l0);
  const equationOfTimeMin =
    4 *
    toDegrees(
      y * Math.sin(2 * l0Rad) -
        2 * e * Math.sin(mRad) +
        4 * e * y * Math.sin(mRad) * Math.cos(2 * l0Rad) -
        0.5 * y * y * Math.sin(4 * l0Rad) -
        1.25 * e * e * Math.sin(2 * mRad),
    );

  return { declinationDeg, equationOfTimeMin };
}

/** Shift a Gregorian CalendarDate by a whole number of days in UTC. */
export function addDaysToCalendarDate(date: CalendarDate, deltaDays: number): CalendarDate {
  const shifted = new Date(Date.UTC(date.year, date.month - 1, date.day + deltaDays));
  return {
    year: shifted.getUTCFullYear(),
    month: shifted.getUTCMonth() + 1,
    day: shifted.getUTCDate(),
  };
}

/**
 * Compute the UTC instant when the sun's center reaches `depressionDeg` below the geometric
 * horizon on `date`, or `null` if the sun never reaches that angle on `date`.
 */
export function solarEventUtc(
  date: CalendarDate,
  latitude: number,
  longitude: number,
  depressionDeg: number,
  isSunrise: boolean,
): Date | null {
  validateCoordinates(latitude, longitude);
  const jd0 = julianDay(date.year, date.month, date.day);
  let tMin = (isSunrise ? 360.0 : 1080.0) - 4.0 * longitude;
  const zenithRad = toRadians(90.0 + depressionDeg);
  const latRad = toRadians(latitude);
  const cosLat = Math.cos(latRad);
  const tanLat = Math.tan(latRad);

  for (let i = 0; i < 5; i += 1) {
    const { declinationDeg, equationOfTimeMin } = solarDeclinationAndEot(jd0 + tMin / 1440.0);
    const declRad = toRadians(declinationDeg);
    const denom = cosLat * Math.cos(declRad);
    if (denom === 0) {
      return null;
    }
    const cosHa = Math.cos(zenithRad) / denom - tanLat * Math.tan(declRad);
    if (cosHa > 1.0 || cosHa < -1.0) {
      return null;
    }
    const haDeg = toDegrees(Math.acos(cosHa));
    tMin = 720.0 - 4.0 * (longitude + (isSunrise ? haDeg : -haDeg)) - equationOfTimeMin;
  }

  const dayStartMs = Date.UTC(date.year, date.month - 1, date.day);
  return new Date(dayStartMs + tMin * MS_PER_MINUTE);
}
