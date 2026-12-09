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
