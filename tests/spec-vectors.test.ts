import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";
import {
  calculateCandleLighting,
  formatTime12h,
  formatTime24h,
  getJewishDayInfo,
  PRESET_CITIES,
  type ZmanKey,
} from "../src/index.js";

const __dirname = dirname(fileURLToPath(import.meta.url));
const vectors = JSON.parse(
  readFileSync(join(__dirname, "..", "spec", "test-vectors.json"), "utf8"),
);

describe("Canonical Shared Spec Vectors (spec/test-vectors.json)", () => {
  it("verifies all 9 Chabad.org screenshot vectors", () => {
    for (const tc of vectors.chabadScreenshots) {
      const info = getJewishDayInfo(tc.date, tc.location);
      expect(info.hebrewDate, tc.label).toMatchObject(tc.expectedHebrewDate);
      expect(info.zmanim.alotUsedMidnightFallback, tc.label).toBe(tc.expectedAlotFallback);

      const shaahSec = (info.zmanim.shaahZmanitMs ?? 0) / 1000;
      expect(Math.abs(shaahSec - tc.expectedShaahSec), tc.label).toBeLessThanOrEqual(1.5);

      for (const [key, expected] of Object.entries(tc.expectedTimes) as [ZmanKey, string][]) {
        expect(formatTime12h(info.zmanim.rounded[key], info.zmanim.location.timezone), `${tc.label}.${key}`).toBe(expected);
      }

      expect(info.chanukahDay, tc.label).toBe(tc.expectedChanukahDay);
      if (tc.expectedChanukahLights === null) {
        expect(info.chanukahLighting, tc.label).toBeNull();
      } else {
        expect(info.chanukahLighting?.lights, tc.label).toBe(tc.expectedChanukahLights);
        expect(info.chanukahLighting?.relation, tc.label).toBe(tc.expectedChanukahRelation);
        expect(info.chanukahLighting?.formatted12h, tc.label).toBe(tc.expectedChanukahTime12h);
        expect(info.chanukahLighting?.earliestFormatted12h ?? null, tc.label).toBe(tc.expectedChanukahEarliest12h);
      }

      expect(info.eveningCandleLighting?.formatted12h ?? null, tc.label).toBe(tc.expectedCandleLighting12h);
    }
  });

  it("verifies all candle lighting vectors", () => {
    for (const tc of vectors.candleLightingCases) {
      const res = calculateCandleLighting(
        tc.date,
        tc.location,
        tc.overrideMinutes !== null ? { candleLightingMinutes: tc.overrideMinutes } : undefined,
      );
      expect(res.offsetMinutes, tc.label).toBe(tc.expectedOffsetMinutes);
      expect(res.formatted.candleLighting12h, tc.label).toBe(tc.expectedCandleLighting12h);
      expect(res.formatted.candleLighting24h, tc.label).toBe(tc.expectedCandleLighting24h);
      expect(res.formatted.shkiah12h, tc.label).toBe(tc.expectedShkiah12h);
      expect(res.formatted.shabbatEnds12h, tc.label).toBe(tc.expectedShabbatEnds12h);
      expect(res.formatted.shabbatEnds24h, tc.label).toBe(tc.expectedShabbatEnds24h);
    }
  });

  it("verifies all Jewish event vectors", () => {
    for (const tc of vectors.jewishEventCases) {
      const info = getJewishDayInfo(tc.date, tc.location, { inIsrael: tc.inIsrael });
      expect(info.isShabbat, tc.label).toBe(tc.expectedIsShabbat);
      expect(info.yomTov?.id ?? null, tc.label).toBe(tc.expectedYomTovId);
      expect(info.eveningCandleLighting?.occasion ?? null, tc.label).toBe(tc.expectedEveningOccasion);
      expect(info.eveningCandleLighting?.timing ?? null, tc.label).toBe(tc.expectedEveningTiming);
      expect(info.eveningCandleLighting?.fromPreExistingFlame ?? null, tc.label).toBe(tc.expectedFromPreExistingFlame);
      expect(info.shabbatOrYomTovEnds?.endingName ?? null, tc.label).toBe(tc.expectedEndsName);
      expect(info.chanukahLighting?.lights ?? null, tc.label).toBe(tc.expectedChanukahLights);
    }
  });

  it("verifies all fast day vectors", () => {
    for (const tc of vectors.fastDayCases) {
      const info = getJewishDayInfo(tc.date, tc.location);
      expect(info.fast?.id ?? null, tc.label).toBe(tc.expectedFastId);
      expect(info.fast?.isMajorFast ?? null, tc.label).toBe(tc.expectedIsMajorFast);
      expect(info.fast?.isPostponedOrAdvanced ?? null, tc.label).toBe(tc.expectedPostponedOrAdvanced);
      expect(info.fast?.beginsBasis ?? null, tc.label).toBe(tc.expectedBeginsBasis);
      expect(info.fast?.endsBasis ?? null, tc.label).toBe(tc.expectedEndsBasis);
      expect(info.eveningFastBegins?.id ?? null, tc.label).toBe(tc.expectedEveningFastBeginsId);
    }
  });

  it("verifies all edge case vectors", () => {
    for (const dt of vectors.edgeCases.dstTransitions) {
      const info = getJewishDayInfo(dt.date, PRESET_CITIES.berlin);
      expect(formatTime24h(info.zmanim.rounded.hanetz, "Europe/Berlin")).toBe(dt.expectedHanetz24h);
    }
    for (const loc of vectors.edgeCases.utcDateRollovers) {
      const info = getJewishDayInfo(loc.date, loc);
      expect(info.zmanim.rounded.shkiah!.getTime()).toBeGreaterThan(info.zmanim.rounded.hanetz!.getTime());
    }
    const polar = getJewishDayInfo(vectors.edgeCases.polarNight.date, vectors.edgeCases.polarNight);
    expect(polar.zmanim.rounded.hanetz).toBeNull();
    expect(polar.zmanim.rounded.shkiah).toBeNull();
    expect(formatTime12h(polar.zmanim.rounded.hanetz, vectors.edgeCases.polarNight.timezone)).toBe("N/A");
  });
});
