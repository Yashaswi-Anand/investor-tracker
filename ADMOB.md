# ADMOB.md — ads in the Android app: what is built, what is off, what only the owner can do

**State: ads are OFF in production and cannot load.** `env/prod.json` has
`ADMOB_ENABLED: false` and no ids, and the live `app-config.json` has
`show_ads: false`. Dev and staging builds can show Google's sample ads.

The website's ads are a separate thing with their own rules: `ADSENSE.md`.

## 1. The gates (all must be open for one ad request)

Defined in `mobile/lib/features/ads/ad_rules.dart`, tested in
`mobile/test/features/ads/ad_slot_test.dart`.

| # | Gate | Where it is set |
|---|---|---|
| 1 | `ADMOB_ENABLED` is true | `mobile/env/prod.json` (needs a release) |
| 2 | A real app id and unit id; Google's sample ids are refused in prod | `mobile/env/prod.json` |
| 3 | `show_ads` is true | `web/public/app-config.json` (no release needed) |
| 4 | The slot is one of three placements | `AdPlacement` in code |
| 5 | Consent, where the law requires it | Google's own form (UMP) |

**To turn ads off for everyone:** set `show_ads` to `false` in
`web/public/app-config.json` and push. Phones follow at their next config
refresh (within about an hour of use).

## 2. Where ads appear

| Env key | Where |
|---|---|
| `ADMOB_UNIT_LIST` | after the last card of the IPO list |
| `ADMOB_UNIT_DETAIL` | on an IPO's page, after the key indicators |
| `ADMOB_UNIT_ARTICLE` | under a news article's text |

Banners only, at most 100 dp high, labelled "Advertisement", with the space
kept free so nothing jumps. No full-screen, app-open or rewarded ads, and none
on Home, Settings, alerts, onboarding or error screens. The list's ad has free
space under it, so the floating tab bar does not rest on top of it.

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
   Play listing. Create three **Banner** units.
2. AdMob → Privacy & messaging: publish the European regulations message.
3. AdMob → Blocking controls: consider blocking gambling, get-rich-quick and
   trading-tip categories. This app gives no investment advice; ads beside it
   should not either.
4. Put the app id and three unit ids in `mobile/env/prod.json` and set
   `ADMOB_ENABLED` to true. Ids are not secrets, but copy them exactly; never
   type one from memory.
5. `app-ads.txt`: served by `web/app/app-ads.txt/route.js` with the publisher
   id in `web/lib/config.js` (`ADMOB`). Once deployed, press *Check for
   updates* in AdMob under Apps → app-ads.txt. The Play listing's website must stay
   https://investor.socialriser.com. AdMob can take a day or more to verify.
6. Update `web/app/privacy/page.jsx` (it says no advertising runs in the app).
7. Play Console → App content: **Ads = Yes**, and review Data safety against
   Google's list for the Mobile Ads SDK.
8. Release that build. When it is live, set `show_ads` to `true` and push.

`mobile/android/app/proguard-rules.pro` keeps a WorkManager constructor the ad SDK
needs. Without it a release build stops at launch, even with ads off, and no
debug run shows it: always start a release build once after changing SDKs.

Never tap a live ad in your own app. Test with the dev build, which uses
Google's sample units.
