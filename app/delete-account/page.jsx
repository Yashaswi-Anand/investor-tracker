import Link from "next/link";
import { SITE } from "../../lib/config";

// The page Google Play links to as this app's "account deletion" URL. It has
// to work for someone who no longer has the app, so it explains every route,
// including the one for a reader who cannot sign in at all.
//
// Dynamic because it reads ?deleted=1, which the account page adds after a
// successful deletion so the reader sees it confirmed in words.
export const dynamic = "force-dynamic";

export const metadata = {
  title: "Delete your account",
  description: `How to delete your ${SITE.name} account and everything stored with it: saved PANs, allotment history and alert settings.`,
  alternates: { canonical: "/delete-account" },
  robots: { index: true, follow: true },
};

export default async function DeleteAccountPage({ searchParams }) {
  const params = await searchParams;
  const deleted = params?.deleted === "1";

  return (
    <div className="container page-pad">
      <article className="card page-card">
        <h1>Delete your {SITE.name} account</h1>
        <p className="subtitle">For the website and the Android app</p>

        {deleted ? (
          <p className="delete-done" role="status">
            Your account and everything stored with it have been deleted.
          </p>
        ) : null}

        <h2>What gets deleted</h2>
        <ul>
          <li>Your sign-in account (Google or phone number)</li>
          <li>Every PAN you have saved</li>
          <li>Your allotment history</li>
          <li>Your IPO alert choices</li>
        </ul>
        <p>
          It is deleted straight away and completely. We keep no archive or
          backup copy, and nothing that identifies you is left behind. The IPO
          data on this site is public and was never linked to you.
        </p>

        <h2>Delete it on the website</h2>
        <ol>
          <li>
            <Link href="/login?next=/account">Sign in</Link> with the same
            Google account or phone number you used before.
          </li>
          <li>
            Open <Link href="/account">your account page</Link>.
          </li>
          <li>
            At the bottom, tap <strong>Delete account</strong>, type{" "}
            <strong>DELETE</strong> and confirm.
          </li>
        </ol>
        <p>
          If your sign-in is more than a few minutes old, you will be asked to
          confirm it&apos;s you first: a Google window, or for a phone account,
          signing out and in again.
        </p>

        <h2>In the Android app</h2>
        <p>
          The app does not ask you to sign in, so it has no account of its own.
          The only thing it stores on our servers is your phone&apos;s
          notification registration (a push token and your alert choices). To
          delete that, open the app and go to{" "}
          <strong>Settings → Privacy &amp; data → Delete account &amp; data</strong>{" "}
          and tap <strong>Delete this phone&apos;s data</strong>. Uninstalling
          the app also stops alerts, and the registration is then removed
          automatically the next time an alert is sent.
        </p>

        <h2>Can&apos;t sign in any more?</h2>
        <p>
          <Link href="/contact">Contact us</Link> with the email address or
          phone number on the account. We will delete the account and
          everything stored with it, and reply once it is done, normally
          within a few days.
        </p>

        <p className="back-row">
          <Link href="/privacy">Privacy Policy</Link>
        </p>
      </article>
    </div>
  );
}
