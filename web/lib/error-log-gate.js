/**
 * What may come in through /api/error-log, as plain functions.
 *
 * Browsers used to write to the error log directly, which meant anybody
 * holding the public Firebase key could fill it. They now post to this site,
 * which is the only holder of ERROR_LOG_KEY, and these are the limits it
 * applies first. An address and an Origin header can both be faked by a
 * determined script; the site-wide cap is what bounds the damage then.
 *
 * No imports, on purpose: run directly by `npm test`.
 */

export const MAX_BODY = 12_000;
export const PER_ADDRESS = { limit: 10, windowMs: 60_000 };
export const SITE_WIDE = { limit: 200, windowMs: 60 * 60_000 };

/** Same-site requests only: the Origin's host must be the host asked for. */
export function sameOrigin(origin, host) {
  if (!origin || !host) return false;
  try {
    return new URL(origin).host === String(host).split(",")[0].trim();
  } catch {
    return false;
  }
}

/** The report cut down to text fields we know, always as source "web". Null when unusable. */
export function cleanReport(raw) {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) return null;
  const text = (v) => (typeof v === "string" ? v : "");
  if (!text(raw.message).trim()) return null;
  return {
    source: "web",
    level: raw.level === "warning" ? "warning" : "error",
    message: text(raw.message),
    where: text(raw.where),
    detail: text(raw.detail),
    version: text(raw.version),
  };
}

/** Counts per address and for the whole site, in this server's memory. */
export function createLimiter() {
  let site = { from: 0, count: 0 };
  let addresses = new Map();
  let addressesFrom = 0;

  return function allow(address, now = Date.now()) {
    if (now - site.from >= SITE_WIDE.windowMs) site = { from: now, count: 0 };
    // Forgetting everyone at once each window keeps the map from growing.
    if (now - addressesFrom >= PER_ADDRESS.windowMs) {
      addresses = new Map();
      addressesFrom = now;
    }
    const used = addresses.get(address) || 0;
    if (used >= PER_ADDRESS.limit || site.count >= SITE_WIDE.limit) return false;
    addresses.set(address, used + 1);
    site.count += 1;
    return true;
  };
}
