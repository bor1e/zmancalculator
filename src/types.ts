export interface CalendarDate {
  readonly year: number;
  readonly month: number;
  readonly day: number;
}

export type DateInput = CalendarDate | string | Date;

export interface Location {
  readonly latitude: number;
  readonly longitude: number;
  readonly timezone: string;
  readonly name?: string;
  readonly candleLightingMinutes?: number;
}

export interface ResolvedLocation {
  readonly name: string;
  readonly latitude: number;
  readonly longitude: number;
  readonly timezone: string;
  readonly candleLightingMinutes: number;
}

export type RoundingMode = "floor" | "ceil" | "nearest";

export interface ZmanimOptions {
  readonly candleLightingMinutes?: number;
}

export type ZmanKey =
  | "alotHashachar"
  | "misheyakir"
  | "hanetz"
  | "sofZmanShema"
  | "sofZmanTefillah"
  | "sofZmanBiurChametz"
  | "chatzotHayom"
  | "minchahGedolah"
  | "minchahKetanah"
  | "plagHaminchah"
  | "candleLighting"
  | "shkiah"
  | "tzeitHakochavim"
  | "shabbatEnds"
  | "chatzotHalailah";

export type ZmanimRoundedTimes = Readonly<Record<ZmanKey, Date | null>>;

export type ZmanimExactTimes = ZmanimRoundedTimes & {
  readonly hanetzAmiti: Date | null;
  readonly shkiahAmitis: Date | null;
};

export interface ZmanimResult {
  readonly date: CalendarDate;
  readonly location: ResolvedLocation;
  readonly exact: ZmanimExactTimes;
  readonly rounded: ZmanimRoundedTimes;
  readonly shaahZmanitMs: number | null;
  readonly alotUsedMidnightFallback: boolean;
}

export interface CandleLightingFormatted {
  readonly candleLighting12h: string;
  readonly candleLighting24h: string;
  readonly shkiah12h: string;
  readonly shkiah24h: string;
  readonly shabbatEnds12h: string;
  readonly shabbatEnds24h: string;
}

export interface CandleLightingResult {
  readonly date: CalendarDate;
  readonly location: ResolvedLocation;
  readonly offsetMinutes: number;
  readonly candleLighting: Date | null;
  readonly candleLightingExact: Date | null;
  readonly shkiah: Date | null;
  readonly shkiahExact: Date | null;
  readonly shabbatEnds: Date | null;
  readonly shabbatEndsExact: Date | null;
  readonly plagHaminchah: Date | null;
  readonly formatted: CandleLightingFormatted;
}

/** Biblical Hebrew month numbering (1 = Nisan .. 7 = Tishrei .. 12 = Adar / Adar I, 13 = Adar II). */
export type HebrewMonth = 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13;

export interface HebrewDate {
  readonly year: number;
  readonly month: HebrewMonth;
  readonly day: number;
  readonly monthName: string;
  readonly isLeapYear: boolean;
}

export type HolidayId =
  | "rosh_hashanah_1"
  | "rosh_hashanah_2"
  | "yom_kippur"
  | "sukkot_1"
  | "sukkot_2"
  | "shemini_atzeret"
  | "simchat_torah"
  | "pesach_1"
  | "pesach_2"
  | "pesach_7"
  | "pesach_8"
  | "shavuot_1"
  | "shavuot_2";

export interface YomTovInfo {
  readonly id: HolidayId;
  readonly name: string;
}

export type FastId =
  | "tzom_gedaliah"
  | "yom_kippur"
  | "asarah_btevet"
  | "taanit_esther"
  | "shivah_asar_btammuz"
  | "tisha_bav";

export interface JewishDayOptions extends ZmanimOptions {
  /** Israel observes 1-day Yom Tov (except Rosh Hashanah); Diaspora observes 2 days. Default: false. */
  readonly inIsrael?: boolean;
}

export interface EveningCandleLighting {
  readonly occasion: "shabbat" | "yom_tov" | "shabbat_yom_tov" | "yom_kippur";
  readonly occasionName: string;
  readonly timing: "beforeShkiah" | "afterNightfall";
  readonly relation: "at" | "after";
  /** True when lighting from a pre-existing flame (e.g., 2nd night of Yom Tov or Yom Tov into Shabbat). */
  readonly fromPreExistingFlame: boolean;
  readonly offsetMinutes: number | null;
  readonly time: Date | null;
  readonly exact: Date | null;
  readonly formatted12h: string;
  readonly formatted24h: string;
}

export interface ShabbatOrYomTovEnds {
  readonly endingName: string;
  readonly time: Date | null;
  readonly exact: Date | null;
  readonly formatted12h: string;
  readonly formatted24h: string;
}

export interface ChanukahLighting {
  /** Number of shamash-excluded lights kindled this evening (1..8). */
  readonly lights: number;
  readonly basis: "shkiah" | "candleLighting" | "shabbatEnds";
  readonly relation: "after" | "before";
  readonly time: Date | null;
  readonly exact: Date | null;
  readonly formatted12h: string;
  readonly formatted24h: string;
  /** On Erev Shabbat Chanukah, earliest time to kindle is Plag Haminchah. */
  readonly earliestTime: Date | null;
  readonly earliestFormatted12h: string | null;
  readonly earliestFormatted24h: string | null;
}

export interface FastDayInfo {
  readonly id: FastId;
  readonly name: string;
  readonly isMajorFast: boolean;
  readonly isPostponedOrAdvanced: boolean;
  readonly beginsOnPreviousEvening: boolean;
  readonly beginsDate: CalendarDate;
  readonly beginsBasis: "alotHashachar" | "shkiah" | "candleLighting";
  readonly begins: Date | null;
  readonly beginsExact: Date | null;
  readonly beginsFormatted12h: string;
  readonly beginsFormatted24h: string;
  readonly endsDate: CalendarDate;
  readonly endsBasis: "tzeitHakochavim" | "shabbatEnds";
  readonly ends: Date | null;
  readonly endsExact: Date | null;
  readonly endsFormatted12h: string;
  readonly endsFormatted24h: string;
}

export interface DaySummaryResult {
  readonly date: CalendarDate;
  readonly dayOfWeek: number;
  readonly hebrewDate: HebrewDate;
  readonly inIsrael: boolean;
  readonly zmanim: ZmanimResult;
  readonly isShabbat: boolean;
  readonly yomTov: YomTovInfo | null;
  readonly chanukahDay: number | null;
  readonly eveningCandleLighting: EveningCandleLighting | null;
  readonly shabbatOrYomTovEnds: ShabbatOrYomTovEnds | null;
  readonly chanukahLighting: ChanukahLighting | null;
  readonly fast: FastDayInfo | null;
  readonly eveningFastBegins: FastDayInfo | null;
}
