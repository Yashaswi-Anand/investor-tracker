/**
 * Error reports, written to Firestore (error_logs) and read by admins on
 * /configuration?tab=errors.
 *
 * WHO WRITES HERE. The browser, the website's server (instrumentation.js),
 * the app, the scraper and GitHub Actions all write to the same collection,
 * each under its own `source`. The browser and the server use this file; the
 * app, the scraper and the workflows have their own copies of the same rules
 * (mobile/lib/core/errors/error_reporter.dart, scraper/error_log.py).
 *
 * ONE DOCUMENT PER KIND OF ERROR. The id is a hash of the source, the
 * message and the route, with numbers blanked out, so the same failure on a
 * thousand page views is one entry whose `count` goes up, not a thousand
 * entries. `detail`, `where` and `version` keep the latest example.
 *
 * NO SDK. Reports go through Firestore's REST API, so neither the server
 * bundle nor a page that never signs in pays for the Firestore SDK just to be
 * able to say something broke. The rules (firebase/firestore.rules) are what
 * keep this honest: anyone may add to a count, only an admin may read.
 *
 * NOTHING PERSONAL. Everything is passed through scrub() first: PANs, email
 * addresses, long numbers and tokens are replaced before they leave the
 * device. The page address is sent without its query string.
 *
 * NEVER THROWS. Reporting an error must not become the error.
 */

const PROJECT = process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID;
const API_KEY = process.env.NEXT_PUBLIC_FIREBASE_API_KEY;

export const LOG_COLLECTION = "error_logs";

/** The longest each field may be; the rules refuse anything longer. */
export const LIMITS = Object.freeze({ message: 500, where: 300, detail: 4000, version: 60 });

/** At most this many reports from one page load, however much goes wrong. */
const PER_PAGE_LOAD = 8;

const sentKeys = new Set();
let sentCount = 0;

/** Replace anything that could identify a reader. */
export function scrub(text) {
  return String(text ?? "")
    .replace(/eyJ[\w-]{8,}\.[\w-]{8,}\.[\w-]{8,}/g, "[token]")
    .replace(/Bearer\s+[\w.~+/=-]+/gi, "Bearer [hidden]")
    .replace(
      /\b(key|token|apikey|api_key|access_token|secret|password|pan)=([^&\s"'<>]+)/gi,
      "$1=[hidden]"
    )
    .replace(/[\w.+-]+@[\w-]+(\.[\w-]+)+/g, "[email]")
    // Not \b on the left: "_" is a word character, so \b never fires inside
    // "some-slug_ABCDE1234F", which is how an allotment document is named.
    // A capture group rather than a lookbehind, which older Safari cannot
    // even parse (and a parse error here would take error reporting down).
    .replace(/(^|[^A-Za-z0-9])[A-Z]{5}[0-9]{4}[A-Z](?![A-Za-z0-9])/gi, "$1[PAN]")
    .replace(/\busers\/[A-Za-z0-9_-]{6,}/g, "users/[uid]")
    .replace(/(^|[^\d])(?:\+?91[\s-]?)?[6-9]\d{4}[\s-]?\d{5}(?!\d)/g, "$1[phone]")
    .replace(/\b\d{10,}\b/g, "[number]");
}

function clip(text, max) {
  const value = scrub(text).trim();
  return value.length > max ? `${value.slice(0, max - 1)}…` : value;
}

/** IPO and news pages differ only by slug; group them as one route. */
export function routeOf(path) {
  return String(path || "/")
    .split("?")[0]
    .replace(/^\/(ipo|news|allotment)\/[^/]+/, "/$1/[slug]");
}

/** Two FNV-1a passes with different seeds: 16 hex characters, stable everywhere. */
function hash16(text) {
  let a = 0x811c9dc5;
  let b = 0x01000193 ^ 0x5bd1e995;
  for (let i = 0; i < text.length; i += 1) {
    const c = text.charCodeAt(i);
    a = Math.imul(a ^ c, 0x01000193) >>> 0;
    b = Math.imul(b ^ c, 0x01000193 + 2) >>> 0;
  }
  return a.toString(16).padStart(8, "0") + b.toString(16).padStart(8, "0");
}

/** The document id: same failure, same id. Numbers do not make it different. */
export function logId(source, message, where) {
  const shape = `${source}|${message}|${routeOf(where)}`
    .toLowerCase()
    .replace(/[0-9a-f]{8,}/g, "#")
    .replace(/\d+/g, "#");
  return `${source}-${hash16(shape)}`;
}

/** The REST body that adds one to a log entry, creating it the first time. */
export function commitBody({ source, level, message, where, detail, version }) {
  const fields = {
    source: { stringValue: source },
    level: { stringValue: level === "warning" ? "warning" : "error" },
    message: { stringValue: clip(message, LIMITS.message) || "Unknown error" },
    where: { stringValue: clip(where, LIMITS.where) },
    detail: { stringValue: clip(detail, LIMITS.detail) },
    version: { stringValue: clip(version, LIMITS.version) },
    resolved: { booleanValue: false },
  };
  const id = logId(source, fields.message.stringValue, fields.where.stringValue);
  return {
    id,
    body: {
      writes: [
        {
          update: {
            name: `projects/${PROJECT}/databases/(default)/documents/${LOG_COLLECTION}/${id}`,
            fields,
          },
          updateMask: { fieldPaths: Object.keys(fields) },
          updateTransforms: [
            { fieldPath: "count", increment: { integerValue: "1" } },
            { fieldPath: "lastAt", setToServerValue: "REQUEST_TIME" },
          ],
        },
      ],
    },
  };
}

/**
 * Send one report. `source` is "web" (a browser) or "server" (this site's
 * Node server). Resolves to true when Firestore took it.
 */
export async function sendErrorLog(report) {
  try {
    if (!PROJECT || !API_KEY) return false;
    const { id, body } = commitBody(report);
    if (typeof window !== "undefined") {
      if (sentKeys.has(id) || sentCount >= PER_PAGE_LOAD) return false;
      sentKeys.add(id);
      sentCount += 1;
    }
    const url =
      `https://firestore.googleapis.com/v1/projects/${encodeURIComponent(PROJECT)}` +
      `/databases/(default)/documents:commit?key=${encodeURIComponent(API_KEY)}`;
    const res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body),
      // Lets a report finish even when the page is being closed.
      keepalive: typeof window !== "undefined",
      cache: "no-store",
    });
    return res.ok;
  } catch {
    return false;
  }
}

/** Errors a browser raises that say nothing about this site. */
export function isNoise(message, stack) {
  const text = `${message || ""}\n${stack || ""}`;
  return (
    /ResizeObserver loop/i.test(text) ||
    /^Script error\.?$/i.test(String(message || "").trim()) ||
    /(chrome|moz|safari)-extension:\/\//i.test(text) ||
    /AbortError|The user aborted a request/i.test(text) ||
    // A deploy replaced the page's files; error.jsx reloads, nothing broke.
    /ChunkLoadError|Loading chunk .* failed|Loading CSS chunk|dynamically imported module|Importing a module script failed/i.test(
      text
    )
  );
}

/** Browser side: report an Error (or anything thrown) from the current page. */
export function reportBrowserError(error, extra = "") {
  if (typeof window === "undefined") return;
  const message =
    (error && (error.message || (typeof error === "string" ? error : ""))) ||
    String(error || "Unknown error");
  const stack = error?.stack || "";
  if (isNoise(message, stack)) return;
  const browser = navigator.userAgent.replace(/\s+/g, " ").slice(0, 200);
  sendErrorLog({
    source: "web",
    level: "error",
    message: `${error?.name && error.name !== "Error" ? `${error.name}: ` : ""}${message}`,
    where: window.location.pathname,
    detail: [extra, stack, `Browser: ${browser}`].filter(Boolean).join("\n\n"),
    version: process.env.NEXT_PUBLIC_BUILD_ID || "",
  });
}
