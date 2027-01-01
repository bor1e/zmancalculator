# zman-calculator (`@bor1e/zman-calculator` · `ZmanCalculator` · `zman_calculator`)

Offline Chabad.org (Alter Rebbe / *Baal HaTanya*) zmanim, Shabbat/Yom Tov & Chanukah candle-lighting, Hebrew calendar, and fast-day library in **TypeScript**, **Swift 6 (SwiftUI / iOS / macOS)**, and **Dart / Flutter**, verified against a single shared [`spec/test-vectors.json`](spec/test-vectors.json) and released in lockstep on every `vX.Y.Z` tag.

Designed for **Lernbegleiter** (Web / Firebase), **`chitas-ios`** (SwiftUI), and **`appsiddur`** (Flutter).

## Installation

### 1. TypeScript / JavaScript (`@bor1e/zman-calculator`)

Add to your app's `.npmrc`:

```ini
@bor1e:registry=https://npm.pkg.github.com
```

Then install:

```bash
npm install @bor1e/zman-calculator
```

### 2. SwiftUI / Xcode / SPM (`ZmanCalculator` for `chitas-ios`)

In `project.yml` (XcodeGen) or Xcode Package Dependencies:

```yaml
packages:
  ZmanCalculator:
    url: https://github.com/bor1e/zmancalculator
    from: "0.4.0"

targets:
  Chitas:
    dependencies:
      - package: ZmanCalculator
        product: ZmanCalculator
```

```swift
import ZmanCalculator

let day = try getJewishDayInfo(isoDate: "2026-12-11", location: PresetCities.nuremberg)
print(day.chanukahLighting?.lights ?? 0)         // 8
print(day.chanukahLighting?.formatted12h ?? "")  // "3:58 PM"
print(day.eveningCandleLighting?.formatted12h ?? "") // "3:58 PM"
```

### 3. Flutter / Dart (`zman_calculator` for `appsiddur`)

In `pubspec.yaml`:

```yaml
dependencies:
  zman_calculator:
    git:
      url: https://github.com/bor1e/zmancalculator.git
      path: dart
      ref: v0.4.0
```

```dart
import 'package:zman_calculator/zman_calculator.dart';

final day = getJewishDayInfo('2026-12-11', PresetCities.nuremberg);
print(day.chanukahLighting?.lights);            // 8
print(day.chanukahLighting?.formatted12h);      // "3:58 PM"
print(day.eveningCandleLighting?.formatted12h); // "3:58 PM"
```

### Local TypeScript workspace development

```json
{
  "dependencies": {
    "@bor1e/zman-calculator": "file:../zmancalculator"
  }
}
```

## Quick Start

### Candle Lighting (Shabbat & Yom Tov)

```ts
import { calculateCandleLighting, PRESET_CITIES } from "@bor1e/zman-calculator";

const result = calculateCandleLighting("2026-12-11", PRESET_CITIES.vienna);
console.log(result.formatted.candleLighting12h); // "3:42 PM"
console.log(result.formatted.candleLighting24h); // "15:42"
console.log(result.formatted.shkiah12h);         // "4:00 PM"
console.log(result.formatted.shabbatEnds12h);    // "4:54 PM"

// Custom coordinates & custom offset (e.g., 40 minutes in Jerusalem)
const custom = calculateCandleLighting(
  { year: 2026, month: 12, day: 11 },
  {
    name: "Jerusalem",
    latitude: 31.7683,
    longitude: 35.2137,
    timezone: "Asia/Jerusalem",
    candleLightingMinutes: 40,
  },
);
```

> **Note on stringency:** `candleLighting` always rounds **down** (`floor`) from `shkiahExact - offsetMinutes` to the earlier minute so candle-lighting times are never rounded late even when `shkiah` rounds to the nearest minute.

### Full Daily Zmanim

```ts
import {
  calculateZmanim,
  formatDurationMmSs,
  formatTime12h,
  formatTime24h,
  PRESET_CITIES,
} from "@bor1e/zman-calculator";

const zmanim = calculateZmanim("2026-12-09", PRESET_CITIES.berlin);

console.log(formatTime12h(zmanim.rounded.alotHashachar, zmanim.location.timezone)); // "6:05 AM"
console.log(formatTime12h(zmanim.rounded.hanetz, zmanim.location.timezone));        // "8:05 AM"
console.log(formatTime24h(zmanim.rounded.shkiah, zmanim.location.timezone));        // "15:52"
console.log(formatDurationMmSs(zmanim.shaahZmanitMs));                              // "40:01 min."
```

### Jewish Day Info, Chanukah, Yom Tov & Fast Days

Use `getJewishDayInfo(date, location, { inIsrael })` to detect Hebrew dates, Shabbat/Yom Tov candle lighting (including 2nd-night pre-existing flame rules), Chanukah menorah lighting (1–8 lights for weekdays, Fridays before Shabbat candles, and Motzaei Shabbat), and all 6 communal fasts (with postponement/advancement rules and start/end times):

```ts
import { getJewishDayInfo, getFastDay, PRESET_CITIES } from "@bor1e/zman-calculator";

// Friday Chanukah Day 7 in Nuremberg (2026-12-11):
const day = getJewishDayInfo("2026-12-11", PRESET_CITIES.nuremberg);
console.log(day.hebrewDate);                          // { year: 5787, month: 10, day: 1, monthName: "Tevet", ... }
console.log(day.chanukahLighting?.lights);            // 8
console.log(day.chanukahLighting?.relation);          // "before"
console.log(day.chanukahLighting?.formatted12h);      // "3:58 PM"
console.log(day.eveningCandleLighting?.occasionName); // "Shabbat"
console.log(day.eveningCandleLighting?.formatted12h); // "3:58 PM"

// Fast day example (Asarah B'Tevet, Yom Kippur, Tisha B'Av, etc.):
const fast = getFastDay("2026-12-20", PRESET_CITIES.berlin);
console.log(fast?.name);                 // "Asarah B'Tevet"
console.log(fast?.beginsFormatted12h);   // Alot Hashachar
console.log(fast?.endsFormatted12h);     // Tzeit Hakochavim
```

## Chabad.org Calculation Methodology

- **Alot Hashachar**: Sun center `16.9°` below horizon (`floor`). At high latitudes in summer when the sun does not dip to `-16.9°`, falls back to solar midnight (`chatzotHayom - 12h`).
- **Misheyakir**: `10.2°` below horizon (`ceil`).
- **Hanetz / Shkiah**: `0.833°` below horizon (`nearest` minute).
- **Hanetz Amiti / Shkiah Amitis**: `1.583°` below horizon (Alter Rebbe's true sunrise/sunset, used for proportional hours).
- **Shaah Zmanit**: `(shkiahAmitis - hanetzAmiti) / 12`.
- **Morning Zmanim** (`floor`): Latest Shema (`+3h`), Latest Shacharit (`+4h`), Biur Chametz (`+5h`), Chatzot Hayom (`+6h`).
- **Afternoon Zmanim** (`ceil`): Minchah Gedolah (`+6.5h`), Minchah Ketanah (`-2.5h`), Plag Haminchah (`-1.25h`).
- **Candle Lighting**: `shkiahExact - candleLightingMinutes` (`floor`, default `18`, Jerusalem `40`).
- **Tzeit Hakochavim**: `6.0°` below horizon (`ceil`).
- **Shabbat / Yom Tov Ends**: `8.5°` below horizon (`ceil`).
- **Chatzot HaLailah**: Midpoint between `shkiahAmitis` and the following day's `hanetzAmiti` (`floor`).

## Shared Spec, CI & Lockstep Releases

All 3 implementations load [`spec/test-vectors.json`](spec/test-vectors.json) in CI (`npm test`, `swift test`, `dart test`), and [`release.yml`](.github/workflows/release.yml) blocks `release-please` unless all 3 pass.

Merging `feat:` / `fix:` commits into `main` automatically:
1. Bumps `package.json`, `src/version.ts`, `Sources/ZmanCalculator/Version.swift`, `dart/pubspec.yaml`, and `dart/lib/src/version.dart` to the same version.
2. Updates `CHANGELOG.md`, merges the release PR, creates tag `vX.Y.Z` (used by SPM & Flutter git deps) and a GitHub Release.
3. Publishes `@bor1e/zman-calculator` to GitHub Packages (and npmjs if `NPM_TOKEN` is configured).

## License & Attribution

Licensed under the [Apache License 2.0](LICENSE).

Any redistribution of this software (in source or binary/app form) must retain the attribution notices in [NOTICE](NOTICE) (per Section 4(d) of the Apache License 2.0), crediting `zman-calculator` and referencing `https://github.com/bor1e/zmancalculator`.
