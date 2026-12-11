"use client";

/**
 * The admin's switches: one per part of the site, each showing subscription
 * in place of GMP there, on the website and in the app. Values are read live
 * from Firestore, so what this page shows is what is set, not what was
 * clicked.
 */

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";

import { saveDisplayConfig, watchDisplayConfig } from "../../lib/site-config";
import { useAuth } from "./AuthProvider";
import useIsAdmin from "./useIsAdmin";

const SWITCHES = [
  {
    key: "home",
    title: "Home page",
    where: "Website and app",
    detail:
      "Top GMP card becomes Top subscribed (highest first). The IPO table and cards show subscription; GMP columns, trend and GMP sorting go.",
  },
  {
    key: "carousel",
    title: "Top carousel",
    where: "App",
    detail: "“High GMP” slides become “High Rated”, ranked by subscription, highest first.",
  },
  {
    key: "ipoList",
    title: "IPO list",
    where: "Website and app",
    detail:
      "IPO cards show subscription instead of GMP, and the GMP sort options are hidden.",
  },
  {
    key: "ipoDetail",
    title: "IPO detail page",
    where: "Website and app",
    detail:
      "Hides the GMP box, estimated listing price, GMP chart and history, and GMP in shared text.",
  },
];

export default function ConfigurationPanel() {
  const { user, loading } = useAuth();
  const { admin, checking } = useIsAdmin();
  const router = useRouter();
  const [config, setConfig] = useState(null);
  const [saving, setSaving] = useState(null);
  const [error, setError] = useState(null);
  const [saved, setSaved] = useState(null);

  useEffect(() => {
    if (!loading && !user) router.replace("/login?next=/configuration");
  }, [loading, user, router]);

  useEffect(() => {
    if (!admin) return undefined;
    let stop = () => {};
    let alive = true;
    watchDisplayConfig(
      (next) => alive && setConfig(next),
      () => alive && setError("Could not load the current settings. Reload the page to try again.")
    ).then((unsubscribe) => {
      if (alive) stop = unsubscribe;
      else unsubscribe();
    });
    return () => {
      alive = false;
      stop();
    };
  }, [admin]);

  if (loading || !user || checking) {
    return (
      <div className="card card-wide auth-card">
        <p className="auth-status" role="status">
          {!loading && !user ? "Taking you to sign-in…" : "Checking your access…"}
        </p>
      </div>
    );
  }

  if (!admin) {
    return (
      <div className="card card-wide auth-card">
        <h1 className="config-title">Configuration</h1>
        <p className="subtitle subtitle-flush">
          This page is for site admins. Your account does not have access.
        </p>
        <p className="back-row">
          <Link href="/account">← Your account</Link>
        </p>
      </div>
    );
  }

  async function toggle(item) {
    if (!config || saving) return;
    const next = { ...config, [item.key]: !config[item.key] };
    setSaving(item.key);
    setError(null);
    setSaved(null);
    try {
      await saveDisplayConfig(next);
      setSaved(
        `${item.title}: ${next[item.key] ? "showing subscription, GMP hidden" : "showing GMP"}.`
      );
    } catch (e) {
      setError(
        e?.code === "permission-denied"
          ? "Firestore refused the change. Check that this account is listed under admins and the latest rules are published."
          : "Could not save. Check your connection and try again."
      );
    } finally {
      setSaving(null);
    }
  }

  return (
    <div className="account">
      <section className="card account-card account-section">
        <h1 className="config-title">Configuration</h1>
        <p className="subtitle subtitle-flush">
          Replace GMP with subscription, page by page. Phones pick changes up
          within seconds; website pages within about half a minute.
        </p>

        <div className="config-list">
          {SWITCHES.map((item) => {
            const on = config?.[item.key] === true;
            const id = `cfg-${item.key}`;
            return (
              <div className="config-row" key={item.key}>
                <div className="config-text">
                  <strong id={id}>
                    {item.title}
                    <span className="config-where">{item.where}</span>
                  </strong>
                  <small>{item.detail}</small>
                  <span className="config-mode" data-on={on || undefined}>
                    {!config ? "Loading…" : on ? "Subscription" : "GMP"}
                  </span>
                </div>
                <button
                  type="button"
                  role="switch"
                  aria-checked={on}
                  aria-labelledby={id}
                  className="config-switch"
                  data-on={on || undefined}
                  disabled={!config || saving !== null}
                  onClick={() => toggle(item)}
                >
                  <span className="config-switch-knob" aria-hidden="true" />
                </button>
              </div>
            );
          })}
        </div>

        <p className="config-state" role="status">
          {!config ? "Loading the current settings…" : saving ? "Saving…" : saved || ""}
        </p>
        {error ? (
          <p className="auth-error" role="alert">
            {error}
          </p>
        ) : null}
      </section>
      <p className="back-row">
        <Link href="/account">← Your account</Link>
      </p>
    </div>
  );
}
