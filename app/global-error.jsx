"use client";

/**
 * The last resort: an error thrown by the root layout itself.
 *
 * error.jsx cannot catch that one, because the boundary lives inside the
 * layout it would have to replace. This file does, and so it has to supply
 * its own <html> and <body> — the layout that normally provides them is the
 * thing that failed.
 *
 * Styled inline for the same reason. Whatever went wrong took the layout with
 * it, and that is where the stylesheet is loaded from; a class name here
 * would be a bet that the CSS arrived, on the one screen that exists because
 * something did not. The colours are the site's, written out by hand.
 *
 * The error itself goes to the admin error log (lib/error-log.js).
 */

import { useEffect } from "react";

import { reportBrowserError } from "../lib/error-log";

const wrap = {
  minHeight: "100vh",
  margin: 0,
  display: "grid",
  placeItems: "center",
  padding: "24px",
  background: "#f2f6f7",
  color: "#0f1c22",
  fontFamily:
    "'Plus Jakarta Sans', ui-sans-serif, system-ui, -apple-system, 'Segoe UI', sans-serif",
};

const card = {
  maxWidth: "420px",
  width: "100%",
  padding: "28px 24px",
  borderRadius: "18px",
  background: "#fff",
  border: "1px solid #c4dae2",
  boxShadow: "0 18px 48px -24px rgba(11, 63, 83, 0.45)",
  textAlign: "center",
};

const button = {
  marginTop: "18px",
  padding: "12px 24px",
  border: "none",
  borderRadius: "999px",
  background: "linear-gradient(120deg, #2e728b 0%, #0f5d7a 48%, #0b3f53 100%)",
  color: "#fff",
  font: "inherit",
  fontWeight: 700,
  cursor: "pointer",
};

export default function GlobalError({ error }) {
  useEffect(() => {
    reportBrowserError(error, error?.digest ? `Layout error, digest ${error.digest}` : "Layout error");
  }, [error]);

  return (
    <html lang="en">
      <body style={wrap}>
        <main style={card}>
          <h1 style={{ margin: "0 0 8px", fontSize: "1.25rem" }}>
            The site failed to load
          </h1>
          <p style={{ margin: 0, fontSize: "0.9rem", color: "#5a6468", lineHeight: 1.6 }}>
            This is on our side, not yours. Reloading usually fixes it.
          </p>
          <button
            type="button"
            style={button}
            onClick={() => window.location.reload()}
          >
            Reload
          </button>
        </main>
      </body>
    </html>
  );
}
