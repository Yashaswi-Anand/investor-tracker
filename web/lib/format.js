/** Display formatting helpers — pure, shared by every component. */

/** IPOs are an Indian market, so every date and time is rendered in IST. */
export const IST_TIMEZONE = "Asia/Kolkata";

export const inr = (n) =>
  n == null ? "—" : `₹${Number(n).toLocaleString("en-IN")}`;

export const times = (n) => (n == null ? "—" : `${Number(n).toFixed(2)}x`);

/**
 * "When does it open and close?", in the tense the dates are in.
 *
 * It was always written in the future, so an issue three months on the
 * market still said "Listing is expected on 24 Sept".
 */
export function datesAnswer(ipo, today = istToday()) {
  const day = (d) => String(d).slice(0, 10);
  const { open_date: open, close_date: close, listing_date: listing, status } = ipo;
  const opened = open && day(open) <= today ? "opened" : "opens";
  // On the closing day itself bidding is still on until 5 pm.
  const closed =
    close && (day(close) < today || ["closed", "allotment", "listed"].includes(status))
      ? "closed"
      : "closes";
  const base = `The issue ${opened} on ${fmtDate(open, true)} and ${closed} on ${fmtDate(close, true)}`;
  if (!listing) return `${base}.`;
  return status === "listed"
    ? `${base}. The shares listed on ${fmtDate(listing, true)}.`
    : `${base}. Listing is expected on ${fmtDate(listing, true)}.`;
}

export function fmtDate(d, withYear = false) {
  if (!d) return "—";
  // Parse as UTC midnight and print in UTC: the value is a calendar date with
  // no time component, so shifting it into any timezone can move it a day.
  return new Date(`${d}T00:00:00Z`).toLocaleDateString("en-IN", {
    day: "numeric",
    month: "short",
    timeZone: "UTC",
    ...(withYear ? { year: "numeric" } : {}),
  });
}

/** A real timestamp (not a calendar date) rendered in IST. */
export function fmtDateTime(value) {
  if (!value) return "—";
  return new Date(value).toLocaleString("en-IN", { timeZone: IST_TIMEZONE });
}

/**
 * "7 Sept 2026, 2:03 pm" — the same instant, unambiguously.
 *
 * toLocaleString's numeric form gives 7/9/2026, which is 7 September to an
 * Indian reader and 9 July to an American one. On a page whose entire claim
 * is that its figures are from today, the timestamp is the last thing that
 * should need a guess about which half is the month.
 */
export function fmtStamp(value) {
  if (!value) return "—";
  return new Date(value).toLocaleString("en-IN", {
    timeZone: IST_TIMEZONE,
    day: "numeric",
    month: "short",
    year: "numeric",
    hour: "numeric",
    minute: "2-digit",
  });
}

/** Clock time of a timestamp in IST, e.g. "2:24 pm". */
export function fmtTime(value) {
  if (!value) return "—";
  return new Date(value).toLocaleTimeString("en-IN", {
    timeZone: IST_TIMEZONE,
    hour: "numeric",
    minute: "2-digit",
  });
}

export function fmtShortDate(value) {
  if (!value) return "—";
  return new Date(value).toLocaleDateString("en-IN", {
    timeZone: IST_TIMEZONE,
    day: "numeric",
    month: "short",
  });
}

/**
 * Today's calendar date in IST as 'YYYY-MM-DD'.
 *
 * Using the server's UTC date would leave the day's milestones unmarked for
 * the first 5.5 hours of every Indian day.
 */
export function istToday() {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: IST_TIMEZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date());
}

/**
 * Whole days from today (IST) until a calendar date; negative once it is past.
 *
 * Both sides are parsed as UTC midnight so the subtraction counts calendar
 * days rather than elapsed hours — otherwise a date could round to the wrong
 * day depending on when the page happened to render.
 */
/* ==========================================================================
   Minimum application
   ========================================================================== */

/**
 * SME issues cannot be applied for one lot at a time; the smallest order is
 * two. Mainboard is one, and the exchange sets the lot so that one lands near
 * ₹15,000. On the SME board the lot is already worth ₹1.1–1.3 lakh and the
 * minimum application is two of them.
 *
 * Kept alongside the scraper's copy of the same rule in util.py. Neither side
 * can read the other, but the figure is derived rather than published — NSE
 * gives the lot and the band and nothing about the smallest order — so it has
 * to exist in both, and both are written to say the same thing.
 */
export const MIN_LOTS_SME = 2;

export const minLots = (ipo) =>
  (ipo?.board || "").trim().toLowerCase() === "sme" ? MIN_LOTS_SME : 1;

/** The smallest cheque an applicant can write, at the top of the band. */
export function minInvestment(ipo) {
  const lot = Number(ipo?.lot_size);
  const high = Number(ipo?.price_band_high);
  if (!lot || !high) return null;
  return Math.round(lot * high * minLots(ipo));
}

/** "2 lots · 2,400 shares" — what the minimum above actually buys. */
export function minLotsLabel(ipo) {
  const lots = minLots(ipo);
  const lot = Number(ipo?.lot_size);
  if (!lot) return null;
  const shares = (lot * lots).toLocaleString("en-IN");
  return `${lots} lot${lots === 1 ? "" : "s"} · ${shares} shares`;
}

/* ==========================================================================
   Periods — "this month", "last week" and friends
   ========================================================================== */

/**
 * The windows the dashboard can be narrowed to.
 *
 * Ordered nearest-first because that is the order they are wanted in, and
 * "All time" leads because it is the escape hatch from all the others.
 */
export const PERIODS = [
  { key: "all", label: "All time" },
  { key: "this-week", label: "This week" },
  { key: "last-week", label: "Last week" },
  { key: "this-month", label: "This month" },
  { key: "last-month", label: "Last month" },
];

export const PERIOD_KEYS = PERIODS.map((p) => p.key);
export const DEFAULT_PERIOD = "this-month";

export const periodLabel = (key) =>
  (PERIODS.find((p) => p.key === key) || PERIODS[0]).label;

const iso = (date) => date.toISOString().slice(0, 10);

/**
 * The first and last day of a period, as IST calendar dates.
 *
 * Built on UTC arithmetic over the IST date string rather than on local Date
 * objects: the server runs in UTC and the reader may be anywhere, and a
 * period called "this month" must mean the same days to both. Weeks start on
 * Monday, which is how a working week is counted here.
 *
 * Returns null for "all", which every caller reads as "no bound".
 */
export function periodRange(key, today = istToday()) {
  if (!key || key === "all") return null;

  const [year, month, day] = today.split("-").map(Number);
  const base = new Date(Date.UTC(year, month - 1, day));
  const shift = (from, days) =>
    new Date(from.getTime() + days * 24 * 60 * 60 * 1000);

  switch (key) {
    case "this-week":
    case "last-week": {
      // getUTCDay is 0 for Sunday, so Sunday is six days into its week.
      const sinceMonday = (base.getUTCDay() + 6) % 7;
      const monday = shift(base, -sinceMonday - (key === "last-week" ? 7 : 0));
      return { from: iso(monday), to: iso(shift(monday, 6)) };
    }
    case "this-month":
    case "last-month": {
      const offset = key === "last-month" ? -1 : 0;
      const first = new Date(Date.UTC(year, month - 1 + offset, 1));
      // Day 0 of the next month is the last day of this one, leap years and
      // all — no table of month lengths to get wrong.
      const last = new Date(Date.UTC(year, month + offset, 0));
      return { from: iso(first), to: iso(last) };
    }
    default:
      return null;
  }
}

/**
 * Does anything about this IPO happen inside the window?
 *
 * Any of its three dates counts, not one chosen "primary" date. An issue that
 * opened in August and lists in September belongs to both months, and a
 * reader asking for September wants to see it; picking a single date would
 * hide it from one of the two.
 *
 * An IPO with no dates at all is never hidden. It has not told us when it
 * happens, and dropping it would be asserting something we do not know.
 */
export function inPeriod(ipo, range) {
  if (!range) return true;
  const dates = [ipo.open_date, ipo.close_date, ipo.listing_date].filter(Boolean);
  if (!dates.length) return true;
  return dates.some((date) => date >= range.from && date <= range.to);
}

export function daysUntil(date, today = istToday()) {
  if (!date) return null;
  const from = Date.parse(`${today}T00:00:00Z`);
  const to = Date.parse(`${date}T00:00:00Z`);
  if (Number.isNaN(from) || Number.isNaN(to)) return null;
  return Math.round((to - from) / 86400000);
}

/**
 * The next thing about to happen to this IPO: {text, urgent} or null.
 *
 * Every stage gets a countdown, not just the open one — an upcoming issue
 * counts down to its open date, a live one to its close, and a closed one to
 * its listing. Which date matters depends entirely on where the IPO is, so
 * reading a single date would be wrong for two thirds of the table.
 *
 * `urgent` marks the day it actually happens, which is the only one worth
 * colouring differently.
 */
export function timelineDays(ipo, today = istToday()) {
  if (!ipo) return null;
  const date = {
    upcoming: ipo.open_date,
    open: ipo.close_date,
    closed: ipo.listing_date,
  }[String(ipo.status || "").toLowerCase()];
  if (!date) return null;

  const days = daysUntil(date, today);
  // A date already past means the scraper has not caught up with the status
  // yet; showing "-2 days left" would be worse than showing nothing.
  return days == null || days < 0 ? null : days;
}

const TIMELINE_WORDS = {
  upcoming: {
    now: "Opens today",
    one: "Opens tomorrow",
    many: (n) => `Opens in ${n} days`,
  },
  open: {
    now: "Last day",
    one: "1 day left",
    many: (n) => `${n} days left`,
  },
  closed: {
    now: "Lists today",
    one: "Lists tomorrow",
    many: (n) => `Lists in ${n} days`,
  },
};

export function timelineLabel(ipo, today = istToday()) {
  const days = timelineDays(ipo, today);
  if (days == null) return null;
  const words = TIMELINE_WORDS[String(ipo.status || "").toLowerCase()];
  if (!words) return null;
  if (days === 0) return { text: words.now, urgent: true };
  return { text: days === 1 ? words.one : words.many(days), urgent: false };
}

/**
 * Issue size in ₹ crore: {value, exact} or null.
 *
 * The issuer's own wording is preferred because it is exact. Failing that we
 * derive it from shares x cap price, which lands close but not on the nose
 * (the real figure depends on the final cut-off price) — hence `exact`, so
 * the display can say so rather than presenting a guess as a fact.
 */
export function issueSizeCrore(ipo) {
  // The whole offer is the fresh issue PLUS the offer for sale, and the
  // scraper reads both halves out of the issuer's sentence. Preferring them
  // over the regex below is not a refinement, it is a correction: that
  // pattern takes the FIRST amount in the prose, which is always the fresh
  // half, so Glass Wall was published at ₹60 Cr against a real ₹428 Cr and
  // Kanohar at ₹300 Cr against ₹1,056 Cr.
  const split = (ipo?.details || {}).issue_split;
  if (split) {
    const price = Number(ipo?.price_band_high);
    // A half given in shares needs the cap price to become rupees, and the
    // result is then only as exact as the final cut-off price makes it.
    const half = (crore, shares) =>
      crore != null
        ? { value: Number(crore), exact: true }
        : shares != null && Number.isFinite(price) && price > 0
          ? { value: (Number(shares) * price) / 1e7, exact: false }
          : null;
    const fresh = half(split.fresh_cr, split.fresh_shares);
    const ofs = half(split.ofs_cr, split.ofs_shares);
    const parts = [fresh, ofs].filter(Boolean);
    if (parts.length) {
      const value = parts.reduce((sum, p) => sum + p.value, 0);
      if (Number.isFinite(value) && value > 0) {
        return { value, exact: parts.every((p) => p.exact) };
      }
    }
  }

  const match = String(ipo?.issue_size || "").match(
    /([\d,]+(?:\.\d+)?)\s*(million|billion|crore|lakh)/i
  );
  if (match) {
    const amount = Number(match[1].replace(/,/g, ""));
    const unit = match[2].toLowerCase();
    const crore =
      unit === "crore" ? amount
      : unit === "million" ? amount / 10
      : unit === "billion" ? amount * 100
      : amount / 100;
    if (Number.isFinite(crore) && crore > 0) return { value: crore, exact: true };
  }
  if (ipo?.issue_size_shares && ipo?.price_band_high) {
    const crore =
      (Number(ipo.issue_size_shares) * Number(ipo.price_band_high)) / 1e7;
    if (Number.isFinite(crore) && crore > 0) return { value: crore, exact: false };
  }
  return null;
}

export function fmtIssueSize(ipo) {
  const size = issueSizeCrore(ipo);
  if (!size) return "—";
  const rupees = `₹${size.value.toLocaleString("en-IN", {
    maximumFractionDigits: size.value >= 100 ? 0 : 1,
  })} Cr`;
  return size.exact ? rupees : `≈${rupees}`;
}

/**
 * Serialise a JSON-LD object for embedding in a <script> tag.
 *
 * Company names come from a scraped source, so a literal '<' in the data
 * could close the script element early. Escaping the three characters that
 * matter keeps the JSON valid while making that impossible.
 */
export function safeJsonLd(data) {
  return JSON.stringify(data)
    .replace(/</g, "\\u003c")
    .replace(/>/g, "\\u003e")
    .replace(/&/g, "\\u0026");
}

/** IST calendar date ('YYYY-MM-DD') of any timestamp. */
export function istDateOf(value) {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone: IST_TIMEZONE,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date(value));
}

/**
 * Collapse 30-minute GMP snapshots into one point per IST day — the day's
 * last recorded value — sorted oldest first.
 *
 * The scraper writes ~48 rows a day per IPO; readers care about the
 * day-over-day movement, not every tick, so this is what the history table,
 * the trend bars and the dashboard delta are all built from.
 */
export function dailyLatest(history, fields = ["gmp"]) {
  const byDay = new Map();
  for (const point of history || []) {
    if (!point || !point.recorded_at) continue;
    // A snapshot counts if it carries any of the fields asked for. Requiring
    // all of them would drop a subscription row taken before the QIB book
    // opened, losing that whole day from the table.
    if (!fields.some((field) => point[field] != null)) continue;

    const date = istDateOf(point.recorded_at);
    const existing = byDay.get(date);
    if (existing && point.recorded_at <= existing.recorded_at) continue;

    const entry = { date, recorded_at: point.recorded_at };
    for (const field of fields) {
      entry[field] = point[field] == null ? null : Number(point[field]);
    }
    byDay.set(date, entry);
  }
  return [...byDay.values()].sort((a, b) => a.date.localeCompare(b.date));
}

/** The GMP series — one point per IST day. */
export function dailySeries(history) {
  return dailyLatest(history, ["gmp"]);
}

/** Signed rupee delta for display: "+₹12" / "−₹4" / null when flat or unknown. */
export function fmtDelta(delta) {
  if (delta == null || Number.isNaN(Number(delta)) || Number(delta) === 0) return null;
  const n = Number(delta);
  return `${n > 0 ? "+" : "−"}₹${Math.abs(n).toLocaleString("en-IN")}`;
}

export function priceBand(ipo) {
  // Only the upper price is known for an issue covered from the secondary
  // list. One real number is shown as one number, not as a dash.
  if (ipo.price_band_low == null && ipo.price_band_high != null) return inr(ipo.price_band_high);
  if (ipo.price_band_low == null || ipo.price_band_high == null) return "—";
  if (ipo.price_band_low === ipo.price_band_high) return inr(ipo.price_band_high);
  return `${inr(ipo.price_band_low)} – ${inr(ipo.price_band_high)}`;
}

/** GMP as a % of the upper price band. */
export function gmpPercent(ipo) {
  if (ipo.gmp == null || !ipo.price_band_high) return null;
  return (ipo.gmp / ipo.price_band_high) * 100;
}

export const STATUS_LABEL = {
  open: "Open",
  upcoming: "Upcoming",
  closed: "Closed",
  // Between the close and the listing, which is the stretch readers care
  // about most — it is when they find out whether they got any.
  allotment: "Allotment",
  listed: "Listed",
};
