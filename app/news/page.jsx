import { NEWS, SITE } from "../../lib/config";
import { getAllIpos } from "../../lib/data";
import { getNews, matchNews } from "../../lib/news";
import NewsCompanies from "../components/NewsCompanies";
import NewsFilter from "../components/NewsFilter";

// Same reasoning as every other page here: new articles arrive during the day
// and a build-time snapshot would show yesterday's.
export const dynamic = "force-dynamic";

export const metadata = {
  title: "IPO News — Latest Indian IPO News and Updates",
  description:
    "Indian IPO news explained simply: new issues, subscription, GMP, allotment and listings, with price band, lot and dates for every IPO. Updated through the day.",
  alternates: { canonical: "/news" },
};

/**
 * Which companies have a story, and which stories.
 *
 * Matching happens here, once, with the same matchNews() the detail pages use.
 * The filter in the browser only ever picks from this — one implementation of
 * "is this article about this company", not two.
 *
 * Companies with nothing are left out: a dropdown of names that all lead to an
 * empty list is worse than a shorter list that always answers.
 */
function companiesInTheNews(articles, ipos) {
  const index = new Map(articles.map((a, i) => [a.link, i]));
  return ipos
    // Open and upcoming only. A headline about an issue that listed weeks ago
    // is history; one about an issue closing tomorrow is a reason to open the
    // page, and mixing them makes a reader sort the live from the finished.
    .filter((ipo) => ipo.status === "open" || ipo.status === "upcoming")
    .map((ipo) => ({
      slug: ipo.slug,
      name: ipo.short_name || ipo.name,
      board: (ipo.board || "Mainboard").toLowerCase(),
      indices: matchNews(articles, ipo)
        .map((a) => index.get(a.link))
        .filter((i) => i != null),
    }))
    .filter((c) => c.indices.length > 0)
    .sort((a, b) => b.indices.length - a.indices.length || a.name.localeCompare(b.name));
}

export default async function NewsPage() {
  const [articles, ipos] = await Promise.all([getNews(), getAllIpos()]);
  const companies = articles.length ? companiesInTheNews(articles, ipos) : [];

  return (
    <div className="container page-pad">
      <section className="news-head">
        <p className="news-kicker">
          <span className="news-pulse" aria-hidden="true" />
          Updated through the day
        </p>
        <h1 className="news-h1">IPO News</h1>
        <p className="subtitle news-lede">
          What is happening in Indian IPOs today, explained simply, with the
          price band, dates, GMP and subscription for each issue.
        </p>
      </section>

      <NewsCompanies companies={companies} />

      {articles.length === 0 ? (
        <section className="card card-wide">
          <p className="subtitle subtitle-flush">
            No news yet today. Check back soon.
          </p>
        </section>
      ) : (
        <NewsFilter articles={articles} companies={companies} />
      )}

      <p className="disclaimer news-disclaimer">
        Articles are written by {NEWS.author} from reported facts and{" "}
        {SITE.name}&apos;s own IPO data. GMP is an unofficial grey-market
        indicator. Nothing here is investment advice.
      </p>
    </div>
  );
}
