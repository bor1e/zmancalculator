import { addDaysToCalendarDate } from "./astronomy.js";
import { formatTime12h, formatTime24h, resolveCalendarDate } from "./format.js";
import {
  dayOfWeek,
  gregorianToHebrew,
  gregorianToRd,
  hebrewToRd,
} from "./hebrew-calendar.js";
import { roundToMinute } from "./rounding.js";
import type {
  CalendarDate,
  ChanukahLighting,
  DateInput,
  DaySummaryResult,
  EveningCandleLighting,
  FastDayInfo,
  FastId,
  HebrewDate,
  JewishDayOptions,
  Location,
  ShabbatOrYomTovEnds,
  YomTovInfo,
  ZmanimResult,
} from "./types.js";
import { calculateZmanim } from "./zmanim.js";

interface FastClassification {
  readonly id: FastId;
  readonly name: string;
  readonly isMajorFast: boolean;
  readonly isPostponedOrAdvanced: boolean;
}

function getYomTovForHebrewDate(hebrewDate: HebrewDate, inIsrael: boolean): YomTovInfo | null {
  const { month, day } = hebrewDate;

  if (month === 7) {
    if (day === 1) return { id: "rosh_hashanah_1", name: "Rosh Hashanah I" };
    if (day === 2) return { id: "rosh_hashanah_2", name: "Rosh Hashanah II" };
    if (day === 10) return { id: "yom_kippur", name: "Yom Kippur" };
    if (day === 15) return { id: "sukkot_1", name: "Sukkot I" };
    if (day === 16 && !inIsrael) return { id: "sukkot_2", name: "Sukkot II" };
    if (day === 22) {
      return {
        id: "shemini_atzeret",
        name: inIsrael ? "Shemini Atzeret / Simchat Torah" : "Shemini Atzeret",
      };
    }
    if (day === 23 && !inIsrael) return { id: "simchat_torah", name: "Simchat Torah" };
  }

  if (month === 1) {
    if (day === 15) return { id: "pesach_1", name: "Pesach I" };
    if (day === 16 && !inIsrael) return { id: "pesach_2", name: "Pesach II" };
    if (day === 21) return { id: "pesach_7", name: "Pesach VII" };
    if (day === 22 && !inIsrael) return { id: "pesach_8", name: "Pesach VIII" };
  }

  if (month === 3) {
    if (day === 6) return { id: "shavuot_1", name: "Shavuot I" };
    if (day === 7 && !inIsrael) return { id: "shavuot_2", name: "Shavuot II" };
  }

  return null;
}

function identifyFastForDate(date: CalendarDate, hebrewDate: HebrewDate): FastClassification | null {
  const dow = dayOfWeek(date);
  const { month, day, isLeapYear } = hebrewDate;

  // Tzom Gedaliah: 3 Tishrei (postponed to Sunday 4 Tishrei if 3 Tishrei is Shabbat)
  if (month === 7 && day === 3 && dow !== 6) {
    return {
      id: "tzom_gedaliah",
      name: "Tzom Gedaliah",
      isMajorFast: false,
      isPostponedOrAdvanced: false,
    };
  }
  if (month === 7 && day === 4 && dow === 0) {
    return {
      id: "tzom_gedaliah",
      name: "Tzom Gedaliah",
      isMajorFast: false,
      isPostponedOrAdvanced: true,
    };
  }

  // Yom Kippur: 10 Tishrei (observed even on Shabbat)
  if (month === 7 && day === 10) {
    return {
      id: "yom_kippur",
      name: "Yom Kippur",
      isMajorFast: true,
      isPostponedOrAdvanced: false,
    };
  }

  // Asarah B'Tevet: 10 Tevet (never falls on Shabbat in the fixed calendar)
  if (month === 10 && day === 10) {
    return {
      id: "asarah_btevet",
      name: "Asarah B'Tevet",
      isMajorFast: false,
      isPostponedOrAdvanced: false,
    };
  }

  // Ta'anit Esther: 13 Adar (or Adar II in leap year); advanced to Thursday 11 Adar if 13 Adar is Shabbat
  const purimAdar = isLeapYear ? 13 : 12;
  if (month === purimAdar && day === 13 && dow !== 6) {
    return {
      id: "taanit_esther",
      name: "Ta'anit Esther",
      isMajorFast: false,
      isPostponedOrAdvanced: false,
    };
  }
  if (month === purimAdar && day === 11 && dow === 4) {
    return {
      id: "taanit_esther",
      name: "Ta'anit Esther",
      isMajorFast: false,
      isPostponedOrAdvanced: true,
    };
  }

  // Shivah Asar B'Tammuz: 17 Tammuz (postponed to Sunday 18 Tammuz if Shabbat)
  if (month === 4 && day === 17 && dow !== 6) {
    return {
      id: "shivah_asar_btammuz",
      name: "Shivah Asar B'Tammuz",
      isMajorFast: false,
      isPostponedOrAdvanced: false,
    };
  }
  if (month === 4 && day === 18 && dow === 0) {
    return {
      id: "shivah_asar_btammuz",
      name: "Shivah Asar B'Tammuz",
      isMajorFast: false,
      isPostponedOrAdvanced: true,
    };
  }

  // Tisha B'Av: 9 Av (postponed to Sunday 10 Av if 9 Av is Shabbat)
  if (month === 5 && day === 9 && dow !== 6) {
    return {
      id: "tisha_bav",
      name: "Tisha B'Av",
      isMajorFast: true,
      isPostponedOrAdvanced: false,
    };
  }
  if (month === 5 && day === 10 && dow === 0) {
    return {
      id: "tisha_bav",
      name: "Tisha B'Av",
      isMajorFast: true,
      isPostponedOrAdvanced: true,
    };
  }

  return null;
}

function buildFastDayInfo(
  classification: FastClassification,
  fastDate: CalendarDate,
  fastZmanim: ZmanimResult,
  erevZmanim: ZmanimResult | null,
): FastDayInfo {
  const tz = fastZmanim.location.timezone;

  if (!classification.isMajorFast) {
    const beginsExact = fastZmanim.exact.alotHashachar;
    const begins = fastZmanim.rounded.alotHashachar;
    const endsExact = fastZmanim.exact.tzeitHakochavim;
    const ends = fastZmanim.rounded.tzeitHakochavim;

    return {
      id: classification.id,
      name: classification.name,
      isMajorFast: false,
      isPostponedOrAdvanced: classification.isPostponedOrAdvanced,
      beginsOnPreviousEvening: false,
      beginsDate: fastDate,
      beginsBasis: "alotHashachar",
      begins,
      beginsExact,
      beginsFormatted12h: formatTime12h(begins, tz),
      beginsFormatted24h: formatTime24h(begins, tz),
      endsDate: fastDate,
      endsBasis: "tzeitHakochavim",
      ends,
      endsExact,
      endsFormatted12h: formatTime12h(ends, tz),
      endsFormatted24h: formatTime24h(ends, tz),
    };
  }

  if (erevZmanim === null) {
    throw new Error("erevZmanim is required for major fasts");
  }

  const beginsDate = erevZmanim.date;
  const isYomKippur = classification.id === "yom_kippur";
  const beginsBasis = isYomKippur ? "candleLighting" : "shkiah";
  const beginsExact = isYomKippur
    ? erevZmanim.exact.candleLighting
    : erevZmanim.exact.shkiah;
  // Tisha B'Av begins at sunset floored so one does not eat past sunset.
  const begins = isYomKippur
    ? erevZmanim.rounded.candleLighting
    : roundToMinute(erevZmanim.exact.shkiah, "floor");

  const endsBasis = isYomKippur ? "shabbatEnds" : "tzeitHakochavim";
  const endsExact = isYomKippur
    ? fastZmanim.exact.shabbatEnds
    : fastZmanim.exact.tzeitHakochavim;
  const ends = isYomKippur
    ? fastZmanim.rounded.shabbatEnds
    : fastZmanim.rounded.tzeitHakochavim;

  return {
    id: classification.id,
    name: classification.name,
    isMajorFast: true,
    isPostponedOrAdvanced: classification.isPostponedOrAdvanced,
    beginsOnPreviousEvening: true,
    beginsDate,
    beginsBasis,
    begins,
    beginsExact,
    beginsFormatted12h: formatTime12h(begins, tz),
    beginsFormatted24h: formatTime24h(begins, tz),
    endsDate: fastDate,
    endsBasis,
    ends,
    endsExact,
    endsFormatted12h: formatTime12h(ends, tz),
    endsFormatted24h: formatTime24h(ends, tz),
  };
}

function resolveEveningCandleLighting(
  dow: number,
  todayYomTov: YomTovInfo | null,
  tomorrowYomTov: YomTovInfo | null,
  zmanim: ZmanimResult,
): EveningCandleLighting | null {
  const todayIsRest = dow === 6 || todayYomTov !== null;
  const tomorrowIsRest = dow === 5 || tomorrowYomTov !== null;
  if (!tomorrowIsRest) {
    return null;
  }

  const tz = zmanim.location.timezone;
  let occasion: EveningCandleLighting["occasion"];
  let occasionName: string;

  if (tomorrowYomTov?.id === "yom_kippur") {
    occasion = "yom_kippur";
    occasionName = "Yom Kippur";
  } else if (dow === 5 && tomorrowYomTov !== null) {
    occasion = "shabbat_yom_tov";
    occasionName = `Shabbat & ${tomorrowYomTov.name}`;
  } else if (dow === 5) {
    occasion = "shabbat";
    occasionName = "Shabbat";
  } else {
    occasion = "yom_tov";
    occasionName = tomorrowYomTov!.name;
  }

  const useBeforeShkiah = !todayIsRest || dow === 5;
  const timing = useBeforeShkiah ? "beforeShkiah" : "afterNightfall";
  const relation = useBeforeShkiah ? "at" : "after";
  const fromPreExistingFlame = todayIsRest;
  const time = useBeforeShkiah ? zmanim.rounded.candleLighting : zmanim.rounded.shabbatEnds;
  const exact = useBeforeShkiah ? zmanim.exact.candleLighting : zmanim.exact.shabbatEnds;

  return {
    occasion,
    occasionName,
    timing,
    relation,
    fromPreExistingFlame,
    offsetMinutes: useBeforeShkiah ? zmanim.location.candleLightingMinutes : null,
    time,
    exact,
    formatted12h: formatTime12h(time, tz),
    formatted24h: formatTime24h(time, tz),
  };
}

function resolveShabbatOrYomTovEnds(
  dow: number,
  todayYomTov: YomTovInfo | null,
  tomorrowYomTov: YomTovInfo | null,
  zmanim: ZmanimResult,
): ShabbatOrYomTovEnds | null {
  const todayIsRest = dow === 6 || todayYomTov !== null;
  const tomorrowIsRest = dow === 5 || tomorrowYomTov !== null;
  if (!todayIsRest || tomorrowIsRest) {
    return null;
  }

  const tz = zmanim.location.timezone;
  const endingName =
    dow === 6 && todayYomTov !== null
      ? `Shabbat & ${todayYomTov.name}`
      : dow === 6
        ? "Shabbat"
        : todayYomTov!.name;
  const time = zmanim.rounded.shabbatEnds;

  return {
    endingName,
    time,
    exact: zmanim.exact.shabbatEnds,
    formatted12h: formatTime12h(time, tz),
    formatted24h: formatTime24h(time, tz),
  };
}

function computeChanukahForDate(
  calendarDate: CalendarDate,
  hebrewDate: HebrewDate,
  dow: number,
  zmanim: ZmanimResult,
): { readonly chanukahDay: number | null; readonly chanukahLighting: ChanukahLighting | null } {
  const rd = gregorianToRd(calendarDate);
  // 24 Kislev..3 Tevet all lie in the same Tishrei-based Hebrew year.
  const firstEveningRd = hebrewToRd(hebrewDate.year, 9, 24);
  const offsetFromFirstEvening = rd - firstEveningRd;

  const chanukahDay =
    offsetFromFirstEvening >= 1 && offsetFromFirstEvening <= 8 ? offsetFromFirstEvening : null;

  const lights = offsetFromFirstEvening + 1;
  if (lights < 1 || lights > 8) {
    return { chanukahDay, chanukahLighting: null };
  }

  const tz = zmanim.location.timezone;
  let basis: ChanukahLighting["basis"];
  let relation: ChanukahLighting["relation"];
  let time: Date | null;
  let exact: Date | null;
  let earliestTime: Date | null = null;

  if (dow === 5) {
    basis = "candleLighting";
    relation = "before";
    time = zmanim.rounded.candleLighting;
    exact = zmanim.exact.candleLighting;
    earliestTime = zmanim.rounded.plagHaminchah;
  } else if (dow === 6) {
    basis = "shabbatEnds";
    relation = "after";
    time = zmanim.rounded.shabbatEnds;
    exact = zmanim.exact.shabbatEnds;
  } else {
    basis = "shkiah";
    relation = "after";
    time = zmanim.rounded.shkiah;
    exact = zmanim.exact.shkiah;
  }

  return {
    chanukahDay,
    chanukahLighting: {
      lights,
      basis,
      relation,
      time,
      exact,
      formatted12h: formatTime12h(time, tz),
      formatted24h: formatTime24h(time, tz),
      earliestTime,
      earliestFormatted12h: earliestTime ? formatTime12h(earliestTime, tz) : null,
      earliestFormatted24h: earliestTime ? formatTime24h(earliestTime, tz) : null,
    },
  };
}

/**
 * Return Chanukah menorah lighting details for the evening of `dateInput`, or `null`
 * if Chanukah is not lit that evening.
 */
export function getChanukahLighting(
  dateInput: DateInput,
  location: Location,
  options?: JewishDayOptions,
): ChanukahLighting | null {
  const zmanim = calculateZmanim(dateInput, location, options);
  const hebrewDate = gregorianToHebrew(zmanim.date);
  const dow = dayOfWeek(zmanim.date);
  return computeChanukahForDate(zmanim.date, hebrewDate, dow, zmanim).chanukahLighting;
}

/**
 * Return communal fast day begin/end times if `dateInput` is a fast day, or `null` otherwise.
 */
export function getFastDay(
  dateInput: DateInput,
  location: Location,
  options?: JewishDayOptions,
): FastDayInfo | null {
  const zmanim = calculateZmanim(dateInput, location, options);
  const hebrewDate = gregorianToHebrew(zmanim.date);
  const classification = identifyFastForDate(zmanim.date, hebrewDate);
  if (classification === null) {
    return null;
  }
  const erevZmanim = classification.isMajorFast
    ? calculateZmanim(addDaysToCalendarDate(zmanim.date, -1), location, options)
    : null;
  return buildFastDayInfo(classification, zmanim.date, zmanim, erevZmanim);
}

/**
 * Compute full Jewish calendar status, Shabbat/Yom Tov & Chanukah lighting, and fast day
 * begin/end times together with all daily zmanim for a given date and location.
 */
export function getJewishDayInfo(
  dateInput: DateInput,
  location: Location,
  options?: JewishDayOptions,
): DaySummaryResult {
  const inIsrael = options?.inIsrael ?? false;
  const zmanim = calculateZmanim(dateInput, location, options);
  const calendarDate = zmanim.date;
  const dow = dayOfWeek(calendarDate);
  const hebrewDate = gregorianToHebrew(calendarDate);

  const tomorrowDate = addDaysToCalendarDate(calendarDate, 1);
  const tomorrowHebrew = gregorianToHebrew(tomorrowDate);

  const todayYomTov = getYomTovForHebrewDate(hebrewDate, inIsrael);
  const tomorrowYomTov = getYomTovForHebrewDate(tomorrowHebrew, inIsrael);

  const eveningCandleLighting = resolveEveningCandleLighting(
    dow,
    todayYomTov,
    tomorrowYomTov,
    zmanim,
  );
  const shabbatOrYomTovEnds = resolveShabbatOrYomTovEnds(
    dow,
    todayYomTov,
    tomorrowYomTov,
    zmanim,
  );
  const { chanukahDay, chanukahLighting } = computeChanukahForDate(
    calendarDate,
    hebrewDate,
    dow,
    zmanim,
  );

  const todayFastClass = identifyFastForDate(calendarDate, hebrewDate);
  const fast =
    todayFastClass === null
      ? null
      : buildFastDayInfo(
          todayFastClass,
          calendarDate,
          zmanim,
          todayFastClass.isMajorFast
            ? calculateZmanim(addDaysToCalendarDate(calendarDate, -1), location, options)
            : null,
        );

  const tomorrowFastClass = identifyFastForDate(tomorrowDate, tomorrowHebrew);
  const eveningFastBegins =
    tomorrowFastClass !== null && tomorrowFastClass.isMajorFast
      ? buildFastDayInfo(
          tomorrowFastClass,
          tomorrowDate,
          calculateZmanim(tomorrowDate, location, options),
          zmanim,
        )
      : null;

  return {
    date: calendarDate,
    dayOfWeek: dow,
    hebrewDate,
    inIsrael,
    zmanim,
    isShabbat: dow === 6,
    yomTov: todayYomTov,
    chanukahDay,
    eveningCandleLighting,
    shabbatOrYomTovEnds,
    chanukahLighting,
    fast,
    eveningFastBegins,
  };
}
