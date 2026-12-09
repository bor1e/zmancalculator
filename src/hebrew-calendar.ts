import type { CalendarDate, HebrewDate, HebrewMonth } from "./types.js";

const MS_PER_DAY = 86_400_000;
const UNIX_EPOCH_RD = 719_163;
const HEBREW_EPOCH_RD = -1_373_428;

const HEBREW_MONTH_NAMES: Readonly<Record<HebrewMonth, string>> = {
  1: "Nisan",
  2: "Iyar",
  3: "Sivan",
  4: "Tammuz",
  5: "Av",
  6: "Elul",
  7: "Tishrei",
  8: "Cheshvan",
  9: "Kislev",
  10: "Tevet",
  11: "Shevat",
  12: "Adar",
  13: "Adar II",
};

const NON_LEAP_MONTH_ORDER: readonly HebrewMonth[] = [7, 8, 9, 10, 11, 12, 1, 2, 3, 4, 5, 6];
const LEAP_MONTH_ORDER: readonly HebrewMonth[] = [7, 8, 9, 10, 11, 12, 13, 1, 2, 3, 4, 5, 6];

/** Return true if `year` is a Hebrew leap year (13 months, with Adar I and Adar II). */
export function isHebrewLeapYear(year: number): boolean {
  const mod = (7 * year + 1) % 19;
  return (mod < 0 ? mod + 19 : mod) < 7;
}

/** Compute elapsed days from the Hebrew epoch to 1 Tishrei of `year` (Gauss / Molad + 4 Dechiyot). */
export function hebrewCalendarElapsedDays(year: number): number {
  const months = Math.floor((235 * year - 234) / 19);
  const parts = 204 + 793 * (months % 1080);
  const hours = 5 + 12 * months + 793 * Math.floor(months / 1080) + Math.floor(parts / 1080);
  let day = 1 + 29 * months + Math.floor(hours / 24);
  const conjParts = 1080 * (hours % 24) + (parts % 1080);

  if (
    conjParts >= 19_440 ||
    (!isHebrewLeapYear(year) && day % 7 === 2 && conjParts >= 9_924) ||
    (isHebrewLeapYear(year - 1) && day % 7 === 1 && conjParts >= 16_789)
  ) {
    day += 1;
  }

  if (day % 7 === 0 || day % 7 === 3 || day % 7 === 5) {
    day += 1;
  }

  return day;
}

/** Return the Rata Die (fixed day number) of 1 Tishrei for Hebrew `year`. */
export function roshHashanahRd(year: number): number {
  return HEBREW_EPOCH_RD + hebrewCalendarElapsedDays(year);
}

/** Return the total number of days in Hebrew `year` (353..355 or 383..385). */
export function hebrewYearDays(year: number): number {
  return hebrewCalendarElapsedDays(year + 1) - hebrewCalendarElapsedDays(year);
}

/** Return the length (29 or 30 days) of `month` in Hebrew `year`. */
export function hebrewMonthDays(year: number, month: HebrewMonth): number {
  switch (month) {
    case 1:
    case 3:
    case 5:
    case 7:
    case 11:
      return 30;
    case 2:
    case 4:
    case 6:
    case 10:
    case 13:
      return 29;
    case 8:
      return hebrewYearDays(year) % 10 === 5 ? 30 : 29;
    case 9:
      return hebrewYearDays(year) % 10 === 3 ? 29 : 30;
    case 12:
      return isHebrewLeapYear(year) ? 30 : 29;
    default: {
      const exhaustive: never = month;
      throw new RangeError(`Unsupported Hebrew month: ${String(exhaustive)}`);
    }
  }
}

/** Convert a Gregorian CalendarDate to Rata Die (days since 0000-12-31). */
export function gregorianToRd(date: CalendarDate): number {
  return Math.floor(Date.UTC(date.year, date.month - 1, date.day) / MS_PER_DAY) + UNIX_EPOCH_RD;
}

/** Return day of week for a Gregorian CalendarDate (0 = Sunday .. 6 = Saturday). */
export function dayOfWeek(date: CalendarDate): number {
  return new Date(Date.UTC(date.year, date.month - 1, date.day)).getUTCDay();
}

/** Convert a Hebrew year/month/day to Rata Die. */
export function hebrewToRd(year: number, month: HebrewMonth, day: number): number {
  const leap = isHebrewLeapYear(year);
  if (month === 13 && !leap) {
    throw new RangeError(`Hebrew year ${year} is not a leap year and has no Adar II`);
  }
  const maxDay = hebrewMonthDays(year, month);
  if (!Number.isInteger(day) || day < 1 || day > maxDay) {
    throw new RangeError(`Invalid Hebrew day ${day} for month ${month} in year ${year}`);
  }

  let rd = roshHashanahRd(year);
  const order = leap ? LEAP_MONTH_ORDER : NON_LEAP_MONTH_ORDER;
  for (const m of order) {
    if (m === month) {
      return rd + day - 1;
    }
    rd += hebrewMonthDays(year, m);
  }
  throw new RangeError(`Unsupported Hebrew month: ${month}`);
}

/** Convert a Gregorian CalendarDate to a HebrewDate. */
export function gregorianToHebrew(date: CalendarDate): HebrewDate {
  const rd = gregorianToRd(date);
  let year = Math.floor((rd - HEBREW_EPOCH_RD) / 365.2468) + 1;
  while (roshHashanahRd(year + 1) <= rd) {
    year += 1;
  }
  while (roshHashanahRd(year) > rd) {
    year -= 1;
  }

  const leap = isHebrewLeapYear(year);
  const order = leap ? LEAP_MONTH_ORDER : NON_LEAP_MONTH_ORDER;
  let remaining = rd - roshHashanahRd(year);

  for (const month of order) {
    const length = hebrewMonthDays(year, month);
    if (remaining < length) {
      const monthName = month === 12 && leap ? "Adar I" : HEBREW_MONTH_NAMES[month];
      return {
        year,
        month,
        day: remaining + 1,
        monthName,
        isLeapYear: leap,
      };
    }
    remaining -= length;
  }

  throw new Error(`Failed to resolve Hebrew date for ${date.year}-${date.month}-${date.day}`);
}
