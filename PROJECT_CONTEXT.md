# PROJECT_CONTEXT.md

**Complete handover for IPO Investor — website, Android app and data pipeline.**
Any AI coding tool (Claude, Codex, Cursor, Gemini, Copilot…) or human should be
able to read this file top to bottom and continue development without the chat
history. `AGENTS.md` is the short version that tools load automatically; this
file is the long one.

| | |
|---|---|
| Product | **IPO Investor** — live IPO tracker for India (Mainboard + SME), by Socialriser |
| Website | https://investor.socialriser.com (Next.js, `web/`) |
| Android app | Flutter, `mobile/`, Play package `com.socialriser.investor` |
| Repo | `Yashaswi-Anand/investor-tracker` — **public**, branch `main` |
| Owner | Yashaswi Anand (brand: Socialriser). Public contact: `contact@socialriser.com` |
| Written against | commit `23fe9ee` (App 1.3.1), 22 Dec 2026 · 214 commits |
| Tests at that commit | scraper ≈325 (`pytest`), app 279 (`flutter test`), web none |
| After the 23 Dec 2026 audit | scraper 380, app 288, web 43 (`npm test`) — see `AUDIT-2026-12-23.md` |
| 1 Jan 2027 | scraper 415, app 382, web 56 |

Companion docs, refreshed 29 Dec 2026; this file wins where they disagree:
`README.md` (short overview and setup), `DEPLOYMENT.md` (hosting and Play),
`NOTIFICATIONS.md` (push), `mobile/README.md` (the app and its server config).

---

## 0. How to start in a new tool / account

1. Read `AGENTS.md`, then this file. Then `git log --oneline -30` — **commit
   messages are the real changelog** and explain *why*.
2. Check the working tree: `git status`. Someone else (another AI session or the
   owner) may be editing in parallel — **treat on-disk changes as current and
   never revert them** without asking.
3. Run the tests for the part you touch (§11) before and after a change.
4. Do **not** commit, push or deploy until the owner asks. A push touching
   `web/**` redeploys the live site.
5. The owner writes in Hinglish (Hindi + English). Reply in simple English or
   Hinglish; keep code, comments and commit messages in English.

---

## 1. The things that matter most

1. **Never state a number the source did not state.** The house defect is "a
   missing value read as a measurement" — shipped five times. Distinguish
   **zero**, **null** and **absent** explicitly. An absent value is shown as absent.
2. **No investment advice.** No apply/avoid verdict, no rating, no target price.
   The owner is not a SEBI-registered adviser.
3. **GMP is OFF everywhere (owner request, 23 Dec 2026).** No grey market
   premium, "estimated listing" or expected gain is collected, shown or
   written about. Three switches, all off: `GMP_SOURCE=none` (scraper +
   `scrape.yml`), `FEATURES.gmp` (web), `Features.gmp` (app). The stored
   figures were wrong from 17 Dec (issue price recorded as the premium) and
   SEBI advised against publishing GMP (PR 75/2026; advisory of 16 Dec 2026).
   Turning it back on is an owner + legal decision, never a routine flag flip.
   The per-surface admin switches (§7.4) still exist but cannot show GMP while
   the flags are off.
3a. **One book per subscription figure.** Every multiple comes from a single
   exchange book, labelled `scope` (`all` = NSE+BSE, `nse` = NSE only) with the
   exchange's own time. Totals are shares bid ÷ shares offered; never add or
   average multiples. `web/lib/subscription.js` is the only reader on the
   site; `sources/nse.parse_book` + `subscription_from_book` the only writer.
3b. **Never promise allotment.** Anything shown while bidding is open is
   "provisional"; only the registrar's result is a result.
3c. **Coverage is not complete and the site must not say it is.** BSE refuses
   our bot, so BSE SME issues come from a secondary list (`sources/secondary.py`),
   labelled, with no subscription.
4. **Rows from `db.fetch_unfinished` are skeletons** (slug, name, status,
   symbol, dates — no registrar, board or price band). A new pipeline stage that
   reads a field off the row silently does nothing for closed issues. Shipped 3×.
5. **`details` jsonb is written back wholesale.** Only `pipeline.merge_details`
   prevents data loss. New stages must copy-then-add, never assign.
6. **The GitHub cron is best-effort.** `37 */2 * * *` can deliver as few as 3
   runs/day. cron-job.org triggers the important 10:05 IST run. Don't "fix" it
   by tightening the schedule — tried three times.
7. **Website env vars are build-time** (`NEXT_PUBLIC_*`): changing one in hPanel
   needs a redeploy, not a restart. **App config is build-time too**
   (`--dart-define-from-file=env/<flavor>.json`).
8. **Caching has hidden a deploy twice.** Verify live with `?cb=<random>`.
9. **Hard boundaries** (owner-agreed, not negotiable by an agent): never solve,
   OCR or bypass a CAPTCHA; no rotating proxies, UA rotation or bot-detection
   evasion; never impersonate a browser or fake a Referer/origin; never
   reproduce a registrar's anti-bot token (MUFG). Scrapers identify themselves
   with `IPOTrackerBot/1.0 (personal IPO dashboard; contact via site)`.
10. **Secrets are the owner's.** Never handle, print or commit: the GitHub PAT,
    Android keystore/`key.properties` passwords, the Google OAuth client
    secret, the Firebase service-account private key, the Cloudflare token,
    the Gemini key. The owner adds secrets themselves. **The repo is public:**
    never write a personal or admin email address into code or docs.

---

## 2. What the product is

For every Indian IPO: open/close dates, price band, lot size, minimum
investment, subscription by category (retail / sNII / bNII / QIB / employee),
timetable to listing, listing price and post-listing chart, offer documents,
company financials/KPIs/peers, registrar and allotment links, plus IPO news
written in-house. GMP history exists but is not headlined.

Three surfaces share one Supabase database:

- **Website** — server-rendered Next.js, data fresh per request.
- **Android app** — native Flutter (since Nov 2026; it replaced the old TWA
  wrapper and ships under the same package id). Reads Supabase directly plus a
  few website APIs. Push alerts via FCM.
- **Pipeline** — Python on GitHub Actions: scrape, alerts, news writing, news
  images, 5 pm close, nightly allotment checks.

---

## 3. Repo map

```
scraper/                 Python 3.12. Writes Supabase (REST) + Firestore (REST).
  config.py              Every URL, endpoint and knob. Secrets only from env.
  pipeline.py            run() — the scrape orchestrator (§5.1).
  db.py                  The only Supabase writer for ipos/history. Locks, merge-upsert.
  util.py                Parsing, IST clock, status ladder (CLOSE_HOUR_IST = 17).
  run_once.py            Scrape entry point. --dry-run needs no keys.
  scheduler.py           Always-on loop alternative (local use).
  maintenance.py         Hand-run data repairs, triple-gated.
  notify.py / notify_rules.py / notify_store.py / push.py   Push alerts (§5.3).
  news_writer.py         In-house IPO articles via Gemini (§5.4).
  news_images.py         AI cover photos via Cloudflare Workers AI (§5.4).
  close_today.py         Marks today's IPOs closed after 5 pm IST (§5.5).
  allotment_nightly.py   Opt-in nightly PAN allotment checks (§8).
  error_log.py           Error reports to Firestore error_logs (§9.4).
  sources/               nse.py, nse_bid.py, gmp.py, timetable.py, company.py,
                         listing.py, prices.py, kfin.py, handoff.py
  fonts/                 Plus Jakarta Sans, used to letter news images.
  tests/                 ≈325 tests in 12 files.

web/                     Next.js 15 App Router, JavaScript (no TypeScript), no tests.
  app/                   Routes, components, globals.css (design system, ~5k lines).
  lib/                   Pure modules (§7.2).
  public/                app-config*.json (the app's server config), icons,
                         llms.txt, sw.js, .well-known/assetlinks.json.

mobile/                  Flutter app (§6). Flavors dev / staging / prod.
  lib/ test/ env/ android/ ios/ assets/ l10n.yaml
  PLAY_STORE_RELEASE.md  Untracked on purpose — Play publishing checklist.

database/
  schema.sql             ipos, gmp_history, subscription_history, scrape_runs.
  migrations/            2026-12-09 notifications, 2026-12-10 news_posts,
                         2026-12-13 news image column + storage bucket.

firebase/
  firestore.rules        All Firestore access rules (§7.5). firebase.json deploys them.

.github/workflows/       scrape, notify, close-at-5pm, allotment-nightly,
                         news-images, maintenance, publish-web-branch (§9.2).

tools/make_icons.py      Current icon + splash generator (candlestick mark).
brand/                   Logo files; brand/play-store/ (untracked) store graphics.
app/, build-app.bat      Legacy TWA (Bubblewrap). Superseded by mobile/. Reference only.
*.bat                    Windows helpers: run-website, run-scraper-once/schedule, test-scraper.
```

---

## 4. Architecture

```
 NSE APIs · chittorgarh · investorgain/ipowatch/ipocentral · NSE bhavcopy
 KFin bundle · Bigshare/MUFG lists · ET IPO RSS · Gemini · Cloudflare AI
                              │
                              ▼
   GitHub Actions (scraper/)  ── service_role ──►  Supabase Postgres + Storage
     scrape / notify / close / news / allotment     ipos · gmp_history ·
                              │                     subscription_history · scrape_runs ·
                              │                     notification_events/_deliveries ·
                              │                     news_posts · bucket news-images
                              │ service account
                              ▼
                       Firebase (project investor-ipo-tracker)
                         Firestore: users/*, push_devices, site_config, admins, error_logs
                         FCM: push to the app        Auth: Google sign-in (website)
                              │
             ┌────────────────┴─────────────────┐
             ▼                                  ▼
   web/ Next.js on Hostinger            mobile/ Flutter app (Play Store)
   anon key, SELECT only                anon key → Supabase directly
   push main → live in 40–90 s          + website /api/news, /api/quote, /api/doc
   serves /app-config.json  ──────────► server-driven config, update prompts
```

---

## 5. The pipeline (scraper/)

### 5.1 `pipeline.run()` — scrape steps

| # | Step | Reads | Writes |
|---|---|---|---|
| 1 | NSE fetch | `all-upcoming-issues`, `ipo-current-issue`, per-IPO `ipo-detail`, `ipo-active-category` when open | `rows` |
| 1b | Carry-forward | `db.fetch_unfinished` | appends **skeleton** rows NSE dropped |
| 1c | BSE SME coverage | `sources/secondary.py` (same list as the timetable; 1 request) | rows with `source=investorgain`, `details.coverage` |
| 2 | GMP | **off** (`GMP_SOURCE=none`); `retire_gmp` clears stored values | — |
| 3 | Existing rows | `db.fetch_existing` | locks, stored details, dates, board |
| 4 | Timetable + company | chittorgarh `/ipo/` page, budgeted; KPIs re-checked daily until listing (`details.kpi_checked`) | dates, registrar, about/financials/KPIs/peers |
| 5 | KFin ids + handoff names | KFin bundle, Bigshare HTML, MUFG list | `details.lookup`, `details.handoff` |
| 6 | Listing price (and the listing date, when the archive shows the stored one is wrong) | NSE bhavcopy | `listing_price`, `listing_gain_pct`, `listing_date` |
| 7 | Daily bars | NSE bhavcopy | `details.prices` |
| 8 | Derive | — | `status`, `min_investment`, `estimated_listing` |
| 9 | Write | — | `ipos` upsert, history tables, `scrape_runs` |

Aborts only if step 1 returns no rows. Later steps degrade, not fail.
`error_log.report` records failures (§9.4).

### 5.2 Invariants

- An unreachable endpoint is **not** an empty list.
- Empty values never overwrite (`apply_locks` drops None/""/empty).
- `row["_clear"]` is the one explicit way to null a known-wrong column; a lock still wins.
- `locked text[]` is hand-curated, never written by the scraper; `db.expand_locks`
  pulls in derived columns.
- History records observations only: no GMP after listing, gaps on outages.
- Request budget: steady state makes ~zero third-party requests per source.
- NSE endpoints disagree (staleness, exchange scope `all|nse`, field spelling
  `noOfsharesBid` vs `noOfshareBid`, missing categories, `"Updated as on null"`,
  `"2.5328946E7"` counts). `parse_book` / `parse_subscription` are high-risk — run tests.
- Status ladder (`util.derive_status`): `listed → allotment → closed → open →
  upcoming`; close triggers on the close date once IST hour ≥ **17**.

### 5.3 Push alerts

- `notify_rules.py` — six types: `new_ipo`, `ipo_open`, `ipo_closing`,
  `allotment`, `listing`, `listing_result`. Quiet hours 21:00–08:00 IST.
- `notify_store.py` — Supabase `notification_events` + `notification_deliveries`;
  one INSERT claim per (event_key, device_id) prevents duplicates; 3 attempts.
- `push.py` — FCM HTTP v1 with google-auth, credentials from env
  `FIREBASE_SERVICE_ACCOUNT`. Reads Firestore `push_devices/*` and
  `users/{uid}/settings/notifications`; deletes dead tokens. Android channel `ipo_alerts`.
- `notify.py` skips admin-hidden IPOs and prunes history so the app shows the last 15.
- Website push was removed (9 Dec); alerts go to the app only. Details: `NOTIFICATIONS.md`.

### 5.4 News

- `news_writer.py` — reads the Economic Times IPO RSS, asks Gemini
  (`GEMINI_MODEL`, default `gemini-flash-lite-latest`) for articles **in our own
  words**: rejects copied 8-word runs, reworded headlines, numbers not in the
  facts, **any GMP mention, listing prediction, advice or allotment promise**,
  and a second article about the same IPO event on the same IST day; one retry
  with the reason, then stored as `rejected`. A story *about* GMP regulation is
  stored as `review` and published only by hand (set `status='published'` and
  `updated_at=now()`). Each article stores `sources` (the report, the RHP, our
  data page). The site re-applies the content rule on read (`web/lib/news-rules.js`). Table `news_posts`
  (dedupe by sha256 of the source URL). Max 6 per run, 48 h window. Exits quietly
  without a key or quota.
- `news_images.py` — Gemini writes a scene, Cloudflare Workers AI (FLUX.2 klein
  9B, fallback 4B) draws it, Pillow letters the headline; 1216×640 JPEG into the
  public bucket `news-images`, URL in `news_posts.image_url`. Free 10k-neuron
  daily allowance. Modes `--backfill/--redo/--sample/--plan`.
- Website `/news/[slug]/opengraph-image` draws a branded card (no GMP; ₹ via
  Noto Sans from Google Fonts, falls back to "Rs"). The **app** draws its own
  cover (`NewsCover`) for articles without an AI photo.

### 5.5 Closing at 5 pm

Bidding and UPI mandates stop at 5 pm IST. `close_today.py` (17:02/17:17/17:37
IST) moves rows still `open` whose close date is today or earlier to `closed`,
respecting locks. `CLOSE_HOUR_IST = 17` makes the ladder agree.

---

## 6. The Flutter app (mobile/)

### 6.1 Stack

Flutter (Dart SDK ^3.12), **Riverpod 3**, **go_router 18**, Dio, freezed +
json_serializable (`dart run build_runner build`), shared_preferences,
cached_network_image, google_fonts, firebase_core / cloud_firestore /
firebase_messaging / firebase_remote_config, in_app_update, share_plus,
url_launcher, intl. `firebase_auth` and `google_sign_in` are declared but
**unused — the app has no sign-in.** Version in `pubspec.yaml` (now `1.5.0+8`).

Flutter is **not on PATH** on the owner's PC: use `C:\src\flutter\bin\flutter`.

### 6.2 Layout

```
lib/main.dart            Prefs + PackageInfo + initFirebase() in parallel → ProviderScope
lib/app.dart             MaterialApp.router; LiquidBackground → PushMessages → AppGate
lib/config/              env.dart (String.fromEnvironment), firebase_setup.dart
lib/core/                constants (features.dart), errors (Result/Failure), network
                         (Dio, retry), providers, router, theme, utils, widgets
lib/features/            app_config, home, ipo, news, notifications, onboarding, settings
                         (data → domain → presentation)
lib/l10n/                app_<locale>.arb + gen/ (generated, committed)
```

Routes (`core/router/app_router.dart`): shell tabs `/` (Home), `/ipo`, `/news`;
full-screen `/ipo/:slug`, `/news/:slug`; `/onboarding`, `/settings`,
`/notifications`. Unknown paths → `NotFoundPage` (offers the website).

### 6.3 Data

- IPOs: Supabase PostgREST with the anon key (`ipo_remote_data_source.dart`) —
  `ipos`, `gmp_history`, `subscription_history`. The web's `lib/*` rules were ported.
- Alert history: Supabase `notification_events` (status sent).
- News: website `/api/news`. Quotes: `/api/quote/{symbol}`. Documents: `/api/doc/{slug}/{kind}`.
- Firestore reads: `site_config/display` (GMP visibility), `site_config/hidden_ipos`.
  Writes: `push_devices/{deviceId}`. Errors go to Crashlytics (§9.4).
- Offline: network-first, last copy cached in prefs with a stale notice.

### 6.4 Flavors and env

| Flavor | Android id | Config file |
|---|---|---|
| dev | `com.socialriser.investor.dev` ("IPO Investor Dev") | `/app-config.staging.json`, refresh 0 min |
| staging | `com.socialriser.investor.staging` ("IPO Investor Beta") | `/app-config.staging.json`, 5 min |
| prod | `com.socialriser.investor` | `/app-config.json`, 60 min |

`env/<flavor>.json` keys: `APP_FLAVOR, APP_NAME, CONFIG_SOURCE, CONFIG_URL,
CONFIG_REFRESH_MINUTES, ENABLE_HTTP_LOGS, WEBSITE_URL, NEWS_API_URL,
SUPABASE_URL, SUPABASE_ANON_KEY, FIREBASE_*` (Android filled for dev/prod;
staging and iOS empty → those run without Firebase). These are public client
values (anon key, Firebase web/Android keys), committed on purpose.
No `google-services.json` — Firebase is configured from dart-defines.

### 6.5 Server-driven config

`web/public/app-config.json` (prod) / `app-config.staging.json`. Fields:
`theme`, `festival_themes`, `launcher_icon`, `banners`, `feature_flags`
(`show_banners, show_market_summary, show_live_ipos,
show_recently_listed, show_news,
show_quick_links, show_onboarding, maintenance`), **`min_app_version`** (force
update), **`latest_app_version`** (soft prompt, once per version), `store_urls`,
`maintenance`, `announcement`, `texts` (remote wording), `onboarding`,
`home_sections`. Loaded device-first (cache → bundled
`assets/config/default_config.json` → fallback), refreshed in the background.
A test checks the published JSON parses. **After a Play release is live, bump
`latest_app_version` here** (a `web/` push → site redeploy).

Code flag `lib/core/constants/features.dart`: `Features.allotmentCheck = false`
(the app's PAN check is off; the website's is on).

### 6.6 Screens

Home (banners, hero carousel of open and upcoming IPOs only (`CarouselIpos`), Open now/Upcoming tiles, Top
subscribed (open only), Upcoming allotment (closed, allotment today or later), live list, latest 5 news, See more buttons) · IPO list (filters,
sorts, search; cards with countdown ring, Fresh/OFS issue bar, blinking LIVE
pill) · IPO detail (hero, KPIs, charts, subscription, application sizes,
registrar "Check allotment" button that opens the registrar's own page from the
allotment date, Watch Live, share) · News list + article (AI photo or drawn
cover) · Settings (theme, language, notifications, share, delete data, version)
· Notification history (bell) · Onboarding · status pages (splash, maintenance,
force update) · Play in-app updates.

### 6.7 Design

`core/theme/app_theme.dart`, `brand_colors.dart` (`BrandColors` primary
`#0F5D7A`, `heroGround`; `MarketColors` up/down/warn kept separate from themes).
Glass look: `glass_card.dart`, `liquid_background.dart`; card fill = theme
`cardTheme` (surface @ 0.42 dark / 0.5 light, radius 22, glass edge). Motion in
`motion.dart`. Bottom bar `animated_nav_bar.dart` (auto-hides on scroll) with
custom drawn icons `nav_glyphs.dart`. Font Plus Jakarta Sans (remote fonts off in tests).
OPEN/LIVE status is **always green**; only the countdown ring turns red on the last day.

### 6.8 Languages

10 locales: en, hi, bn, gu, kn, ml, mr, pa, ta, te (~373 keys). To add a string:
add it to `lib/l10n/app_en.arb` **and every other ARB**, then
`flutter gen-l10n` (or `flutter pub get`). Generated `lib/l10n/gen/*` is
committed. Native-speaker review of new strings is still pending.

### 6.9 Build, run, release

```powershell
cd mobile
C:\src\flutter\bin\flutter pub get
C:\src\flutter\bin\flutter analyze
C:\src\flutter\bin\flutter test
# debug on a phone (dev flavor)
C:\src\flutter\bin\flutter build apk --debug --flavor dev --dart-define-from-file=env/dev.json
#   adb install -r build\app\outputs\flutter-apk\app-dev-debug.apk
# release bundle for Play (owner runs this; signing from android/key.properties)
C:\src\flutter\bin\flutter build appbundle --release --flavor prod --dart-define-from-file=env/prod.json
#   → build\app\outputs\bundle\prodRelease\app-prod-release.aab
```

Release checklist: bump `version: x.y.z+N` (N must exceed the last Play
version code) → build AAB → Play Console → Closed testing → new release →
release notes → send for review → after approval set `latest_app_version`.
Android Studio's Build menu cannot pass the flavor + dart-defines — use its
Terminal with the command above. `android/key.properties` and keystores are
gitignored; without them release falls back to the debug key.

Phone testing rules: install with `adb install -r` only (never uninstall —
it wipes the owner's app data); never unlock the phone or change its settings;
don't launch the app while the owner is using another app.

---

## 7. The website (web/)

### 7.1 Routes

| Route | Notes |
|---|---|
| `/`, `/ipo`, `/ipo/[slug]` | force-dynamic. Detail page is the money page. |
| `/news`, `/news/[slug]` (+ `opengraph-image`) | In-house articles from `news_posts`. |
| `/allotment` | Live, indexed, behind `FEATURES.allotmentCheck` (§8). |
| `/about`, `/faq`, `/editorial`, `/contact`, `/privacy`, `/terms` | `revalidate = 600` (never a year). |
| `/login`, `/account` | noindex. Google sign-in. |
| `/delete-account` | **indexed** — Play requires a public deletion URL. |
| `/configuration` | Admin: tabs `display` (GMP visibility), `hidden` (hide IPOs), `errors` (error log). |
| `/api/news` | JSON for the app (latest 40, full body). Never 500s. |
| `/api/quote/[symbol]`, `/api/doc/[slug]/[kind]` | Live NSE price; offer-document proxy. |
| `/ads.txt` | 404 unless a valid AdSense id is set. The file Google reads is on the ROOT domain, a separate project — see `ADSENSE.md`. |
| `/app-ads.txt` | For the app's AdMob ads: one line, from `ADMOB.publisherId` in `lib/config.js`. Google reads this one, on the subdomain — see `ADMOB.md`. |

### 7.2 lib/

`data.js` (Supabase reads; drops hidden IPOs) · `format.js` · `bids.js` ·
`bars.js` · `config.js` (SITE, FEATURES, JSON-LD helpers) · `registrars.js` ·
`kfin.js` (browser-side KFin lookup) · `documents.js` · `news.js` · `nse.js` ·
`highlight.js` (mirrors the app's) · `firebase.js` (lazy, browser-only) ·
`pans.js` · `allotments.js` · `account-deletion.js` · `site-config.js` (GMP
switches, `isAdmin`, hidden IPOs) · `hidden-ipos.js` · `error-log.js`,
`error-log-admin.js`.

### 7.3 Admin

An admin is any user with a Firestore doc `admins/{uid}`, created by hand in the
Firebase console. No email check anywhere. The UI only hides controls —
**Firestore rules are the enforcement.**

### 7.4 GMP visibility and hidden IPOs

Firestore `site_config/display` `{hideGmpHome, hideGmpCarousel, hideGmpIpoList,
hideGmpIpoDetail}` (legacy `hideGmp` fallback) and `site_config/hidden_ipos
{slugs[]}`. Public read, admin write. Read by site (REST, 20 s revalidate),
app (Firestore) and `notify.py`.

### 7.5 Firestore rules (`firebase/firestore.rules`)

`users/{uid}` owner-only; `pans/{PAN}` (doc id = PAN, regex-checked, optional
`label`, server-time `consentAt`, opt-in `nightly` + `nightlyAt`);
`settings/notifications`; `allotments/{slug}_{PAN}` (PAN must be saved;
validated result) · `admins/{uid}` read-own · `site_config/*` public read, admin
write · `error_logs` create/increment only with the server's key, admin read ·
`push_devices/{id}` write-only. Deploy: `firebase deploy --only firestore:rules`
from `firebase/` (owner does this).

### 7.6 Auth and PANs

Google sign-in only (Firebase Auth, project `investor-ipo-tracker`); phone OTP
is switched off (`FEATURES.phoneSignIn = false`). Pop-up with redirect fallback.
Respect `loading` before deciding "signed out". PANs live in
`users/{uid}/pans/{PAN}`; never kept for a signed-out reader;
`clearLocalPanTraces()` on sign-out. Account deletion order: PANs → allotments →
settings → user doc → Auth user (needs a sign-in < 4 min old).

### 7.7 Design, SEO, security headers

`app/globals.css`: tokens on `:root` (light), dark under both
`prefers-color-scheme` (guarded `:root:not([data-theme="light"])`) and
`[data-theme="dark"]`; never define a colour only inside a media/theme block.
Brand teal `#0f5d7a`; semantic `--up/--down/--warn/--info`. Glass layer
(`--glass-*`, solid fallback for reduced transparency). Font: Plus Jakarta Sans
self-hosted via `next/font/local` from `web/app/fonts/` (a build must not need
Google); the ₹ sign is in the `latin-ext` file, so keep both. SEO: JSON-LD, sitemap (incl. news), robots,
`llms.txt`. `next.config.mjs`: www→apex 308, HSTS etc., `/__/auth` rewrite to
Firebase, noindex on `/api/*`. npm `overrides` (postcss, sharp,
@opentelemetry/core) patch Hostinger-reported vulnerabilities.

---

## 8. Allotment

Owner's long-standing priority ("Allotment automation"). Three layers:

1. **Registrar links (website + app).** From the allotment date, a "Check
   allotment" button opens the registrar's own status page (KFin, Bigshare,
   MUFG Intime, Skyline, Cameo, Maashitla, Purva, MAS). App:
   `ipo/domain/usecases/registrar_portal.dart`.
2. **Website `/allotment`.** KFin issues are checked live **from the reader's
   browser** (no CAPTCHA, CORS open; the PAN never touches our server). Others
   are hand-offs, naming the issue the way the registrar files it. Multi-issue
   batch check; saved PANs with labels and consent.
   **Hidden / paused since 23 Dec 2026 (owner request):** the "My PAN &
   allotment" tab (`FEATURES.myPanTab = false`) and, with it, the nightly
   check (`ALLOTMENT_NIGHTLY: "off"` in the workflow; the script exits before
   reading any PAN). `/allotment` now shows registrar hand-offs only and
   `/account` lists saved PANs with a Remove link but accepts no new ones.
   Flip both switches together, and the privacy policy text follows the flag.
3. **Nightly check (`allotment_nightly.py`, opt-in per PAN).** Owner-approved
   (14 Dec 2026). Reads PANs with `nightly == true`, checks **Bigshare,
   Maashitla, MAS Services, Purva** (only registrars with no CAPTCHA on the
   lookup), writes `users/{uid}/allotments/{slug}_{PAN}`. 4 s between requests,
   ≤400 per registrar per night, PANs masked in logs, applicant names not stored,
   never re-asks a final answer. `--plan` shows who would be asked.

**Excluded, with reasons — do not revisit without new evidence:** MUFG Intime
(obfuscated anti-bot token), Bigshare's CAPTCHA page path, Skyline (reCAPTCHA),
NSE/BSE (CAPTCHA, PII oracle / false-Referer), Cameo and Integrated (owner
declined automating them), KFin (already browser-side). Requests to registrars
for official APIs (MUFG, KFin) are the owner's open task.

The app's own PAN check (`Features.allotmentCheck`) is **off**; backlog item #12
is to bring the website's allotment flow into the app (needs sign-in in the app).

---

## 9. Infrastructure

### 9.1 Website deploy

Hostinger Node.js Web App, Git-connected to `main`, root directory `web`.
`npm ci` · `npm run build` · `npm run start -- -p $PORT` · Node 20/22.
Push to `main` → live in 40–90 s, behind Hostinger CDN. No staging.
`publish-web-branch.yml` mirrors `web/` to `web-deploy` (fallback, unused).
The owner does not want Hostinger connected to anything else or used for cron.

### 9.2 Workflows (UTC schedules)

| File | Schedule | Runs |
|---|---|---|
| `scrape.yml` | `37 */2 * * *`, `35 4 * * 1-5` (10:05 IST backup; cron-job.org is primary) | `run_once.py` → `notify.py` → `news_writer.py` → `news_images.py --backfill 3` |
| `notify.yml` | `7,22,37,52 2-15 * * *` | `notify.py` |
| `close-at-5pm.yml` | `32 11`, `47 11`, `7 12` daily | `close_today.py` |
| `allotment-nightly.yml` | `32 19`, `2 22` daily (01:02 / 03:32 IST); manual check/plan | `allotment_nightly.py` |
| `news-images.yml` | manual | `news_images.py` modes |
| `maintenance.yml` | manual, apply only with `confirm=DELETE` | `maintenance.py` |
| `publish-web-branch.yml` | push touching `web/**` | subtree split |

Every Python workflow ends with `error_log.py action-failed` on failure.
**Secrets (names only):** `SUPABASE_URL`, `SUPABASE_SERVICE_KEY`,
`FIREBASE_SERVICE_ACCOUNT`, `GEMINI_API_KEY`, `CLOUDFLARE_ACCOUNT_ID`,
`CLOUDFLARE_API_TOKEN`.

### 9.3 Environment variables

- **Scraper:** the secrets above, plus optional knobs in `config.py`
  (`GMP_SOURCE`, `GMP_FALLBACKS`, `TIMETABLE_*`, `LISTING_*`, `GEMINI_MODEL`,
  `NEWS_IMAGE_MODEL`, `NEWS_IMAGE_FALLBACK_MODEL`, timeouts/delays). Nothing in
  Python reads `.env`; the `.bat` files load `scraper/.env`.
- **Web (hPanel, build-time):** `NEXT_PUBLIC_SUPABASE_URL`,
  `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `NEXT_PUBLIC_SITE_URL`,
  `NEXT_PUBLIC_CONTACT_EMAIL`, six `NEXT_PUBLIC_FIREBASE_*`, optional
  `NEXT_PUBLIC_ADSENSE_ID`, `NEXT_PUBLIC_ADS_ENABLED` (the ad kill switch),
  `NEXT_PUBLIC_ADSENSE_SLOT_LIST/_DETAIL/_ARTICLE`,
  `NEXT_PUBLIC_GOOGLE_VERIFICATION`, `NEXT_PUBLIC_BUILD_ID`.
- **App:** `mobile/env/<flavor>.json` (§6.4).

### 9.4 Error log

Failures from the website (browser and `instrumentation.js`), the scraper and
Actions go to Firestore `error_logs` (never from `npm run dev`), deduped by hash with a count, PII scrubbed
(PANs, emails, tokens). Viewed at `/configuration?tab=errors` by admins.

Browsers do not write there. They post to `/api/error-log`, which checks the
origin, caps reports per address and per hour, and writes with `ERROR_LOG_KEY`
(hPanel, secret). The rules compare it with the `key` field of Firestore
`private/error_log`; without a match nobody can write.

The **app** reports to **Firebase Crashlytics** (`ErrorReporter`), after 1.4.0.
There is no Crashlytics Gradle plugin: Firebase starts from Dart, so
`build.gradle.kts` sets `com.crashlytics.RequireBuildId` to false and
`res/raw/keep.xml` stops the shrinker dropping it. Remove either and release
builds stop reporting.

A crash before Firebase starts from Dart (the first moments of a launch) never
reaches Crashlytics; look for those in Play Console, Android vitals.

### 9.5 Databases

Supabase Postgres, PostgREST only. Writer = service_role (bypasses RLS);
readers = anon (SELECT-only policies). No migration tool: run `schema.sql` /
`migrations/*.sql` in the Supabase SQL editor (owner). A DELETE run there as
anon silently matches nothing. `details` jsonb catalogue: see `pipeline.py` /
`sources/*` docstrings (prose fields, doc URLs, `issue_split`, `category_bids`,
`lookup`, `handoff`, `prices`, `financials`, KPIs, peers). `manual` jsonb is
human-owned; `locked` is hand-curated.

---

## 10. Standing decisions — ask before reversing

- Deploy / commit / push **only when the owner asks**.
- Cron stays on GitHub Actions (+ cron-job.org trigger); don't move it to Hostinger.
- No named individual on the site; organisational accountability only.
- No homepage prose paragraph.
- Google sign-in only on the website; it gates nothing except `/account` and
  saved-PAN actions. Content stays public (search traffic).
- GMP text off cards/share images (owner, 21 Dec); OPEN always green.
- Dropped backlog items (do not propose again): 7b, 15, 6, 10. "Rate the app" is hidden.
- `/allotment` has been hidden/restored four times — ask before changing it.
- Release AABs and Play Console actions (terms, rollouts, "Send for review") are the owner's.
- Don't reproduce competitor images or copy aggregator text.
- Engineering costs already paid: static pages `revalidate = 600`; fonts
  self-hosted; all-zero subscription rows never written; category ratio derived
  locally; npm overrides instead of a Next major bump.

---

## 11. Commands

```powershell
# Scraper
cd scraper; pip install -r requirements.txt
python -m pytest tests -q
python run_once.py --dry-run           # no keys needed
python notify.py --dry-run
python allotment_nightly.py --plan

# Website (dev server on port 3333)
cd web; npm install; npm run dev        # or run-website.bat
npm test                                # pure-module tests, Node's own runner
#   never run `npm run build` while `npm run dev` is running — it corrupts .next

# App — see §6.9
```

Windows gotchas: use UTF-8-safe tools for file edits. **Do not write files with
Windows PowerShell 5.1** (`Set-Content`/redirection garbles UTF-8: "→" becomes
"â†’"). Line-ending warnings (LF→CRLF) are harmless; generated l10n files may
show as modified with only line-ending changes — leave them out of commits.

Before a commit: app `flutter analyze` + `flutter test`; scraper `pytest`; web
— no test runner, at least make sure the changed file compiles. Check the diff
for secrets and personal emails (public repo).

---

## 12. Known defects and stale bits

- (Fixed 23 Dec 2026: detail JSON-LD `@context`, back-link, `llms.txt`.)
- NSE requests present a browser User-Agent and Referer (`scraper/config.py`
  `NSE_HEADERS`, `web/lib/config.js` `NSE.headers`), which contradicts hard
  boundary 9 as written. Predates the audit; needs an owner decision.
- The website sends no Content-Security-Policy.
- (Fixed 29 Dec 2026: issues stuck at `closed`.) With no listing date from the
  timetable, `pipeline.fill_listing_dates` uses the first day the share traded,
  read off its stored daily bars. Name matching also ignores word spacing, and
  `gmp.KNOWN_AS` maps brands (Oravel Stays → OYO). Still by hand: an issue
  listed only on BSE (NSE's own), because the bars come from NSE.
- Never remove a git worktree that has a junction into `web/node_modules`:
  `git worktree remove --force` follows it and empties the real folder.
- `.well-known/assetlinks.json` lists four public fingerprints: Play's current
  signing key, its post-quantum key, the previous signing key (older installs
  are still signed with it) and the upload key. Keep all four if a key changes.
- Scraper: `compute_derived`'s stored-lot fallback never fires (`lot_size` is not
  read back);
  `fetch_unfinished` has `limit=200` without pagination; history tables have no
  dedupe key; `details.demand` written, never read.
- Copied About prose from aggregators on detail pages — needs an owner decision.

---

## 13. Pending work

**Code (needs the owner's go-ahead):**
1. #12 — PAN allotment check inside the app (sign-in in the app, port of the
   website flow). Then Mudra and Skyline registrars where allowed.
2. #9 — Notifications inbox beyond the existing bell history.
3. Veritas GMP data bug (offered, not started).

**Owner's own tasks:** the remaining AdMob settings
(`ADMOB.md`; banners, native video and one full-screen ad are built; 1.5.0 went to 100% and `show_ads` was turned on, 1 Jan 2027); 1.4.1 went live on
Google Play on 28 Dec 2026, in 178 countries (owner's decision, keep them); native-speaker review of new strings in 9 languages; send
API request emails to MUFG and KFin; optional cron-job.org backup for the 5 pm
close; Play Data-safety form must reflect PANs, accounts and push tokens.

---

## 14. Working agreements

- Explain outcomes plainly; if a test fails, say so with the output; if a step
  was skipped, say so. Never fabricate a figure — in the product or a report.
- Commit messages: a short subject, then a body explaining *why*. Add your own
  tool's co-author trailer if it uses one.
- Verify UI changes on the real surface (dev server or phone) when possible;
  don't ask the owner to check manually.
- Keep this file current: when you change architecture, workflows, flags or
  standing decisions, update the relevant section in the same commit.
