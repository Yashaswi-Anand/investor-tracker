import Link from "next/link";

import { NEWS, SITE } from "../../lib/config";

/**
 * Editorial standards.
 *
 * WHY THIS PAGE EXISTS. Google grades a finance site under YMYL, where its
 * raters are told to establish who is accountable for the information and
 * how it is produced. This site had none of that: the data was good and the
 * publisher was anonymous. /about tells the story in prose; this is the
 * policy, in the register a rater and a reader both expect — what is
 * checked, what is not, who pays for it, and what happens when something is
 * wrong.
 *
 * It also gives the Organization schema somewhere to point. schema.org has
 * publishingPrinciples, correctionsPolicy and ownershipFundingInfo, all of
 * which take a URL, and all of which were empty because there was no
 * document to name.
 *
 * Everything below is a commitment that can be checked against the site.
 * Nothing here claims an editorial board, a review process or a team, none
 * of which exist — a policy that overstates is worse than none, because the
 * first reader who tests it stops believing the figures too.
 */

export const revalidate = 600;

export const metadata = {
  title: "Editorial Standards — How This IPO Data Is Sourced and Corrected",
  description:
    "How IPO Investor collects IPO data, what is checked and what is not, who publishes it, how it is funded, and how to get an error corrected. The accountability policy behind every figure on this site.",
  alternates: { canonical: "/editorial" },
  robots: { index: true, follow: true },
};

export default function EditorialPage() {
  return (
    <div className="container page-pad">
      <article className="card page-card">
        <h1>Editorial standards</h1>
        <p className="subtitle">
          What this site checks, what it does not, and who answers for it.
        </p>

        <h2>Who publishes this</h2>
        <p>
          {SITE.name} is published by <strong>{SITE.owner}</strong>. It is
          maintained by one person, not a newsroom, and this page does not
          pretend otherwise — there is no editorial board, no panel of
          analysts and no review committee. What there is instead is a narrow
          scope, named sources, and a correction route that works.
        </p>
        {SITE.contactEmail && (
          <p>
            Everything here is answerable at{" "}
            <a href={`mailto:${SITE.contactEmail}`}>{SITE.contactEmail}</a>, and
            that address is read.
          </p>
        )}

        <h2>How the figures are produced</h2>
        <p>
          The figures on this site come from the sources named below and are
          refreshed every two hours. Pages are rendered on each request, so
          what you see is the latest update rather than a snapshot baked into
          a build. Every IPO page carries the time of that update, in IST, so the
          freshness is checkable rather than asserted.
        </p>
        <dl className="detail-grid">
          <div>
            <dt>Issue mechanics</dt>
            <dd>
              The National Stock Exchange — dates, price band, lot size, issue
              size, registrar and the offer documents. Where anything on this
              site disagrees with NSE, NSE is right.
            </dd>
          </div>
          <div>
            <dt>Subscription</dt>
            <dd>
              NSE publishes two books for an issue: its own, and NSE and
              BSE combined. Every figure here comes from one of them and says
              which, with the exchange&apos;s own time on it. The total is
              always shares bid divided by shares offered; category multiples
              are never added together. A figure that is old while bidding is
              open is marked as not current, and the day-wise table is dated
              by the exchange&apos;s time, not by when we read it.
            </dd>
          </div>
          <div>
            <dt>BSE SME issues</dt>
            <dd>
              BSE does not make its issue data available to us, so issues
              offered only on its SME platform are listed from a public IPO
              listing instead. Those pages say so, show the issue&apos;s terms
              only, and carry no subscription figure. Coverage of BSE is
              therefore not exchange-verified and may be incomplete.
            </dd>
          </div>
          <div>
            <dt>Share price after listing</dt>
            <dd>
              NSE&apos;s last traded price during market hours, and their
              end-of-day bhavcopy for the daily candles.
            </dd>
          </div>
          <div>
            <dt>News</dt>
            <dd>
              Published as {NEWS.author}. Each article is drafted by an AI
              model from the facts of a published news report and exchange
              data, and is labelled AI-assisted. It is checked automatically
              before publication: no copied wording; every figure must match
              the report or the data; no grey market premium, predicted
              listing price or advice; and no second article about the same
              event. An article that fails is not published. One whose subject
              needs judgement is held until a person has read it. Articles
              are not otherwise reviewed by a person before publication.
              Each lists its sources, including the report it was drawn from
              and the offer document where we hold one.
            </dd>
          </div>
        </dl>

        <h2>What is checked, and what is not</h2>
        <ul className="policy-list">
          <li>
            <strong>Checked.</strong> Figures are parsed from the source rather
            than retyped, so a transcription error is not possible. Where two
            sources disagree, the more authoritative and more recent one wins
            and the page records which was used and when.
          </li>
          <li>
            <strong>Not checked.</strong> Nothing here is verified against the
            prospectus by a human before publication. A source that publishes a
            wrong figure will be republished wrong until it is corrected or
            reported.
          </li>
          <li>
            <strong>Never generated.</strong> No figure on this site is
            estimated, interpolated or filled in when a source is silent. An
            absent value is shown as absent, because a plausible number is
            worse than a gap on a page people act on.
          </li>
        </ul>

        <h2>What this site does not do</h2>
        <ul className="policy-list">
          <li>
            <strong>No recommendations.</strong> No apply/avoid verdict, no
            rating, no target price, anywhere. {SITE.owner} is not a
            SEBI-registered investment adviser, research analyst or broker, and
            nothing here is investment advice.
          </li>
          <li>
            <strong>No grey market premium, no listing predictions.</strong>{" "}
            The site does not publish GMP, an &quot;estimated listing
            price&quot; or an expected gain. SEBI has advised that these
            figures create misleading expectations (press release PR No.
            75/2026, 23 November 2026; advisory of 16 December 2026).
          </li>
          <li>
            <strong>No promise of allotment.</strong> Any allotment outlook
            shown while bidding is open is provisional arithmetic on the
            subscription at that moment. Only the registrar&apos;s result is a
            result.
          </li>
          <li>
            <strong>No paid placement.</strong> No issuer, registrar, broker or
            intermediary has paid for coverage, position or emphasis on this
            site, and none has been offered the opportunity. Ordering is by
            date and status, never by arrangement.
          </li>
          <li>
            <strong>No allotment lookup through us.</strong> Only the registrar
            knows. Where one answers a browser directly — KFin does — the{" "}
            <Link href="/allotment">allotment page</Link> asks it from yours,
            so the lookup itself never passes through this site; where the
            registrar answers only on its own page, the page routes you to the registrar
            rather than working around it. A PAN you save is a separate
            matter, and the <Link href="/privacy">privacy policy</Link> covers
            it.
          </li>
        </ul>

        <h2 id="funding">How this is funded</h2>
        <p>
          By advertising, or by nothing. There is no subscription, no paywall,
          no affiliate link to a broker, and no commission on any application
          made after reading this site. If display advertising is running, it
          is disclosed in the{" "}
          <Link href="/privacy">privacy policy</Link>, and advertisers have no
          influence over what appears here or in what order.
        </p>

        <h2 id="corrections">Corrections</h2>
        <p>
          Data collected automatically goes wrong — a band published late, a
          figure a source got wrong, a date that moved. If a figure here does
          not match the exchange or the prospectus,{" "}
          <Link href="/contact">tell us</Link> and it will be fixed.
        </p>
        <p>
          Most errors are fixed at the source and reach the site with the next
          update, within two hours. Where an error was visible
          long enough to have been acted on, the correction is noted on the
          page rather than made silently. Until a correction lands, the
          prospectus and the exchange are right and this site is not.
        </p>

        <h3>Corrections log</h3>
        <ul className="policy-list">
          <li>
            <strong>23 December 2026 — grey market premium withdrawn.</strong>{" "}
            From 17 December 2026 the figure shown as each issue&apos;s grey
            market premium was the issue price itself, after the source we
            read stopped publishing premiums. For 28 issues the site therefore
            showed an &quot;estimated listing&quot; of exactly double the
            price, and news articles repeated it as a 100% expected gain. Those
            figures were wrong. Grey market premium and listing estimates have
            been removed from the site and app altogether, and 41 articles
            that stated them have been withdrawn.
          </li>
          <li>
            <strong>23 December 2026 — subscription figures.</strong> Some
            pages showed a total from one exchange book above category figures
            from another (for example a 43.54x total above a 0.81x QIB
            figure), and the day-wise table could repeat one day&apos;s closing
            figure under the next day&apos;s date. Every figure now comes from
            a single book, labelled with its exchanges and the
            exchange&apos;s time.
          </li>
          <li>
            <strong>23 December 2026 — allotment wording.</strong> The page
            for an issue still open for bidding could say &quot;Every valid
            application should get shares&quot;. That was not a statement the
            site could make and it has been removed.
          </li>
          <li>
            <strong>23 December 2026 — BSE SME issues.</strong> Issues
            offered only on BSE&apos;s SME platform were missing from the site
            while its description said every SME IPO was covered. They are
            now listed from a secondary source and labelled; the description
            has been corrected.
          </li>
        </ul>

        <p className="back-row">
          <Link href="/about">← About this site</Link> ·{" "}
          <Link href="/contact">Contact</Link> ·{" "}
          <Link href="/privacy">Privacy Policy</Link> ·{" "}
          <Link href="/terms">Terms of Use</Link>
        </p>
      </article>
    </div>
  );
}
