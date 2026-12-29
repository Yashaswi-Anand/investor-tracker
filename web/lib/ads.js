/**
 * Advertising rules, as plain functions.
 *
 * Everything that decides WHETHER an ad may appear lives here and nowhere
 * else, so it can be read in one sitting and is run by `npm test`
 * (web/tests/ads.test.mjs). The component that draws a slot
 * (app/components/Ads.jsx) asks this file and does what it is told.
 *
 * The order of the gates, each of which alone keeps ads off:
 *
 *   1. NEXT_PUBLIC_ADS_ENABLED must be exactly "true"      (the kill switch)
 *   2. a real publisher id must be configured               (never invented)
 *   3. the page must be on the allow-list below             (never near a PAN)
 *   4. the reader must have said yes                        (consent)
 *   5. the slot must have a real ad unit id
 *
 * No imports, on purpose: this module is run directly by `node --test`.
 */

/** "pub-" and sixteen digits, exactly as AdSense shows it. Nothing else. */
const PUBLISHER_ID = /^pub-\d{16}$/;
const SLOT_ID = /^\d{6,20}$/;

/** A placeholder is not an id: all zeros is what every example uses. */
export function validPublisherId(id) {
  const value = String(id || "").trim();
  return PUBLISHER_ID.test(value) && !/^pub-0+$/.test(value);
}

export function validSlotId(id) {
  return SLOT_ID.test(String(id || "").trim());
}

/** The id as the ad script wants it: "ca-pub-…". Null when not valid. */
export function clientId(publisherId) {
  return validPublisherId(publisherId) ? `ca-${String(publisherId).trim()}` : null;
}

/**
 * The one line ads.txt carries, or null when there is no real id.
 * f08c47fec0942fa0 is Google's own certification id, the same for everyone.
 */
export function adsTxtLine(publisherId) {
  if (!validPublisherId(publisherId)) return null;
  return `google.com, ${String(publisherId).trim()}, DIRECT, f08c47fec0942fa0`;
}

/**
 * The answer to /ads.txt and /app-ads.txt. adsTxtLine refuses anything that
 * is not a real "pub-" id (empty, a typo, the all-zero placeholder), so a
 * mis-set value gives a 404, not a file naming a seller that does not exist.
 */
export function sellersFile(line) {
  const headers = { "Content-Type": "text/plain; charset=utf-8" };
  if (!line) {
    return new Response("Not found\n", {
      status: 404,
      headers: { ...headers, "Cache-Control": "no-store" },
    });
  }
  return new Response(`${line}\n`, {
    status: 200,
    headers: {
      ...headers,
      // Crawled daily at most, and a stale copy for an hour costs nothing.
      "Cache-Control": "public, max-age=3600",
      "X-Content-Type-Options": "nosniff",
    },
  });
}

/**
 * Where an ad may appear: an ALLOW-list, not a block-list.
 *
 * A block-list is wrong the day someone adds a page and forgets it; with an
 * allow-list a new page carries no ads until somebody decides it should.
 * Only pages whose whole content is public editorial or market data are
 * here. Deliberately absent, and to stay absent:
 *
 *   /allotment, /account, /login, /delete-account   a PAN or an identity is
 *                                                   typed or shown there
 *   /configuration                                  admin
 *   /api/*  (incl. /api/doc, the offer documents)   not pages
 *   /privacy, /terms, /contact, /editorial,         policy and utility pages:
 *   /about, /faq                                    no ads beside the rules
 *   error, not-found and offline screens            no publisher content
 */
const ALLOWED = [
  /^\/$/,
  /^\/ipo$/,
  /^\/ipo\/[a-z0-9-]+$/,
  /^\/news$/,
  /^\/news\/[a-z0-9-]+$/,
];

export function adsAllowedOn(pathname) {
  // No path is not the home page. Before the router has reported where it is
  // the answer is "not here", never a guess.
  if (typeof pathname !== "string" || !pathname.startsWith("/")) return false;
  const path = pathname.split(/[?#]/)[0].replace(/\/+$/, "") || "/";
  return ALLOWED.some((pattern) => pattern.test(path));
}

export const CONSENT_KEY = "ipo-ads-consent";
/** A choice is asked for again after this long, so it never becomes permanent by neglect. */
export const CONSENT_MAX_AGE_DAYS = 180;

/**
 * The reader's stored choice: "granted", "denied", or null when there is
 * none, it is unreadable, or it is too old to rely on. Anything but a clear
 * and recent "granted" means no ad script is loaded.
 */
export function readConsent(raw, now = Date.now()) {
  if (!raw) return null;
  try {
    const value = typeof raw === "string" ? JSON.parse(raw) : raw;
    if (value?.choice !== "granted" && value?.choice !== "denied") return null;
    const at = Number(value.at);
    if (!Number.isFinite(at) || at > now) return null;
    if (now - at > CONSENT_MAX_AGE_DAYS * 24 * 60 * 60 * 1000) return null;
    return value.choice;
  } catch {
    return null;
  }
}

export function consentRecord(choice, now = Date.now()) {
  return JSON.stringify({ choice: choice === "granted" ? "granted" : "denied", at: now });
}

/**
 * The single decision: may this slot make an ad request right now?
 *
 * @param {object} input
 * @param {boolean} input.enabled      NEXT_PUBLIC_ADS_ENABLED === "true"
 * @param {string}  input.publisherId  "pub-…"
 * @param {string}  input.pathname
 * @param {string|null} input.consent  "granted" | "denied" | null
 * @param {string}  [input.slotId]     the ad unit id; omit to ask about the script alone
 */
export function mayServe({ enabled, publisherId, pathname, consent, slotId }) {
  if (enabled !== true) return false;
  if (!validPublisherId(publisherId)) return false;
  if (!adsAllowedOn(pathname)) return false;
  if (consent !== "granted") return false;
  if (slotId !== undefined && !validSlotId(slotId)) return false;
  return true;
}
