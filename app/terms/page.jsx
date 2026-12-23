import Link from "next/link";
import { FEATURES, SITE } from "../../lib/config";

// The disclaimers here are not decoration. This site publishes grey market
// premium, which is an unregulated number, next to listing gains a reader may
// act on. If the site ever starts taking money, carrying ads, or making
// "apply / avoid" calls, have a lawyer read this page first — those change
// what it has to say.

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
  title: "Terms of Use",
  description: `Terms of use for ${SITE.name} — an independent IPO information service for India. Not investment advice.`,
  alternates: { canonical: "/terms" },
  robots: { index: true, follow: true },
};

const EFFECTIVE_DATE = "23 December 2026";

export default function TermsPage() {
  const host = SITE.url.replace("https://", "");
  return (
    <div className="container page-pad">
      <article className="card page-card">
        <h1>Terms of Use</h1>
        <p className="subtitle">
          {SITE.name} ({host}) · Effective {EFFECTIVE_DATE}
        </p>

        <h2>What this site is</h2>
        <p>
          {SITE.name} is an independent information service that collects
          publicly available details about Initial Public Offerings in India —
          Mainboard and SME — and presents them in one place. By using the site
          or the Android app you accept these terms. If you do not accept them,
          please do not use the service.
        </p>

        <h2>This is not investment advice</h2>
        <p>
          Nothing here is a recommendation to buy, sell, apply for or avoid any
          security. We are <strong>not</strong> a SEBI-registered investment
          adviser, research analyst, merchant banker or broker, and we have no
          relationship with any issuer, registrar, lead manager or exchange
          whose information appears on this site. We do not tell you what to
          apply for, and we publish no &quot;apply or avoid&quot; verdict.
        </p>
        <p>
          IPO investing carries risk, including the loss of capital. Decide for
          yourself, on the prospectus and your own circumstances, and consult a
          SEBI-registered adviser if you want advice.
        </p>

        <h2>Grey market premium is not published here</h2>
        <p>
          The grey market is an <strong>unofficial and unregulated</strong>{" "}
          market. No exchange, regulator or issuer publishes a grey market
          premium, a figure of that kind cannot be audited, and SEBI has
          advised that publishing it creates misleading expectations about
          listing prices and returns (press release PR No. 75/2026 of 23
          November 2026, and its advisory of 16 December 2026).
        </p>
        <p>
          This site published grey market premium and an &quot;estimated
          listing price&quot; until 23 December 2026. Both were removed on
          that date, from the website, the app and the news archive. From 17
          December 2026 the figures shown had also been wrong: the issue price
          was being recorded as the premium, which made every affected issue
          appear to promise a listing at double its price. If you saw such a
          figure here, it was an error and not a market reading.
        </p>
        <p>
          We do not publish any prediction of a listing price or gain, do not
          trade in the grey market, do not deal in &quot;subject to&quot;
          applications or Kostak rates, and have no connection to anyone who
          does.
        </p>

        <h2>Accuracy, and where the data comes from</h2>
        <p>
          IPO dates, price bands, lot sizes, subscription figures and issue
          details come from the National Stock Exchange of India. Timetable
          dates and registrar details come from the issuer&apos;s published
          prospectus timetable as republished by third parties. Listing prices
          come from NSE&apos;s daily bhavcopy archive.
        </p>
        <p>
          <strong>Coverage is not complete.</strong> BSE does not make its
          issue data available to us. Issues offered only on BSE&apos;s SME
          platform are therefore listed from a public third-party IPO listing
          rather than from the exchange, are marked as such on their pages,
          and carry no subscription figures. An issue missing from this site
          is not an issue that does not exist.
        </p>
        <p>
          <strong>Subscription figures are snapshots.</strong> Each is shown
          with the exchanges it covers — NSE and BSE combined, or NSE alone —
          and with the time the exchange stamped it. The two differ, sometimes
          widely, and a figure can be hours old; the page says so when it is.
          Any allotment outlook shown while bidding is open is provisional
          arithmetic on such a snapshot and is never a promise of allotment.
        </p>
        <p>
          The data is collected automatically and refreshed periodically, so it
          can be delayed, incomplete or wrong — a source can change its format,
          go down, or publish an error, and we will republish it. Scheduled
          dates such as allotment and listing are the issuer&apos;s stated
          plan, and plans move.
        </p>
        <p>
          <strong>News articles are AI-assisted.</strong> They are drafted by
          an AI model from a published news report and exchange data, checked
          automatically, and not individually reviewed by a person before
          publication. They can be wrong. Corrections are recorded on the
          article and in our{" "}
          <Link href="/editorial#corrections">corrections log</Link>.
        </p>
        <p>
          <strong>
            Before you apply, verify on NSE, BSE, the registrar&apos;s own
            website or the prospectus.
          </strong>{" "}
          Those are authoritative. This site is not.
        </p>

        <h2>No warranty</h2>
        <p>
          The service is provided &quot;as is&quot; and &quot;as
          available&quot;, without warranty of any kind, express or implied,
          including accuracy, completeness, timeliness, fitness for a
          particular purpose or uninterrupted availability. We may change,
          suspend or discontinue any part of it at any time without notice.
        </p>

        <h2>Limitation of liability</h2>
        <p>
          To the fullest extent permitted by law, we are not liable for any
          loss or damage — including trading or investment losses, lost
          profits, or losses arising from a missed date, a wrong figure, or the
          service being unavailable — resulting from your use of, or reliance
          on, anything published here.
        </p>

        <h2>Acceptable use</h2>
        <p>
          Please use the site normally. Do not attempt to disrupt it, break
          into it, or scrape it in a way that degrades service for others. Do
          not present our pages as your own or republish the data in bulk as a
          competing dataset. Reasonable personal use, linking to us, and
          quoting a figure with attribution are all fine.
        </p>

        <h2>The allotment page</h2>
        {!FEATURES.myPanTab && (
          <p>
            <strong>At present this page asks for no PAN.</strong> It names
            each issue&apos;s registrar and the steps to check on the
            registrar&apos;s own site. Checking from a saved PAN, described
            in the rest of this section, is switched off; a PAN saved earlier
            stays on your account until you remove it there.
          </p>
        )}
        <p>
          For issues whose registrar is KFin Technologies, that page asks KFin
          directly from your browser — the same request KFin&apos;s own page
          makes — and shows you what KFin answered. For every other registrar
          it cannot: they answer only on their own page, behind a CAPTCHA or a
          server that refuses requests from other sites, and we do not work
          around either. There the page hands you the right
          registrar with your PAN ready to paste, and keeps a note of what you
          found. KFin&apos;s answer and your notes are saved to your account so
          you do not have to check again.
        </p>
        <p>
          <strong>The registrar is the only authority on allotment.</strong>
          Anything shown on that page is a copy of what the registrar answered
          at the time, or your own record of what you saw on their site. It is not a confirmation, it is not evidence of an
          allotment, and it should never be relied on in place of the
          registrar&apos;s own answer or your demat statement. If the two
          disagree, the registrar is right.
        </p>
        <p>
          A PAN you save is stored against your account, readable only by you,
          and deleted when you remove it. Saving one requires signing in;
          signed out, nothing is kept. Enter only PANs you are entitled to use
          — your own, or those you are authorised to act for.
        </p>

        <h2>Third-party names and links</h2>
        <p>
          Company names, trademarks and logos mentioned here belong to their
          owners and are used only to identify the IPO being described. Their
          appearance implies no endorsement or affiliation in either direction.
          Links to other sites — exchanges, registrars, prospectus documents —
          are provided for convenience; we do not control them and are not
          responsible for their content.
        </p>

        <h2>Privacy</h2>
        <p>
          If you sign in and save a PAN, we hold it — which makes us a data
          fiduciary for it under the DPDP Act, with the duties that carries.
          What exactly is held, where, who can reach it and how to have it
          deleted is set out in our{" "}
          <Link href="/privacy">Privacy Policy</Link>. Browse without signing
          in and we receive nothing.
        </p>

        <h2>Advertising</h2>
        <p>
          Pages here may carry advertising served by Google. Those ads are
          chosen and delivered by Google, not selected, written or endorsed by
          us, and an advertiser appearing beside an issue implies nothing about
          that issue or about them. Anything an ad claims is between you and
          the advertiser.
        </p>
        <p>
          What advertising never does here is change the data. No figure on
          this site is placed, ordered, withheld or coloured by anyone paying
          for space, and no company can pay to appear, to rank higher, or to
          have its figures shown differently. Advertising is never loaded on
          the allotment, account or sign-in pages, and only loads elsewhere
          if you allow it.
        </p>

        <h2>Changes to these terms</h2>
        <p>
          These terms may be updated as the service changes. The effective date
          at the top will change with them, and continuing to use the site
          after that means you accept the revised terms.
        </p>

        <h2>Governing law</h2>
        <p>
          These terms are governed by the laws of India, and the courts of
          India have jurisdiction over any dispute arising from them.
        </p>

        <h2>Contact</h2>
        <p>
          {/* This used to send readers to "the contact address listed on our
              Google Play listing" — an app that was never published, so the
              only contact route the terms offered was a dead end, on the one
              document where being reachable is the point. */}
          Questions about these terms can be sent to us on the{" "}
          <Link href="/contact">contact page</Link>.
        </p>

        <p className="back-row">
          <Link href="/">← Back to all IPOs</Link> ·{" "}
          <Link href="/privacy">Privacy Policy</Link>
        </p>
      </article>
    </div>
  );
}
