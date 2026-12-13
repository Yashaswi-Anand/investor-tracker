import Link from "next/link";
import { notFound } from "next/navigation";
import { NEWS, SITE } from "../../../lib/config";
import { getIpoBySlug } from "../../../lib/data";
import { fmtDate, fmtStamp, priceBand, safeJsonLd } from "../../../lib/format";
import { getNews, getNewsPost, newsImagePath } from "../../../lib/news";
import NewsImage from "../../components/NewsImage";
import { splitHighlights } from "../../../lib/highlight";
import NewsList from "../../components/NewsList";

export const dynamic = "force-dynamic";

export async function generateMetadata({ params }) {
  const { slug } = await params;
  const post = await getNewsPost(slug);
  if (!post) return { title: "Article not found", robots: { index: false } };
  return {
    title: post.title,
    description: post.summary,
    alternates: { canonical: `/news/${post.slug}` },
    openGraph: {
      type: "article",
      title: post.title,
      description: post.summary,
      url: `/news/${post.slug}`,
      publishedTime: post.published || undefined,
      authors: [NEWS.author],
    },
    twitter: { card: "summary_large_image", title: post.title, description: post.summary },
  };
}

/** The issue's key figures, for the box under the article. */
function ipoLine(ipo) {
  const bits = [];
  const band = priceBand(ipo);
  if (band !== "—") bits.push(`Price band ${band}`);
  if (ipo.open_date && ipo.close_date) {
    bits.push(`Bidding ${fmtDate(ipo.open_date)} – ${fmtDate(ipo.close_date, true)}`);
  } else if (ipo.listing_date) {
    bits.push(`Listing ${fmtDate(ipo.listing_date, true)}`);
  }
  return bits.join(" · ");
}

export default async function NewsArticlePage({ params }) {
  const { slug } = await params;
  const post = await getNewsPost(slug);
  if (!post) notFound();

  const [ipo, latest] = await Promise.all([
    post.ipoSlug ? getIpoBySlug(post.ipoSlug) : null,
    getNews(7),
  ]);
  const more = latest.filter((a) => a.slug !== post.slug).slice(0, 4);
  const url = `${SITE.url}/news/${post.slug}`;

  const jsonLd = {
    "@context": "https://schema.org",
    "@type": "NewsArticle",
    headline: post.title,
    description: post.summary,
    image: [`${SITE.url}${newsImagePath(post.slug)}`],
    datePublished: post.published,
    dateModified: post.published,
    mainEntityOfPage: url,
    author: { "@type": "Organization", name: NEWS.author, url: SITE.url },
    publisher: {
      "@type": "Organization",
      name: SITE.name,
      url: SITE.url,
      logo: { "@type": "ImageObject", url: `${SITE.url}/icons/icon-512.png` },
    },
    ...(post.company ? { about: { "@type": "Organization", name: post.company } } : {}),
  };

  return (
    <div className="container page-pad">
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: safeJsonLd(jsonLd) }}
      />

      <article className="article">
        <nav className="article-crumbs" aria-label="Breadcrumb">
          <Link href="/">Home</Link>
          <span aria-hidden="true">/</span>
          <Link href="/news">IPO News</Link>
        </nav>

        {(post.company || ipo?.board) && (
          <p className="article-kicker">
            {[ipo?.board, post.company].filter(Boolean).join(" · ")}
          </p>
        )}
        <h1 className="article-title">{post.title}</h1>
        <p className="article-lede">{post.summary}</p>

        <p className="article-meta">
          <span>{NEWS.author}</span>
          {post.published && (
            <>
              <span aria-hidden="true">·</span>
              <time dateTime={post.published}>{fmtStamp(post.published)} IST</time>
            </>
          )}
        </p>

        {/* The AI photo, or the branded card (opengraph-image.jsx). */}
        <div className="article-image-wrap">
          <NewsImage
            article={post}
            className="article-image"
            alt={
              post.aiImage
                ? "AI-generated picture illustrating this story"
                : post.company
                  ? `${post.company} IPO`
                  : "IPO news"
            }
            width={1200}
            height={630}
          />
        </div>

        <div className="article-body">
          {(post.body || []).map((paragraph, i) => (
            <p key={i}>
              {/* Its key figures and dates stand out (lib/highlight.js). */}
              {splitHighlights(paragraph).map((part, j) =>
                part.key ? (
                  <strong key={j} className="article-key">
                    {part.text}
                  </strong>
                ) : (
                  part.text
                ),
              )}
            </p>
          ))}
        </div>

        {ipo && (
          <aside className="article-ipo">
            <div>
              <strong>{ipo.short_name || ipo.name} IPO</strong>
              <span>{ipoLine(ipo) || "Details, GMP and subscription"}</span>
            </div>
            <Link className="link-btn" href={`/ipo/${ipo.slug}`}>
              View IPO details
            </Link>
          </aside>
        )}

        {post.tags.length > 0 && (
          <ul className="article-tags" aria-label="Topics">
            {post.tags.map((tag) => (
              <li key={tag}>{tag}</li>
            ))}
          </ul>
        )}

        <p className="disclaimer news-disclaimer">
          GMP is an unofficial grey-market indicator and can change quickly.
          This article is for information only and is not investment advice.
        </p>

        {more.length > 0 && (
          <section className="article-more">
            <h2>More IPO news</h2>
            <NewsList articles={more} />
          </section>
        )}
      </article>
    </div>
  );
}
