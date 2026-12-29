/**
 * Central configuration for the website.
 * Every base URL and endpoint path lives here; keys come from env vars.
 */

import { validPublisherId } from "./ads";

export const SITE = {
  name: "IPO Investor",
  shortName: "IPO Investor",
  // Who actually owns the thing. The product is called IPO Investor; the notice
  // at the foot of every page is a copyright claim, and that belongs to the
  // company rather than to the product's name.
  owner: "Socialriser",
  url: (process.env.NEXT_PUBLIC_SITE_URL || "https://investor.socialriser.com").replace(/\/$/, ""),
  description:
    "Live IPO tracker for India — Mainboard and SME IPOs with exchange subscription status, price band, lot size, allotment and listing dates.",
  // The only two colours outside globals.css, and they have to be: the web
  // manifest is JSON and the theme-color meta tag is served in the HTML, so
  // neither can read a CSS variable at build time. They mirror --theme-bar
  // and --bg from the light palette; change those and change these with them.
  themeColor: "#0f5d7a",
  // The picture a shared link shows. News articles draw their own.
  shareImage: { url: "/icons/icon-512.png", width: 512, height: 512, alt: "IPO Investor" },
  backgroundColor: "#f2f6f7",
  // A reachable address is a condition of running ads, and the only contact
  // route this site has. Set NEXT_PUBLIC_CONTACT_EMAIL before applying to
  // AdSense: with it empty the contact page says so rather than printing a
  // placeholder nobody can write to.
  contactEmail: process.env.NEXT_PUBLIC_CONTACT_EMAIL || "",
  // Search Console's HTML-tag verification. Kept as a variable rather than
  // pasted into the layout so proving ownership is a setting rather than a
  // commit — and so the token is not in a public repository. Empty means the
  // tag is simply not emitted; Next omits it rather than writing an empty one.
  googleVerification: process.env.NEXT_PUBLIC_GOOGLE_VERIFICATION || "",
};

/**
 * Features that are built but not ready for readers yet.
 *
 * Off means hidden everywhere a reader could reach it: links, menus, the
 * sitemap, and the page itself answers 404. The code stays, so switching a
 * feature back on is this one line. The app has the same two switches in
 * lib/core/config/features.dart; keep them in step.
 */
export const FEATURES = {
  // The PAN-based allotment check (/allotment, saved PANs on /account).
  allotmentCheck: true,
  // Phone-number (OTP) sign-in. Google sign-in is unaffected.
  phoneSignIn: false,
  // The "My PAN & allotment" tab on /allotment (saved PANs checked against
  // recent issues). Hidden at the owner's request, 23 Dec 2026: the page
  // then shows "Check allotment" alone, with no tab bar. Saved PANs and
  // stored answers are untouched, so switching this back on restores it.
  //
  // THE NIGHTLY CHECK IS PAUSED WITH IT and the privacy policy says so:
  // ALLOTMENT_NIGHTLY is "off" in .github/workflows/allotment-nightly.yml.
  // Change the two together, never one alone.
  myPanTab: false,
  // Grey market premium and everything derived from it (estimated listing
  // price, "expected gain", the GMP chart, GMP sorting and ranking).
  //
  // OFF since 23 Dec 2026, for two reasons that each suffice on their own:
  //   * From 17 Dec the stored "premium" for 28 issues was the issue price
  //     itself, so the site showed an estimated 100% listing gain on each.
  //   * SEBI advised that publication of GMP "may be discontinued across the
  //     securities market" (PR No. 75/2026, 23 Nov 2026) and told regulated
  //     entities not to associate with sites that publish it (16 Dec 2026).
  //
  // While this is false, lib/data.js strips the columns from every row before
  // any component sees them and lib/site-config.js reports every surface as
  // hidden, so no page, feed, card, title or structured-data block can carry
  // a premium whatever the admin switches say. Turning it back on is a
  // decision for the owner with legal advice, not a routine flag flip; the
  // app's twin is Features.gmp.
  gmp: false,
};

/** True when grey market premium may be shown at all. */
export const gmpEnabled = () => FEATURES.gmp === true;

/**
 * Advertising.
 *
 * TWO FLAGS, NOT ONE, AND THE ORDER MATTERS. `publisherId` is what ads.txt
 * needs and what a reviewer checks; `enabled` is what actually puts a script
 * on the page. They are separate so the disclosure can go up first — Google
 * requires the privacy policy to describe third-party ad cookies BEFORE ads
 * serve, and applying with a policy that says "we set no advertising
 * cookies" is how an application gets refused.
 *
 * The privacy page reads `enabled` and changes tense accordingly, so the
 * document is true on both sides of the switch. That is deliberate: this
 * site has twice shipped a feature and left a policy behind contradicting
 * it, and a flag both of them read is the only thing that stops a third.
 */
export const ADS = {
  // "pub-" and sixteen digits, from AdSense → Account → Settings. Never
  // typed into the code: an id here is a statement about who sells this
  // site's inventory, and only the account owner can make it.
  publisherId: (process.env.NEXT_PUBLIC_ADSENSE_ID || "").trim(),
  // THE KILL SWITCH. Anything but the exact string "true" means no ad
  // script, no ad request and no consent prompt on any page. Like every
  // NEXT_PUBLIC_ value it is read at build time, so turning ads off is
  // "set it to false in hPanel and redeploy" (about a minute).
  enabled: process.env.NEXT_PUBLIC_ADS_ENABLED === "true",
  // One ad unit id per placement, from AdSense → Ads → By ad unit. A
  // placement with no id renders nothing, so units can be switched on one
  // at a time. See lib/ads.js for where ads may appear at all.
  slots: {
    list: (process.env.NEXT_PUBLIC_ADSENSE_SLOT_LIST || "").trim(),
    detail: (process.env.NEXT_PUBLIC_ADSENSE_SLOT_DETAIL || "").trim(),
    article: (process.env.NEXT_PUBLIC_ADSENSE_SLOT_ARTICLE || "").trim(),
  },
};

/**
 * The Android app's ads (AdMob), for /app-ads.txt only: nothing on this site
 * reads it to show an ad. Given by the account owner on 29 Dec 2026, and
 * public by design. It must be the middle of the app id in
 * mobile/env/prod.json. Empty would make /app-ads.txt a 404. See ADMOB.md.
 */
export const ADMOB = {
  publisherId: "pub-5946510299643585",
};

/** Ads only ever run when the switch is on AND there is a real id to run them under. */
export const adsLive = () => Boolean(ADS.enabled && validPublisherId(ADS.publisherId));

export const SUPABASE = {
  url: (process.env.NEXT_PUBLIC_SUPABASE_URL || "").replace(/\/$/, ""),
  anonKey: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || "",
  endpoints: {
    ipos: "/rest/v1/ipos",
    gmpHistory: "/rest/v1/gmp_history",
    subscriptionHistory: "/rest/v1/subscription_history",
    newsPosts: "/rest/v1/news_posts",
  },
};

/**
 * Who the figures belong to, named wherever they are shown. GMP is reported
 * by these sites; market prices are NSE's.
 */
export const CREDITS = {
  gmp: [
    { name: "InvestorGain", url: "https://www.investorgain.com" },
    { name: "IPO Watch", url: "https://ipowatch.in" },
    { name: "IPO Central", url: "https://ipocentral.in" },
  ],
  nse: { name: "NSE India", url: "https://www.nseindia.com" },
};

/**
 * IPO news — written by IPO Investor.
 *
 * Articles are original: scraper/news_writer.py takes the facts of the day's
 * IPO stories, has them written up in our own words alongside our own IPO
 * data, checks nothing was copied, and stores them in news_posts. The site
 * and the app read only that table; no publisher text, image or link is
 * shown anywhere.
 */
export const NEWS = {
  author: "IPO Investor Desk",
  // How many articles the news page and the app's feed list.
  pageSize: 60,
};

/**
 * NSE, for the live quote and the intraday chart on listed issues.
 *
 * The same site the scraper reads issue data from, and the same rule: it is
 * asked from our server, never from the reader's browser, so NSE never sees
 * a visitor. Everything goes through their newer NextApi, which is what
 * nseindia.com's own quote page calls; the older quote-equity endpoint now
 * answers 403 and chart-databyindex answers with an empty shell.
 *
 * NSE wants a cookie from a real page before its API will talk. `seedPath`
 * is the page we ask first; the headers are what a browser arriving from it
 * would send. The identifiers below are NSE's own: symbol + series + market
 * type, e.g. SKYWAYSEQN — and getSymbolData hands the exact string back in
 * metaData.identifier, which is what the chart call then uses.
 */
export const NSE = {
  baseUrl: "https://www.nseindia.com",
  seedPath: "/market-data/all-upcoming-issues-ipo",
  api: "/api/NextApi/apiClient/GetQuoteApi",
  functions: {
    meta: "getMetaData",
    quote: "getSymbolData",
    chart: "getSymbolChartData",
  },
  marketType: "N",
  headers: {
    "User-Agent":
      "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36",
    Accept: "application/json, text/plain, */*",
    "Accept-Language": "en-US,en;q=0.9",
    Referer: "https://www.nseindia.com/market-data/all-upcoming-issues-ipo",
  },
  timeoutMs: 12000,
  // How long one answer is reused before NSE is asked again. Thirty seconds
  // while the market trades is live enough for anyone not day-trading off
  // this page, and means NSE gets at most two requests a minute per symbol
  // however many people are looking. Outside hours nothing changes, so the
  // answer is good for five minutes.
  cacheOpenSeconds: 30,
  cacheClosedSeconds: 300,
  // The warmed cookie jar is kept this long before a fresh seed request.
  sessionSeconds: 600,
};

/**
 * The publisher, as structured data.
 *
 * A finance site is judged under YMYL, where Google's raters are told to look
 * first for who is behind the information. This site had no Organization node
 * anywhere: no name, no URL, no logo, nothing tying the domain to an entity.
 * That is the single largest E-E-A-T gap a data site can have, and it is
 * invisible in the HTML — the About page says all of this in prose and none of
 * it in a form a machine reads.
 *
 * Referenced by @id from every other node rather than repeated, so the graph
 * has one publisher and not one per page.
 */
export function organizationLd() {
  return {
    "@type": "Organization",
    "@id": `${SITE.url}/#organization`,
    name: SITE.name,
    legalName: SITE.owner,
    url: SITE.url,
    logo: {
      "@type": "ImageObject",
      url: `${SITE.url}/icons/icon-512.png`,
      width: 512,
      height: 512,
    },
    description: SITE.description,
    areaServed: { "@type": "Country", name: "India" },
    // schema.org's accountability properties, and the reason /editorial
    // exists: each takes a URL, and all three were empty because there was no
    // document to name. Google asks publishers for exactly these on a site
    // reporting figures people act on.
    publishingPrinciples: `${SITE.url}/editorial`,
    correctionsPolicy: `${SITE.url}/editorial#corrections`,
    ownershipFundingInfo: `${SITE.url}/editorial#funding`,
    // No founder or employee node. This is published by an organisation and
    // maintained by one person who has chosen not to be named; inventing a
    // Person to fill the gap is what Google penalises when it emerges that
    // nobody by that name exists.
    knowsAbout: [
      "Initial public offerings in India",
      "IPO subscription status",
      "IPO allotment process",
      "SME IPO",
    ],
    ...(SITE.contactEmail
      ? {
          contactPoint: {
            "@type": "ContactPoint",
            contactType: "customer support",
            email: SITE.contactEmail,
            areaServed: "IN",
            availableLanguage: ["en", "hi"],
          },
        }
      : {}),
  };
}

/** The site itself, so Google stops guessing the name it shows in results. */
export function webSiteLd() {
  return {
    "@type": "WebSite",
    "@id": `${SITE.url}/#website`,
    url: SITE.url,
    name: SITE.name,
    description: SITE.description,
    publisher: { "@id": `${SITE.url}/#organization` },
    inLanguage: "en-IN",
  };
}

export function supabaseUrl(key) {
  return SUPABASE.url + SUPABASE.endpoints[key];
}

export function supabaseHeaders() {
  return {
    apikey: SUPABASE.anonKey,
    Authorization: `Bearer ${SUPABASE.anonKey}`,
    Accept: "application/json",
  };
}

export const isConfigured = () => Boolean(SUPABASE.url && SUPABASE.anonKey);
