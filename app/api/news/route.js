/**
 * The IPO headlines as JSON, for the mobile app.
 *
 * The app reads this rather than the publisher's feed so the publisher's
 * load stays what it is today. getNews() already caches the feed for
 * NEWS.revalidateSeconds, and the CDN header below lets every phone in the
 * same quarter-hour share one answer — so however many people install the
 * app, The Economic Times hears from us at most four times an hour.
 *
 * Headlines, links and the trimmed summary only, exactly what /news shows.
 *
 * NEVER A 500. An unreachable feed is an empty list with ok:false, the same
 * way /news shows "Headlines are unavailable right now" instead of failing.
 */

import { NEWS } from "../../../lib/config";
import { getNews } from "../../../lib/news";

export const dynamic = "force-dynamic";

export async function GET() {
  const articles = await getNews();
  return Response.json(
    {
      ok: articles.length > 0,
      publisher: NEWS.publisher,
      publisherUrl: NEWS.publisherUrl,
      articles: articles.map(({ title, link, summary, published }) => ({
        title,
        link,
        summary,
        published,
      })),
    },
    {
      headers: {
        // An empty answer is not worth keeping: the next request should try
        // the publisher again rather than repeat the failure for 15 minutes.
        "Cache-Control": articles.length
          ? `public, max-age=300, s-maxage=${NEWS.revalidateSeconds}, stale-while-revalidate=3600`
          : "no-store",
      },
    }
  );
}
