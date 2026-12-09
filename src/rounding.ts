import type { RoundingMode, ZmanKey } from "./types.js";

const MS_PER_MINUTE = 60_000;

/**
 * Chabad.org display rounding modes per zman.
 * Visible sunrise/sunset use nearest minute; candle lighting floors for stringency.
 */
export const CHABAD_ROUNDING_RULES: Readonly<Record<ZmanKey, RoundingMode>> = {
  alotHashachar: "floor",
  misheyakir: "ceil",
  hanetz: "nearest",
  sofZmanShema: "floor",
  sofZmanTefillah: "floor",
  sofZmanBiurChametz: "floor",
  chatzotHayom: "floor",
  minchahGedolah: "ceil",
  minchahKetanah: "ceil",
  plagHaminchah: "ceil",
  candleLighting: "floor",
  shkiah: "nearest",
  tzeitHakochavim: "ceil",
  shabbatEnds: "ceil",
  chatzotHalailah: "floor",
};

/**
 * Round a Date to a whole minute using UTC epoch milliseconds so DST transitions
 * never distort wall-clock arithmetic.
 */
export function roundToMinute(date: Date | null, mode: RoundingMode): Date | null {
  if (date === null) {
    return null;
  }
  const ms = date.getTime();
  if (!Number.isFinite(ms)) {
    throw new RangeError("Invalid Date provided to roundToMinute");
  }

  switch (mode) {
    case "floor":
      return new Date(Math.floor(ms / MS_PER_MINUTE) * MS_PER_MINUTE);
    case "ceil":
      return new Date(Math.ceil(ms / MS_PER_MINUTE) * MS_PER_MINUTE);
    case "nearest":
      return new Date(Math.round(ms / MS_PER_MINUTE) * MS_PER_MINUTE);
    default: {
      const exhaustive: never = mode;
      throw new Error(`Unsupported rounding mode: ${String(exhaustive)}`);
    }
  }
}
