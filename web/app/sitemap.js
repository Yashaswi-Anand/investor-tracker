import { FEATURES, SITE } from "../lib/config";
import { getAllSlugs } from "../lib/data";
import { getNewsSlugs } from "../lib/news";

/** Dynamic sitemap built from the database — served at /sitemap.xml. */
export default async function sitemap() {
  const [rows, news] = await Promise.all([getAllSlugs(), getNewsSlugs()]);

  // lastModified was `new Date()` for every static page, which reports the
  // moment the sitemap was requested rather than the moment anything
  // changed — so every crawl saw six pages that had "just changed" and none
  // of them had. Crawlers learn to distrust a lastmod that is always now.
  // The newest row we hold is the real answer for the pages built from it.
  const newest = rows.reduce(
    (latest, row) =>
      row.updated_at && (!latest || new Date(row.updated_at) > latest)
        ? new Date(row.updated_at)
        : latest,
    null
  );

  return [
    {
      url: SITE.url,
      lastModified: newest,
      changeFrequency: "hourly",
      priority: 1,
    },
    ...rows.map(({ slug, updated_at }) => ({
      url: `${SITE.url}/ipo/${slug}`,
      lastModified: updated_at ? new Date(updated_at) : new Date(),
      changeFrequency: "hourly",
      priority: 0.8,
    })),
    // /ipo lists every issue we hold, so it is the one page that reaches
    // the ones the homepage's current-month view does not.
    {
      url: `${SITE.url}/ipo`,
      lastModified: newest,
      changeFrequency: "daily",
      priority: 0.9,
    },
    // /allotment only while the feature is switched on (lib/config FEATURES).
    ...(FEATURES.allotmentCheck
      ? [
          {
            url: `${SITE.url}/allotment`,
            lastModified: newest,
            changeFrequency: "daily",
            priority: 0.9,
          },
        ]
      : []),
    ...["/news", "/about", "/faq", "/editorial", "/contact"].map((path) => ({
      url: `${SITE.url}${path}`,
      lastModified: newest,
      changeFrequency: "daily",
      priority: 0.6,
    })),
    // Our own articles. Written once and not edited, so the publish time is
    // the honest lastmod.
    ...news.map(({ slug, published_at }) => ({
      url: `${SITE.url}/news/${slug}`,
      lastModified: published_at ? new Date(published_at) : undefined,
      changeFrequency: "monthly",
      priority: 0.5,
    })),
    // These change once a year at most, and saying otherwise every time the
    // sitemap is requested is the same lie as above, only slower to notice.
    ...["/privacy", "/terms"].map((path) => ({
      url: `${SITE.url}${path}`,
      changeFrequency: "yearly",
      priority: 0.3,
    })),
  ];
}
