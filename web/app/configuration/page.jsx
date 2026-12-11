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

export default function ConfigurationPage() {
  return (
    <div className="container page-pad">
      <div className="auth-wrap account-wrap">
        <ConfigurationPanel />
      </div>
    </div>
  );
}
