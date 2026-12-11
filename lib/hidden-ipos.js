/**
 * IPOs an admin has hidden from the website and the app.
 *
 * WHERE THEY LIVE. Firestore, document site_config/hidden_ipos:
 *   { slugs: string[], updatedAt: timestamp }
 * Set from /configuration (the Hidden IPOs tab) or the admin-only button on
 * an IPO's own page. Anyone can read it; only an admin can write it
 * (firebase/firestore.rules). The app and the scraper's alert sender read
 * the same document, so one hide takes an IPO off every surface.
 *
 * A hidden IPO is left out of every list, the home page, the sitemap and
 * the news; its own page answers 404. Nothing is deleted: unhiding brings
 * it straight back.
 *
 * FAILING SOFT. If Firestore cannot be reached nothing is hidden: showing
 * an IPO that should be hidden is better than an empty site.
 */

const PROJECT = process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID;
const API_KEY = process.env.NEXT_PUBLIC_FIREBASE_API_KEY;

/** Seconds a server render may reuse the last answer. A hide shows within this. */
const REVALIDATE = 20;

const EMPTY = new Set();

/** The `slugs` list of the document, defensively, as a Set. */
export function slugsFrom(values) {
  if (!Array.isArray(values)) return EMPTY;
  const out = new Set();
  for (const value of values) {
    if (typeof value === "string" && value.trim()) out.add(value.trim());
  }
  return out;
}

/** Server side: the hidden slugs, via Firestore's REST API. Never throws. */
export async function getHiddenSlugs() {
  if (!PROJECT || !API_KEY) return EMPTY;
  const url =
    `https://firestore.googleapis.com/v1/projects/${encodeURIComponent(PROJECT)}` +
    `/databases/(default)/documents/site_config/hidden_ipos?key=${encodeURIComponent(API_KEY)}`;
  try {
    const res = await fetch(url, { next: { revalidate: REVALIDATE } });
    if (!res.ok) return EMPTY;
    const body = await res.json();
    const values = body?.fields?.slugs?.arrayValue?.values || [];
    return slugsFrom(values.map((v) => v?.stringValue));
  } catch {
    return EMPTY;
  }
}

/**
 * A PostgREST filter that leaves the hidden slugs out, for queries whose
 * paging and row count must already exclude them. "" when nothing is hidden.
 */
export function excludeSlugsFilter(hidden) {
  if (!hidden || hidden.size === 0) return "";
  const quoted = [...hidden].map((s) => `"${s.replace(/["\\]/g, "\\$&")}"`);
  return `&slug=not.in.(${encodeURIComponent(quoted.join(","))})`;
}
