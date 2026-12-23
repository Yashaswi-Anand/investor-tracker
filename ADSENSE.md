# ADSENSE.md — advertising: what is built, what is off, what only the owner can do

**State on this branch: ads are OFF and cannot load.** `NEXT_PUBLIC_ADS_ENABLED`
is `false`, no publisher id is configured, and `/ads.txt` answers 404. Nothing
in this document turns them on; the owner does, after approval.

Sources checked on 23 Dec 2026 (Google's own help pages):
[ads.txt guide](https://support.google.com/adsense/answer/7679060) ·
[ads.txt line format](https://support.google.com/adsense/answer/12171612) ·
[Sites](https://support.google.com/adsense/answer/12170421) ·
[Program policies](https://support.google.com/adsense/answer/48182) ·
[Ad placement](https://support.google.com/adsense/answer/1346295) ·
[Required content](https://support.google.com/adsense/answer/1348695) ·
[Consent / certified CMP](https://support.google.com/adsense/answer/13554116) ·
[Publisher Policies](https://support.google.com/publisherpolicies/answer/10502938)

---

## 1. The gates (all must be open for one ad request)

Defined in `web/lib/ads.js`, tested in `web/tests/ads.test.mjs` (`npm test`).

| # | Gate | Where it is set |
|---|---|---|
| 1 | Kill switch: `NEXT_PUBLIC_ADS_ENABLED` is exactly `true` | hPanel env var (build-time) |
| 2 | A real publisher id (`pub-` + 16 digits, not all zeros) | `NEXT_PUBLIC_ADSENSE_ID` |
| 3 | The page is on the allow-list | `ALLOWED` in `web/lib/ads.js` |
| 4 | The reader chose **Allow ads** (asked again after 180 days) | browser `localStorage` |
| 5 | The placement has a real ad unit id | `NEXT_PUBLIC_ADSENSE_SLOT_*` |

**To turn ads off immediately:** set `NEXT_PUBLIC_ADS_ENABLED=false` in hPanel
and redeploy (about a minute). Like every `NEXT_PUBLIC_*` value it is baked in
at build time, so a restart alone does not change it.

## 2. Where ads can and cannot appear

Allow-list, not block-list: a page nobody listed carries no ads.

| Ads may load | Ads never load (no script, no request) |
|---|---|
| `/` · `/ipo` · `/ipo/[slug]` · `/news` · `/news/[slug]` | `/allotment`, `/account`, `/login`, `/delete-account` (PAN / identity) |
| | `/configuration` (admin) |
| | `/api/*`, including `/api/doc/…` (offer documents) |
| | `/privacy`, `/terms`, `/contact`, `/editorial`, `/about`, `/faq` |
| | 404, error and offline screens |

How it is enforced:

- The ad script is **never in the server's HTML**. It is added in the browser,
  after consent, only on an allowed route (`app/components/Ads.jsx`).
- Moving in-app from an allowed page to a blocked one **reloads the page once**
  so the script loaded earlier is gone before a PAN can be typed.
- No PAN, account detail or other personal data is passed to an ad request;
  ad code never runs on the pages that hold them.

Placements (one per page, each with reserved height so nothing shifts, labelled
"Advertisement", fenced by a rule above and below, not adjacent to tabs,
filters, pagination or buttons):

| Env var | Where |
|---|---|
| `NEXT_PUBLIC_ADSENSE_SLOT_LIST` | below the full IPO list on `/` and `/ipo` |
| `NEXT_PUBLIC_ADSENSE_SLOT_DETAIL` | between two cards on an IPO page |
| `NEXT_PUBLIC_ADSENSE_SLOT_ARTICLE` | under an article's sources, above "More IPO news" |

Do **not** switch on Auto ads, anchor ads or vignettes in the AdSense account:
they place ads where Google chooses, which defeats the placement rules above.

## 3. Consent

- **Everyone:** a first-party notice asks before any ad script loads. *Decline*
  and *Allow ads* are equal buttons; declining loads nothing. The footer link
  *Advertising choices* reopens it.
- **EEA, UK, Switzerland:** Google requires a **Google-certified CMP integrated
  with the IAB TCF** for personalised ads. Use Google's own: AdSense →
  *Privacy & messaging* → *European regulations* → create and publish the
  message. It is delivered by the ad script itself, so no extra code is needed —
  but it must be published **before** `NEXT_PUBLIC_ADS_ENABLED` is set to true.
- **India:** Google states no CMP requirement for India. Whether the DPDP Act
  requires consent for advertising cookies was **not confirmed from an official
  source**; the first-party notice above is the cautious position. Confirm with
  a qualified adviser.

## 4. ads.txt — the root domain is a separate project

**Finding (23 Dec 2026):** `https://socialriser.com/ads.txt` returns **HTTP 404
with the company homepage's HTML** as the body. `https://www.socialriser.com/ads.txt`
redirects to it. Google treats a 404 as "no ads.txt", whatever the body.

Why it matters: AdSense lists sites by **root domain**. You add `socialriser.com`
under Sites, not `investor.socialriser.com`, and the crawler reads
`socialriser.com/ads.txt`. The subdomain's own file is only consulted if the
root file points to it.

`socialriser.com` is **not in this repository**. It is a static, prerendered
site on Hostinger (hashed `/assets/index-*.js`; unknown paths fall back to the
homepage). The fix has to be made there:

1. Put a plain text file named `ads.txt` in that project's `public/` folder (or
   the site's `public_html` root in hPanel) so it is served with **HTTP 200**
   and `Content-Type: text/plain`.
2. Its content is the one line AdSense gives you — copy it from AdSense → *Ads*
   → *ads.txt*. The format is:

   ```
   google.com, pub-XXXXXXXXXXXXXXXX, DIRECT, f08c47fec0942fa0
   ```

   `pub-XXXXXXXXXXXXXXXX` is a placeholder. **Do not publish it as written and
   do not guess the id** — it must be exactly the id in your account, with no
   `ca-` prefix.
3. Check: `https://socialriser.com/ads.txt` returns 200 and that one line.

This repo's `/ads.txt` route (`web/app/ads.txt/route.js`) serves the same line
on the subdomain when `NEXT_PUBLIC_ADSENSE_ID` holds a valid id, and 404
otherwise. It is correct but **not sufficient on its own**.

Note that the review will cover `socialriser.com` itself, since that is the
site added to AdSense. Its content must be review-ready too.

## 5. Readiness checklist

### Done in code (this branch)

- [x] Ads off by default; kill switch documented and tested
- [x] Publisher id validated; placeholder and malformed ids rejected
- [x] `/ads.txt` on the subdomain: 200 `text/plain` with a real id, else 404
- [x] Allow-list of ad-eligible routes; PAN, account, sign-in, admin, API,
      policy and error pages excluded; hard reload on entering an excluded page
- [x] Consent asked before any ad script; decline loads nothing
- [x] Reserved slot sizes (no layout shift), labelled, away from controls
- [x] Privacy policy: Google's three required disclosures, opt-out links
      (Google Ads Settings, aboutads.info), the consent mechanism, the ad-free
      pages; tense follows the flag
- [x] Terms: advertising section updated
- [x] Site-ownership meta tag emitted only when a real id is set
- [x] GMP, "estimated listing" and listing-gain content removed from site, app
      feed and news (misrepresentative-content risk under Publisher Policies)
- [x] "Every IPO" coverage claims removed; AI-assisted label and sources on
      news; corrections log published on `/editorial`
- [x] Contact, About, Editorial, Privacy, Terms pages present and linked

### Owner must do (cannot be done from this repo)

- [ ] Run the three SQL files in `database/migrations/2026-12-23_*.sql`
      (see `AUDIT-2026-12-23.md` §6) so withdrawn articles and wrong premiums
      are gone from the database itself, not only hidden
- [ ] Publish the real `ads.txt` at `https://socialriser.com/ads.txt` (§4)
- [ ] AdSense → Sites → add **`socialriser.com`**; complete verification
- [ ] Copy the publisher id into `NEXT_PUBLIC_ADSENSE_ID` in hPanel; redeploy
- [ ] AdSense → Privacy & messaging → publish the European regulations message
- [ ] Create three display ad units; put their ids in the `SLOT_*` variables
- [ ] Decide on third-party ad serving; if left on, the privacy policy must
      name the other vendors (it currently names Google only)
- [ ] After approval: set `NEXT_PUBLIC_ADS_ENABLED=true`, redeploy, then check
      `/allotment`, `/account` and `/login` in the browser's Network tab for
      requests to `googlesyndication.com` (there must be none)
- [ ] Update the Play Console Data-safety form if ads are ever added to the app
      (they are not: this integration is website-only)

### Known risks to approval (not fixed here)

- **Thin or replicated content.** News is AI-rewritten from one publisher's
  feed. Sources are now credited and duplicates suppressed, but Google's
  "replicated content" and "low value content" tests are judgement calls.
- **Copied "About" prose** on some IPO pages comes from an aggregator
  (PROJECT_CONTEXT §12). Needs an owner decision; ads should not run beside it.
- **No Content-Security-Policy** on the site. Not required by AdSense, but worth
  adding before third-party ad scripts ship.
