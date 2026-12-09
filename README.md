# @bor1e/zman-calculator

Zero-dependency TypeScript / JavaScript library for Chabad.org (Alter Rebbe / *Baal HaTanya*) zmanim and Shabbat/Yom Tov candle-lighting calculations using NOAA / Jean Meeus solar astronomy.

Designed for web and Node apps (Siddur, Chitas, Lernbegleiter). Works in browsers, Node.js (>= 18), Deno, Bun, and edge runtimes with dual ESM and CommonJS exports and full TypeScript declarations.

## Installation

### From GitHub Packages

Add to your app's `.npmrc`:

```ini
@bor1e:registry=https://npm.pkg.github.com
```

Then install:

```bash
npm install @bor1e/zman-calculator
```

### Local workspace development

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
console.log(result.formatted.shabbatEnds12h);    // "4:49 PM"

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

## Release & Versioning

This repository uses [Conventional Commits](https://www.conventionalcommits.org/) with `release-please` (`release-please-config.json` + `.github/workflows/release.yml`):
- Merging `feat:` / `fix:` commits into `main` automatically opens/merges a release PR, bumps `package.json`, `.release-please-manifest.json`, and `src/version.ts`, updates `CHANGELOG.md`, tags `vX.Y.Z`, creates a GitHub Release, and publishes the package to GitHub Packages (and npmjs if `NPM_TOKEN` is configured).
