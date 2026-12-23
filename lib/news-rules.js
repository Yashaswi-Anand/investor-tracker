/**
 * Rules applied to a stored news row before it is shown anywhere.
 *
 * Kept apart from lib/news.js, and free of imports, so `npm test` can run
 * them directly (web/tests/news-rules.test.mjs).
 */

/**
 * What an article may not say, checked again at the door.
 *
 * The writer (scraper/news_writer.py) refuses these before publishing. This
 * is the same rule applied to what is ALREADY in the table: articles written
 * before 23 Dec 2026 state a grey market premium, and from 17 Dec the figure
 * they state is the issue price, read as a 100% listing gain. Until the
 * correction script has withdrawn them in the database, this keeps them off
 * every page, the sitemap and the app's feed. A published row that fails is
 * treated as if it were not published.
 */
const BLOCKED = new RegExp(
  [
    "\\bgmp\\b",
    "gr[ae]y[\\s-]*market",
    "\\bkostak\\b",
    "estimated listing",
    "listing (?:gains?|value|pop)\\b",
    "(?:expected|likely|potential|poised|tipped) to list",
  ].join("|"),
  "i"
);

export function articleAllowed(row) {
  if (!row) return false;
  // A person has edited this article since it was written (updated_at is
  // never set by the writer). That is how a story held for review — one
  // reporting on the grey market as a subject, such as a SEBI advisory — is
  // released, and it is trusted as read.
  if (row.updated_at) return true;
  const text = [row.title, row.summary, ...(Array.isArray(row.body) ? row.body : [])]
    .filter(Boolean)
    .join(" ");
  return !BLOCKED.test(text);
}

/** Tags that name a thing this site does not publish are dropped. */
export const cleanTags = (tags) =>
  (Array.isArray(tags) ? tags : []).filter((tag) => typeof tag === "string" && !BLOCKED.test(tag));

/**
 * Sources as stored by the writer, kept only when they are links we are
 * willing to send a reader to: https, or a path on this site.
 */
export function cleanSources(sources) {
  if (!Array.isArray(sources)) return [];
  return sources
    .map((item) => {
      if (!item || typeof item.label !== "string" || !item.label.trim()) return null;
      const url = typeof item.url === "string" && /^https:\/\//.test(item.url) ? item.url : null;
      const path = typeof item.path === "string" && /^\/(?!\/)[a-z0-9/_-]*$/i.test(item.path) ? item.path : null;
      if (!url && !path) return null;
      return {
        label: item.label.trim().slice(0, 160),
        url,
        path,
        kind: typeof item.kind === "string" ? item.kind : null,
        note: typeof item.note === "string" ? item.note.slice(0, 200) : null,
      };
    })
    .filter(Boolean)
    .slice(0, 8);
}

