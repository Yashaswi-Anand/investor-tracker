/**
 * Which articles are about which IPO.
 *
 * Kept apart from lib/news.js, and free of imports, so `npm test` can run it
 * directly (web/tests/news-match.test.mjs).
 */

/** Words too common to identify a company on their own. */
const STOPWORDS = new Set([
  "limited", "ltd", "india", "indian", "private", "pvt", "company", "co",
  "industries", "enterprises", "group", "the", "and", "of", "services",
  "solutions", "technologies", "tech", "projects", "international",
]);

/**
 * Places and everyday words that also start a company's name. "Plants in
 * Gujarat" is not a story about Gujarat Victory Forgings. Same list in
 * scraper/news_writer.py and the app's news_matching.dart.
 */
const COMMON_LEADS = new Set([
  "ahmedabad", "andhra", "bengal", "bharat", "bombay", "chennai", "deccan",
  "delhi", "gujarat", "himalayan", "hyderabad", "karnataka", "kerala", "kolkata",
  "madras", "maharashtra", "mumbai", "punjab", "rajasthan", "asset", "bench",
  "cloud", "crystal", "digital", "energy", "finance", "global", "german",
  "glass", "green", "mother", "national", "orient", "power", "priority",
  "purple", "shree", "shriram", "social", "steel",
]);

/**
 * The distinctive words in a company's name.
 *
 * "Hy-Tech Engineers Limited" -> ["hy-tech", "engineers"]. Legal suffixes and
 * words that describe half the market are dropped, because an article
 * matching on "Limited" would match every company there is.
 */
export function nameTokens(ipo) {
  const raw = `${ipo?.short_name || ""} ${ipo?.name || ""}`.toLowerCase();
  const words = raw
    .replace(/[^a-z0-9\s-]/g, " ")
    .split(/\s+/)
    .filter((w) => w.length > 2 && !STOPWORDS.has(w));
  return [...new Set(words)];
}

/**
 * Articles that are actually about this IPO.
 *
 * The writer links an article to the IPO it was written about (ipoSlug), and
 * that link wins. Otherwise the company's leading distinctive word must appear
 * as a WHOLE word — "ABH" appears inside "abhi", and an unrelated story filed
 * under a company's name is worse than no story at all on a page people read
 * before spending money. A second token, where the name has one, must appear
 * too: the first is enough alone only if it is long, not an everyday word, and
 * in the headline. A name that starts with a place or an everyday word needs
 * both words in the headline.
 */
export function matchNews(articles, ipo) {
  const tokens = nameTokens(ipo);

  const escape = (w) => w.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const whole = (w) => new RegExp(`(^|[^a-z0-9])${escape(w)}([^a-z0-9]|$)`, "i");
  const lead = tokens.length ? whole(tokens[0]) : null;
  const second = tokens[1] ? whole(tokens[1]) : null;

  return (articles || []).filter((a) => {
    if (a.ipoSlug) return a.ipoSlug === ipo?.slug;
    if (!lead) return false;
    const hay = `${a.title} ${a.summary}`;
    if (!second) return lead.test(hay);
    if (COMMON_LEADS.has(tokens[0])) return lead.test(a.title) && second.test(a.title);
    if (lead.test(hay) && second.test(hay)) return true;
    return tokens[0].length >= 6 && lead.test(a.title);
  });
}
