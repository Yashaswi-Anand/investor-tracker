"use client";

/**
 * Admin-only strip on an IPO's page: hide this IPO from the website and the
 * app in one click, with an undo. Renders nothing for everyone else. The
 * Firestore rules are the real guard; this only spares admins a trip to
 * /configuration.
 */

import Link from "next/link";
import { useState } from "react";

import { setIpoHidden } from "../../lib/site-config";
import useIsAdmin from "./useIsAdmin";

export default function AdminIpoHide({ slug, name }) {
  const { admin } = useIsAdmin();
  const [hidden, setHidden] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);

  if (!admin) return null;

  async function change(hide) {
    setBusy(true);
    setError(null);
    try {
      await setIpoHidden(slug, hide);
      setHidden(hide);
    } catch (e) {
      setError(
        e?.code === "permission-denied"
          ? "Firestore refused the change. Publish the latest rules and try again."
          : "Could not save. Try again."
      );
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="ipo-admin-hide" role="group" aria-label="Admin">
      {hidden ? (
        <>
          <span>
            <strong>{name}</strong> is hidden. Readers no longer see it here
            or in the app.
          </span>
          <button
            type="button"
            className="ghost-btn"
            onClick={() => change(false)}
            disabled={busy}
          >
            {busy ? "Saving…" : "Undo"}
          </button>
        </>
      ) : (
        <>
          <span>Admin: take this IPO off the website and the app.</span>
          <button
            type="button"
            className="ghost-btn"
            onClick={() => change(true)}
            disabled={busy}
          >
            {busy ? "Saving…" : "Hide this IPO"}
          </button>
        </>
      )}
      <Link href="/configuration?tab=hidden">Manage hidden IPOs</Link>
      {error ? (
        <span className="auth-error" role="alert">
          {error}
        </span>
      ) : null}
    </div>
  );
}
