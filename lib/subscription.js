/**
 * One reading of an issue's subscription, for every place that prints it.
 *
 * WHY THIS FILE EXISTS. The figures used to be read from two places that did
 * not have to agree: the row's subscription_* columns and the category book
 * in details.category_bids. On 23 Dec 2026 Carlsberg India showed a total of
 * 43.54x (NSE's final book) above a QIB bar of 0.81x (the combined table,
 * from the morning of the last day) and a category table reading 115.77x.
 * Three numbers for one fact, on one card.
 *
 * THE RULES, each of which is tested in web/tests/subscription.test.mjs:
 *
 *   1. One book supplies everything. If the row carries a category book,
 *      the total and every category come from it and the columns are
 *      ignored. Only a row with no book falls back to its columns.
 *   2. The total is shares bid over shares offered. Multiples are never
 *      added or averaged: 100x on a small category and 1x on a large one is
 *      not 50x.
 *   3. Every figure says which exchanges it covers. "all" is NSE and BSE
 *      combined, "nse" is NSE's book alone. Unknown stays unknown: a row
 *      written before scope was recorded is not labelled with a guess.
 *   4. Every figure says when the exchange stamped it. That is the source's
 *      time, never the time our job happened to read it.
 *   5. A figure that is old for an issue still taking bids says so.
 *
 * No imports, on purpose: this module is run directly by `node --test`.
 */

const IST_OFFSET_MINUTES = 330;
const MONTHS = {
  jan: 0, feb: 1, mar: 2, apr: 3, may: 4, jun: 5,
  jul: 6, aug: 7, sep: 8, oct: 9, nov: 10, dec: 11,
};

/** The categories that add up to the issue. nii_big and nii_small are parts of nii. */
const TOP_LEVEL = ["qib", "nii", "retail", "employee", "shareholder"];

/** Bidding runs 10:00 to 17:00 IST on working days. */
const BID_OPEN_MINUTE = 10 * 60;
const BID_CLOSE_MINUTE = 17 * 60;

/** A book this much older than "now", during bidding hours, is called stale. */
export const STALE_AFTER_MINUTES = 150;

export const SCOPE_LABEL = {
  all: "NSE + BSE",
  nse: "NSE only",
};

export const SCOPE_LONG = {
  all: "NSE and BSE combined",
  nse: "NSE only (BSE bids are not included)",
};

/**
 * "23-Dec-2026 14:18:02 IST" -> a Date for that instant, or null.
 *
 * NSE stamps its books in Indian time and nothing else. Books stored before
 * the scraper began writing an ISO copy carry only this text.
 */
export function parseExchangeStamp(stamp) {
  const match = /(\d{1,2})-([A-Za-z]{3})-(\d{4})\s+(\d{1,2}):(\d{2})(?::(\d{2}))?/.exec(
    String(stamp || "")
  );
  if (!match) return null;
  const month = MONTHS[match[2].toLowerCase()];
  if (month == null) return null;
  const utc = Date.UTC(
    Number(match[3]), month, Number(match[1]),
    Number(match[4]), Number(match[5]), Number(match[6] || 0)
  );
  const date = new Date(utc - IST_OFFSET_MINUTES * 60 * 1000);
  return Number.isNaN(date.getTime()) ? null : date;
}

function toDate(value) {
  if (!value) return null;
  const date = value instanceof Date ? value : new Date(value);
  return Number.isNaN(date.getTime()) ? null : date;
}

function num(value) {
  if (value == null || value === "") return null;
  const n = Number(value);
  return Number.isFinite(n) ? n : null;
}

const round2 = (n) => Math.round(n * 100) / 100;

/**
 * {bid, offered, times} for a book, from share counts only.
 *
 * The scraper writes this as book.total; books stored before it did are
 * summed here from the top-level categories, and only when every one of
 * them carries both figures — a total with a category missing from the
 * denominator is a larger number than the truth.
 */
export function bookTotal(book) {
  const stored = book?.total;
  if (stored && num(stored.times) != null) {
    return { bid: num(stored.bid), offered: num(stored.offered), times: num(stored.times) };
  }
  const rows = Array.isArray(book?.rows) ? book.rows : [];
  const top = rows.filter((row) => TOP_LEVEL.includes(row?.key));
  if (!top.length) return null;
  if (!top.every((row) => num(row.bid) != null && num(row.offered) > 0)) return null;
  const bid = top.reduce((sum, row) => sum + Number(row.bid), 0);
  const offered = top.reduce((sum, row) => sum + Number(row.offered), 0);
  return { bid, offered, times: round2(bid / offered) };
}

/**
 * The subscription to print for one IPO row.
 *
 * @returns {{
 *   source: "book"|"columns"|null, scope: "all"|"nse"|null,
 *   at: string|null, atDate: Date|null,
 *   total: number|null, qib: number|null, nii: number|null,
 *   retail: number|null, emp: number|null,
 *   other: {scope: string, times: number, at: string|null}|null,
 *   any: boolean
 * }}
 */
export function subscriptionView(ipo) {
  const book = ipo?.details?.category_bids;
  const rows = Array.isArray(book?.rows) ? book.rows : [];
  const priced = rows.filter((row) => num(row?.times) != null);
  const total = bookTotal(book);

  // A book is used when it can say something. One with bids but no
  // reservations (some SME issues) prices nothing; then the columns, which
  // hold NSE's own headline, are all there is.
  if (priced.length || total) {
    const by = (key) => num(rows.find((row) => row?.key === key)?.times);
    const scope = book.scope === "all" || book.scope === "nse" ? book.scope : null;
    const atDate = toDate(book.at_iso) || parseExchangeStamp(book.at);
    const other =
      book.other && num(book.other.times) != null
        ? { scope: book.other.scope, times: num(book.other.times), at: book.other.at || null }
        : null;
    return {
      source: "book",
      scope,
      at: book.at || null,
      atDate,
      // No silent fallback to the column for the total: when the book cannot
      // give one, the column may be from another scope and another hour.
      // It is used only for a book that prices no category at all.
      total: total ? total.times : priced.length ? null : num(ipo?.subscription_total),
      qib: by("qib"),
      nii: by("nii"),
      retail: by("retail"),
      emp: by("employee"),
      other,
      any: true,
    };
  }

  const columns = {
    total: num(ipo?.subscription_total),
    qib: num(ipo?.subscription_qib),
    nii: num(ipo?.subscription_nii),
    retail: num(ipo?.subscription_retail),
    emp: num(ipo?.subscription_emp),
  };
  const any = Object.values(columns).some((value) => value != null);
  return {
    source: any ? "columns" : null,
    // The issue list these come from is NSE's own book and carries no time.
    // That is known for the scraper as it runs today; for a row last written
    // by an older version it is not, so nothing is claimed.
    scope: null,
    at: null,
    atDate: null,
    ...columns,
    other: null,
    any,
  };
}

/** Minutes since midnight and weekday (0 = Sunday), both in IST. */
function istClock(date) {
  const shifted = new Date(date.getTime() + IST_OFFSET_MINUTES * 60 * 1000);
  return {
    minute: shifted.getUTCHours() * 60 + shifted.getUTCMinutes(),
    weekday: shifted.getUTCDay(),
    day: shifted.toISOString().slice(0, 10),
  };
}

/**
 * How current the figure is, in words a page can print.
 *
 *   final      bidding is over; this is the last book, not a stale one.
 *   live       taken within the last couple of hours of an open session.
 *   stale      the issue is taking bids right now and the book is old.
 *   previous   the issue is open but the market is not (evening, night,
 *              weekend): the last session's closing book is the right one.
 *   untimed    the exchange put no time on it.
 *   none       nothing to show.
 */
export function freshness(ipo, view, now = new Date()) {
  if (!view?.any) return { state: "none", ageMinutes: null };
  const status = ipo?.status;
  if (status && status !== "open" && status !== "upcoming") {
    return { state: "final", ageMinutes: null };
  }
  if (!view.atDate) return { state: "untimed", ageMinutes: null };

  const ageMinutes = Math.max(0, Math.round((now.getTime() - view.atDate.getTime()) / 60000));
  const clock = istClock(now);
  const trading =
    clock.weekday >= 1 && clock.weekday <= 5 &&
    clock.minute >= BID_OPEN_MINUTE && clock.minute < BID_CLOSE_MINUTE;
  if (!trading) {
    // After hours a book from this session's close is as fresh as it gets.
    // One from an earlier day is not, whatever the clock says.
    const bookDay = istClock(view.atDate).day;
    const lastSession = clock.minute >= BID_CLOSE_MINUTE ? clock.day : null;
    if (lastSession && bookDay < lastSession && clock.weekday >= 1 && clock.weekday <= 5) {
      return { state: "stale", ageMinutes };
    }
    return { state: "previous", ageMinutes };
  }
  // In session: allow for the minutes before the first book of the day.
  const sinceOpen = clock.minute - BID_OPEN_MINUTE;
  if (ageMinutes > STALE_AFTER_MINUTES && sinceOpen > STALE_AFTER_MINUTES) {
    return { state: "stale", ageMinutes };
  }
  if (ageMinutes > STALE_AFTER_MINUTES) return { state: "previous", ageMinutes };
  return { state: "live", ageMinutes };
}

/** "2 h 10 min", "45 min", "3 days". */
export function ageText(minutes) {
  if (minutes == null) return "";
  if (minutes < 60) return `${Math.max(1, minutes)} min`;
  if (minutes < 48 * 60) {
    const hours = Math.floor(minutes / 60);
    const rest = minutes % 60;
    return rest >= 5 ? `${hours} h ${rest} min` : `${hours} h`;
  }
  return `${Math.round(minutes / 1440)} days`;
}

const FIGURES = ["qib", "nii", "retail", "emp", "total"];

function sameFigures(a, b) {
  return FIGURES.every((key) => {
    const x = num(a[key]);
    const y = num(b[key]);
    return x == null && y == null ? true : x != null && y != null && round2(x) === round2(y);
  });
}

/**
 * Subscription history as distinct observations, oldest first.
 *
 * Each snapshot is placed at the time the EXCHANGE says it was true
 * (source_at) when the row has one, and at the time we stored it otherwise.
 * Rows that repeat the observation before them are dropped: the same source
 * time, or — for rows stored before source times were kept — the same
 * figures. Without this a book frozen at 5pm is drawn again on every later
 * run, and Sagar Defence's 22 Dec close appeared as a row for 23 Dec.
 */
export function observations(history) {
  const out = [];
  const sorted = (history || [])
    .filter((row) => row && (row.source_at || row.recorded_at))
    .map((row) => ({
      ...row,
      at: row.source_at || row.recorded_at,
      observed: Boolean(row.source_at),
    }))
    .sort((a, b) => new Date(a.at) - new Date(b.at));
  for (const row of sorted) {
    const prev = out[out.length - 1];
    if (prev) {
      const sameInstant =
        row.observed && prev.observed &&
        new Date(row.at).getTime() === new Date(prev.at).getTime();
      const scopeMoved = row.scope && prev.scope && row.scope !== prev.scope;
      if (sameInstant) continue;
      if (!row.observed && !scopeMoved && sameFigures(row, prev)) continue;
    }
    out.push(row);
  }
  return out;
}

function istDay(value) {
  return istClock(new Date(value)).day;
}

/**
 * One row per IST day — that day's last observation.
 *
 * `mixedScope` is true when the days do not all cover the same exchanges,
 * so a table can say that a step in the line may be a change of book rather
 * than a change in demand.
 */
export function dailyObservations(history) {
  const byDay = new Map();
  for (const row of observations(history)) {
    if (!FIGURES.some((key) => num(row[key]) != null)) continue;
    byDay.set(istDay(row.at), {
      date: istDay(row.at),
      at: row.at,
      observed: row.observed,
      scope: row.scope || null,
      qib: num(row.qib),
      nii: num(row.nii),
      retail: num(row.retail),
      emp: num(row.emp),
      total: num(row.total),
    });
  }
  const days = [...byDay.values()].sort((a, b) => a.date.localeCompare(b.date));
  const scopes = new Set(days.map((day) => day.scope).filter(Boolean));
  return { days, mixedScope: scopes.size > 1, allObserved: days.every((day) => day.observed) };
}

/**
 * A provisional reading of the two categories allotted by draw.
 *
 * NEVER A PROMISE. While bidding is open the book is still filling — most
 * of an issue's demand usually arrives on the last afternoon — so "it is
 * undersubscribed now" says nothing about the close. And after the close
 * the registrar's basis of allotment decides, not this division: invalid
 * and withdrawn applications drop out, an undersubscribed category can
 * receive spill-over, and the draw is by lot.
 *
 * @returns {null | {times: number, oversubscribed: boolean, oneIn: number|null,
 *                   phase: "provisional"|"final"}}
 */
export function allotmentEstimate(ipo, category = "retail") {
  if (!["open", "closed", "allotment"].includes(ipo?.status)) return null;
  const rows = ipo?.details?.category_bids?.rows || [];
  const row = rows.find((r) => r?.key === category);
  const times = num(row?.times ?? (category === "retail" ? subscriptionView(ipo).retail : null));
  if (times == null || times <= 0) return null;
  return {
    times,
    oversubscribed: times > 1,
    oneIn: times > 1 ? Math.max(2, Math.round(times)) : null,
    phase: ipo.status === "open" ? "provisional" : "final",
  };
}
