import { describe, expect, it } from "vitest";
import {
  formatTime12h,
  getChanukahLighting,
  getFastDay,
  getJewishDayInfo,
  gregorianToHebrew,
  hebrewMonthDays,
  isHebrewLeapYear,
  PRESET_CITIES,
  roundToMinute,
} from "../src/index.js";

describe("Hebrew Calendar Conversion", () => {
  it("matches all Chabad.org screenshot dates", () => {
    expect(gregorianToHebrew({ year: 2026, month: 12, day: 9 })).toMatchObject({
      year: 5787,
      month: 9,
      day: 29,
      monthName: "Kislev",
      isLeapYear: true,
    });
    expect(gregorianToHebrew({ year: 2026, month: 12, day: 10 })).toMatchObject({
      year: 5787,
      month: 9,
      day: 30,
      monthName: "Kislev",
    });
    expect(gregorianToHebrew({ year: 2026, month: 12, day: 11 })).toMatchObject({
      year: 5787,
      month: 10,
      day: 1,
      monthName: "Tevet",
    });
    expect(gregorianToHebrew({ year: 2026, month: 12, day: 24 })).toMatchObject({
      year: 5787,
      month: 10,
      day: 14,
      monthName: "Tevet",
    });
    expect(gregorianToHebrew({ year: 2027, month: 7, day: 14 })).toMatchObject({
      year: 5787,
      month: 4,
      day: 9,
      monthName: "Tammuz",
    });
    expect(gregorianToHebrew({ year: 2027, month: 8, day: 17 })).toMatchObject({
      year: 5787,
      month: 5,
      day: 14,
      monthName: "Av",
    });
  });

  it("handles leap years (Adar I / Adar II) and 29-day vs 30-day Kislev", () => {
    expect(isHebrewLeapYear(5787)).toBe(true);
    expect(isHebrewLeapYear(5788)).toBe(false);
    expect(hebrewMonthDays(5784, 9)).toBe(29);
    expect(hebrewMonthDays(5787, 9)).toBe(30);

    // 5787 Adar I & Adar II
    expect(gregorianToHebrew({ year: 2027, month: 2, day: 8 })).toMatchObject({
      year: 5787,
      month: 12,
      day: 1,
      monthName: "Adar I",
    });
    expect(gregorianToHebrew({ year: 2027, month: 3, day: 10 })).toMatchObject({
      year: 5787,
      month: 13,
      day: 1,
      monthName: "Adar II",
    });
  });
});

describe("Chanukah Menorah Lighting", () => {
  it("matches Chabad.org Nuremberg & Vienna screenshots (weekday and Friday)", () => {
    // 2026-12-09 (Wed, 29 Kislev 5787): Chanukah Day 5, light 6 lights after shkiah (4:16 PM Nuremberg / 4:00 PM Vienna)
    const nurWed = getJewishDayInfo("2026-12-09", PRESET_CITIES.nuremberg);
    expect(nurWed.chanukahDay).toBe(5);
    expect(nurWed.chanukahLighting).not.toBeNull();
    expect(nurWed.chanukahLighting!.lights).toBe(6);
    expect(nurWed.chanukahLighting!.basis).toBe("shkiah");
    expect(nurWed.chanukahLighting!.relation).toBe("after");
    expect(nurWed.chanukahLighting!.formatted12h).toBe("4:16 PM");
    expect(nurWed.eveningCandleLighting).toBeNull();

    const vieWed = getJewishDayInfo("2026-12-09", PRESET_CITIES.vienna);
    expect(vieWed.chanukahDay).toBe(5);
    expect(vieWed.chanukahLighting!.lights).toBe(6);
    expect(vieWed.chanukahLighting!.formatted12h).toBe("4:00 PM");

    // 2026-12-10 (Thu, 30 Kislev 5787): Chanukah Day 6, light 7 lights after shkiah (3:52 PM Berlin)
    const berThu = getJewishDayInfo("2026-12-10", PRESET_CITIES.berlin);
    expect(berThu.chanukahDay).toBe(6);
    expect(berThu.chanukahLighting!.lights).toBe(7);
    expect(berThu.chanukahLighting!.formatted12h).toBe("3:52 PM");

    // 2026-12-11 (Fri, 1 Tevet 5787): Chanukah Day 7, light 8 lights before Shabbat candles
    const nurFri = getJewishDayInfo("2026-12-11", PRESET_CITIES.nuremberg);
    expect(nurFri.chanukahDay).toBe(7);
    expect(nurFri.chanukahLighting!.lights).toBe(8);
    expect(nurFri.chanukahLighting!.basis).toBe("candleLighting");
    expect(nurFri.chanukahLighting!.relation).toBe("before");
    expect(nurFri.chanukahLighting!.formatted12h).toBe("3:58 PM");
    expect(nurFri.chanukahLighting!.earliestFormatted12h).toBe("3:30 PM");
    expect(nurFri.eveningCandleLighting?.occasion).toBe("shabbat");
    expect(nurFri.eveningCandleLighting?.formatted12h).toBe("3:58 PM");

    const vieFri = getJewishDayInfo("2026-12-11", PRESET_CITIES.vienna);
    expect(vieFri.chanukahDay).toBe(7);
    expect(vieFri.chanukahLighting!.lights).toBe(8);
    expect(vieFri.chanukahLighting!.formatted12h).toBe("3:42 PM");
    expect(vieFri.chanukahLighting!.earliestFormatted12h).toBe("3:13 PM");

    // 2026-12-12 (Sat, 2 Tevet 5787): Chanukah Day 8, Shabbat ends, no menorah lit on Sat evening
    const nurSat = getJewishDayInfo("2026-12-12", PRESET_CITIES.nuremberg);
    expect(nurSat.isShabbat).toBe(true);
    expect(nurSat.chanukahDay).toBe(8);
    expect(nurSat.chanukahLighting).toBeNull();
    expect(nurSat.shabbatOrYomTovEnds?.endingName).toBe("Shabbat");
  });

  it("handles Saturday night (Motzaei Shabbat) Chanukah lighting after shabbatEnds", () => {
    // 2026-12-05 (Sat, 25 Kislev 5787): Chanukah Day 1 -> light 2 lights after Shabbat ends
    const berSat = getJewishDayInfo("2026-12-05", PRESET_CITIES.berlin);
    expect(berSat.isShabbat).toBe(true);
    expect(berSat.chanukahDay).toBe(1);
    expect(berSat.chanukahLighting).not.toBeNull();
    expect(berSat.chanukahLighting!.lights).toBe(2);
    expect(berSat.chanukahLighting!.basis).toBe("shabbatEnds");
    expect(berSat.chanukahLighting!.relation).toBe("after");
    expect(berSat.chanukahLighting!.formatted12h).toBe(berSat.shabbatOrYomTovEnds!.formatted12h);
  });

  it("handles 29-day Kislev (5784) where 8th candle is lit on 2 Tevet", () => {
    // 2023-12-14 is 2 Tevet 5784 (since Kislev 5784 has 29 days: 24..29 Kislev = 6 nights, 1..2 Tevet = nights 7..8)
    const night8 = getChanukahLighting("2023-12-14", PRESET_CITIES.berlin);
    expect(night8).not.toBeNull();
    expect(night8!.lights).toBe(8);
    expect(getChanukahLighting("2023-12-15", PRESET_CITIES.berlin)).toBeNull();
  });
});

describe("Shabbat & Yom Tov Candle Lighting (Israel vs Diaspora)", () => {
  it("handles Rosh Hashanah (2 days everywhere, Sat night -> RH II afterNightfall)", () => {
    // Erev Rosh Hashanah 5787: Friday 2026-09-11
    const erevRh = getJewishDayInfo("2026-09-11", PRESET_CITIES.berlin);
    expect(erevRh.eveningCandleLighting).toMatchObject({
      occasion: "shabbat_yom_tov",
      occasionName: "Shabbat & Rosh Hashanah I",
      timing: "beforeShkiah",
      relation: "at",
      fromPreExistingFlame: false,
      offsetMinutes: 18,
    });

    // Rosh Hashanah I = Saturday 2026-09-12 -> Rosh Hashanah II on Sunday (both Israel & Diaspora)
    const rh1Israel = getJewishDayInfo("2026-09-12", PRESET_CITIES.jerusalem, { inIsrael: true });
    expect(rh1Israel.yomTov?.id).toBe("rosh_hashanah_1");
    expect(rh1Israel.eveningCandleLighting).toMatchObject({
      occasion: "yom_tov",
      occasionName: "Rosh Hashanah II",
      timing: "afterNightfall",
      relation: "after",
      fromPreExistingFlame: true,
      offsetMinutes: null,
    });
    expect(rh1Israel.shabbatOrYomTovEnds).toBeNull();

    // Rosh Hashanah II = Sunday 2026-09-13 -> ends at nightfall
    const rh2 = getJewishDayInfo("2026-09-13", PRESET_CITIES.jerusalem, { inIsrael: true });
    expect(rh2.yomTov?.id).toBe("rosh_hashanah_2");
    expect(rh2.eveningCandleLighting).toBeNull();
    expect(rh2.shabbatOrYomTovEnds?.endingName).toBe("Rosh Hashanah II");
  });

  it("distinguishes 1-day Israel vs 2-day Diaspora Yom Tov (Pesach 5787)", () => {
    // 2027-04-22 (Thu, 15 Nisan 5787): Pesach I
    const diasporaP1 = getJewishDayInfo("2027-04-22", PRESET_CITIES.berlin, { inIsrael: false });
    expect(diasporaP1.yomTov?.id).toBe("pesach_1");
    expect(diasporaP1.eveningCandleLighting).toMatchObject({
      occasion: "yom_tov",
      occasionName: "Pesach II",
      timing: "afterNightfall",
      fromPreExistingFlame: true,
    });
    expect(diasporaP1.shabbatOrYomTovEnds).toBeNull();

    const israelP1 = getJewishDayInfo("2027-04-22", PRESET_CITIES.jerusalem, { inIsrael: true });
    expect(israelP1.yomTov?.id).toBe("pesach_1");
    expect(israelP1.eveningCandleLighting).toBeNull();
    expect(israelP1.shabbatOrYomTovEnds?.endingName).toBe("Pesach I");

    // 2027-04-23 (Fri, 16 Nisan 5787): Pesach II in Diaspora -> Shabbat candle lighting from pre-existing flame
    const diasporaP2 = getJewishDayInfo("2027-04-23", PRESET_CITIES.berlin, { inIsrael: false });
    expect(diasporaP2.yomTov?.id).toBe("pesach_2");
    expect(diasporaP2.eveningCandleLighting).toMatchObject({
      occasion: "shabbat",
      timing: "beforeShkiah",
      fromPreExistingFlame: true,
      offsetMinutes: 18,
    });

    // Same Friday in Israel is Chol HaMoed -> normal Shabbat candle lighting (no pre-existing flame required)
    const israelFri = getJewishDayInfo("2027-04-23", PRESET_CITIES.jerusalem, { inIsrael: true });
    expect(israelFri.yomTov).toBeNull();
    expect(israelFri.eveningCandleLighting).toMatchObject({
      occasion: "shabbat",
      timing: "beforeShkiah",
      fromPreExistingFlame: false,
      offsetMinutes: 40,
    });
  });

  it("handles Shavuot II falling on Shabbat in Diaspora (2026-05-22 Fri)", () => {
    const friShavuot = getJewishDayInfo("2026-05-22", PRESET_CITIES.berlin, { inIsrael: false });
    expect(friShavuot.yomTov?.id).toBe("shavuot_1");
    expect(friShavuot.eveningCandleLighting).toMatchObject({
      occasion: "shabbat_yom_tov",
      occasionName: "Shabbat & Shavuot II",
      timing: "beforeShkiah",
      fromPreExistingFlame: true,
    });
  });
});

describe("Communal Fast Days (Beginning & End Times)", () => {
  it("computes all 4 minor fasts on standard dates (Alot -> Tzeit 6.0°)", () => {
    const cases = [
      { date: "2026-09-14", id: "tzom_gedaliah", name: "Tzom Gedaliah" }, // 3 Tishrei 5787 (Mon)
      { date: "2026-12-20", id: "asarah_btevet", name: "Asarah B'Tevet" }, // 10 Tevet 5787 (Sun)
      { date: "2027-03-22", id: "taanit_esther", name: "Ta'anit Esther" }, // 13 Adar II 5787 (Mon)
      { date: "2027-07-22", id: "shivah_asar_btammuz", name: "Shivah Asar B'Tammuz" }, // 17 Tammuz 5787 (Thu)
    ] as const;

    for (const tc of cases) {
      const info = getJewishDayInfo(tc.date, PRESET_CITIES.berlin);
      expect(info.fast).not.toBeNull();
      expect(info.fast!.id).toBe(tc.id);
      expect(info.fast!.name).toBe(tc.name);
      expect(info.fast!.isMajorFast).toBe(false);
      expect(info.fast!.isPostponedOrAdvanced).toBe(false);
      expect(info.fast!.beginsOnPreviousEvening).toBe(false);
      expect(info.fast!.beginsBasis).toBe("alotHashachar");
      expect(info.fast!.endsBasis).toBe("tzeitHakochavim");
      expect(info.fast!.begins).toEqual(info.zmanim.rounded.alotHashachar);
      expect(info.fast!.ends).toEqual(info.zmanim.rounded.tzeitHakochavim);
      expect(info.eveningFastBegins).toBeNull();
    }
  });

  it("handles postponed (nidche) and advanced (mukdam) fasts", () => {
    // Tzom Gedaliah postponed from Sat 3 Tishrei to Sun 4 Tishrei 5785 (2024-10-06)
    expect(getFastDay("2024-10-05", PRESET_CITIES.berlin)).toBeNull();
    const gedaliahNidche = getFastDay("2024-10-06", PRESET_CITIES.berlin);
    expect(gedaliahNidche).toMatchObject({
      id: "tzom_gedaliah",
      isPostponedOrAdvanced: true,
    });

    // Ta'anit Esther advanced from Sat 13 Adar II to Thu 11 Adar II 5784 (2024-03-21)
    expect(getFastDay("2024-03-23", PRESET_CITIES.berlin)).toBeNull();
    const estherMukdam = getFastDay("2024-03-21", PRESET_CITIES.berlin);
    expect(estherMukdam).toMatchObject({
      id: "taanit_esther",
      isPostponedOrAdvanced: true,
    });

    // Shivah Asar B'Tammuz postponed to Sun 18 Tammuz 5782 (2022-07-17)
    expect(getFastDay("2022-07-16", PRESET_CITIES.berlin)).toBeNull();
    expect(getFastDay("2022-07-17", PRESET_CITIES.berlin)).toMatchObject({
      id: "shivah_asar_btammuz",
      isPostponedOrAdvanced: true,
    });

    // Tisha B'Av postponed from Sat 9 Av to Sun 10 Av 5782 (2022-08-07)
    expect(getFastDay("2022-08-06", PRESET_CITIES.berlin)).toBeNull();
    const avNidche = getFastDay("2022-08-07", PRESET_CITIES.berlin);
    expect(avNidche).toMatchObject({
      id: "tisha_bav",
      isMajorFast: true,
      isPostponedOrAdvanced: true,
      beginsOnPreviousEvening: true,
      beginsDate: { year: 2022, month: 8, day: 6 },
      endsDate: { year: 2022, month: 8, day: 7 },
    });
  });

  it("computes Yom Kippur (candleLighting -> shabbatEnds 8.5°) on both Erev and Yom Kippur", () => {
    // Erev Yom Kippur 5787: Sun 2026-09-20; Yom Kippur: Mon 2026-09-21
    const erev = getJewishDayInfo("2026-09-20", PRESET_CITIES.berlin);
    expect(erev.fast).toBeNull();
    expect(erev.eveningCandleLighting).toMatchObject({
      occasion: "yom_kippur",
      timing: "beforeShkiah",
      offsetMinutes: 18,
    });
    expect(erev.eveningFastBegins).not.toBeNull();
    expect(erev.eveningFastBegins!.id).toBe("yom_kippur");
    expect(erev.eveningFastBegins!.beginsBasis).toBe("candleLighting");
    expect(erev.eveningFastBegins!.begins).toEqual(erev.zmanim.rounded.candleLighting);

    const yk = getJewishDayInfo("2026-09-21", PRESET_CITIES.berlin);
    expect(yk.yomTov?.id).toBe("yom_kippur");
    expect(yk.fast).not.toBeNull();
    expect(yk.fast!.id).toBe("yom_kippur");
    expect(yk.fast!.isMajorFast).toBe(true);
    expect(yk.fast!.beginsOnPreviousEvening).toBe(true);
    expect(yk.fast!.beginsDate).toEqual({ year: 2026, month: 9, day: 20 });
    expect(yk.fast!.begins).toEqual(erev.zmanim.rounded.candleLighting);
    expect(yk.fast!.endsBasis).toBe("shabbatEnds");
    expect(yk.fast!.ends).toEqual(yk.zmanim.rounded.shabbatEnds);
    expect(yk.shabbatOrYomTovEnds?.time).toEqual(yk.zmanim.rounded.shabbatEnds);
  });

  it("computes Tisha B'Av (shkiah floored -> tzeit 6.0°) on both Erev and Tisha B'Av", () => {
    // 9 Av 5787 = Thu 2027-08-12; Erev = Wed 2027-08-11
    const erev = getJewishDayInfo("2027-08-11", PRESET_CITIES.nuremberg);
    expect(erev.fast).toBeNull();
    expect(erev.eveningFastBegins).not.toBeNull();
    expect(erev.eveningFastBegins!.id).toBe("tisha_bav");
    expect(erev.eveningFastBegins!.beginsBasis).toBe("shkiah");
    expect(erev.eveningFastBegins!.begins).toEqual(
      roundToMinute(erev.zmanim.exact.shkiah, "floor"),
    );

    const tishaBav = getJewishDayInfo("2027-08-12", PRESET_CITIES.nuremberg);
    expect(tishaBav.fast).not.toBeNull();
    expect(tishaBav.fast!.id).toBe("tisha_bav");
    expect(tishaBav.fast!.isMajorFast).toBe(true);
    expect(tishaBav.fast!.beginsOnPreviousEvening).toBe(true);
    expect(tishaBav.fast!.beginsDate).toEqual({ year: 2027, month: 8, day: 11 });
    expect(tishaBav.fast!.endsBasis).toBe("tzeitHakochavim");
    expect(tishaBav.fast!.ends).toEqual(tishaBav.zmanim.rounded.tzeitHakochavim);
    expect(tishaBav.fast!.beginsFormatted12h).toBe(
      formatTime12h(roundToMinute(erev.zmanim.exact.shkiah, "floor"), "Europe/Berlin"),
    );
  });

  it("returns null on normal non-fast, non-holiday weekdays", () => {
    const info = getJewishDayInfo("2026-12-24", PRESET_CITIES.berlin);
    expect(info.isShabbat).toBe(false);
    expect(info.yomTov).toBeNull();
    expect(info.chanukahDay).toBeNull();
    expect(info.chanukahLighting).toBeNull();
    expect(info.eveningCandleLighting).toBeNull();
    expect(info.shabbatOrYomTovEnds).toBeNull();
    expect(info.fast).toBeNull();
    expect(info.eveningFastBegins).toBeNull();
  });
});
