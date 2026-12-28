import Link from "next/link";
import { notFound } from "next/navigation";
import { FEATURES, organizationLd, SITE, webSiteLd } from "../../../lib/config";
import {
  getGmpHistory,
  getIpoBySlug,
  getSubscriptionHistory,
} from "../../../lib/data";
import { getNews, matchNews } from "../../../lib/news";
import { CREDITS, NEWS } from "../../../lib/config";
import {
  dailyLatest,
  dailySeries,
  fmtDate,
  fmtStamp,
  fmtDelta,
  fmtIssueSize,
  fmtShortDate,
  fmtTime,
  inr,
  gmpPercent,
  istToday,
  minLotsLabel,
  priceBand,
  safeJsonLd,
  STATUS_LABEL,
  times,
} from "../../../lib/format";
import { getDisplayConfig } from "../../../lib/site-config";
import { documentsFor, documentUrl } from "../../../lib/documents";
import AdminIpoHide from "../../components/AdminIpoHide";
import Financials from "../../components/Financials";
import LiveChart from "../../components/LiveChart";
import { dailyBars } from "../../../lib/bars";
import {
  applicationCount,
  categoryRows,
  categoryScope,
  categoryStamp,
  demandCrore,
  lotLadder,
  RETAIL_CAP,
  SHNI_CAP,
} from "../../../lib/bids";
import NewsList from "../../components/NewsList";
import Reveal from "../../components/Reveal";
import ShareButton from "../../components/ShareButton";
import {
  SCOPE_LABEL,
  SCOPE_LONG,
  ageText,
  allotmentEstimate,
  dailyObservations,
  freshness,
  subscriptionView,
} from "../../../lib/subscription";
import GmpLineChart from "../../components/GmpLineChart";
import { AdSlot } from "../../components/Ads";
import {
  BoardBadge,
  Credit,
  GmpValue,
  KV,
  ListingResult,
  Stat,
  StatusBadge,
} from "../../components/ui";

// Rendered on every request so the GMP, subscription figures and history
// are always the latest — no build-time snapshot, no ISR cache.
export const dynamic = "force-dynamic";

export async function generateMetadata({ params }) {
  const { slug } = await params;
  const ipo = await getIpoBySlug(slug);
  if (!ipo) return { title: "IPO Not Found" };

  // An issue covered from the secondary list carries only its upper price.
  const band =
    ipo.price_band_low != null && ipo.price_band_high != null
      ? `₹${ipo.price_band_low}–₹${ipo.price_band_high}`
      : ipo.price_band_high != null
        ? `₹${ipo.price_band_high}`
        : "TBA";
  // The short name where there is one: "Rays of Belief Limited (For Profit
  // Social Enterprise) FPSE IPO — GMP Today, Date, Price Band" is 96
  // characters before the site name is appended, and Google truncates near
  // 60. What survived was the company's legal suffix, not the topic.
  const label = ipo.short_name || ipo.name;

  // One title per lifecycle stage. Every page carried the pre-listing one,
  // so a company that listed a fortnight ago still advertised its price band
  // to anyone searching its name — answering a question nobody was asking
  // and matching none of the queries it could still win.
  const titles = {
    upcoming: `${label} IPO — Date, Price Band, Lot Size`,
    open: `${label} IPO — Subscription Status Today`,
    closed: `${label} IPO — Subscription, Allotment Date`,
    allotment: `${label} IPO Allotment Status — Date & Listing`,
    listed: `${label} IPO — Listing Price & Gain`,
  };
  const title = titles[ipo.status] || titles.upcoming;

  const descriptions = {
    upcoming: `${label} IPO opens ${fmtDate(ipo.open_date, true)}. Price band ${band}, lot ${ipo.lot_size ?? "TBA"}. Dates, minimum investment and how to apply.`,
    open: `${label} IPO is open today. Price band ${band}, lot ${ipo.lot_size ?? "TBA"}. Live subscription by QIB, NII and retail. Closes ${fmtDate(ipo.close_date, true)}.`,
    closed: `${label} IPO closed ${fmtDate(ipo.close_date, true)} — final subscription by category, allotment ${fmtDate(ipo.allotment_date, true)} and listing date.`,
    allotment: `${label} IPO allotment ${fmtDate(ipo.allotment_date, true)}. Check status with the registrar, plus final subscription and listing on ${fmtDate(ipo.listing_date, true)}.`,
    listed: `${label} IPO listed ${fmtDate(ipo.listing_date, true)} at ${ipo.listing_price != null ? `₹${ipo.listing_price}` : "TBA"}. Live share price, listing gain, and the full subscription record.`,
  };
  const description = descriptions[ipo.status] || descriptions.upcoming;

  return {
    title,
    description,
    alternates: { canonical: `/ipo/${ipo.slug}` },
    openGraph: {
      title,
      description,
      url: `${SITE.url}/ipo/${ipo.slug}`,
      type: "article",
      // A page-level openGraph object REPLACES the layout's rather than
      // merging with it, so these have to be repeated here.
      siteName: SITE.name,
      images: [SITE.shareImage],
    },
  };
}

/**
 * Backslashes the scraper copied from the source's own escaping. Rows saved
 * before it learnt to drop them end every bullet with a backslash pair, and
 * the description starts with one. Company copy has no use for a backslash.
 */
function scrubProse(text) {
  if (typeof text !== "string") return text;
  // A written-out newline ("\\n Strong R&D. \\n") goes with its letter, or
  // every bullet is left starting and ending with a stray "n".
  const clean = text
    .replace(/\\+[nrt]?/g, " ")
    .replace(/\s{2,}/g, " ")
    .trim();
  return clean || null;
}

function scrubList(items) {
  return Array.isArray(items) ? items.map(scrubProse).filter(Boolean) : items;
}

/**
 * GMP history: one bar + one table row per IST day (the day's last value).
 * Readers check this every visit, so the table leads with the most recent
 * day and shows the day-over-day change and the implied listing price.
 */
function GmpHistory({ history, ipo }) {
  const days = dailySeries(history);

  if (!days.length) {
    return (
      <p className="subtitle subtitle-flush">
        No GMP recorded yet.
      </p>
    );
  }

  // Nothing after the listing day. The scraper stops recording there now,
  // but snapshots written before it learned to are still in the table, and a
  // premium plotted past the listing is a guess drawn over a fact.
  const listingDay = ipo.listing_date ? String(ipo.listing_date).slice(0, 10) : null;
  const upToListing = listingDay ? days.filter((d) => d.date < listingDay) : days;
  const recent = upToListing.slice(-30);
  const high = ipo.price_band_high != null ? Number(ipo.price_band_high) : null;

  // Newest first for the table, with change vs the previous day.
  const rows = recent
    .map((day, index) => ({
      ...day,
      delta: index > 0 ? Number((day.gmp - recent[index - 1].gmp).toFixed(2)) : null,
    }))
    .reverse();

  return (
    <>
      {/* `updated_at` is stamped on every scraper run, so this reads as
          "last refreshed" even on a run where no premium moved. */}
      <p className="subtitle hist-caption">
        {ipo.gmp != null && <>Latest GMP {inr(ipo.gmp)} · </>}
        Last updated{" "}
        <strong className="hist-stamp">
          {fmtStamp(ipo.updated_at || ipo.gmp_updated_at)} IST
        </strong>
      </p>

      {/* Day-wise line graph (one point per day = that day's last GMP); the
          table beside it lists the same days newest-first. */}
      <div className="hist-layout">
      {recent.length >= 2 ? (
        <Reveal className="chart-reveal">
          <GmpLineChart points={recent} mode="daily" ariaLabel={`${ipo.name} GMP trend`} />
        </Reveal>
      ) : (
        <p className="subtitle subtitle-flush">
          The graph appears from the second day of GMP data.
        </p>
      )}

      <div className="hist-wrap">
        <table className="hist">
          <thead>
            <tr>
              <th>Date</th>
              <th>GMP</th>
              {/* The premium as a share of the price band: the only form of
                  it that is comparable with any other issue. */}
              <th>GMP %</th>
              <th>Change</th>
              <th>Est. Listing</th>
              {/* Each row is a day; the time is that day's last recorded
                  snapshot, so readers can see exactly how fresh it is. */}
              <th>Updated (IST)</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => {
              const delta = fmtDelta(row.delta);
              return (
                <tr key={row.date}>
                  <td>{fmtDate(row.date)}</td>
                  <td className={row.gmp > 0 ? "gmp-up" : row.gmp < 0 ? "gmp-down" : "gmp-flat"}>
                    {inr(row.gmp)}
                  </td>
                  <td className={row.gmp > 0 ? "gmp-up" : row.gmp < 0 ? "gmp-down" : "gmp-flat"}>
                    {high ? `${row.gmp > 0 ? "+" : ""}${((row.gmp / high) * 100).toFixed(1)}%` : "—"}
                  </td>
                  <td>
                    {delta ? (
                      <span className={row.delta > 0 ? "gmp-up" : "gmp-down"}>{delta}</span>
                    ) : (
                      <span className="gmp-flat">—</span>
                    )}
                  </td>
                  <td>{high != null ? inr(high + row.gmp) : "—"}</td>
                  <td className="hist-updated">
                    <time dateTime={row.recorded_at}>{fmtTime(row.recorded_at)}</time>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      </div>
    </>
  );
}

/** A full bar means 10x subscribed; green means fully subscribed (>= 1x). */
const SUBSCRIPTION_FULL_SCALE = 10;

/**
 * How demand built, one row per day.
 *
 * The scraper has been writing a subscription snapshot on every run since the
 * table existed; nothing read it until now. Only each day's LAST snapshot is
 * kept, so a row reads as where the book stood at the end of that day rather
 * than wherever it happened to be when a run fired.
 *
 * Hidden below two days: with a single row this repeats the bars above it.
 */
function SubscriptionHistory({ history }) {
  // One row per day the EXCHANGE reported, not per day our job ran: a book
  // that stood still overnight is one observation, and is dated when the
  // exchange stamped it (lib/subscription.js).
  const { days, mixedScope, allObserved } = dailyObservations(history);
  if (days.length < 2) return null;

  const recent = days.slice(-15);
  const rows = [...recent].reverse();

  return (
    <>
      <p className="subtitle sub-hist-caption">
        Day-wise subscription
      </p>
      <div className="hist-layout">
      <Reveal className="chart-reveal">
        <GmpLineChart
          points={recent}
          valueKey="total"
          format={times}
          ariaLabel="Total subscription trend"
        />
      </Reveal>
      <div className="hist-wrap">
        <table className="hist">
          <caption className="sr-only">
            Subscription at the end of each bidding day, in times subscribed
          </caption>
          <thead>
            <tr>
              <th scope="col">Date</th>
              <th scope="col">QIB</th>
              <th scope="col">NII / HNI</th>
              <th scope="col">Retail</th>
              <th scope="col">Total</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((day) => (
              <tr key={day.date}>
                <td>{fmtDate(day.date)}</td>
                <td>{times(day.qib)}</td>
                <td>{times(day.nii)}</td>
                <td>{times(day.retail)}</td>
                <td>{times(day.total)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      </div>
      <p className="subtitle table-foot">
        Each row is the last book the exchange published that day
        {allObserved
          ? ", dated by the exchange's own timestamp."
          : ". Rows from before 23 Dec 2026 are dated by when we recorded them, which can be later than when the exchange published them."}
        {mixedScope &&
          " Some days cover NSE and BSE together and others NSE alone, so a jump between two days can be a change of book rather than of demand."}
      </p>
    </>
  );
}

/** The issue mechanics NSE publishes, in the order a reader meets them. */
const ISSUE_DETAIL_ROWS = [
  ["issue_type", "Issue Type"],
  ["discount", "Discount"],
  ["min_order_qty", "Minimum Order"],
  ["categories", "Categories"],
  ["upi_categories", "UPI Eligible"],
  ["max_retail", "Max Bid (Retail)"],
  ["max_employee", "Max Bid (Employee)"],
  ["max_bid_qib", "Max Bid (QIB)"],
  ["max_bid_nii", "Max Bid (NII)"],
  ["tick_size", "Tick Size"],
  ["market_timings", "Bidding Hours"],
  ["upi_cutoff", "UPI Mandate Cut-off"],
  ["sponsor_bank", "Sponsor Bank"],
];


/**
 * Fresh issue against offer for sale — where the money actually goes.
 *
 * A fresh issue is new shares, and the cash reaches the company. An offer
 * for sale is existing holders selling out, and the cash reaches them; the
 * business gets nothing from it. Both sit in one sentence in NSE\'s issue
 * size text, which this page has always printed whole and never read. Only
 * the components NSE states are shown — a pure OFS has no fresh half, and
 * printing a zero for it would say the company raises nothing rather than
 * that it was never raising anything.
 */
function IssueSplit({ split }) {
  if (!split) return null;
  const line = (cr, shares) =>
    cr != null
      ? `₹${cr} Cr`
      : shares != null
        ? `${shares.toLocaleString("en-IN")} shares`
        : null;
  const fresh = line(split.fresh_cr, split.fresh_shares);
  const ofs = line(split.ofs_cr, split.ofs_shares);
  if (!fresh && !ofs) return null;

  return (
    <>
      {fresh && (
        <KV label="Fresh Issue">
          {fresh}
          <span className="kv-note kv-note-inline"> (to the company)</span>
        </KV>
      )}
      {ofs && (
        <KV label="Offer for Sale">
          {ofs}
          <span className="kv-note kv-note-inline"> (to selling holders)</span>
        </KV>
      )}
    </>
  );
}

/**
 * What an application costs at each rung of the book.
 *
 * The single "minimum investment" figure answers one question — the cheapest
 * way in — and hides the one that decides how an applicant is treated. SEBI
 * sorts bids by rupee value, not by who makes them: under two lakh is retail
 * and allotted by lottery, above it the bid competes proportionately in an
 * HNI pool. Someone adding one more lot to a ₹1.9 lakh bid changes which of
 * those they are in, and until now nothing on this page said so.
 */
function LotLadder({ ipo }) {
  const rows = lotLadder(ipo);
  if (rows.length < 2) return null;

  return (
    <>
      <p className="subtitle sub-hist-caption">Application sizes</p>
      <div className="table-scroll">
        <table className="hist ladder-table">
          <thead>
            <tr>
              <th scope="col">Category</th>
              <th scope="col" className="num">Lots</th>
              <th scope="col" className="num">Shares</th>
              <th scope="col" className="num">Amount</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => (
              <tr key={row.label}>
                <th scope="row">
                  {row.label}
                  {row.note && <span className="kv-note ladder-note">{row.note}</span>}
                </th>
                <td className="num">{row.lots}</td>
                <td className="num">{row.shares.toLocaleString("en-IN")}</td>
                <td className="num">{inr(Math.round(row.amount))}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <p className="subtitle table-foot">
        {String(ipo.board || "").toLowerCase() === "sme" ? (
          <>
            Priced at the top of the band. On an SME issue an individual
            applies for the minimum only; any larger bid is HNI, S-HNI up to{" "}
            {inr(SHNI_CAP)}.
          </>
        ) : (
          <>
            Priced at the top of the band. Retail up to {inr(RETAIL_CAP)}, S-HNI
            up to {inr(SHNI_CAP)}.
          </>
        )}
      </p>
    </>
  );
}

/** "₹1,234 Cr", "₹12.4 Cr", "₹0.85 Cr", or a dash. */
function croreText(value) {
  if (value == null) return "—";
  if (value >= 100) return `₹${Math.round(value).toLocaleString("en-IN")} Cr`;
  return `₹${value < 1 ? value.toFixed(2) : value.toFixed(1)} Cr`;
}

/**
 * Where the two lottery categories stand, and what that does and does not
 * tell an applicant.
 *
 * This replaced a list that read "Every valid application should get
 * shares — High" beside any category under 1x, including on the first
 * morning of bidding. That is a promise the page cannot keep: most of an
 * issue's bids arrive on the last afternoon, and even at the close it is
 * the registrar's basis of allotment that decides, not a division.
 *
 * So: while bidding is open nothing here is an outcome, only where the book
 * stands and when. After the close the same arithmetic is a floor on the
 * odds, labelled as an estimate, with the registrar named as the answer.
 */
function AllotmentOutlook({ ipo, view, fresh }) {
  const sme = String(ipo.board || "").toLowerCase() === "sme";
  const rows = [
    [sme ? "Individual" : "Retail", allotmentEstimate(ipo, "retail")],
    ["S-HNI", allotmentEstimate(ipo, "nii_small")],
  ].filter(([, estimate]) => estimate);
  if (!rows.length) return null;
  const provisional = rows[0][1].phase === "provisional";
  const asOf = view?.at ? ` as of ${view.at}` : "";

  return (
    <>
      <p className="subtitle sub-hist-caption">
        {provisional ? "Allotment outlook (provisional)" : "Allotment estimate"}
      </p>
      <ul className="chance-list">
        {rows.map(([label, estimate]) => (
          <li key={label} className="chance-row">
            <span className="chance-label">{label}</span>
            <span className="chance-odds">
              {estimate.oversubscribed
                ? provisional
                  ? `${estimate.times}x so far: if bidding ended now, about 1 application in ${estimate.oneIn.toLocaleString("en-IN")} or better`
                  : `About 1 application in ${estimate.oneIn.toLocaleString("en-IN")} or better`
                : provisional
                  ? `${estimate.times}x so far: not yet fully subscribed`
                  : `${estimate.times}x at the close: not fully subscribed`}
            </span>
            <span className="chance-pill chance-neutral">
              {provisional ? "Provisional" : "Estimate"}
            </span>
          </li>
        ))}
      </ul>
      <div className="note-box" role="note">
        {provisional ? (
          <p>
            <strong>Bidding is still open, so none of this is an outcome.</strong>{" "}
            These figures are the exchange&apos;s book{asOf}
            {fresh?.state === "stale" ? ", which is not current" : ""}. Subscription
            usually rises sharply on the final day, and a category that is
            under 1x now can close many times oversubscribed. No one is
            assured of an allotment while bids are still being taken.
          </p>
        ) : (
          <p>
            <strong>This is an estimate from the final subscription, not a result.</strong>{" "}
            The registrar decides the allotment after removing invalid and
            withdrawn applications, and the confirmed result is only on the
            registrar&apos;s own site
            {ipo.allotment_date ? `, from ${fmtDate(ipo.allotment_date, true)}` : ""}.
          </p>
        )}
        <p>
          <strong>How allotment works.</strong>{" "}
          {sme
            ? "On an SME issue an individual applies for exactly two lots. If the individual portion is oversubscribed, the applicants who receive those two lots are chosen by a computerised draw; the rest receive nothing and their money is unblocked."
            : "If the retail portion is oversubscribed, a computerised draw decides which applicants receive one lot each; applying for more lots does not improve the chance. If it is not oversubscribed, valid retail applications are normally allotted in full, subject to the registrar's checks."}{" "}
          The S-HNI and B-HNI portions are also allotted by draw, of the
          minimum application size. QIB bids are allotted in proportion to
          the size of the bid. An undersubscribed category can be filled
          from another, so one category&apos;s figure alone does not settle
          the outcome.
        </p>
        {FEATURES.allotmentCheck && (
          <p>
            Once allotment is out, <Link href="/allotment">check the confirmed result</Link>{" "}
            with the registrar.
          </p>
        )}
      </div>
    </>
  );
}

/**
 * Which book the subscription figures are, when the exchange stamped it,
 * and whether that is still current. Printed directly under the heading so
 * no figure in the card is read without it.
 */
function SubscriptionSource({ view, fresh }) {
  if (!view.any) return null;
  return (
    <p className="subtitle subtitle-flush sub-source" data-state={fresh.state}>
      {view.scope ? (
        <strong>{SCOPE_LONG[view.scope]}</strong>
      ) : (
        <>Exchange scope not recorded for this figure</>
      )}
      {view.at ? (
        <>
          {" "}· exchange time{" "}
          <time dateTime={view.atDate ? view.atDate.toISOString() : undefined}>{view.at}</time>
        </>
      ) : (
        <> · the exchange published no time with this figure</>
      )}
      {fresh.state === "stale" && (
        <>
          {" "}
          <span className="stale-flag" role="status">
            Not current: this book is {ageText(fresh.ageMinutes)} old while bidding is open.
          </span>
        </>
      )}
      {fresh.state === "previous" && (
        <span className="stale-note">
          {" "}Last book before the market closed; bidding resumes at 10:00 am IST.
        </span>
      )}
      {fresh.state === "final" && (
        <span className="stale-note"> Final figures: bidding has closed.</span>
      )}
      {view.other && SCOPE_LABEL[view.other.scope] && (
        <span className="sub-other">
          {" "}For comparison, {SCOPE_LABEL[view.other.scope]}:{" "}
          <strong>{times(view.other.times)}</strong>
          {view.other.at ? ` (${view.other.at})` : ""}.
        </span>
      )}
    </p>
  );
}

/**
 * The category table behind the subscription bars.
 *
 * NSE has always returned shares offered, shares bid and the application
 * count per category in the same response the one subscription number came
 * from. The bars say retail wanted the issue four times over; this says how
 * many shares that was and how many people were holding them — and it
 * carries the split of NII into bids above and below ten lakh, which is the
 * line that decides which HNI pool an application lands in.
 */
function CategoryBook({ ipo }) {
  const details = ipo.details;
  const rows = categoryRows(details);
  if (!rows.length) return null;
  const anyDemand = rows.some((r) => demandCrore(ipo, r) != null);

  const stamp = categoryStamp(details);
  const scope = categoryScope(details);
  const anyOffered = rows.some((r) => r.offered);
  const counts = Object.fromEntries(rows.map((r) => [r.key, applicationCount(ipo, r)]));
  const anyApplications = rows.some((r) => counts[r.key]);
  const anyEstimated = rows.some((r) => counts[r.key]?.estimated);

  return (
    <>
      <p className="subtitle sub-hist-caption">Category-wise bidding</p>
      <div className="table-scroll">
        <table className="hist cat-table">
          <thead>
            <tr>
              <th scope="col">Category</th>
              {anyOffered && <th scope="col" className="num">Offered</th>}
              <th scope="col" className="num">Bid for</th>
              {anyApplications && <th scope="col" className="num">Applications</th>}
              {anyDemand && <th scope="col" className="num">Demand</th>}
              <th scope="col" className="num">Times</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => (
              <tr key={row.key} data-nested={row.nested || undefined}>
                <th scope="row">{row.label}</th>
                {anyOffered && (
                  <td className="num">
                    {row.offered ? row.offered.toLocaleString("en-IN") : "—"}
                    {row.pct != null && (
                      <span className="kv-note cat-pct">{row.pct.toFixed(1)}%</span>
                    )}
                  </td>
                )}
                <td className="num">{row.bid ? row.bid.toLocaleString("en-IN") : "—"}</td>
                {anyApplications && (
                  <td className="num">
                    {counts[row.key]
                      ? `${counts[row.key].estimated ? "≤ " : ""}${counts[row.key].count.toLocaleString("en-IN")}`
                      : "—"}
                  </td>
                )}
                {anyDemand && <td className="num">{croreText(demandCrore(ipo, row))}</td>}
                <td className="num">{row.times != null ? `${row.times}x` : "—"}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <p className="subtitle table-foot">
        {/* Which book, then when. An issue on both exchanges has two
            different right answers for "how many shares were bid", and a
            table that does not say which one it is showing invites the
            reader to compare it against the other.

            A row written before the scraper began recording `scope` has no
            answer here, and the first version of this defaulted such rows to
            "across NSE and BSE" — which was wrong for every one of them,
            since the code that wrote them read NSE alone. Absent means
            unknown, and unknown says nothing. */}
        Bids received
        {scope === "nse" ? (
          <>
            {" "}
            <strong>on NSE</strong>
          </>
        ) : scope === "all" ? (
          <>
            {" "}
            <strong>across NSE and BSE</strong>
          </>
        ) : null}
        {stamp ? (
          <>
            , as at <strong>{stamp}</strong>
          </>
        ) : null}
        . The two NII rows are parts of the NII total above them, not
        additions to it.{anyDemand && " Demand is the shares bid for at the top of the band."}
        {anyEstimated &&
          " Applications marked ≤ are the most there could be — the shares bid divided by the smallest application in that category. Anyone who bid more makes the real count lower."}
      </p>
    </>
  );
}

/**
 * Company and issue detail collected by the scraper.
 *
 * NSE first: it carries every mechanic here — issue type, discount, UPI
 * cut-off, the prospectus link. What it does NOT carry is what the business
 * actually is, so the description, sector and promoters come from the
 * fallback source and only fill gaps NSE leaves.
 *
 * Renders nothing at all when the blob is empty, rather than an empty card.
 */
const KPI_LABELS = {
  roe: "ROE",
  roce: "ROCE",
  ronw: "RoNW",
  debt_equity: "Debt / Equity",
  pat_margin: "PAT margin",
  ebitda_margin: "EBITDA margin",
  price_to_book: "Price to book",
};

/** A KPI figure with its unit; "Negative" for the source's -ve marker. */
function kpiText(value, unit) {
  if (value === "negative") return "Negative";
  if (typeof value !== "number" || !Number.isFinite(value)) return "—";
  const text = value.toLocaleString("en-IN", { maximumFractionDigits: 2 });
  return unit === "%" ? `${text}%` : unit === "x" ? `${text}x` : text;
}

function kpiClass(value) {
  return value === "negative" || (typeof value === "number" && value < 0)
    ? "num kpi-neg"
    : "num";
}

/**
 * The issuer's KPIs as its RHP states them, the valuation before and after
 * the issue, and the listed peers it compares itself with. All of it is
 * the company's own disclosure, republished — not a rating of ours.
 */
function KeyIndicators({ ipo }) {
  const kpis = ipo.details?.kpis;
  const peers = (ipo.details?.peers || []).filter((p) => p && p.name);
  const rows = kpis?.rows || [];
  const valuation = kpis?.valuation || {};
  const periods = kpis?.periods || [];
  const pairs = [
    ["EPS (₹)", valuation.eps, ""],
    ["P/E", valuation.pe, "x"],
    ["Promoter holding", valuation.promoter_holding, "%"],
  ].filter(([, pair]) => Array.isArray(pair) && pair.some((v) => v != null));
  if (!rows.length && !pairs.length && !valuation.market_cap_cr && peers.length < 2) {
    return null;
  }

  return (
    <section className="card card-wide">
      <h2>Key indicators</h2>
      <div className="hist-layout">
        {rows.length > 0 && (
          <div className="table-scroll">
            <table className="hist kpi-table">
              <thead>
                <tr>
                  <th scope="col">KPI</th>
                  {periods.map((p) => (
                    <th scope="col" className="num" key={p}>
                      {p}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {rows.map((row) => (
                  <tr key={row.key}>
                    <th scope="row">{KPI_LABELS[row.key] || row.key}</th>
                    {periods.map((p, i) => (
                      <td className={kpiClass(row.values?.[i])} key={p}>
                        {kpiText(row.values?.[i], row.unit)}
                      </td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
        {(pairs.length > 0 || valuation.market_cap_cr) && (
          <div className="table-scroll">
            <table className="hist kpi-table">
              <thead>
                <tr>
                  <th scope="col">Valuation</th>
                  <th scope="col" className="num">Pre-issue</th>
                  <th scope="col" className="num">Post-issue</th>
                </tr>
              </thead>
              <tbody>
                {pairs.map(([label, pair, unit]) => (
                  <tr key={label}>
                    <th scope="row">{label}</th>
                    <td className={kpiClass(pair[0])}>{kpiText(pair[0], unit)}</td>
                    <td className={kpiClass(pair[1])}>{kpiText(pair[1], unit)}</td>
                  </tr>
                ))}
                {valuation.market_cap_cr ? (
                  <tr>
                    <th scope="row">Market cap</th>
                    <td className="num" colSpan={2}>
                      {croreText(valuation.market_cap_cr)}
                    </td>
                  </tr>
                ) : null}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {peers.length >= 2 && (
        <>
          <p className="subtitle sub-hist-caption">Listed peers, from the RHP</p>
          <div className="table-scroll">
            <table className="hist kpi-table peer-table">
              <thead>
                <tr>
                  <th scope="col">Company</th>
                  <th scope="col" className="num">EPS</th>
                  <th scope="col" className="num">NAV</th>
                  <th scope="col" className="num">P/E</th>
                  <th scope="col" className="num">RoNW</th>
                </tr>
              </thead>
              <tbody>
                {peers.map((peer) => (
                  <tr key={peer.name} data-subject={peer.subject || undefined}>
                    <th scope="row">
                      {peer.name}
                      {peer.subject && <span className="kv-note peer-tag">This IPO</span>}
                      {peer.basis && <span className="kv-note peer-basis">{peer.basis}</span>}
                    </th>
                    <td className={kpiClass(peer.eps_basic)}>{kpiText(peer.eps_basic, "")}</td>
                    <td className="num">{kpiText(peer.nav, "")}</td>
                    <td className={kpiClass(peer.pe)}>{kpiText(peer.pe, "x")}</td>
                    <td className={kpiClass(peer.ronw)}>{kpiText(peer.ronw, "%")}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </>
      )}
      <p className="subtitle table-foot">
        As the company states them in its offer document. KPIs are for the
        periods shown; pre-issue P/E uses the latest full-year earnings,
        post-issue P/E the annualised latest period. These are the issuer&apos;s
        own figures, not a rating.
      </p>
    </section>
  );
}

function IssueDetails({ ipo }) {
  const details = ipo.details || {};
  const issueRows = ISSUE_DETAIL_ROWS.filter(([key]) => details[key]);
  const documents = documentsFor(ipo);

  const ladder = lotLadder(ipo).length >= 2;
  if (!details.objects && !issueRows.length && !documents.length && !ladder) return null;

  return (
    <section className="card card-wide">
      {/* Not "Issue Details" — that heading is already on this page, on the
          card carrying the price band and lot size. Two identical headings
          on one document help nobody and read as a duplicate to a crawler. */}
      <h2>Offer details</h2>

      {details.objects && (
        <>
          <p className="subtitle sub-hist-caption">Objects of the issue</p>
          <p className="about-text">{details.objects}</p>
        </>
      )}

      <LotLadder ipo={ipo} />

      {issueRows.length > 0 && (
        <>
          <p className="subtitle sub-hist-caption">Issue mechanics</p>
          <dl className="detail-grid">
            {issueRows.map(([key, label]) => (
              <KV key={key} label={label}>
                <span className="kv-note">{details[key]}</span>
              </KV>
            ))}
          </dl>
        </>
      )}

      {(details.registrar_address || details.registrar_contact) && (
        <>
          <p className="subtitle sub-hist-caption">Registrar</p>
          <dl className="detail-grid">
            {ipo.registrar && <KV label="Name">{ipo.registrar}</KV>}
            {details.registrar_address && (
              <KV label="Address">
                <span className="kv-note">{details.registrar_address}</span>
              </KV>
            )}
            {details.registrar_contact && (
              <KV label="Contact">
                <span className="kv-note">{details.registrar_contact}</span>
              </KV>
            )}
          </dl>
        </>
      )}

      {documents.length > 0 && (
        <>
          <p className="subtitle sub-hist-caption">Documents</p>
          <ul className="doc-list">
            {documents.map((doc) => (
              <li key={doc.kind}>
                {/* Our own route, not NSE's URL: it takes the PDF out of the
                    ZIP NSE serves, so this opens a document instead of
                    downloading an archive a phone cannot open. If anything
                    about that fails it redirects to the ZIP, which is where
                    this link used to go.

                    nofollow because robots.txt now disallows /api/: a
                    followed link to a blocked URL is a crawl request Google
                    is told to refuse, five times over on every IPO page. */}
                <a
                  className="doc-link"
                  href={`/api/doc/${ipo.slug}/${doc.kind}`}
                  target="_blank"
                  rel="nofollow noopener noreferrer"
                >
                  <span className="doc-icon" aria-hidden="true">
                    <svg viewBox="0 0 24 24" width="17" height="17" fill="none">
                      <path
                        d="M14 3v5h5M14 3H7a1 1 0 0 0-1 1v16a1 1 0 0 0 1 1h10a1 1 0 0 0 1-1V8l-4-5Z"
                        stroke="currentColor"
                        strokeWidth="1.7"
                        strokeLinejoin="round"
                      />
                      <path
                        d="M9 13h6M9 16.5h4"
                        stroke="currentColor"
                        strokeWidth="1.7"
                        strokeLinecap="round"
                      />
                    </svg>
                  </span>
                  <span className="doc-text">
                    <span className="doc-label">{doc.label}</span>
                    <span className="doc-note">{doc.note}</span>
                  </span>
                  <span className="doc-open">PDF</span>
                </a>
              </li>
            ))}
          </ul>
          <p className="doc-source">
            Published by NSE as ZIP archives; opened here as the PDF inside.
          </p>
        </>
      )}

      <p className="subtitle sub-hist-caption">
        Collected from NSE and public sources. Always confirm against the
        prospectus before applying.
      </p>
    </section>
  );
}

function SubscriptionBar({ label, value }) {
  if (value == null) return null;
  const amount = Number(value);
  // No minimum width: a floor would draw a sliver of progress for a category
  // that has taken no bids at all, contradicting the 0.00x printed beside it.
  const pct = Math.min(100, (amount / SUBSCRIPTION_FULL_SCALE) * 100);
  return (
    <div className="sub-row">
      <div className="sub-head">
        <span>{label}</span>
        <strong>{times(value)}</strong>
      </div>
      <div className="sub-track">
        <div
          className="sub-fill"
          data-over={amount >= 1}
          style={{ "--fill": `${pct}%` }}
        />
      </div>
    </div>
  );
}

function Timeline({ ipo }) {
  // IST, not the server's UTC date — otherwise every milestone stays
  // unmarked for the first 5.5 hours of each Indian day.
  const today = istToday();
  const steps = [
    ["Open", ipo.open_date],
    ["Close", ipo.close_date],
    ["Allotment", ipo.allotment_date],
    ["Refunds", ipo.refund_date],
    ["Demat credit", ipo.demat_date],
    ["Listing", ipo.listing_date],
  ].filter(([, date]) => date);

  if (!steps.length) {
    return <p className="subtitle subtitle-flush">Dates not announced yet.</p>;
  }

  return (
    <div className="timeline">
      {steps.map(([label, date]) => (
        <div className="tl-item" key={label} data-done={date <= today}>
          <div className="tl-label">{label}</div>
          <div className="tl-date">{fmtDate(date, true)}</div>
        </div>
      ))}
    </div>
  );
}

/**
 * Question/answer pairs built from the IPO's own data.
 *
 * Rendered visibly on the page AND emitted as FAQPage structured data — the
 * two must always match, so they are generated here once.
 */
function buildFaq(ipo, hideGmp = false) {
  const items = [
    !hideGmp && {
      question: `What is the GMP of ${ipo.name} IPO today?`,
      answer:
        ipo.gmp != null
          ? `The latest grey market premium for ${ipo.name} IPO is ₹${ipo.gmp}. GMP is unofficial and indicative only — it is not a guarantee of listing price.`
          : `No grey market premium has been recorded for ${ipo.name} IPO yet.`,
    },
    {
      question: `What is the price band of ${ipo.name} IPO?`,
      answer: `The price band is ${priceBand(ipo)}${
        ipo.lot_size
          ? `, with a lot size of ${ipo.lot_size} shares`
          : ""
      }${
        ipo.min_investment
          ? `. The minimum investment is ${inr(ipo.min_investment)}`
          : ""
      }.`,
    },
    {
      question: `When does ${ipo.name} IPO open and close?`,
      answer: `The issue opens on ${fmtDate(
        ipo.open_date,
        true
      )} and closes on ${fmtDate(ipo.close_date, true)}${
        ipo.listing_date
          ? `. Listing is expected on ${fmtDate(ipo.listing_date, true)}`
          : ""
      }.`,
    },
  ];

  if (ipo.registrar) {
    items.push({
      question: `Who is the registrar for ${ipo.name} IPO?`,
      answer: `${ipo.registrar} is the registrar. Allotment status can be checked on the registrar's website once allotment is finalised.`,
    });
  }

  return items.filter(Boolean);
}

/**
 * What actually gets forwarded.
 *
 * Written as lines rather than a paragraph because it is read in a chat
 * window, and skipped entirely where a figure is missing — "GMP —" in a
 * WhatsApp message is worse than one line fewer.
 */
function shareSummary(ipo, hideGmp = false) {
  const lines = [`${ipo.name} IPO`];

  if (!hideGmp && ipo.gmp != null) {
    const pct = gmpPercent(ipo);
    const est = ipo.estimated_listing != null ? ` → ₹${ipo.estimated_listing}` : "";
    const move = pct != null ? ` (${pct > 0 ? "+" : ""}${pct.toFixed(1)}%)` : "";
    lines.push(`GMP ₹${ipo.gmp}${est}${move}`);
  }

  const band = priceBand(ipo);
  if (band && band !== "—") lines.push(`Price band ${band}`);
  if (ipo.min_investment) lines.push(`Min investment ${inr(ipo.min_investment)}`);
  if (ipo.open_date || ipo.close_date) {
    lines.push(`${fmtDate(ipo.open_date)} – ${fmtDate(ipo.close_date)}`);
  }
  lines.push(`${ipo.board || "Mainboard"} · ${STATUS_LABEL[ipo.status] || ipo.status}`);
  return lines.join("\n");
}

export default async function IpoDetailPage({ params }) {
  const { slug } = await params;
  // The admin's IPO detail switch (/configuration): subscription, no GMP.
  const { ipoDetail: hideGmp } = await getDisplayConfig();
  const [ipo, gmpHistory, subscriptionHistory, allNews] = await Promise.all([
    getIpoBySlug(slug),
    hideGmp ? [] : getGmpHistory(slug),
    getSubscriptionHistory(slug),
    // Our own articles; matchNews below keeps the ones about this IPO.
    getNews(),
  ]);
  if (!ipo) notFound();

  const manual = ipo.manual || {};
  // Hand-written content always wins over anything scraped.
  const details = ipo.details || {};
  const about = scrubProse(manual.about || details.about);
  const strengths = scrubList(
    Array.isArray(manual.strengths) && manual.strengths.length
      ? manual.strengths
      : details.strengths
  );
  // Same rule as strengths: hand-written wins, scraped fills the gap. The
  // source publishes risks for some issues and not others, so this section
  // simply does not appear when neither has any.
  const risks = scrubList(
    Array.isArray(manual.risks) && manual.risks.length
      ? manual.risks
      : details.risks
  );
  // Only stories about this company: the ones the writer linked to it, or
  // that name it. Most coverage is about other issues, and showing it here
  // would be worse than showing nothing.
  const news = matchNews(allNews, ipo);

  // The same Q&A drives both the visible FAQ section and the JSON-LD.
  // Google requires structured-data content to be visible on the page, so
  // markup describing answers the reader cannot see would be a violation.
  const faq = buildFaq(ipo, hideGmp);

  // One reading of the subscription for the whole page (lib/subscription.js).
  const sub = subscriptionView(ipo);
  const subFresh = freshness(ipo, sub);

  // The page had a breadcrumb and an FAQ and no subject: nothing said what
  // this document is ABOUT, so the strongest entity signal on the site's
  // money pages was absent. The issuing company is modelled here as the
  // thing the page describes, the site as its publisher, and the scraper's
  // own stamp as dateModified — which is the claim the page makes in words
  // at the top and made nowhere a machine could read.
  const jsonLd = [
    {
      "@context": "https://schema.org",
      "@type": "WebPage",
      "@id": `${SITE.url}/ipo/${ipo.slug}#webpage`,
      url: `${SITE.url}/ipo/${ipo.slug}`,
      name: `${ipo.short_name || ipo.name} IPO`,
      isPartOf: { "@id": `${SITE.url}/#website` },
      publisher: { "@id": `${SITE.url}/#organization` },
      inLanguage: "en-IN",
      ...(ipo.updated_at
        ? { dateModified: new Date(ipo.updated_at).toISOString() }
        : {}),
      about: {
        "@type": "Corporation",
        name: ipo.name,
        ...(about ? { description: about.slice(0, 400) } : {}),
        ...(ipo.symbol ? { tickerSymbol: ipo.symbol } : {}),
        ...(details.sector ? { industry: details.sector } : {}),
        ...(details.incorporated
          ? { foundingDate: String(details.incorporated) }
          : {}),
      },
    },
    // Each node in a bare array is its own document and needs its own
    // context; without it Search Console reported both as invalid.
    { "@context": "https://schema.org", ...organizationLd() },
    { "@context": "https://schema.org", ...webSiteLd() },
    {
      "@context": "https://schema.org",
      "@type": "BreadcrumbList",
      itemListElement: [
        {
          "@type": "ListItem",
          position: 1,
          name: "IPOs",
          item: `${SITE.url}/ipo`,
        },
        {
          "@type": "ListItem",
          position: 2,
          name: `${ipo.name} IPO`,
          item: `${SITE.url}/ipo/${ipo.slug}`,
        },
      ],
    },
    {
      "@context": "https://schema.org",
      "@type": "FAQPage",
      mainEntity: faq.map(({ question, answer }) => ({
        "@type": "Question",
        name: question,
        acceptedAnswer: { "@type": "Answer", text: answer },
      })),
    },
  ];

  return (
    <>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: safeJsonLd(jsonLd) }}
      />

      <div className="container">
      <Link href="/ipo" className="back-link">
        ← All IPOs
      </Link>

      <section className="detail-head">
        <div className="detail-badges">
          <StatusBadge status={ipo.status} />
          <BoardBadge board={ipo.board} />
          {ipo.symbol && <span className="badge badge-board">{ipo.symbol}</span>}
        </div>
        <div className="detail-title-row">
          <h1 className="detail-title">{ipo.name} IPO</h1>
          {/* A summary, not a bare link: a URL alone in a group chat tells
              nobody whether it is worth opening. */}
          <ShareButton
            title={`${ipo.name} IPO`}
            summary={shareSummary(ipo, hideGmp)}
            url={`${SITE.url}/ipo/${ipo.slug}`}
          />
        </div>
        <p className="subtitle subtitle-flush">
          {fmtDate(ipo.open_date, true)} – {fmtDate(ipo.close_date, true)}
        </p>
        {ipo.details?.coverage?.source === "secondary" && (
          <p className="note-box" role="note">
            <strong>BSE SME issue · secondary source.</strong> The dates,
            price and lot size on this page are taken from a public IPO
            listing, not from the exchange, because BSE does not make its
            issue data available to us. Check the offer document before
            relying on any of them.
          </p>
        )}
        <AdminIpoHide slug={ipo.slug} name={ipo.short_name || ipo.name} />

        <Reveal className="hero-stats-detail" count>
          {hideGmp ? (
            <Stat label={sub.scope ? `Subscription (${SCOPE_LABEL[sub.scope]})` : "Subscription"}>
              {times(sub.total)}
            </Stat>
          ) : (
            <div className="stat-gmp">
              <Stat label="GMP">
                <GmpValue ipo={ipo} showPercent />
              </Stat>
            </div>
          )}
          <Stat label="Price Band">{priceBand(ipo)}</Stat>
          {/* Next to the band because both describe the offer rather than
              what one application costs. */}
          <Stat label="Issue Size">{fmtIssueSize(ipo)}</Stat>
          <Stat label="Lot Size">{ipo.lot_size ?? "—"}</Stat>
          {/* The lot count is on the figure itself. On the SME board the
              minimum is two lots, and a number two and a half times the one
              beside it reads as an error until it says why. */}
          <Stat label="Min Investment" note={minLotsLabel(ipo)}>
            {inr(ipo.min_investment)}
          </Stat>
          {ipo.listing_price != null ? (
            <Stat label="Listed At">
              <ListingResult ipo={ipo} />
            </Stat>
          ) : hideGmp ? null : (
            // Band + GMP, so it goes with the GMP.
            <Stat label="Est. Listing">{inr(ipo.estimated_listing)}</Stat>
          )}
        </Reveal>
      </section>

      <div className="grid">
        {/* Once it trades there is a real price, quoted all day, and it is
            the first thing anyone opening a listed issue came for — so it
            leads the page, ahead of the band and lot size the offer is over
            and the premium history the market has already answered. It sits
            outside the cluster below because it wants the full width, not a
            column shared with a short list of facts. */}
        {ipo.status === "listed" && ipo.symbol && (
          <section className="card card-wide">
            <h2>Share Price</h2>
            {/* Live from NSE through our server, with the daily candles from
                our own records as the second view and the fallback. The
                daily bars are computed here, on the server, so the client
                component ships the numbers and not the derivation. */}
            <LiveChart symbol={ipo.symbol} name={ipo.name} daily={dailyBars(ipo)} />
            <Credit label="Price data:" sources={CREDITS.nse} />
          </section>
        )}

        {/* Two short KV cards that read side by side on a wide screen and
            stack on a phone. Inside a cluster rather than loose in the grid:
            a cluster divides only the space it is given, so a missing card
            widens its neighbour instead of leaving a hole. */}
        <div className="grid-cluster">
        <section className="card">
          <h2>Issue Details</h2>
          <dl>
            <KV label="Price Band">{priceBand(ipo)}</KV>
            <KV label="Lot Size">
              {ipo.lot_size ? `${ipo.lot_size} shares` : "—"}
            </KV>
            <KV label="Min Investment">
              {inr(ipo.min_investment)}
              {minLotsLabel(ipo) ? (
                <span className="kv-note kv-note-inline"> ({minLotsLabel(ipo)})</span>
              ) : null}
            </KV>
            <KV label="Face Value">{inr(ipo.face_value)}</KV>
            <IssueSplit split={(ipo.details || {}).issue_split} />
            {Array.isArray((ipo.details || {}).exchanges) && (
              <KV label="Listing At">
                {(ipo.details || {}).exchanges.join(" · ")}
              </KV>
            )}
            <KV label="Issue Size">
              <span className="kv-note">
                {ipo.issue_size || "—"}
              </span>
            </KV>
            <KV label="Registrar">
              {ipo.registrar_url ? (
                <a href={ipo.registrar_url} target="_blank" rel="noopener noreferrer">
                  {ipo.registrar || "Check allotment"} ↗
                </a>
              ) : (
                ipo.registrar || "—"
              )}
            </KV>
          </dl>
        </section>

        <section className="card">
          <h2>Timetable</h2>
          <Timeline ipo={ipo} />
        </section>
        </div>

        {!hideGmp && (
          <section className="card card-wide">
            <h2>GMP History</h2>
            <GmpHistory history={gmpHistory} ipo={ipo} />
            <Credit label="GMP as reported by" sources={CREDITS.gmp} />
          </section>
        )}

        <section className="card card-wide">
          <h2>Subscription</h2>
          {/* Gate on ANY figure being present. Category-wise numbers often
              arrive before the total, and gating on the total alone would
              hide QIB/NII/Retail data we already have. */}
          {ipo.details?.coverage?.source === "secondary" ? (
            <p className="subtitle subtitle-flush">
              This issue is offered on BSE&apos;s SME platform only. We do not
              have an exchange subscription feed for BSE, so no subscription
              figure is shown rather than one borrowed from a third party.
            </p>
          ) : !sub.any ? (
            <p className="subtitle subtitle-flush">
              Subscription figures appear once bidding opens.
            </p>
          ) : (
            <>
              <SubscriptionSource view={sub} fresh={subFresh} />
              <Reveal className="sub-bars" count>
              <SubscriptionBar label="QIB" value={sub.qib} />
              <SubscriptionBar label="NII / HNI" value={sub.nii} />
              <SubscriptionBar label="Retail" value={sub.retail} />
              <SubscriptionBar label="Employee" value={sub.emp} />
              <SubscriptionBar label="Total" value={sub.total} />
              </Reveal>
              {/* There are two different reasons the bars can be bare. On an
                  SME issue NSE publishes the bids category by category and
                  puts a zero against every reservation, so the split is
                  right there and only the multiple is unobtainable; on
                  others it has published the headline and nothing else. */}
              {sub.total != null &&
                [sub.qib, sub.nii, sub.retail, sub.emp].every((value) => value == null) && (
                  <p className="subtitle subtitle-flush">
                    {categoryRows(details).some((row) => row.bid != null)
                      ? "NSE publishes what each category bid for on this issue but not how many shares were reserved for it, so the bids below stand without a multiple against them."
                      : "NSE has published the overall figure but not the category-wise split for this issue yet."}
                  </p>
                )}
              {sub.total == null && (
                <p className="subtitle subtitle-flush">
                  No overall figure is shown: the exchange&apos;s book does not
                  give every category&apos;s reserved shares, and a total
                  worked out from part of the issue would overstate it.
                </p>
              )}
            </>
          )}
          <AllotmentOutlook ipo={ipo} view={sub} fresh={subFresh} />
          <CategoryBook ipo={ipo} />
          <SubscriptionHistory history={subscriptionHistory} />
        </section>

        {/* One slot per IPO page, between two cards, full width so it is not
            mistaken for one of them. Nothing clickable of ours touches it. */}
        <div className="card-wide">
          <AdSlot placement="detail" />
        </div>

        {/* Straight after the demand, because they answer the question the
            demand raises. Subscription says how many people want the issue;
            the accounts say what they are buying. Between them sat the
            description, the strengths, the risks and the lead managers —
            four cards of prose separating a number from the thing that
            justifies it. */}
        {details.financials ? (
          <section className="card card-wide">
            <h2>Financials</h2>
            <Financials financials={details.financials} />
          </section>
        ) : (
          manual.financials &&
          typeof manual.financials === "object" && (
            <section className="card">
              <h2>Financials</h2>
              <dl>
                {Object.entries(manual.financials).map(([key, value]) => (
                  <KV key={key} label={key}>
                    {String(value)}
                  </KV>
                ))}
              </dl>
            </section>
          )
        )}

        <KeyIndicators ipo={ipo} />

        {about && (
          <section className="card card-wide about-card">
            <h2>About {ipo.short_name || ipo.name}</h2>

            {/* The sector sits under the heading as a label rather than as a
                row in the table below, because it is the one fact that frames
                everything the paragraph then says. */}
            {details.sector && (
              <p className="about-tags">
                <span className="about-tag">{details.sector}</span>
                {details.incorporated && (
                  <span className="about-tag about-tag-quiet">
                    Incorporated {details.incorporated}
                  </span>
                )}
              </p>
            )}

            {/* Two columns on a wide screen: the description keeps a line
                length worth reading, and the promoter facts fill the width it
                does not use. Capped and alone, the paragraph left a third of
                the card empty beside it while everything else ran full width,
                which read as an indent rather than a measure. */}
            {/* Only split when there is something to put in the second
                column. With no promoter detail the grid would reserve a
                third of the card for nothing. */}
            <div
              className={
                details.promoters ||
                details.promoter_holding_pre ||
                details.promoter_holding_post
                  ? "about-split"
                  : undefined
              }
            >
              <p className="about-text about-prose">{about}</p>

              {(details.promoters ||
                details.promoter_holding_pre ||
                details.promoter_holding_post) && (
                <dl className="detail-grid about-meta">
                  {details.promoters && (
                    <KV label="Promoters">{details.promoters}</KV>
                  )}
                  {details.promoter_holding_pre && (
                    <KV label="Promoter holding (pre-issue)">
                      {details.promoter_holding_pre}
                    </KV>
                  )}
                  {details.promoter_holding_post && (
                    <KV label="Promoter holding (post-issue)">
                      {details.promoter_holding_post}
                    </KV>
                  )}
                </dl>
              )}
            </div>

            {/* Said out loud, because a reader deserves to know whose
                description of the company they are reading. */}
            <p className="subtitle sub-hist-caption">
              As published in the company's own offer documents.
            </p>
          </section>
        )}

        {/* Three short lists, any of which may be absent: the source does not
            publish risks for every issue. Auto-fitting them together means
            whichever exist divide the row between them. */}
        <div className="grid-cluster">
        {Array.isArray(strengths) && strengths.length > 0 && (
          <section className="card">
            <h2>Strengths</h2>
            <ul className="list">
              {strengths.map((item, i) => (
                <li key={i}>{item}</li>
              ))}
            </ul>
            {!(Array.isArray(manual.strengths) && manual.strengths.length) && (
              <p className="subtitle sub-hist-caption">
                As stated by the company in its prospectus — not our assessment.
              </p>
            )}
            {/* Strengths render on 17 of 25 issues and risks on none: the
                source publishes the company's competitive strengths and not
                its risk factors. Printing one half of a prospectus argument
                and staying silent about the other is the wrong shape for a
                page people read before committing money, so where the other
                half is missing the page says where to find it rather than
                leaving the omission to be noticed. */}
            {!(Array.isArray(risks) && risks.length > 0) && (
              <p className="subtitle sub-hist-caption">
                <strong>The company&apos;s own risk factors are not shown
                here.</strong>{" "}
                {documentUrl(ipo, "rhp") ? (
                  <>
                    They run to dozens of pages in the{" "}
                    <a href={`/api/doc/${ipo.slug}/rhp`} rel="nofollow">
                      Red Herring Prospectus
                    </a>
                    , under &ldquo;Risk Factors&rdquo;, and are worth the read
                    before applying.
                  </>
                ) : (
                  <>
                    They are set out under &ldquo;Risk Factors&rdquo; in the
                    company&apos;s prospectus.
                  </>
                )}
              </p>
            )}
          </section>
        )}

        {Array.isArray(risks) && risks.length > 0 && (
          <section className="card">
            <h2>Risks</h2>
            <ul className="list">
              {risks.map((item, i) => (
                <li key={i}>{item}</li>
              ))}
            </ul>
            {!(Array.isArray(manual.risks) && manual.risks.length) && (
              <p className="subtitle sub-hist-caption">
                As stated by the company in its prospectus — not our assessment.
              </p>
            )}
          </section>
        )}
        {Array.isArray(ipo.lead_managers) && ipo.lead_managers.length > 0 && (
          <section className="card">
            <h2>Lead Managers</h2>
            <ul className="list">
              {ipo.lead_managers.map((item, i) => (
                <li key={i}>{item}</li>
              ))}
            </ul>
          </section>
        )}
        </div>

        {/* Mechanics last: they matter at the moment of applying, not while
            deciding, so the business comes first and the UPI cut-off after. */}
        <IssueDetails ipo={ipo} />

      </div>

        {news.length > 0 && (
          <section className="card card-wide news-card">
            <h2>In the news</h2>
            {/* Two, not six, and no match count beside the heading. This now
                sits at the end of a long page: it is context rather than the
                reason anyone came, and the News tab has the rest. */}
            <NewsList articles={news} limit={2} />
            <p className="subtitle sub-hist-caption">
              Written by {NEWS.author}. Not investment advice.{" "}
              <Link href="/news">More IPO news</Link>
            </p>
          </section>
        )}

      {/* Visible counterpart of the FAQPage structured data above. */}
      <section className="card faq">
        <h2>Frequently Asked Questions</h2>
        {faq.map(({ question, answer }) => (
          <details key={question} className="faq-item">
            <summary>{question}</summary>
            <p>{answer}</p>
          </details>
        ))}
      </section>
      </div>
    </>
  );
}
