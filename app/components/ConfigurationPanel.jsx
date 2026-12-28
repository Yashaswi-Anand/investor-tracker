"use client";

/**
 * Three tabs. Display: the admin's switches, one per part of the site, each showing subscription
 * in place of GMP there, on the website and in the app. Values are read live
 * from Firestore, so what this page shows is what is set, not what was
 * clicked. Hidden IPOs: take any IPO off the website and the app
 * (HiddenIposPanel). Errors: what went wrong anywhere, from the website to
 * GitHub Actions (ErrorLogPanel).
 */

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";

import { saveDisplayConfig, watchDisplayConfig } from "../../lib/site-config";
import { useAuth } from "./AuthProvider";
import ErrorLogPanel from "./ErrorLogPanel";
import HiddenIposPanel from "./HiddenIposPanel";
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
    detail: "“High GMP” slides become open and upcoming IPOs, highest subscription first. The leading one says “Most subscribed”.",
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

const TABS = [
  { key: "display", label: "GMP display" },
  { key: "hidden", label: "Hidden IPOs" },
  { key: "errors", label: "Errors" },
];

export default function ConfigurationPanel({ ipos = [], initialTab = "display" }) {
  const [tab, setTab] = useState(
    TABS.some((t) => t.key === initialTab) ? initialTab : "display"
  );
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

  function pickTab(key) {
    setTab(key);
    // Keep the tab in the address so a reload or a shared link opens it.
    const url = key === "display" ? "/configuration" : `/configuration?tab=${key}`;
    window.history.replaceState(null, "", url);
  }

  return (
    <div className="account">
      <section className="card account-card account-section">
        <h1 className="config-title">Configuration</h1>
        <div className="config-tabs" role="tablist" aria-label="Configuration sections">
          {TABS.map((t) => (
            <button
              key={t.key}
              type="button"
              role="tab"
              id={`cfg-tab-${t.key}`}
              aria-selected={tab === t.key}
              aria-controls={`cfg-panel-${t.key}`}
              className="config-tab"
              data-on={tab === t.key || undefined}
              onClick={() => pickTab(t.key)}
            >
              {t.label}
            </button>
          ))}
        </div>
        <div role="tabpanel" id={`cfg-panel-${tab}`} aria-labelledby={`cfg-tab-${tab}`}>
        {tab === "errors" ? (
          <ErrorLogPanel />
        ) : tab === "hidden" ? (
          <HiddenIposPanel ipos={ipos} />
        ) : (
        <>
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
        </>
        )}
        </div>
      </section>
      <p className="back-row">
        <Link href="/account">← Your account</Link>
      </p>
    </div>
  );
}
