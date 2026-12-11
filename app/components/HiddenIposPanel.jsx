"use client";

/**
 * The Hidden IPOs tab of /configuration: take any IPO off the website and
 * the app, or bring it back. The hidden list is read live from Firestore
 * (site_config/hidden_ipos), so what is shown is what is in force.
 */

import Link from "next/link";
import { useEffect, useMemo, useState } from "react";

import { STATUS_LABEL, fmtDate } from "../../lib/format";
import { setIpoHidden, watchHiddenIpos } from "../../lib/site-config";

const MAX_RESULTS = 40;

function errorText(e) {
  return e?.code === "permission-denied"
    ? "Firestore refused the change. Check that this account is listed under admins and the latest rules are published."
    : "Could not save. Check your connection and try again.";
}

export default function HiddenIposPanel({ ipos }) {
  const [hidden, setHidden] = useState(null); // array of slugs, null while loading
  const [query, setQuery] = useState("");
  const [busy, setBusy] = useState(null); // slug being saved
  const [error, setError] = useState(null);
  const [saved, setSaved] = useState(null);

  useEffect(() => {
    let stop = () => {};
    let alive = true;
    watchHiddenIpos(
      (next) => alive && setHidden(next),
      () => alive && setError("Could not load the hidden list. Reload the page to try again.")
    ).then((unsubscribe) => {
      if (alive) stop = unsubscribe;
      else unsubscribe();
    });
    return () => {
      alive = false;
      stop();
    };
  }, []);

  const bySlug = useMemo(() => new Map(ipos.map((ipo) => [ipo.slug, ipo])), [ipos]);
  const hiddenSet = useMemo(() => new Set(hidden || []), [hidden]);

  const results = useMemo(() => {
    const q = query.trim().toLowerCase();
    const visible = ipos.filter((ipo) => !hiddenSet.has(ipo.slug));
    const matches = q
      ? visible.filter(
          (ipo) => ipo.name.toLowerCase().includes(q) || ipo.slug.includes(q)
        )
      : visible;
    return matches.slice(0, MAX_RESULTS);
  }, [ipos, hiddenSet, query]);

  async function change(slug, hide) {
    if (busy) return;
    const name = bySlug.get(slug)?.name || slug;
    setBusy(slug);
    setError(null);
    setSaved(null);
    try {
      await setIpoHidden(slug, hide);
      setSaved(hide ? `${name} is hidden.` : `${name} is shown again.`);
    } catch (e) {
      setError(errorText(e));
    } finally {
      setBusy(null);
    }
  }

  return (
    <>
      <p className="subtitle subtitle-flush">
        A hidden IPO leaves every list, the home page, its news and alerts,
        and its own page answers “not found”, on the website and in the app.
        Nothing is deleted: show it again and it is back. Phones pick changes
        up within seconds; website pages within about half a minute.
      </p>

      <h2 className="hide-heading">
        Hidden now
        <span className="hide-count num">{hidden ? hidden.length : "…"}</span>
      </h2>
      {!hidden ? (
        <p className="auth-status">Loading…</p>
      ) : hidden.length === 0 ? (
        <p className="hide-empty">No IPO is hidden.</p>
      ) : (
        <ul className="hide-list">
          {hidden.map((slug) => {
            const ipo = bySlug.get(slug);
            return (
              <li className="hide-row" key={slug} data-hidden="">
                <div className="hide-text">
                  <strong>{ipo?.name || slug}</strong>
                  <small>
                    {ipo
                      ? `${STATUS_LABEL[ipo.status] || ipo.status || "—"} · opens ${fmtDate(ipo.open_date, true)}`
                      : "No longer in the IPO data"}
                  </small>
                </div>
                <button
                  type="button"
                  className="ghost-btn hide-btn"
                  onClick={() => change(slug, false)}
                  disabled={busy !== null}
                >
                  {busy === slug ? "Saving…" : "Show"}
                </button>
              </li>
            );
          })}
        </ul>
      )}

      <h2 className="hide-heading">Hide an IPO</h2>
      <input
        type="search"
        className="hide-search"
        placeholder="Search by company name"
        aria-label="Search IPOs to hide"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
      />
      {results.length === 0 ? (
        <p className="hide-empty">
          {query.trim() ? "No IPO matches that name." : "No IPOs to show."}
        </p>
      ) : (
        <ul className="hide-list">
          {results.map((ipo) => (
            <li className="hide-row" key={ipo.slug}>
              <div className="hide-text">
                <strong>
                  <Link href={`/ipo/${ipo.slug}`}>{ipo.name}</Link>
                </strong>
                <small>
                  {STATUS_LABEL[ipo.status] || ipo.status || "—"} · opens{" "}
                  {fmtDate(ipo.open_date, true)}
                </small>
              </div>
              <button
                type="button"
                className="ghost-btn hide-btn"
                onClick={() => change(ipo.slug, true)}
                disabled={!hidden || busy !== null}
              >
                {busy === ipo.slug ? "Saving…" : "Hide"}
              </button>
            </li>
          ))}
        </ul>
      )}
      {!query.trim() && ipos.length - hiddenSet.size > MAX_RESULTS ? (
        <p className="hide-empty">
          Showing the {MAX_RESULTS} nearest. Search to find any other.
        </p>
      ) : null}

      <p className="config-state" role="status">
        {busy ? "Saving…" : saved || ""}
      </p>
      {error ? (
        <p className="auth-error" role="alert">
          {error}
        </p>
      ) : null}
    </>
  );
}
