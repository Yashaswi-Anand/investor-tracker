# IPO Investor — Flutter app

Android and iOS app for investor.socialriser.com: live IPO tracking for India.
It replaces the Play Store TWA under the same package id
(`com.socialriser.investor`), so it ships as an update to that listing.

## Run it

Flutter is at `C:\src\flutter` (not on PATH):

```bash
/c/src/flutter/bin/flutter pub get
/c/src/flutter/bin/dart run build_runner build
/c/src/flutter/bin/flutter run --flavor dev --dart-define-from-file=env/dev.json
```

| Flavour | Android id | Name | Config document | Refresh |
|---|---|---|---|---|
| dev | `com.socialriser.investor.dev` | IPO Investor Dev | `app-config.staging.json` | every resume |
| staging | `com.socialriser.investor.staging` | IPO Investor Beta | `app-config.staging.json` | 5 min |
| prod | `com.socialriser.investor` | IPO Investor | `app-config.json` | 60 min |

All three install side by side. The flavour must match the env file:
`--flavor prod --dart-define-from-file=env/prod.json`.

Checks: `flutter analyze` and `flutter test`.

## Layout

```
lib/
  config/            build-time env (dart-define) and optional Firebase start
  core/              errors, Result, Dio, theme, router, shared widgets
  features/
    app_config/      the server-driven config: data → domain → presentation
    ipo/             IPO list and detail, read from Supabase
    home/            home screen, drawn from the config's section list
    onboarding/      first-run slides
  l10n/              app_en.arb, app_hi.arb (generated code in l10n/gen)
```

Each feature follows the same split: **data** (JSON models, data sources,
repository implementation) → **domain** (plain-Dart entities, repository
interface, use cases) → **presentation** (Riverpod providers, widgets, pages).
The domain layer imports nothing from Flutter. Repositories return
`Result<T>` (`Ok` / `Err` with a sealed `Failure`); nothing above the data
layer catches exceptions.

## IPO data

The app reads the same Supabase tables as the website (`ipos`,
`gmp_history`, `subscription_history`) with the public read-only anon key,
through PostgREST. The website's rules are ported, not re-invented, and
each port names its source:

- list order and countdowns: `web/lib/data.js`, `web/lib/format.js`
- SME minimum of two lots, estimated listing, issue size: `web/lib/format.js`
- one GMP point per IST day, day-over-day delta: `dailySeries`, `gmpDeltas`

Change one of those rules on the website and the matching file under
`lib/features/ipo/domain/` needs the same change.

The list is network first and saved on the device; offline, the saved list
shows with a notice. A detail screen draws from the list row at once and
fills in the rest as it loads.

## News

Headlines come from the website's `/api/news`, which is the Economic Times
IPO feed behind the website's 15-minute cache — so the publisher's load does
not grow with the number of phones. Only if the website is down does the app
read the feed itself, and offline it shows the last headlines it saved.
Company matching ("In the news" on an IPO, the company chips) is a port of
`matchNews` in `web/lib/news.js`.

## Changing the app without a release

Edit `web/public/app-config.json` (prod) or `app-config.staging.json` and
deploy the website. The app picks it up on its next refresh. To use Firebase
Remote Config instead, put the same JSON in a string parameter named
`app_config` and set `CONFIG_SOURCE` to `firebase`; nothing else changes.

What the document controls:

| Field | Effect |
|---|---|
| `schema_version` | Required. A document without it is rejected, never cached. |
| `app_logo` | Logo URL. The bundled logo shows while loading and if it fails. |
| `theme` | `primary`, `secondary` (hex), `font_family` (any Google Font), `mode` (`light`/`dark`/`system`). |
| `festival_themes[]` | Themes with `start`/`end`; the first active one is laid over `theme`. May set `launcher_icon`. |
| `banners[]` | `id`, `image`, `title`, `subtitle`, `deep_link`, `priority` (lower first), `start`, `end`. |
| `feature_flags` | Booleans: `show_banners`, `show_market_summary`, `show_live_ipos`, `show_news`, `show_quick_links`, `show_onboarding`, `maintenance`. |
| `home_sections[]` | Order of the home screen; each `{id, visible, flag}`. Ids this build draws: `banners`, `market_summary`, `live_ipos`, `news`, `quick_links`. Others are skipped. |
| `min_app_version` | Below this, the app is blocked with an update screen. |
| `latest_app_version` | Below this, an "update available" prompt, once per version. |
| `store_urls` | `android`, `ios`. |
| `maintenance` | `{enabled, title, message}`. Either this or the flag turns it on. |
| `announcement` | `{id, title, message, cta_label, deep_link, start, end, once}`. Change `id` to show it again. |
| `texts` | `{"en": {...}, "hi": {...}}` overrides for app wording. |
| `onboarding[]` | `{title, body, image}` slides; without any, the bundled ones show. |

Dates are ISO-8601 with an offset, e.g. `2026-11-08T00:00:00+05:30`.
A malformed entry costs only that entry: a banner with a bad date is
dropped and the rest still show. `test/features/app_config/data/app_config_model_test.dart`
checks that both published files parse without dropping anything, so run
`flutter test` after editing them.

Links (`deep_link`) take an app path (`/allotment`) or a URL. A path this
build has a screen for opens in the app; any other path on the website opens
in an in-app browser tab; other sites open in the browser.

### Launcher icons

Icons cannot be downloaded — iOS and Android only switch between icons
compiled into the app. This build ships `default`, `diwali` and `newyear`; a
festival theme names one with `launcher_icon`. Adding a new one is a release:
add an `activity-alias` in `AndroidManifest.xml` and its map entry in
`MainActivity.kt`, an `AppIcon-<name>.appiconset` plus the name in the
`ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES` build setting and
`AppDelegate.swift`, and the name in `AppConstants.bundledLauncherIcons`.

- **Android** switches when the app goes to the background. Some launchers
  take a few seconds to redraw; a few drop a pinned shortcut.
- **iOS** always shows a system alert after a change, so the app changes
  icon once per festival, only while it is open.

## Not done yet

- **Firebase per-platform values**: `FIREBASE_ANDROID_API_KEY`/`APP_ID` and
  `FIREBASE_IOS_API_KEY`/`APP_ID` in `env/*.json` are empty until the Android
  and iOS apps are registered in the Firebase console
  (`investor-ipo-tracker`). The app runs without them on the REST config.
- **iOS flavours** need Xcode schemes (`dev`, `staging`, `prod`) and
  per-configuration bundle ids, which have to be created on a Mac.
- **Android release signing**: create `android/key.properties`
  (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`). It must be the
  same upload key as the current TWA listing. Never commit it.
- **App Links**: the manifest claims `/`, `/ipo` and `/ipo/*` on
  investor.socialriser.com, but Android only opens them in the app once
  `web/public/.well-known/assetlinks.json` carries the real SHA-256
  fingerprints (upload key and Play app signing key) in place of its two
  `REPLACE_WITH_...` placeholders. iOS Universal Links need an Apple team id
  and an `apple-app-site-association` file.
