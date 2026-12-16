/**
 * How much an application costs, and who is allowed to make it.
 *
 * SEBI splits an Indian book by the RUPEE VALUE of the bid, not by who is
 * bidding: up to two lakh is retail, two to ten lakh is small-HNI, above ten
 * lakh is big-HNI. Applicants care about the boundaries because a bid one
 * lot over the retail line stops competing in the retail lottery — where
 * allotment is by draw and a small application is as good as a large one —
 * and starts competing in a proportionate pool where it is not.
 *
 * Nothing here needs a new source. The ladder is arithmetic over the lot
 * size and the top of the price band, both of which we already store; the
 * thresholds are the regulator's, fixed, and stated below so a reader can
 * check the sum rather than trust it.
 */

/** SEBI's bid-value bands, in rupees. */
export const RETAIL_CAP = 200000;
export const SHNI_CAP = 1000000;

/** The smallest SME application, in lots (SEBI, from 2025). */
export const SME_MIN_LOTS = 2;

/**
 * The lot ladder: the cheapest and dearest application in each category.
 *
 * Priced at the TOP of the band, which is what an applicant actually pays
 * at cut-off and what the exchange uses to police the limits. Pricing at
 * the floor would put a bid over the line that the floor kept under it.
 *
 * Returns [] when we do not hold a lot size or a band — better an absent
 * table than one built on a guess about either.
 */
export function lotLadder(ipo) {
  const lot = Number(ipo?.lot_size);
  const price = Number(ipo?.price_band_high);
  if (!Number.isFinite(lot) || !Number.isFinite(price) || lot <= 0 || price <= 0) {
    return [];
  }

  const perLot = lot * price;
  const under = (cap) => Math.floor(cap / perLot);
  const row = (label, lots, note) =>
    lots > 0
      ? { label, lots, shares: lots * lot, amount: lots * perLot, note }
      : null;
  const shniMax = under(SHNI_CAP);

  // SME is not the mainboard ladder with a higher floor. An individual on an
  // SME issue applies for the minimum — two lots — and nothing else; any
  // larger bid is NII, so S-HNI starts at three lots. The earlier ladder
  // began SME at one lot, a bid the exchange does not accept there.
  let rows;
  if (String(ipo?.board || "").toLowerCase() === "sme") {
    const nii = SME_MIN_LOTS + 1;
    rows = [
      row("Individual (min)", SME_MIN_LOTS, "the only size an individual applies for"),
      row("S-HNI (min)", nii, "first bid above the individual minimum"),
      shniMax > nii ? row("S-HNI (max)", shniMax, "most that stays under ₹10L") : null,
      row("B-HNI (min)", Math.max(shniMax + 1, nii), "first bid over ₹10L"),
    ];
  } else {
    const retailMax = under(RETAIL_CAP);
    rows = [
      row("Retail (min)", 1, "one lot, the smallest bid allowed"),
      row("Retail (max)", retailMax, "most that stays under ₹2L"),
      row("S-HNI (min)", retailMax + 1, "first bid over ₹2L"),
      row("S-HNI (max)", shniMax, "most that stays under ₹10L"),
      row("B-HNI (min)", shniMax + 1, "first bid over ₹10L"),
    ];
  }

  // Deduplicate by lot count: on a very expensive lot, "first bid over ₹2L"
  // and "first bid over ₹10L" can land on the same application, and printing
  // it twice would suggest two different rungs where there is one.
  const seen = new Set();
  return rows.filter((r) => r && !seen.has(r.lots) && seen.add(r.lots));
}

/**
 * The odds of a minimum application being allotted in a lottery category:
 * retail, or sHNI ("nii_small") since 2022. Null once the draw is done, or
 * when there is no figure to read.
 *
 * Read from the category's subscription in SHARES, which gives a floor on
 * the odds rather than the odds: it counts every applicant as bidding the
 * minimum, and many bid more, so fewer applications chase the same lots.
 * "At least 1 in 58" is what the figure supports, and all the page says.
 */
export function allotmentChance(ipo, category = "retail") {
  if (!["open", "closed", "allotment"].includes(ipo?.status)) return null;
  const row = ((ipo?.details || {}).category_bids?.rows || []).find(
    (r) => r.key === category
  );
  const times = Number(
    row?.times ?? (category === "retail" ? ipo?.subscription_retail : null)
  );
  if (!Number.isFinite(times) || times <= 0) return null;
  const level =
    times <= 1 ? "high" : times <= 3 ? "good" : times <= 15 ? "low" : "very-low";
  return {
    times,
    level,
    oneIn: times <= 1 ? null : Math.max(2, Math.round(times)),
  };
}

/**
 * Applications in a category: NSE's own count when it publishes one, and
 * otherwise the MOST there could be — the shares bid divided by the
 * smallest application that category accepts. {count, estimated} or null.
 *
 * The estimate is a ceiling, not a guess at the real number: every
 * applicant who bid more than the minimum makes the true count smaller.
 * QIBs are left out; a count of institutions is not what anyone asks.
 */
export function applicationCount(ipo, row) {
  if (!row || row.key === "qib") return null;
  if (row.applications) return { count: row.applications, estimated: false };
  const lot = Number(ipo?.lot_size);
  const price = Number(ipo?.price_band_high);
  if (!row.bid || !Number.isFinite(lot) || lot <= 0) return null;
  const sme = String(ipo?.board || "").toLowerCase() === "sme";
  const perLot = Number.isFinite(price) && price > 0 ? lot * price : null;
  const retailMax = perLot ? Math.floor(RETAIL_CAP / perLot) : null;
  const shniMax = perLot ? Math.floor(SHNI_CAP / perLot) : null;
  const minLots = {
    retail: sme ? SME_MIN_LOTS : 1,
    employee: sme ? SME_MIN_LOTS : 1,
    shareholder: sme ? SME_MIN_LOTS : 1,
    nii_small: sme ? SME_MIN_LOTS + 1 : retailMax != null ? retailMax + 1 : null,
    nii: sme ? SME_MIN_LOTS + 1 : retailMax != null ? retailMax + 1 : null,
    nii_big: shniMax != null ? Math.max(shniMax + 1, sme ? SME_MIN_LOTS + 1 : 1) : null,
  }[row.key];
  if (!minLots || minLots <= 0) return null;
  const count = Math.floor(row.bid / (minLots * lot));
  return count > 0 ? { count, estimated: true } : null;
}

/** Shares bid for, as rupees in crore at the top of the band; null if unknown. */
export function demandCrore(ipo, row) {
  const price = Number(ipo?.price_band_high);
  if (!row?.bid || !Number.isFinite(price) || price <= 0) return null;
  return (row.bid * price) / 1e7;
}

/**
 * Category rows NSE published, with the share of the book each was given —
 * and the time NSE last wrote them.
 *
 * Shares bid and applications come from NSE's live bidDetails; shares
 * offered and the ratio, when NSE publishes them at all, come from its
 * category table. The timestamp is the live one, and it is not decoration:
 * the category table lags badly — measured three days behind on an issue
 * that had gone from twelve times subscribed to twenty-three — so anything
 * sourced from it is the half that can be stale.
 */
export function categoryRows(details) {
  const book = (details || {}).category_bids;
  const rows = Array.isArray(book?.rows) ? book.rows : [];
  if (!rows.length) return [];

  // The sub-rows of NII already sit inside the NII total, so a percentage
  // taken against their sum would count that book twice.
  const top = rows.filter((r) => !r.key.startsWith("nii_"));
  // A share of the book is only meaningful when the whole book is in the
  // denominator. Rows come from NSE's live response and reservations from
  // its category table, which does not carry every row — so with QIB's
  // reservation alone the arithmetic said QIB had 100% of an issue whose
  // retail half was three times larger. Either every top-level row has its
  // reservation or no percentage is shown.
  const complete = top.length > 0 && top.every((r) => r.offered);
  const base = complete ? top.reduce((sum, r) => sum + r.offered, 0) : 0;

  // Applications used to live in their own details key. Rows written before
  // that changed still hold them there, and those issues have closed, so
  // nothing will ever rewrite them — read the old shape rather than drop a
  // column off every page that already had one.
  const legacy = new Map(
    ((details || {}).applications || []).map((a) => [a.key, a.applications])
  );

  return rows.map((r) => ({
    ...r,
    nested: r.key.startsWith("nii_"),
    pct: base && r.offered ? (r.offered / base) * 100 : null,
    applications: r.applications ?? legacy.get(r.key) ?? null,
  }));
}

/** When the book shown was last written, or null if we do not know. */
export function categoryStamp(details) {
  return (details || {}).category_bids?.at || null;
}

/**
 * Which exchanges the book covers: "all" for the combined NSE+BSE table,
 * "nse" when that table was too stale to use and NSE's own was read instead.
 *
 * Worth printing. On a mainboard issue the two differ by half again —
 * measured at 3.88 crore shares on NSE against 5.83 crore across both — so
 * a reader comparing this table to a figure quoted elsewhere needs to know
 * which of the two they are looking at.
 */
export function categoryScope(details) {
  return (details || {}).category_bids?.scope || null;
}
