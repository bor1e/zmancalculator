import { describe, expect, it } from "vitest";
import {
  calculateCandleLighting,
  calculateZmanim,
  formatDurationMmSs,
  formatTime12h,
  formatTime24h,
  PRESET_CITIES,
  resolveCalendarDate,
  roundToMinute,
  type Location,
  type ZmanKey,
} from "../src/index.js";

interface ReferenceCase {
  readonly label: string;
  readonly location: Location;
  readonly date: string;
  readonly expectedAlotFallback?: boolean;
  readonly expectedShaahSec: number;
  readonly expectedTimes: Partial<Record<ZmanKey, string>>;
}

const CHABAD_SCREENSHOT_CASES: readonly ReferenceCase[] = [
  {
    label: "Nuremberg 2026-12-09",
    location: PRESET_CITIES.nuremberg,
    date: "2026-12-09",
    expectedShaahSec: 42 * 60 + 20,
    expectedTimes: {
      alotHashachar: "6:09 AM",
      misheyakir: "6:54 AM",
      hanetz: "7:59 AM",
      sofZmanShema: "10:00 AM",
      sofZmanTefillah: "10:43 AM",
      chatzotHayom: "12:07 PM",
      minchahGedolah: "12:30 PM",
      minchahKetanah: "2:37 PM",
      plagHaminchah: "3:30 PM",
      shkiah: "4:16 PM",
      tzeitHakochavim: "4:54 PM",
      chatzotHalailah: "12:08 AM",
    },
  },
  {
    label: "Nuremberg 2026-12-11 (Friday Candle Lighting)",
    location: PRESET_CITIES.nuremberg,
    date: "2026-12-11",
    expectedShaahSec: 42 * 60 + 10,
    expectedTimes: {
      alotHashachar: "6:11 AM",
      misheyakir: "6:56 AM",
      hanetz: "8:01 AM",
      sofZmanShema: "10:02 AM",
      sofZmanTefillah: "10:44 AM",
      chatzotHayom: "12:08 PM",
      minchahGedolah: "12:30 PM",
      minchahKetanah: "2:37 PM",
      plagHaminchah: "3:30 PM",
      candleLighting: "3:58 PM",
      shkiah: "4:16 PM",
      tzeitHakochavim: "4:54 PM",
      chatzotHalailah: "12:09 AM",
    },
  },
  {
    label: "Berlin 2026-12-09",
    location: PRESET_CITIES.berlin,
    date: "2026-12-09",
    expectedShaahSec: 40 * 60 + 1,
    expectedTimes: {
      alotHashachar: "6:05 AM",
      misheyakir: "6:53 AM",
      hanetz: "8:05 AM",
      sofZmanShema: "9:58 AM",
      sofZmanTefillah: "10:38 AM",
      chatzotHayom: "11:58 AM",
      minchahGedolah: "12:19 PM",
      minchahKetanah: "2:19 PM",
      plagHaminchah: "3:09 PM",
      shkiah: "3:52 PM",
      tzeitHakochavim: "4:34 PM",
      chatzotHalailah: "11:59 PM",
    },
  },
  {
    label: "Berlin 2026-12-10",
    location: PRESET_CITIES.berlin,
    date: "2026-12-10",
    expectedShaahSec: 39 * 60 + 55,
    expectedTimes: {
      alotHashachar: "6:06 AM",
      misheyakir: "6:54 AM",
      hanetz: "8:06 AM",
      sofZmanShema: "9:59 AM",
      sofZmanTefillah: "10:39 AM",
      chatzotHayom: "11:59 AM",
      minchahGedolah: "12:19 PM",
      minchahKetanah: "2:19 PM",
      plagHaminchah: "3:09 PM",
      shkiah: "3:52 PM",
      tzeitHakochavim: "4:34 PM",
      chatzotHalailah: "11:59 PM",
    },
  },
  {
    label: "Berlin 2026-12-24",
    location: PRESET_CITIES.berlin,
    date: "2026-12-24",
    expectedShaahSec: 39 * 60 + 21,
    expectedTimes: {
      alotHashachar: "6:15 AM",
      misheyakir: "7:04 AM",
      hanetz: "8:16 AM",
      sofZmanShema: "10:07 AM",
      sofZmanTefillah: "10:47 AM",
      chatzotHayom: "12:05 PM",
      minchahGedolah: "12:26 PM",
      minchahKetanah: "2:24 PM",
      plagHaminchah: "3:13 PM",
      shkiah: "3:56 PM",
      tzeitHakochavim: "4:38 PM",
      chatzotHalailah: "12:06 AM",
    },
  },
  {
    label: "Berlin 2027-07-14 (Summer Alot Fallback)",
    location: PRESET_CITIES.berlin,
    date: "2027-07-14",
    expectedAlotFallback: true,
    expectedShaahSec: 83 * 60 + 1,
    expectedTimes: {
      alotHashachar: "1:11 AM",
      misheyakir: "3:27 AM",
      hanetz: "5:00 AM",
      sofZmanShema: "9:02 AM",
      sofZmanTefillah: "10:25 AM",
      chatzotHayom: "1:11 PM",
      minchahGedolah: "1:54 PM",
      minchahKetanah: "6:03 PM",
      plagHaminchah: "7:47 PM",
      shkiah: "9:24 PM",
      tzeitHakochavim: "10:11 PM",
      chatzotHalailah: "1:12 AM",
    },
  },
  {
    label: "Vienna 2026-12-09",
    location: PRESET_CITIES.vienna,
    date: "2026-12-09",
    expectedShaahSec: 43 * 60 + 12,
    expectedTimes: {
      alotHashachar: "5:46 AM",
      misheyakir: "6:29 AM",
      hanetz: "7:33 AM",
      sofZmanShema: "9:37 AM",
      sofZmanTefillah: "10:20 AM",
      chatzotHayom: "11:46 AM",
      minchahGedolah: "12:09 PM",
      minchahKetanah: "2:18 PM",
      plagHaminchah: "3:12 PM",
      shkiah: "4:00 PM",
      tzeitHakochavim: "4:37 PM",
      chatzotHalailah: "11:47 PM",
    },
  },
  {
    label: "Vienna 2026-12-11 (Friday Candle Lighting)",
    location: PRESET_CITIES.vienna,
    date: "2026-12-11",
    expectedShaahSec: 43 * 60 + 2,
    expectedTimes: {
      alotHashachar: "5:47 AM",
      misheyakir: "6:31 AM",
      hanetz: "7:35 AM",
      sofZmanShema: "9:38 AM",
      sofZmanTefillah: "10:21 AM",
      chatzotHayom: "11:47 AM",
      minchahGedolah: "12:10 PM",
      minchahKetanah: "2:19 PM",
      plagHaminchah: "3:13 PM",
      candleLighting: "3:42 PM",
      shkiah: "4:00 PM",
      tzeitHakochavim: "4:37 PM",
      chatzotHalailah: "11:48 PM",
    },
  },
  {
    label: "Vienna 2027-08-17",
    location: PRESET_CITIES.vienna,
    date: "2027-08-17",
    expectedShaahSec: 71 * 60 + 59,
    expectedTimes: {
      alotHashachar: "3:55 AM",
      misheyakir: "4:48 AM",
      hanetz: "5:51 AM",
      sofZmanShema: "9:22 AM",
      sofZmanTefillah: "10:34 AM",
      chatzotHayom: "12:58 PM",
      minchahGedolah: "1:35 PM",
      minchahKetanah: "5:11 PM",
      plagHaminchah: "6:41 PM",
      shkiah: "8:05 PM",
      tzeitHakochavim: "8:40 PM",
      chatzotHalailah: "12:58 AM",
    },
  },
];

describe("Chabad.org Reference Screenshots (9 cases / 110 clock zmanim)", () => {
  for (const tc of CHABAD_SCREENSHOT_CASES) {
    it(`matches ${tc.label}`, () => {
      const result = calculateZmanim(tc.date, tc.location);
      expect(result.alotUsedMidnightFallback).toBe(Boolean(tc.expectedAlotFallback));

      for (const [key, expected] of Object.entries(tc.expectedTimes) as [ZmanKey, string][]) {
        const actual = formatTime12h(result.rounded[key], result.location.timezone);
        expect(actual, `${tc.label} -> ${key}`).toBe(expected);
      }

      expect(result.shaahZmanitMs).not.toBeNull();
      const shaahSec = (result.shaahZmanitMs ?? 0) / 1000;
      expect(Math.abs(shaahSec - tc.expectedShaahSec)).toBeLessThanOrEqual(1.5);
    });
  }
});

describe("Candle Lighting API (calculateCandleLighting)", () => {
  it("computes Friday candle lighting for Vienna and Nuremberg on 2026-12-11", () => {
    const vienna = calculateCandleLighting("2026-12-11", PRESET_CITIES.vienna);
    expect(vienna.offsetMinutes).toBe(18);
    expect(vienna.formatted.candleLighting12h).toBe("3:42 PM");
    expect(vienna.formatted.candleLighting24h).toBe("15:42");
    expect(vienna.formatted.shkiah12h).toBe("4:00 PM");
    expect(vienna.formatted.shabbatEnds12h).toBe("4:54 PM");
    expect(vienna.formatted.shabbatEnds24h).toBe("16:54");

    const nuremberg = calculateCandleLighting("2026-12-11", PRESET_CITIES.nuremberg);
    expect(nuremberg.offsetMinutes).toBe(18);
    expect(nuremberg.formatted.candleLighting12h).toBe("3:58 PM");
    expect(nuremberg.formatted.candleLighting24h).toBe("15:58");
    expect(nuremberg.formatted.shkiah12h).toBe("4:16 PM");
    expect(nuremberg.formatted.shabbatEnds12h).toBe("5:12 PM");
    expect(nuremberg.formatted.shabbatEnds24h).toBe("17:12");
  });

  it("floors candleLighting even when shkiah rounds up via NEAREST", () => {
    // On Berlin 2026-12-24, shkiahExact is ~15:55:39 (rounds NEAREST -> 3:56 PM),
    // while candleLightingExact is ~15:37:39 and must FLOOR to 3:37 PM (15:37).
    const berlin = calculateCandleLighting("2026-12-24", PRESET_CITIES.berlin);
    expect(berlin.formatted.shkiah12h).toBe("3:56 PM");
    expect(berlin.formatted.candleLighting12h).toBe("3:37 PM");
    expect(berlin.formatted.candleLighting24h).toBe("15:37");
  });

  it("uses location default (Jerusalem 40m) and supports per-call override", () => {
    const jerusalem = calculateCandleLighting("2026-12-11", PRESET_CITIES.jerusalem);
    expect(jerusalem.offsetMinutes).toBe(40);
    expect(jerusalem.formatted.shkiah24h).toBe("16:36");
    expect(jerusalem.formatted.candleLighting24h).toBe("15:55");

    const custom = calculateCandleLighting("2026-12-11", PRESET_CITIES.jerusalem, {
      candleLightingMinutes: 30,
    });
    expect(custom.offsetMinutes).toBe(30);
    expect(custom.formatted.candleLighting24h).toBe("16:05");
  });
});

describe("DateInput, Rounding, Formatting, and Edge Cases", () => {
  it("accepts CalendarDate, ISO YYYY-MM-DD, and JS Date in target timezone", () => {
    const tz = "America/New_York";
    const fromStr = resolveCalendarDate("2026-12-09", tz);
    const fromObj = resolveCalendarDate({ year: 2026, month: 12, day: 9 }, tz);
    // 2026-12-10T02:00:00Z is still 2026-12-09 21:00 in America/New_York
    const fromDate = resolveCalendarDate(new Date("2026-12-10T02:00:00Z"), tz);

    expect(fromStr).toEqual({ year: 2026, month: 12, day: 9 });
    expect(fromObj).toEqual({ year: 2026, month: 12, day: 9 });
    expect(fromDate).toEqual({ year: 2026, month: 12, day: 9 });
    expect(() => resolveCalendarDate("2026-02-30", tz)).toThrow(RangeError);
  });

  it("rounds floor, ceil, and nearest accurately at minute boundaries", () => {
    const exact = new Date("2026-12-09T06:59:00.000Z");
    const plus1ms = new Date("2026-12-09T06:59:00.001Z");
    const belowHalf = new Date("2026-12-09T06:59:29.999Z");
    const atHalf = new Date("2026-12-09T06:59:30.000Z");
    const plus59s = new Date("2026-12-09T06:59:59.000Z");
    const nextMin = new Date("2026-12-09T07:00:00.000Z");

    expect(roundToMinute(exact, "floor")).toEqual(exact);
    expect(roundToMinute(exact, "ceil")).toEqual(exact);
    expect(roundToMinute(exact, "nearest")).toEqual(exact);

    expect(roundToMinute(plus1ms, "floor")).toEqual(exact);
    expect(roundToMinute(plus59s, "floor")).toEqual(exact);

    expect(roundToMinute(plus1ms, "ceil")).toEqual(nextMin);
    expect(roundToMinute(plus59s, "ceil")).toEqual(nextMin);

    expect(roundToMinute(belowHalf, "nearest")).toEqual(exact);
    expect(roundToMinute(atHalf, "nearest")).toEqual(nextMin);
    expect(roundToMinute(null, "floor")).toBeNull();
    expect(formatDurationMmSs(2_400_760)).toBe("40:01 min.");
  });

  it("handles UTC date rollovers cleanly for Honolulu and Auckland", () => {
    const honolulu: Location = {
      name: "Honolulu",
      latitude: 21.3069,
      longitude: -157.8583,
      timezone: "Pacific/Honolulu",
    };
    const auckland: Location = {
      name: "Auckland",
      latitude: -36.8485,
      longitude: 174.7633,
      timezone: "Pacific/Auckland",
    };

    for (const loc of [honolulu, auckland]) {
      const res = calculateZmanim("2026-12-09", loc);
      expect(res.rounded.hanetz).not.toBeNull();
      expect(res.rounded.shkiah).not.toBeNull();
      expect(res.rounded.shkiah!.getTime()).toBeGreaterThan(res.rounded.hanetz!.getTime());
      const hanetzHour = Number(formatTime24h(res.rounded.hanetz, loc.timezone).split(":")[0]);
      const shkiahHour = Number(formatTime24h(res.rounded.shkiah, loc.timezone).split(":")[0]);
      expect(hanetzHour).toBeGreaterThanOrEqual(5);
      expect(hanetzHour).toBeLessThanOrEqual(8);
      expect(shkiahHour).toBeGreaterThanOrEqual(17);
      expect(shkiahHour).toBeLessThanOrEqual(21);
    }
  });

  it("handles DST transitions cleanly via UTC arithmetic", () => {
    const preSpring = calculateZmanim("2026-03-28", PRESET_CITIES.berlin);
    const spring = calculateZmanim("2026-03-29", PRESET_CITIES.berlin);
    const springShiftMin =
      (spring.rounded.hanetz!.getTime() - preSpring.rounded.hanetz!.getTime()) / 60_000;
    expect(springShiftMin).toBeLessThan(1440);
    // Wall clock jumps forward by ~1h on 2026-03-29 (5:50 -> 6:48)
    expect(formatTime24h(preSpring.rounded.hanetz, "Europe/Berlin")).toBe("05:50");
    expect(formatTime24h(spring.rounded.hanetz, "Europe/Berlin")).toBe("06:48");

    const preFall = calculateZmanim("2026-10-24", PRESET_CITIES.berlin);
    const fall = calculateZmanim("2026-10-25", PRESET_CITIES.berlin);
    expect(formatTime24h(preFall.rounded.hanetz, "Europe/Berlin")).toBe("07:48");
    expect(formatTime24h(fall.rounded.hanetz, "Europe/Berlin")).toBe("06:50");
  });

  it("returns null gracefully during polar night without throwing", () => {
    const longyearbyen: Location = {
      name: "Longyearbyen",
      latitude: 78.2232,
      longitude: 15.6267,
      timezone: "Arctic/Longyearbyen",
    };
    const res = calculateZmanim("2026-12-21", longyearbyen);
    expect(res.rounded.hanetz).toBeNull();
    expect(res.rounded.shkiah).toBeNull();
    expect(res.rounded.candleLighting).toBeNull();
    expect(res.shaahZmanitMs).toBeNull();
    expect(formatTime12h(res.rounded.hanetz, longyearbyen.timezone)).toBe("N/A");
  });
});
