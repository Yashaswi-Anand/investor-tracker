# IPO notifications

Six automatic alerts, a settings screen on the website and in the app, and a
scheduler that sends each alert to each device exactly once.

| Alert | Sent when | Opens |
|---|---|---|
| New IPO announced | the IPO first appears (row created ≤ 3 days ago) and opens after today | the IPO |
| IPO opens | today (IST) is the open date | the IPO |
| Closes today | today is the close date | the IPO |
| Allotment date | today is the allotment date | /allotment |
| Listing date | today is the listing date | the IPO |
| Listing gain/loss | the real listing price is stored (NSE bhavcopy, evening of listing day or next day), listing ≤ 3 days ago | the IPO |

Nothing is sent between 21:00 and 08:00 IST; those events go out on the first
daytime run. Several events of one type in one run become one push
("3 IPOs close today: A, B and C").

## How it fits the existing system

```
GitHub Actions cron (every 2 h)
  scraper/run_once.py        updates Supabase (unchanged)
  scraper/notify.py          NEW step: finds due events, sends, logs
        │  reads  Supabase ipos                     (service key)
        │  reads  Firestore push_devices, users/*/settings/notifications
        │  writes Supabase notification_events, notification_deliveries
        └  sends  FCM HTTP v1 (service account)
Website  /settings/notifications   gear icon in the header
App      Home → gear icon          same screen, same Firestore documents
```

No new server. All state is in Supabase and Firestore, so a restart or a
missed run loses nothing.

### Where the data lives

| Data | Where | Who writes |
|---|---|---|
| Device push token + its settings | Firestore `push_devices/{deviceId}` | the browser / app (rules-checked) |
| Signed-in reader's settings | Firestore `users/{uid}/settings/notifications` | the reader (owner only) |
| Events announced | Supabase `notification_events` | scheduler (service role) |
| Per-device deliveries | Supabase `notification_deliveries` | scheduler (service role) |

A signed-in reader's account settings win over the copy on any one device,
so changing them on one device applies everywhere.

### Duplicate prevention

1. Each event has a key: `{slug}:{type}:{date}` for the four calendar events,
   `{slug}:new_ipo` and `{slug}:listing_result` for the once-ever ones.
2. Before sending to a device, the scheduler INSERTs
   `(event_key, device_id)`. The table's unique constraint lets exactly one
   insert succeed — a repeated run, an overlapping run or a resumed run
   cannot claim the same device again.
3. The result is recorded on that row:
   * `sent`
   * `failed` — temporary (FCM 429/5xx, network); retried on later runs,
     at most 3 attempts in all, and only while the event is still due
   * `invalid_token` — the device is deleted from Firestore (only if it has
     not re-registered meanwhile)
   * `rejected` — permanent, not retried
   * `unknown` — a run died after claiming; **not** resent (a missed alert
     beats a duplicate)
4. One push per token: if a browser re-registered under a new device id
   with the same token, only the newest registration is used.

Date changes: a moved date is a new key, so readers hear about the real
day. Listing-price corrections are not re-announced: the first valid price
is the one notified; the pages always show the current value.

The listing gain uses the `listing_gain_pct` the scraper computes against
NSE's **final issue price**, not the top of the band. The issue price shown
in the alert is recovered from the stored price and percentage and appears
only when it comes out as a whole rupee; otherwise the alert gives the exact
percentage without rupee figures. GMP estimates never appear in alerts.

## One-time setup (you)

1. **Supabase**: SQL Editor → run
   `database/migrations/2026-12-09_ipo_notifications.sql`.
2. **Firestore rules**: Firebase console → Firestore → Rules. Merge the two
   new blocks from `firebase/firestore.rules` (`users/{uid}/settings` and
   `push_devices`) into the live rules; compare the `pans` block with yours
   and keep the stricter. Publish.
3. **Web push key**: Firebase console → Project settings → Cloud Messaging →
   Web Push certificates → Generate key pair. Put the public key in hPanel
   as `NEXT_PUBLIC_FIREBASE_VAPID_KEY` and **redeploy** (NEXT_PUBLIC values
   are baked in at build time).
4. **Sender credentials**: Firebase console → Project settings → Service
   accounts → Generate new private key. In GitHub → Settings → Secrets →
   Actions, create `FIREBASE_SERVICE_ACCOUNT` and paste the whole JSON file.
   Never commit it or put it in the website or app.
5. **App** (when Firebase Android is registered): fill
   `FIREBASE_ANDROID_API_KEY` / `FIREBASE_ANDROID_APP_ID` in
   `mobile/env/*.json`. iOS additionally needs an APNs key uploaded in the
   Firebase console.

Until step 4 the scheduler logs "notifications are off" and exits cleanly;
until step 3 the website's settings page says notifications are not set up.

## Environment variables

| Name | Where | Secret? |
|---|---|---|
| `FIREBASE_SERVICE_ACCOUNT` | GitHub Actions secret | **yes** |
| `SUPABASE_URL`, `SUPABASE_SERVICE_KEY` | GitHub Actions secrets (existing) | yes |
| `NEXT_PUBLIC_FIREBASE_VAPID_KEY` | hPanel (website build) | no |
| `NEXT_PUBLIC_FIREBASE_*` | hPanel (existing) | no |
| `FIREBASE_ANDROID_*`, `FIREBASE_IOS_*` | `mobile/env/*.json` | no |

## Testing without touching real users

```bash
# Rules and sending logic, with fakes (no network):
cd scraper && python -m pytest tests/test_notify_rules.py tests/test_notify_run.py

# What would go out right now, against live IPO data. Writes and sends nothing;
# works without Firebase credentials:
cd scraper && python notify.py --dry-run

# One real push to ONE device, nothing logged — copy the device id from the
# bottom of the settings page (website or app):
cd scraper && FIREBASE_SERVICE_ACCOUNT="$(cat service-account.json)" \
  python notify.py --test-device <DEVICE_ID>
```

On the settings page, **Send a test notification** (website) draws one
through the site's service worker, which checks that alerts can appear on
that device; `--test-device` checks the whole FCM path.

## Files

Backend: `scraper/notify.py`, `notify_rules.py`, `notify_store.py`,
`push.py`, `tests/test_notify_*.py`, `requirements.txt` (google-auth),
`.github/workflows/scrape.yml` (new step).
Database: `database/migrations/2026-12-09_ipo_notifications.sql`.
Firestore: `firebase/firestore.rules`.
Website: `lib/notifications.js`, `app/settings/notifications/page.jsx`,
`components/NotificationSettings.jsx`, `NotificationHistory.jsx`,
`NotificationSync.jsx`, `SettingsLink.jsx`, `public/sw.js` (push handlers
added), `layout.jsx`, `globals.css`, `lib/config.js`, `lib/data.js`,
`privacy/page.jsx`, `.env.example`.
App: `mobile/lib/features/notifications/*`, router, Home app bar,
`app.dart`, `MainActivity.kt` (channel, settings shortcut),
`AndroidManifest.xml`, `res/drawable-*/ic_stat_notify.png`.
