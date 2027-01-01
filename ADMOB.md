# ADMOB.md — ads in the Android app: what is built, what is off, what only the owner can do

**State: real ads are OFF, held by one switch.** From 1.5.0 `env/prod.json`
has `ADMOB_ENABLED: true`, so `show_ads: false` in the live `app-config.json`
is what keeps them off. 1.4.1 and older can never show one. Dev and staging builds can show Google's sample ads.

The website's ads are a separate thing with their own rules: `ADSENSE.md`.

## 1. The gates (all must be open for one ad request)

Defined in `mobile/lib/features/ads/ad_rules.dart`, tested in
`mobile/test/features/ads/`.

| # | Gate | Where it is set |
|---|---|---|
| 1 | `ADMOB_ENABLED` is true | `mobile/env/prod.json` (needs a release) |
| 2 | A real app id and unit id; Google's sample ids are refused in prod | `mobile/env/prod.json` |
| 3 | `show_ads` is true | `web/public/app-config.json` (no release needed) |
| 4 | The slot is one of the placements in section 2 | `AdPlacement` in code |
| 5 | Consent, where the law requires it | Google's own form (UMP) |

**To turn ads off for everyone:** set `show_ads` to `false` in
`web/public/app-config.json` and push. Phones follow at their next config
refresh (within about an hour of use).

## 2. Where ads appear

| Env key | AdMob unit type | Where |
|---|---|---|
| `ADMOB_UNIT_HOME_TOP` | Native advanced | Home, above "Live and upcoming" |
| `ADMOB_UNIT_HOME_LIST` | Native advanced | Home, after the third card, if more follow |
| `ADMOB_UNIT_NEWS_LIST` | Native advanced | News, after every fourth card, never the last |
| `ADMOB_UNIT_IPO_CARDS` | Native advanced | IPO list, after every fourth card, at most eight |
| `ADMOB_UNIT_ARTICLE_MIDDLE` | Native advanced | inside the text of a long article (3+ paragraphs, 900+ characters) |
| `ADMOB_UNIT_SETTINGS` | Native advanced | Settings, between "Help & feedback" and "Privacy & data" |
| `ADMOB_UNIT_SETTINGS_TOP` | Banner | the top of Settings |
| `ADMOB_UNIT_ALERTS_TOP` | Banner | Notifications (past alerts), above the first |
| `ADMOB_UNIT_ALERTS_LIST` | Native advanced | Notifications, after every fourth alert |
| `ADMOB_UNIT_FINANCIALS` | Native advanced | on an IPO's page, after its financials, if it has any |
| `ADMOB_UNIT_DETAIL_END` | Native advanced | the last thing on an IPO's page |
| `ADMOB_UNIT_LEAVE` | Interstitial | going back from an IPO's page |
| `ADMOB_UNIT_LIST` | Banner | after the last card of the IPO list |
| `ADMOB_UNIT_DETAIL` | Banner | on an IPO's page, after the key indicators |
| `ADMOB_UNIT_ARTICLE` | Banner | under a news article's text |

**Native (video)** ads are drawn by `VideoAd.kt`, with an "Ad" badge, in two
layouts. *Compact*, everywhere but Home, is 144 dp tall: a 120 dp video, the
smallest Google serves video to, beside the ad's words. *Wide*, on Home, is
184 dp tall: the 120 dp video centred in the card, with the words under it. Videos start muted. Whether a unit serves only video or images too
is set on the unit in AdMob; video only means more empty slots.

**Banners** are at most 100 dp high, labelled "Advertisement". The list's one
has free space under it, so the floating tab bar does not rest on top of it.

**The full-screen ad** (`leave_ad.dart`) shows when the reader goes *back*,
not when the page opens. Google Play's Ads policy names an ad "after a user
has clicked on a button, and before the action intended" as a violation
(support.google.com/googleplay/android-developer/answer/9857753). At most
every third IPO page and never within three minutes of the last; fetched
ahead, and skipped if it is not ready.

No app-open or rewarded ads, and none in an alert itself or on onboarding,
allotment, error or empty screens. The Notifications page has a banner and
video ads at the owner's request (1 Jan 2027), only when it has alerts. Settings has two at the owner's request (31 Dec 2026 and 1 Jan 2027).

In production several placements share a unit, so AdMob's report shows them
together.

### Testers

The app has no sign-in, so a tester is known by the phone, not by an email.
A tester's phone passes the same gates and then asks for Google's test units,
in every placement:

- **By hand:** Settings → tap *App version* seven times. The line "Test ads are on for
  this phone" appears under it. Seven more taps undo it. It survives updates
  but not clearing the app's data. **Do this on every tester's phone before
  real ads go live.**
- **By itself:** a production build that was not installed by Google Play
  (an APK copied to a phone) only ever shows test ads.

Play's closed-test members are not detected: Play does not tell the app which
track it came from.

## 3. Privacy choices made in code

- Every request asks for **non-personalised** ads.
- The advertising ID permission and Android's three ad-services permissions
  are removed in `AndroidManifest.xml`. So the Play Console **Advertising ID**
  answer stays **No**. Personalised ads would pay more, but would mean putting
  the permission back, changing that answer and the Data safety form, and
  rewriting the privacy policy.
- Ads are limited to content rated PG or below.

## 4. Steps to switch on (owner)

1. After the app is public on Play, create the app in AdMob and link it to the
   Play listing. Create
   three **Banner**, six **Native advanced** (or one, used in all six
   places) and one **Interstitial** unit.
2. AdMob → Privacy & messaging: publish the European regulations message.
3. AdMob → Blocking controls: consider blocking gambling, get-rich-quick and
   trading-tip categories. This app gives no investment advice; ads beside it
   should not either.
4. Put the app id and the fifteen unit ids in `mobile/env/prod.json` and set
   `ADMOB_ENABLED` to true. Ids are not secrets, but copy them exactly; never
   type one from memory.
5. `app-ads.txt`: served by `web/app/app-ads.txt/route.js` with the publisher
   id in `web/lib/config.js` (`ADMOB`). Once deployed, press *Check for
   updates* in AdMob under Apps → app-ads.txt. The Play listing's website must stay
   https://investor.socialriser.com. AdMob can take a day or more to verify.
6. `web/app/privacy/page.jsx` describes the app's ads (done 1 Jan 2027). It
   must be live before `show_ads` is turned on. It tells European readers they
   can refuse, so keep *Do not consent* ON in the message of step 2.
7. Play Console → App content: **Ads = Yes**, and Data safety to match what
   the Mobile Ads SDK collects and shares
   (developers.google.com/admob/android/privacy/play-data-disclosure):
   approximate location (from the IP address), app interactions, crash logs
   and diagnostics, device or other IDs; for advertising, analytics and fraud
   prevention.
8. Release that build. When it is live, set `show_ads` to `true` and push.

`mobile/android/app/proguard-rules.pro` keeps a WorkManager constructor the ad SDK
needs. Without it a release build stops at launch, even with ads off, and no
debug run shows it: always start a release build once after changing SDKs.

Never tap a live ad in your own app. Test with the dev build, or mark the
phone as a tester's (section 2).
