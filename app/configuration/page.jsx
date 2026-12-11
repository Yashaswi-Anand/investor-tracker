import { getAllIpos } from "../../lib/data";
import ConfigurationPanel from "../components/ConfigurationPanel";

/**
 * Site-wide display switches, for admins only. Out of search and the
 * sitemap: there is nothing here for anyone else. The real guard is the
 * Firestore rules — this page only hides the controls from non-admins.
 */
export const dynamic = "force-dynamic";

export const metadata = {
  title: "Configuration",
  description: "Site-wide display settings.",
  alternates: { canonical: "/configuration" },
  robots: { index: false, follow: false },
};

export default async function ConfigurationPage({ searchParams }) {
  const { tab } = await searchParams;
  // Every IPO, hidden ones included, for the Hidden IPOs tab. Only the
  // fields the tab shows: names and dates are public anyway.
  const ipos = (await getAllIpos({ includeHidden: true })).map((ipo) => ({
    slug: ipo.slug,
    name: ipo.short_name || ipo.name || ipo.slug,
    status: ipo.status || null,
    open_date: ipo.open_date || null,
  }));
  return (
    <div className="container page-pad">
      <div className="auth-wrap account-wrap">
        <ConfigurationPanel ipos={ipos} initialTab={tab} />
      </div>
    </div>
  );
}
