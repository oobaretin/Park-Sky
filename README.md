# Park Sky

Compare weekend weather across your favorite **U.S. national parks** and decide where to go. iOS 17+, SwiftUI, **SwiftData** favorites (migrated from legacy UserDefaults), **NPS** park metadata/alerts, **Open-Meteo** forecasts, **StoreKit 2** Pro.

**Bundle ID:** `com.parksky.app`

## Project layout

```
ParkSkyCore/          # SPM: models, NPS/Open-Meteo clients, caching, scoring, weekend compare
ios/
  ParkSky/
    App/              # ParkSkyApp, AppModel, AppContainer, Secrets
    Design/           # Theme, motion, haptics, accessibility, thumb zone
    Models/           # SwiftData @Model types
    Services/         # API repos, cache, StoreKit, widget sync
    Components/       # Shared SwiftUI (cards, scores, branding)
    Features/
      Shell/          # RootView, MainTabView
      Onboarding/
      Weekend/        # View + ViewModel, score rows
      Parks/
      ParkDetail/
      Settings/
      Paywall/
    Data/             # Curated parks (offline)
  ParkSkyTests/
  Configuration/      # ParkSky.storekit
  ParkSkyWidget/
  project.yml
```

## Quick start

1. **NPS API key** (free): [NPS Developer](https://www.nps.gov/subjects/developer/get-started.htm) → copy `ios/ParkSky/Secrets.plist.example` to `ios/ParkSky/Secrets.plist` and set `NPS_API_KEY`. Never commit `Secrets.plist`.
2. **Generate Xcode project** (requires [XcodeGen](https://github.com/yonaskolb/XcodeGen)):

   ```bash
   # from repo root (folder idea8):
   cd ios && xcodegen generate
   # or: ./generate-xcode.sh
   ```

3. Open **`ParkSky.xcworkspace`** (not only `.xcodeproj`): `./open-xcode.sh` or open `ParkSky.xcworkspace` in Xcode. Select the **ParkSky** scheme, pick an **iPhone simulator**, and run (⌘R).
   - After `xcodegen`, always run **`./generate-xcode.sh`** (applies SPM fixes). Do not run bare `xcodegen` alone.
   - If **File → Packages** is missing or grayed out, resolve from Terminal: **`./ios/Scripts/resolve-packages.sh`**
4. **Device builds:** set the same **Team** on targets **ParkSky** and **ParkSkyWidget** (Signing & Capabilities) and enable App Group `group.com.parksky.app` in the Developer portal.
5. **StoreKit testing:** Edit scheme → **Options** → StoreKit Configuration → `Configuration/ParkSky.storekit`.

### Tests

```bash
# Core scoring (no Xcode required)
cd ParkSkyCore && swift test

# Full app tests (simulator)
cd ios && xcodebuild test -scheme ParkSky -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Core loop

1. **Explore** — search NPS parks, save favorites (free: **3** parks).
2. **Weekend** — Sat/Sun visit scores for all favorites (higher = better weather).
3. **Park detail** — 7-day forecast + NPS alerts when available.

**Accessibility:** VoiceOver labels on scores and navigation, Dynamic Type up through accessibility2 on score layouts, Reduce Motion respected for animations, adaptive colors in light and dark mode.
4. **Pro** — unlimited favorites, compare any two dates, **Next trip** home-screen widget.

## APIs & rate limits

### NPS Developer API v1

| Use | Method | Endpoint |
|-----|--------|----------|
| Search parks | `GET` | `https://developer.nps.gov/api/v1/parks?q={query}&limit={n}&api_key=` |
| Park by code | `GET` | `https://developer.nps.gov/api/v1/parks?parkCode={code}&limit=1&api_key=` |
| Alerts | `GET` | `https://developer.nps.gov/api/v1/alerts?parkCode={code}&limit=50&api_key=` |

- Docs: [API documentation](https://www.nps.gov/subjects/developer/api-documentation.htm)
- Auth: query `api_key` and header `X-Api-Key` (both used in `NPSClient`).
- **Rate limit:** NPS documents **1,000 requests/hour** per API key (confirm in your developer portal). The app caches responses (~1h parks, ~30m alerts) and uses a client-side limiter (~900/hour).

### Open-Meteo Forecast API

| Use | Method | Endpoint |
|-----|--------|----------|
| Daily forecast | `GET` | `https://api.open-meteo.com/v1/forecast?latitude=&longitude=&daily=weathercode,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,windspeed_10m_max&timezone=auto&forecast_days=7` |

- Docs: [open-meteo.com](https://open-meteo.com/en/docs)
- No API key for non-commercial / fair-use tier.
- Client cache TTL ~30 minutes; limiter ~60 requests/minute locally.

## Scoring (tunable in `ParkSkyCore`)

`WeatherScoring` produces **0–100** per day: comfortable max temp (ideal ~10–28°C), penalties for precipitation, wind, and adverse WMO weather codes. Adjust `WeatherScoringConfig.default` in Core.

## Monetization (StoreKit 2)

| Product ID | Type |
|------------|------|
| `parksky.pro.monthly` | Auto-renewable subscription |
| `parksky.pro.yearly` | Auto-renewable subscription |

Configured in `ios/Configuration/ParkSky.storekit` for local testing.

## Attribution

Shown in **Settings**: data from **U.S. National Park Service**; weather from **Open-Meteo**. Location is **not** required in v1—users pick parks manually.

## License

Private / all rights reserved unless you add a license file.