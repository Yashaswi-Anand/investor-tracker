/**
 * IPO news as JSON, for the mobile app.
 *
 * Our own articles (see lib/news.js), with their full text so the app can
 * show an article without another request and keep the list for offline
 * reading. Image and page URLs are absolute because the app has no base URL
 * of its own to resolve them against.
 *
 * NEVER A 500. No database or no articles is an empty list with ok:false,
 * the same way /news shows its empty state instead of failing.
 */

import { NEWS, SITE } from "../../../lib/config";
import { getNewsWithBody } from "../../../lib/news";

export const dynamic = "force-dynamic";

const LIMIT = 40;

export async function GET() {
  const list = await getNewsWithBody(LIMIT);
  const articles = list.map((a) => ({
    slug: a.slug,
    title: a.title,
    summary: a.summary,
    body: a.body || [],
    company: a.company,
    ipoSlug: a.ipoSlug,
    tags: a.tags,
    published: a.published,
    url: `${SITE.url}${a.link}`,
    // App 1.0.0 opens `link` in the browser. It now points at our own
    // article page, so installed copies keep working until they update.
    link: `${SITE.url}${a.link}`,
    // The AI photo (already a full URL) or the branded card.
    image: a.image.startsWith("https://") ? a.image : `${SITE.url}${a.image}`,
    card: `${SITE.url}${a.card}`,
    aiImage: a.aiImage,
    // Added 23 Dec 2026; older app versions ignore fields they do not know.
    aiAssisted: true,
    updated: a.updated,
    correction: a.correction,
    sources: a.sources.map((source) => ({
      label: source.label,
      url: source.url || `${SITE.url}${source.path}`,
      kind: source.kind,
      note: source.note,
    })),
  }));

  return Response.json(
    { ok: articles.length > 0, author: NEWS.author, articles },
    {
      headers: {
        "Cache-Control": articles.length
          ? "public, max-age=300, s-maxage=300, stale-while-revalidate=3600"
          : "no-store",
      },
    }
  );
}
