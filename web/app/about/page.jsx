import Link from "next/link";
import { CREDITS, FEATURES, NEWS, SITE } from "../../lib/config";

// Who runs this and where the numbers come from. Written for two readers:
// someone deciding whether to trust a GMP figure, and a reviewer deciding
// whether there is a real publisher behind the domain. Both want the same
// thing — the sources named, the limits admitted.

// Static content, but not for a year.
//
// Next marks a prerendered page `s-maxage=31536000` on the assumption that a
// deploy purges the CDN. Hostinger's does not, so an edit to this page was
// invisible behind an edge copy until the cache felt like expiring — measured
// at an hour and a half old and counting, still serving text two commits out
// of date. Ten minutes is long enough that this costs nothing and short
// enough that a correction actually reaches a reader.
export const revalidate = 600;

export const metadata = {
  // "About | Investor" was sixteen characters carrying no topic and no
  // entity, on the page that exists to establish both.
  title: "About — Who Runs This IPO Tracker and Where the Data Comes From",
  description: `What ${SITE.name} is, where its IPO data comes from, how often it updates, and what it deliberately does not do.`,
  alternates: { canonical: "/about" },
  robots: { index: true, follow: true },
};

export default function AboutPage() {
  const host = SITE.url.replace("https://", "");

  return (
    <div className="container page-pad">
      <article className="card page-card">
        <h1>About {SITE.name}</h1>
        <p className="subtitle">{host}</p>

        <h2>What this is</h2>
        <p>
          A live tracker for Indian IPOs — every Mainboard and SME issue in one
          list, with the figures people actually check before applying: grey
          market premium and its day-by-day history, subscription across QIB,
          NII and retail, price band, lot size, the minimum application, and
          the dates for opening, closing, allotment and listing.
        </p>
        <p>
          It exists because that information is scattered. The exchange has the
          mechanics, the registrar has the allotment, the grey market has the
          premium, and the news has the context — and an applicant deciding on
          the last day of a bidding window has neither the time nor the
          patience to visit four places for one answer.
        </p>

        <h2>Where the numbers come from</h2>
        <dl className="detail-grid">
          <div>
            <dt>Issue data</dt>
            <dd>
              The{" "}
              <a
                href="https://www.nseindia.com/market-data/all-upcoming-issues-ipo"
                target="_blank"
                rel="noopener noreferrer"
              >
                National Stock Exchange
              </a>{" "}
              — dates, price band, lot size, issue size, registrar, and the
              offer documents. This is the authoritative source and everything
              here defers to it.
            </dd>
          </div>
          <div>
            <dt>Subscription</dt>
            <dd>
              NSE&apos;s category-wise figures, recorded through each bidding
              day so the page can show how demand built day by day rather than only where it
              ended.
            </dd>
          </div>
          <div>
            <dt>Listing prices</dt>
            <dd>
              NSE&apos;s daily bhavcopy — the exchange&apos;s own end-of-day
              record, which is where the candles after listing come from.
            </dd>
          </div>
          <div>
            <dt>Grey market premium</dt>
            <dd>
              As reported by{" "}
              {CREDITS.gmp.map((s, i) => (
                <span key={s.name}>
                  {i > 0 ? (i === CREDITS.gmp.length - 1 ? " and " : ", ") : ""}
                  <a href={s.url} target="_blank" rel="noopener noreferrer nofollow">
                    {s.name}
                  </a>
                </span>
              ))}
              . Read the caution below before relying on it.
            </dd>
          </div>
          <div>
            <dt>News</dt>
            <dd>
              Written by {NEWS.author}. Each article is drafted with the help
              of an AI model from the facts of the day&apos;s IPO reporting and
              our own issue data, then checked automatically: no copied
              wording, and every figure must match a reported fact or our
              data. Nothing in it is investment advice.
            </dd>
          </div>
        </dl>

        <h2>How often it updates</h2>
        <p>
          The data is refreshed every two hours, and pages are rendered on
          each request, so nothing you see is a cached snapshot from a build.
          Every IPO page carries the time of the last update, in IST, so you can judge the freshness yourself instead
          of taking our word for it.
        </p>
        <p>
          The one exception is the share price of an issue that has listed:
          that is asked of NSE live when you open the page, through our server
          rather than your browser, and refreshed every half minute while the
          market trades. The time beside it is NSE&apos;s own stamp for that
          price.
        </p>

        <h2>About that grey market premium</h2>
        <p>
          The grey market is <strong>unofficial and unregulated</strong>. No
          exchange, regulator or issuer publishes a GMP. Every figure here is
          collected from third-party sites that report what dealers are said to
          be quoting — it cannot be audited, it moves through the day, it is
          frequently wrong, and a strong premium has repeatedly preceded a weak
          listing.
        </p>
        <p>
          We publish it because readers ask for it, not because it predicts
          anything. We do not trade in the grey market, deal in
          &ldquo;subject to&rdquo; applications or Kostak rates, and have no
          connection to anyone who does.
        </p>

        <h2>What this deliberately does not do</h2>
        <ul className="policy-list">
          <li>
            <strong>No recommendations.</strong> There is no apply/avoid
            verdict, no rating and no target price anywhere on this site. We
            are not a SEBI-registered adviser, analyst or broker.
          </li>
          {FEATURES.allotmentCheck ? (
            <li>
              <strong>Allotment lookup only where the registrar allows it.</strong>{" "}
              KFin&apos;s allotment API answers a browser directly, so the{" "}
              <Link href="/allotment">allotment page</Link> asks it from yours —
              the lookup itself never passes through this site. Every other
              registrar answers only on its own page — behind a CAPTCHA, or a
              server that refuses other sites asking on your behalf — and there the page takes you to them
              instead of pretending otherwise. A PAN you save is stored against
              your account so it is there on every device; the{" "}
              <Link href="/privacy">privacy policy</Link> says exactly what that
              means.
            </li>
          ) : null}
          <li>
            <strong>No tracking, and no account you need.</strong> There is no
            analytics here. Sign-in exists and is entirely optional — it
            unlocks no IPO data, because every page is public either way. The
            only thing it adds is a saved PAN, and the{" "}
            <Link href="/privacy">privacy policy</Link> says where that sits
            and what else your browser keeps.
          </li>
        </ul>

        <h2>Corrections</h2>
        <p>
          Data collected automatically goes wrong sometimes — a band NSE
          published late, a premium a source got wrong, a date that changed. If
          you find a figure that does not match the exchange or the
          prospectus, <Link href="/contact">tell us</Link> and it will be
          fixed. Until then, the prospectus and the exchange are right and this
          site is not.
        </p>

        <p className="back-row">
          <Link href="/editorial">Editorial standards</Link> ·{" "}
          <Link href="/">← Back to all IPOs</Link> ·{" "}
          <Link href="/contact">Contact</Link> ·{" "}
          <Link href="/privacy">Privacy Policy</Link>
        </p>
      </article>
    </div>
  );
}
