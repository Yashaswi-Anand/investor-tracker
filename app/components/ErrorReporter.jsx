"use client";

/**
 * Sends errors nobody caught to the admin error log (lib/error-log.js):
 * a script that throws, or a promise that rejects with no one waiting on it.
 * Errors inside a page render are reported by app/error.jsx instead. Renders
 * nothing.
 */

import { useEffect } from "react";

import { reportBrowserError } from "../../lib/error-log";

export default function ErrorReporter() {
  useEffect(() => {
    function onError(event) {
      const where = event.filename
        ? `at ${event.filename.split("?")[0]}:${event.lineno}:${event.colno}`
        : "";
      reportBrowserError(event.error || event.message, where);
    }
    function onRejection(event) {
      reportBrowserError(event.reason, "Unhandled promise rejection");
    }
    window.addEventListener("error", onError);
    window.addEventListener("unhandledrejection", onRejection);
    return () => {
      window.removeEventListener("error", onError);
      window.removeEventListener("unhandledrejection", onRejection);
    };
  }, []);
  return null;
}
