/**
 * IPO news, written by IPO Investor.
 *
 * Every article here is our own: scraper/news_writer.py takes the facts of
 * the day's IPO stories, has them written up in original words together with
 * our own IPO data, checks that nothing was copied and that every figure is
 * one we can stand behind, and stores the result in `news_posts`. This file
 * only reads that table. No publisher text, image or link is ever shown.
 *
 * Reads fail soft like everything in lib/data.js: no database means no news
 * section, never an error page.
 */

import { NEWS, isConfigured, supabaseHeaders, supabaseUrl } from "./config";
import { getHiddenSlugs } from "./hidden-ipos";

// image_url: the article's AI photo (scraper/news_images.py), or null.
const LIST_COLUMNS = "slug,title,summary,company,ipo_slug,tags,published_at,image_url";
const FULL_COLUMNS = `${LIST_COLUMNS},body`;

async function read(query) {
  const rows = await readOnce(query);
  if (rows !== null) return rows;
  // Before database/migrations/2026-12-13_news_images.sql is run there is no
  // image_url column and PostgREST refuses the whole query. Ask again
  // without it, so the news keeps showing (with branded cards).
  return (await readOnce(query.replace(",image_url", ""))) || [];
}

/** Rows, [] when unavailable, or null when the query itself was refused. */
async function readOnce(query) {
  if (!isConfigured()) return [];
  try {
    const res = await fetch(`${supabaseUrl("newsPosts")}?${query}`, {
      headers: supabaseHeaders(),
      // A minute is plenty: articles arrive a few times a day, and the
      // news page is the most-read page that is not about one IPO.
      next: { revalidate: 60 },
    });
    if (res.status === 400 && query.includes("image_url")) return null;
    if (!res.ok) return [];
    const body = await res.json();
    return Array.isArray(body) ? body : [];
  } catch {
    return [];
  }
}

/** Path of an article's page. */
export const newsPath = (slug) => `/news/${slug}`;

/** Path of an article's branded card, drawn by opengraph-image.jsx. It is
 * the image when there is no AI photo, the fallback when the photo fails to
 * load, and always the image shared links show. */
export const newsImagePath = (slug) => `/news/${slug}/opengraph-image`;

/** Only https URLs from our own Supabase project are shown. */
function safeImageUrl(url) {
  if (typeof url !== "string" || !url.startsWith("https://")) return null;
  const base = process.env.NEXT_PUBLIC_SUPABASE_URL || "";
  return base && url.startsWith(`${base.replace(/\/$/, "")}/storage/v1/object/public/`) ? url : null;
}

/** A stored row -> the article object every component uses. */
export function toArticle(row) {
  return {
    slug: row.slug,
    // `link` is the identity the list and filter components key on. It is our
    // own page now, never a third-party URL.
    link: newsPath(row.slug),
    // The AI photo when there is one, else the branded card.
    image: safeImageUrl(row.image_url) || newsImagePath(row.slug),
    card: newsImagePath(row.slug),
    aiImage: Boolean(safeImageUrl(row.image_url)),
    title: row.title,
    summary: row.summary,
    body: Array.isArray(row.body) ? row.body.filter(Boolean) : undefined,
    company: row.company || null,
    ipoSlug: row.ipo_slug || null,
    tags: Array.isArray(row.tags) ? row.tags : [],
    published: row.published_at || null,
  };
}

/** The latest articles, newest first, or an empty list. Never throws. */
export async function getNews(limit = NEWS.pageSize) {
  const [rows, hidden] = await Promise.all([
    read(`select=${LIST_COLUMNS}&status=eq.published&order=published_at.desc&limit=${limit}`),
    getHiddenSlugs(),
  ]);
  return withoutHidden(rows, hidden).map(toArticle);
}

/** Articles written about an IPO an admin has hidden go with it. */
function withoutHidden(rows, hidden) {
  if (!hidden.size) return rows;
  return rows.filter((row) => !row.ipo_slug || !hidden.has(row.ipo_slug));
}

/** The latest articles WITH their text, for the app's feed. */
export async function getNewsWithBody(limit = 40) {
  const [rows, hidden] = await Promise.all([
    read(`select=${FULL_COLUMNS}&status=eq.published&order=published_at.desc&limit=${limit}`),
    getHiddenSlugs(),
  ]);
  return withoutHidden(rows, hidden).map(toArticle);
}

/** One article with its body, or null. */
export async function getNewsPost(slug) {
  if (!slug || !/^[a-z0-9-]{3,120}$/.test(slug)) return null;
  const [rows, hidden] = await Promise.all([
    read(`select=${FULL_COLUMNS}&status=eq.published&slug=eq.${encodeURIComponent(slug)}&limit=1`),
    getHiddenSlugs(),
  ]);
  const row = withoutHidden(rows, hidden)[0];
  return row ? toArticle(row) : null;
}

/** Every published slug, for the sitemap. */
export async function getNewsSlugs(limit = 1000) {
  const [rows, hidden] = await Promise.all([
    read(`select=slug,ipo_slug,published_at&status=eq.published&order=published_at.desc&limit=${limit}`),
    getHiddenSlugs(),
  ]);
  return withoutHidden(rows, hidden);
}

/** Words too common to identify a company on their own. */
const STOPWORDS = new Set([
  "limited", "ltd", "india", "indian", "private", "pvt", "company", "co",
  "industries", "enterprises", "group", "the", "and", "of", "services",
  "solutions", "technologies", "tech", "projects", "international",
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
 * too.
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
    if (!lead.test(hay)) return false;
    // A single distinctive word is enough only when the name has just one.
    return second ? second.test(hay) || tokens[0].length >= 6 : true;
  });
}
