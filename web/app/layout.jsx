import localFont from "next/font/local";
import Link from "next/link";
import { ADS, FEATURES, SITE } from "../lib/config";
import Logo from "./components/Logo";
import ServiceWorker from "./components/ServiceWorker";
import ErrorReporter from "./components/ErrorReporter";
import ThemeToggle from "./components/ThemeToggle";
import ScrollJump from "./components/ScrollJump";
import SiteMenu from "./components/SiteMenu";
import AuthProvider from "./components/AuthProvider";
import { getDisplayConfig, hidesAllGmp } from "../lib/site-config";
import { clientId } from "../lib/ads";
import { AdChoicesLink, AdsRoot } from "./components/Ads";
import AuthButton from "./components/AuthButton";
import "./globals.css";

export const metadata = {
  metadataBase: new URL(SITE.url),
  title: {
    default: `${SITE.name} — Live IPO Tracker: Subscription, Allotment & Listing`,
    template: `%s | ${SITE.name}`,
  },
  description: SITE.description,
  applicationName: SITE.name,
  keywords: [
    "IPO tracker",
    "IPO subscription status",
    "upcoming IPO",
    "SME IPO",
    "IPO allotment status",
    "IPO listing date",
    "IPO price band lot size",
  ],
  openGraph: {
    siteName: SITE.name,
    type: "website",
    // No url, title or description: a page without its own openGraph object
    // inherits this one whole, so /allotment shared itself as the homepage.
    // Left out, Next fills each page's own title and description in.
    images: [SITE.shareImage],
  },
  twitter: { card: "summary" },
  icons: {
    icon: [{ url: "/icons/favicon.png", type: "image/png" }],
    apple: [{ url: "/icons/apple-touch-icon.png", sizes: "180x180" }],
  },
  // No robots directive here either, for the same reason as the canonical
  // below: index,follow is already the default, so stating it in the ROOT
  // layout bought nothing and was inherited by Next's not-found boundary —
  // which emits its own noindex first, leaving every 404 carrying two
  // contradictory robots tags. Pages that need noindex say so themselves.
  // No canonical here. A canonical in the ROOT layout is inherited by every
  // page that does not set its own — which includes Next's not-found
  // boundary, so a 404 was serving `canonical: https://investor...` and
  // pointing at the homepage while also carrying two contradictory robots
  // tags. The homepage sets its own canonical in app/page.jsx, as does
  // every other route, so nothing loses one by removing it from here.
  appleWebApp: {
    capable: true,
    statusBarStyle: "default",
    title: SITE.shortName,
  },
  formatDetection: { telephone: false },
  // AdSense's ownership check, by meta tag. It is only a statement of which
  // account the site belongs to — no script, no cookie, no request — so it
  // is safe on every page, the PAN pages included. Emitted only for a real
  // publisher id; with none configured there is no tag at all.
  ...(clientId(ADS.publisherId)
    ? { other: { "google-adsense-account": clientId(ADS.publisherId) } }
    : {}),
  // Only when a token is configured — an empty verification block would put
  // <meta name="google-site-verification" content=""> on every page, which
  // is worse than absent because it looks like a failed attempt.
  ...(SITE.googleVerification
    ? { verification: { google: SITE.googleVerification } }
    : {}),
};

export const viewport = {
  themeColor: SITE.themeColor,
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
};

/**
 * Runs before first paint: restores the user's saved theme so the page never
 * flashes the wrong colours. Kept tiny and dependency-free on purpose.
 */
// Applies the stored theme before first paint, so a dark-mode reader never
// sees a flash of the light palette. The chrome colour is read from
// `--theme-bar` in globals.css rather than repeated here — no colour literal
// belongs in a script. If the stylesheet has not applied yet the value is
// empty and the meta tag is left as served.
const THEME_INIT = `(function(){try{var t=localStorage.getItem("theme");if(t!=="dark"&&t!=="light")return;var r=document.documentElement;r.setAttribute("data-theme",t);var m=document.querySelector('meta[name="theme-color"]');if(!m)return;var b=getComputedStyle(r).getPropertyValue("--theme-bar").trim();if(b)m.setAttribute("content",b)}catch(e){}})();`;

/**
 * Recovers from a chunk that is no longer on the server.
 *
 * A deploy replaces every hashed filename, so HTML served moments before it
 * asks for scripts that have just been deleted. React then cannot hydrate and
 * the reader gets a blank page reading "Application error: a client-side
 * exception has occurred". Reloading fixes it, because the fresh HTML names
 * the files that now exist — so do that automatically instead of leaving a
 * dead page on screen.
 *
 * Runs before React, because if hydration is what failed no effect of ours
 * will ever run. Rate-limited rather than once-only: a tight loop would be
 * worse than the bug, but a genuine second deploy an hour later still heals.
 */
const CHUNK_RECOVERY = `(function(){var K="ipo-chunk-reload";addEventListener("error",function(e){var el=e.target;if(!el||el.tagName!=="SCRIPT")return;if(String(el.src||"").indexOf("/_next/static/")<0)return;try{var last=parseInt(sessionStorage.getItem(K)||"0",10);if(Date.now()-last<15000)return;sessionStorage.setItem(K,String(Date.now()))}catch(err){return}location.reload()},true)})();`;

/**
 * The typeface, self-hosted.
 *
 * It used to arrive as a <link> to fonts.googleapis.com — the one
 * render-blocking resource on the site, on a third-party origin, needing a
 * DNS lookup, a TLS handshake and a CSS round trip before the first
 * paragraph could paint, and two <link rel=preconnect> tags to soften a
 * cost that did not need paying. Then next/font/google fetched it while
 * building, and one odd answer from Google failed a deploy (29 Dec 2026).
 * So the files live in app/fonts (Google's own subsets, variable weight,
 * OFL licence beside them) and a build needs nobody else's server.
 */
const jakarta = localFont({
  src: "./fonts/PlusJakartaSans-latin.woff2",
  weight: "200 800",
  display: "swap",
  variable: "--font-jakarta",
  // The stack the CSS already names, so the adjusted metrics are computed
  // against what a reader actually sees before the webfont arrives.
  fallback: ["-apple-system", "BlinkMacSystemFont", "Segoe UI", "Roboto", "Arial"],
});

/**
 * The rest of the same typeface: accented letters and, above all, the ₹ sign,
 * which the latin file does not have. globals.css names it first, and the
 * unicode-range keeps it to these characters, so it is fetched only by a page
 * that uses one. No fallback of its own: it must not answer for plain text.
 */
const jakartaExt = localFont({
  src: "./fonts/PlusJakartaSans-latin-ext.woff2",
  weight: "200 800",
  display: "swap",
  variable: "--font-jakarta-ext",
  preload: false,
  adjustFontFallback: false,
  declarations: [
    {
      prop: "unicode-range",
      value:
        "U+0100-02BA, U+02BD-02C5, U+02C7-02CC, U+02CE-02D7, U+02DD-02FF, U+1D00-1DBF, U+1E00-1E9F, U+1EF2-1EFF, U+20A0-20AB, U+20AD-20C4, U+2113, U+2C60-2C7F, U+A720-A7FF",
    },
  ],
});

export default async function RootLayout({ children }) {
  // The footer's GMP disclaimer goes only when all three website page
  // switches on /configuration show subscription; until then a page shows GMP.
  const hideGmp = hidesAllGmp(await getDisplayConfig());
  return (
    <html lang="en" className={`${jakarta.variable} ${jakartaExt.variable}`} suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{ __html: THEME_INIT }} />
        <script dangerouslySetInnerHTML={{ __html: CHUNK_RECOVERY }} />
      </head>
      <body>
        {/* First thing a keyboard or screen-reader user reaches: past the
            header and straight to the page. Invisible until focused. */}
        <a className="skip-link" href="#main">
          Skip to content
        </a>
        {/* Wraps everything: one auth listener for the whole app, and the
            header control and any protected page read the same state. */}
        <AuthProvider>
        <header className="site-header">
          <div className="container">
            <Link href="/" className="brand" aria-label={`${SITE.name} — home`}>
              <Logo tagline="Track. Analyze. Invest" />
            </Link>
            <div className="header-actions">
              {/* One tab, not a nav bar: the site has exactly two places to
                  be, and a row of links where two would do is noise. */}
              <nav className="site-nav" aria-label="Sections">
                <Link href="/news" className="nav-link">
                  News
                </Link>
              </nav>
              <AuthButton />
              <ThemeToggle />
              <SiteMenu />
            </div>
          </div>
        </header>

        <AdsRoot>
        <main id="main" tabIndex={-1}>{children}</main>

        <footer className="disclaimer">
          <div className="container">
            <p className="disclaimer-text">
              {hideGmp ? (
                <>
                  <strong>Disclaimer:</strong> Data: NSE India; BSE SME
                  issues from a secondary listing, marked on their pages.
                  Subscription figures are snapshots with the exchange&apos;s
                  time on them. Verify on NSE/BSE and in the offer document
                  before applying. Nothing here is investment advice or a
                  prediction of allotment or listing price.
                </>
              ) : (
                <>
                  <strong>Disclaimer:</strong> GMP is unofficial and indicative
                  only. Data: NSE India. Verify on NSE/BSE before applying.
                  Nothing here is investment advice.
                </>
              )}
            </p>
            <div className="footer-row">
              <div className="footer-links">
                <Link href="/">Live dashboard</Link>
                {FEATURES.allotmentCheck ? (
                  <Link href="/allotment">Check allotment</Link>
                ) : null}
                <Link href="/ipo">All IPOs</Link>
                <Link href="/about">About</Link>
                <Link href="/faq">FAQs</Link>
                <Link href="/editorial">Editorial Standards</Link>
                <Link href="/contact">Contact</Link>
                <Link href="/privacy">Privacy Policy</Link>
                <Link href="/terms">Terms of Use</Link>
                <AdChoicesLink />
                <a
                  href="https://www.nseindia.com/market-data/all-upcoming-issues-ipo"
                  target="_blank"
                  rel="noopener noreferrer"
                >
                  NSE Source
                </a>
              </div>
              <span>
                © {new Date().getFullYear()} {SITE.owner}. All rights reserved.
              </span>
            </div>
          </div>
        </footer>
        </AdsRoot>
        </AuthProvider>

        {/* Last in the document on purpose: a shortcut past the page belongs
            after the page, both for reading order and for tab order. */}
        <ScrollJump />

        <ServiceWorker />
        <ErrorReporter />
      </body>
    </html>
  );
}
