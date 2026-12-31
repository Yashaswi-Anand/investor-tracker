# AGENTS.md — start here

Instructions for any AI coding agent (Claude Code, Codex, Cursor, Gemini CLI,
Copilot, Windsurf…) working on this repo. **Read `PROJECT_CONTEXT.md` next** —
it is the full handover (architecture, data rules, workflows, pending work).

## The project in one paragraph

**IPO Investor** (by Socialriser) tracks Indian IPOs — Mainboard and SME.
Three parts share one Supabase database:
`scraper/` (Python 3.12 on GitHub Actions: scrape NSE and others, push alerts,
AI-written news, 5 pm close, opt-in nightly allotment checks) →
`web/` (Next.js 15, JavaScript, live at https://investor.socialriser.com, hosted
on Hostinger, auto-deploys on push to `main`) and
`mobile/` (Flutter Android app `com.socialriser.investor`, Riverpod + go_router,
flavors dev/staging/prod). Firebase (`investor-ipo-tracker`) holds Firestore
user data, admin config, error log, and sends FCM push.

## Rules that are not negotiable

1. **Don't commit, push or deploy unless the owner asks.** Pushing `web/**`
   redeploys the live site. Release AABs and Play Console actions are the owner's.
2. **The repo is public.** Never write a personal/admin email, and never handle,
   print or commit secrets (keystore passwords, `key.properties`, service-account
   keys, API tokens, GitHub PAT). The owner adds secrets.
3. **Never invent a number.** Distinguish zero / null / absent. Absent shows as absent.
4. **No investment advice, no GMP, no listing predictions, no promise of
   allotment** — anywhere: site, app, news, images, feeds. GMP is switched off
   (`GMP_SOURCE=none`, `FEATURES.gmp`, `Features.gmp`); do not turn it back on.
   Every subscription figure carries its exchange scope and the exchange's time.
5. **No CAPTCHA solving or bypass, no proxy/UA rotation, no faking a browser,
   Referer or anti-bot token.** Bots identify as
   `IPOTrackerBot/1.0 (personal IPO dashboard; contact via site)`.
6. **Someone may be editing in parallel.** Treat on-disk changes as current;
   never revert work you didn't make.
7. Leave these untracked: `brand/play-store/`, `mobile/PLAY_STORE_RELEASE.md`,
   `.codex/`, any `*.aab`, `*.sql` one-offs at the root.

## Commands

```powershell
# App (Flutter is not on PATH)
cd mobile
C:\src\flutter\bin\flutter analyze
C:\src\flutter\bin\flutter test
C:\src\flutter\bin\flutter build apk --debug --flavor dev --dart-define-from-file=env/dev.json
C:\src\flutter\bin\flutter build appbundle --release --flavor prod --dart-define-from-file=env/prod.json

# Scraper
cd scraper; python -m pytest tests -q; python run_once.py --dry-run

# Website (port 3333). Never run `npm run build` while `npm run dev` is running.
cd web; npm run dev
```

Run the tests for what you touch before and after a change (app 357 tests,
scraper 399; website 56 via `cd web; npm test`, pure modules only).

## Conventions

- Strings in the app: add to `mobile/lib/l10n/app_en.arb` **and all 9 other
  ARBs** (hi, bn, gu, kn, ml, mr, pa, ta, te), then `flutter gen-l10n`.
- App server config lives in `web/public/app-config.json`; after a Play release
  is approved, bump `latest_app_version` there.
- Feature flags: `mobile/lib/core/constants/features.dart` and `web/lib/config.js`
  (`FEATURES`) mirror each other.
- Ads: every rule is in `web/lib/ads.js` (allow-list of pages, consent, kill
  switch). Never add an ad slot to a page that is not on that list. See
  `ADSENSE.md`. The app's ads: `mobile/lib/features/ads/ad_rules.dart` and
  `ADMOB.md`; testers' phones only get Google's test ads.
- Windows: don't write files with PowerShell 5.1 (it garbles UTF-8). LF→CRLF
  warnings are harmless; don't commit line-ending-only changes.
- Commit messages: short subject + a body explaining *why*. `git log` is the
  real changelog — read it when something looks odd.
- The owner writes Hinglish; reply in plain English or Hinglish. Code and
  commits stay in English.
- Keep `PROJECT_CONTEXT.md` up to date when you change architecture, workflows,
  flags or standing decisions.
