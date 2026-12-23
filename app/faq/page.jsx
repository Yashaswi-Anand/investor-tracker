import Link from "next/link";
import { SITE } from "../../lib/config";

// Static questions; ten minutes so an edit reaches readers past Hostinger's
// CDN, which a deploy does not purge (see the contact page).
export const revalidate = 600;

export const metadata = {
  title: "FAQs",
  description: `Answers to common questions about IPOs and ${SITE.name}: subscription, allotment odds, application sizes, KPIs and how the figures are sourced.`,
  alternates: { canonical: "/faq" },
  robots: { index: true, follow: true },
};

// Plain answers, written for someone applying for their first IPO. Nothing
// here says whether to apply for any issue — that is advice, and this site
// does not give it.
const GROUPS = [
  {
    title: "IPO basics",
    items: [
      {
        q: "What is an IPO?",
        a: "An initial public offering is when a company first sells its shares to the public and then lists them on NSE and/or BSE. You apply during the few days the issue is open, shares are allotted a day or so after it closes, and trading starts on the listing date.",
      },
      {
        q: "What is the difference between a mainboard and an SME IPO?",
        a: "Mainboard issues list on the main NSE and BSE boards. SME issues list on NSE Emerge or BSE SME, are smaller, and have bigger lots: an individual applies for exactly two lots, and anything larger is treated as an HNI (NII) bid.",
      },
      {
        q: "What are retail, sHNI and bHNI?",
        a: "Categories set by the size of your application at the top of the price band. Retail is up to ₹2 lakh, small HNI (sNII) is ₹2–10 lakh, and big HNI (bNII) is above ₹10 lakh. The Application sizes table on every IPO page works out the lots for each.",
      },
      {
        q: "What is a lot?",
        a: "The fixed number of shares you must apply in multiples of. The minimum investment is one lot (two on an SME issue) at the upper price band.",
      },
    ],
  },
  {
    title: "Subscription",
    items: [
      {
        q: "What does '58x subscribed' mean?",
        a: "Investors in that category bid for 58 times the shares set aside for them. The figure is shares bid divided by shares offered. Each one is labelled with the exchanges it covers (NSE and BSE combined, or NSE only) and the exchange's own time, because the two differ and a figure can be hours old. Issues offered only on BSE's SME platform show no subscription figure here.",
      },
      {
        q: "How is the allotment outlook worked out, and can I rely on it?",
        a: "It is arithmetic on the category's subscription, not a result. If retail is 58 times subscribed at the close, about 1 minimum application in 58 can be allotted, because lots are drawn by a computerised lottery. While bidding is still open the figure is provisional: most bids arrive on the last day, so a category that is undersubscribed in the morning can close heavily oversubscribed, and nobody is assured of an allotment. After the close the registrar removes invalid applications and decides. Only the registrar's result is confirmed.",
      },
      {
        q: "Why do some application counts show '≤'?",
        a: "When the exchange does not publish the number of applications, we show the most there could be: the shares bid divided by the smallest application in that category. Anyone who bid more makes the real number lower.",
      },
    ],
  },
  {
    title: "Company figures",
    items: [
      {
        q: "Where do KPIs and peer comparisons come from?",
        a: "From the company's own offer document (the RHP). ROE, ROCE, RoNW, margins, EPS, P/E and the list of listed peers are the issuer's figures, republished — not our rating of the company.",
      },
      {
        q: "Where can I read the prospectus?",
        a: "Open any IPO and look under Offer documents for the Red Herring Prospectus, the basis of issue price, the anchor allocation and the application form, straight from the exchange.",
      },
    ],
  },
  {
    title: "Allotment and listing",
    items: [
      {
        q: "How do I check my allotment?",
        a: "Only the registrar knows. Each IPO page names the registrar and links to its status page; you need your PAN or application number there.",
      },
      {
        q: "When do I get my shares or my money back?",
        a: "Shares reach your demat account, and unused money is released from your bank, on the dates in each IPO's timetable — usually the day after allotment.",
      },
    ],
  },
  {
    title: "About this app and site",
    items: [
      {
        q: "Is this investment advice?",
        a: "No. We are not a SEBI-registered adviser. The site and app collect public data so you can read it in one place; whether to apply is your decision.",
      },
      {
        q: "How often is the data updated?",
        a: "Our data is refreshed about every two hours, more often around the open and close. Subscription figures carry the exchange's own timestamp, and the page marks a figure as not current when it is old while bidding is open.",
      },
      {
        q: "Something looks wrong. How do I tell you?",
        a: "Write in from the Contact page with the IPO, the figure and what the exchange or prospectus shows instead. Corrections are made against the source.",
      },
    ],
  },
];

export default function FaqPage() {
  const structured = {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: GROUPS.flatMap((group) =>
      group.items.map((item) => ({
        "@type": "Question",
        name: item.q,
        acceptedAnswer: { "@type": "Answer", text: item.a },
      }))
    ),
  };

  return (
    <div className="container page-pad">
      <article className="card page-card faq-page">
        <h1>Frequently asked questions</h1>
        <p className="subtitle">
          Short answers about IPOs and how {SITE.name} reads them. Still stuck?{" "}
          <Link href="/contact">Contact us</Link>.
        </p>

        {GROUPS.map((group) => (
          <section key={group.title} className="faq">
            <h2>{group.title}</h2>
            {group.items.map((item) => (
              <details key={item.q} className="faq-item">
                <summary>{item.q}</summary>
                <p>{item.a}</p>
              </details>
            ))}
          </section>
        ))}

        <p className="back-row">
          <Link href="/">← Back to all IPOs</Link> ·{" "}
          <Link href="/contact">Contact</Link> ·{" "}
          <Link href="/privacy">Privacy Policy</Link>
        </p>
      </article>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{ __html: JSON.stringify(structured) }}
      />
    </div>
  );
}
