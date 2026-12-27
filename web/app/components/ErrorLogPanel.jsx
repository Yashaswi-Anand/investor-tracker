"use client";

/**
 * The Errors tab of /configuration: everything that went wrong on the
 * website, its server, the scraper and GitHub Actions, newest first
 * (lib/error-log.js explains how it is collected). The same failure is one
 * row with a count. "Mark fixed" puts a row away; if it happens again it
 * comes back by itself. "App" holds reports from versions up to 1.4.0; newer
 * ones are in Firebase Crashlytics.
 */

import { useEffect, useMemo, useState } from "react";

import { deleteLogs, LOG_LIMIT, setLogResolved, watchErrorLogs } from "../../lib/error-log-admin";

const SOURCES = [
  { key: "all", label: "All" },
  { key: "web", label: "Website" },
  { key: "server", label: "Web server" },
  { key: "app", label: "App (old)" },
  { key: "backend", label: "Scraper" },
  { key: "action", label: "GitHub Actions" },
];

const SOURCE_LABEL = Object.fromEntries(SOURCES.map((s) => [s.key, s.label]));

function ago(date) {
  if (!date) return "just now";
  const seconds = Math.max(0, (Date.now() - date.getTime()) / 1000);
  if (seconds < 60) return "just now";
  if (seconds < 3600) return `${Math.floor(seconds / 60)} min ago`;
  if (seconds < 86400) return `${Math.floor(seconds / 3600)} h ago`;
  return `${Math.floor(seconds / 86400)} d ago`;
}

function stamp(date) {
  return date
    ? date.toLocaleString("en-IN", {
        day: "numeric",
        month: "short",
        hour: "numeric",
        minute: "2-digit",
        timeZone: "Asia/Kolkata",
      })
    : "";
}

function failText(e) {
  return e?.code === "permission-denied"
    ? "Firestore refused. Check that this account is listed under admins and the latest rules are published."
    : "Could not save. Check your connection and try again.";
}

/** A link in the detail (a GitHub run, say) is made clickable. */
function Detail({ text }) {
  const parts = text.split(/(https:\/\/[^\s]+)/g);
  return (
    <pre className="errlog-detail">
      {parts.map((part, i) =>
        /^https:\/\//.test(part) ? (
          <a key={i} href={part} target="_blank" rel="noreferrer">
            {part}
          </a>
        ) : (
          part
        )
      )}
    </pre>
  );
}

export default function ErrorLogPanel() {
  const [logs, setLogs] = useState(null);
  const [source, setSource] = useState("all");
  const [showFixed, setShowFixed] = useState(false);
  const [open, setOpen] = useState(null);
  const [busy, setBusy] = useState(null);
  const [confirmClear, setConfirmClear] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    let stop = () => {};
    let alive = true;
    watchErrorLogs(
      (next) => alive && setLogs(next),
      (e) =>
        alive &&
        setError(
          e?.code === "permission-denied"
            ? "Firestore refused to show the log. Publish the latest rules (firebase/firestore.rules) and reload."
            : "Could not load the error log. Reload the page to try again."
        )
    ).then((unsubscribe) => {
      if (alive) stop = unsubscribe;
      else unsubscribe();
    });
    return () => {
      alive = false;
      stop();
    };
  }, []);

  const openCounts = useMemo(() => {
    const counts = {};
    for (const log of logs || []) {
      if (log.resolved) continue;
      counts[log.source] = (counts[log.source] || 0) + 1;
      counts.all = (counts.all || 0) + 1;
    }
    return counts;
  }, [logs]);

  const shown = useMemo(
    () =>
      (logs || []).filter(
        (log) => (source === "all" || log.source === source) && log.resolved === showFixed
      ),
    [logs, source, showFixed]
  );

  const fixedIds = useMemo(
    () => (logs || []).filter((log) => log.resolved).map((log) => log.id),
    [logs]
  );

  async function act(id, work) {
    if (busy) return;
    setBusy(id);
    setError(null);
    try {
      await work();
    } catch (e) {
      setError(failText(e));
    } finally {
      setBusy(null);
    }
  }

  return (
    <>
      <p className="subtitle subtitle-flush">
        Errors from the website, its server, the app, the scraper and GitHub
        Actions, newest first. The same error is one row with a count. Mark
        it fixed once it is dealt with; if it happens again it comes back here.
      </p>

      <div className="errlog-filters" role="group" aria-label="Where the error came from">
        {SOURCES.map((s) => (
          <button
            key={s.key}
            type="button"
            className="errlog-chip"
            data-on={source === s.key || undefined}
            aria-pressed={source === s.key}
            onClick={() => setSource(s.key)}
          >
            {s.label}
            {openCounts[s.key] ? <span className="errlog-chip-count">{openCounts[s.key]}</span> : null}
          </button>
        ))}
      </div>

      <div className="config-tabs errlog-state" role="group" aria-label="Open or fixed">
        <button
          type="button"
          className="config-tab"
          data-on={!showFixed || undefined}
          aria-pressed={!showFixed}
          onClick={() => setShowFixed(false)}
        >
          Open
        </button>
        <button
          type="button"
          className="config-tab"
          data-on={showFixed || undefined}
          aria-pressed={showFixed}
          onClick={() => setShowFixed(true)}
        >
          Fixed
        </button>
      </div>

      {error ? (
        <p className="auth-error" role="alert">
          {error}
        </p>
      ) : null}

      {logs === null && !error ? (
        <p className="config-state" role="status">
          Loading the error log…
        </p>
      ) : null}

      {logs !== null && shown.length === 0 ? (
        <p className="config-state" role="status">
          {showFixed ? "Nothing marked fixed." : "No open errors. All clear."}
        </p>
      ) : null}

      <ul className="errlog-list">
        {shown.map((log) => {
          const expanded = open === log.id;
          return (
            <li key={log.id} className="errlog-row" data-level={log.level}>
              <button
                type="button"
                className="errlog-head"
                aria-expanded={expanded}
                onClick={() => setOpen(expanded ? null : log.id)}
              >
                <span className="errlog-meta">
                  <span className="errlog-level" data-level={log.level}>
                    {log.level === "warning" ? "Warning" : "Error"}
                  </span>
                  <span className="config-where">{SOURCE_LABEL[log.source] || log.source}</span>
                  <span className="errlog-when" title={stamp(log.lastAt)}>
                    {ago(log.lastAt)}
                  </span>
                  <span className="errlog-count" title="Times it happened">
                    ×{log.count}
                  </span>
                </span>
                <span className="errlog-message">{log.message}</span>
                {log.where ? <span className="errlog-where">{log.where}</span> : null}
              </button>
              {expanded ? (
                <div className="errlog-body">
                  <p className="errlog-facts">
                    Last seen {stamp(log.lastAt)} IST
                    {log.version ? ` · version ${log.version}` : ""}
                  </p>
                  {log.detail ? <Detail text={log.detail} /> : <p className="errlog-facts">No detail.</p>}
                  <div className="errlog-actions">
                    <button
                      type="button"
                      className="error-btn"
                      disabled={busy !== null}
                      onClick={() => act(log.id, () => setLogResolved(log.id, !log.resolved))}
                    >
                      {log.resolved ? "Open again" : "Mark fixed"}
                    </button>
                    <button
                      type="button"
                      className="error-btn error-btn-quiet"
                      disabled={busy !== null}
                      onClick={() => act(log.id, () => deleteLogs([log.id]))}
                    >
                      Delete
                    </button>
                  </div>
                </div>
              ) : null}
            </li>
          );
        })}
      </ul>

      {showFixed && fixedIds.length ? (
        <p className="errlog-clear">
          {confirmClear ? (
            <>
              Delete {fixedIds.length} fixed {fixedIds.length === 1 ? "entry" : "entries"} for good?{" "}
              <button
                type="button"
                className="error-btn"
                disabled={busy !== null}
                onClick={() =>
                  act("clear", async () => {
                    await deleteLogs(fixedIds);
                    setConfirmClear(false);
                  })
                }
              >
                Delete
              </button>{" "}
              <button
                type="button"
                className="error-btn error-btn-quiet"
                onClick={() => setConfirmClear(false)}
              >
                Keep them
              </button>
            </>
          ) : (
            <button
              type="button"
              className="error-btn error-btn-quiet"
              onClick={() => setConfirmClear(true)}
            >
              Delete all fixed
            </button>
          )}
        </p>
      ) : null}

      {logs && logs.length >= LOG_LIMIT ? (
        <p className="config-state">Showing the latest {LOG_LIMIT}.</p>
      ) : null}
    </>
  );
}
