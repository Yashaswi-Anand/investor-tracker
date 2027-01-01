"""
The pipeline: fetch -> resolve locks -> derive -> write.

Called by run_once.py (single run) and scheduler.py (every N minutes).

Ordering matters here. Existing rows are read BEFORE derived fields are
computed, because a locked column (e.g. a GMP you maintain by hand) must be
the value that estimated_listing and the GMP history snapshot are based on.
Computing first and locking afterwards would leave the stored GMP saying one
thing and the numbers derived from it saying another.
"""

import datetime
import time
import traceback

import requests

import config
import db
import error_log
import util
from sources import gmp as gmp_source
from sources import handoff as handoff_source
from sources import kfin as kfin_source
from sources import nse
from sources import nse_bid as nse_bid_source
from sources import listing as listing_source
from sources import prices as prices_source
from sources import secondary as secondary_source
from sources import timetable as timetable_source


def effective_gmp(row, existing_row):
    """The GMP that will actually be in the database after this run.

    When 'gmp' is locked, the scraped value is discarded and the stored value
    wins — so everything downstream must use the stored value too.
    """
    locked = set((existing_row or {}).get("locked") or [])
    if "gmp" in locked:
        return (existing_row or {}).get("gmp")
    scraped = row.get("gmp")
    return scraped if scraped is not None else (existing_row or {}).get("gmp")


def gmp_is_observed(row, existing_row, today=None):
    """Whether this run actually has a premium worth recording in history.

    A locked GMP is maintained by hand and is authoritative on every run, so
    it keeps building a trend. But when the source gave us nothing and the
    value is not locked, effective_gmp falls back to the STORED number —
    appending that to gmp_history would record yesterday's premium as if it
    had been observed today, drawing a confident flat line straight through
    an outage. The GMP history is the one dataset nobody else has; it must
    not contain values we never saw.

    Nothing is recorded once the issue has listed. A grey market premium is a
    guess about a price that does not exist yet; the moment the share trades
    there IS a price, quoted all day, and the guess is not a second opinion
    about it. The source keeps publishing a number for a week or so after
    listing and recording it would draw the chart past the only point on it
    that was ever going to matter.
    """
    listing_date = effective_listing_date(row, existing_row)
    if listing_date and (today or util.ist_today()) >= listing_date:
        return False

    locked = set((existing_row or {}).get("locked") or [])
    if "gmp" in locked:
        return True
    return row.get("gmp") is not None


def effective_listing_date(row, existing_row):
    """The listing date that will actually be stored after this run.

    Mirrors effective_gmp. Two things matter here:

      * A locked listing_date must win, exactly as a locked GMP does.
        Without this, apply_locks correctly holds the column back while the
        status computed from the rejected value is still written — the lock
        protects the evidence and leaks the conclusion.
      * Everything is normalised to ISO first, because status is decided by
        comparing date strings. '01/09/2026' sorts BEFORE today's
        '2026-08-26', so an unnormalised value would promote an IPO that
        lists next month to 'listed' — and nothing ever demotes it.
    """
    locked = set((existing_row or {}).get("locked") or [])
    stored = util.to_date((existing_row or {}).get("listing_date"))
    if "listing_date" in locked:
        return stored
    return util.to_date(row.get("listing_date")) or stored


def fill_listing_dates(rows, existing):
    """Give rows with no listing date the day their shares first traded.

    Only fills a gap: a date from the timetable, or one an editor has locked
    (an empty one included), stands. Returns {slug: date} for what it filled.
    """
    filled = {}
    for row in rows:
        stored = existing.get(row["slug"]) or {}
        if effective_listing_date(row, stored) or "listing_date" in (stored.get("locked") or ()):
            continue
        day = prices_source.first_traded(
            (stored.get("details") or {}).get("prices"),
            row.get("close_date") or stored.get("close_date"),
        )
        if day:
            row["listing_date"] = filled[row["slug"]] = day
    return filled


def apply_status(row, existing_row, today=None):
    """Recompute status from the timetable, every row, every run.

    This used to only ever promote to 'listed'. Everything else was whatever
    the source said when it last saw the issue — and NSE keeps an issue marked
    'active' past its close date, then drops it from the list entirely. The
    result was four issues sitting on the site as 'open' with closing dates
    one to five days gone, with nothing in the system able to correct them.

    Deriving the whole ladder here instead means the timetable is the single
    authority, and a stored status can never outlive the dates it came from.
    """
    # Keep what we store in the column ISO too, so a source that hands us a
    # regional format can never reach Postgres ambiguously (03/04 is April 3
    # or March 4 depending on who is reading).
    normalised = util.to_date(row.get("listing_date"))
    if normalised:
        row["listing_date"] = normalised

    stored = existing_row or {}
    # Each date falls back to what is stored, so a run that carries only a
    # skeleton row still reasons about the full timetable.
    listing_date = effective_listing_date(row, existing_row)
    open_date = util.to_date(row.get("open_date")) or stored.get("open_date")
    close_date = util.to_date(row.get("close_date")) or stored.get("close_date")
    allotment_date = (
        util.to_date(row.get("allotment_date")) or stored.get("allotment_date")
    )

    # With no timetable at all there is nothing to derive from, and the
    # source's own guess is better than overwriting it with "upcoming".
    if not any((open_date, close_date, allotment_date, listing_date)):
        return row

    derived = util.derive_status(
        open_date,
        close_date,
        listing_date,
        allotment_date,
        today=today or util.ist_today(),
    )
    # "upcoming" is the ladder's fallback, not a finding. Reaching it without
    # an open or close date means only that no later milestone had a date to
    # match against — which is no reason to tell a reader that a closed issue
    # has not opened yet. Keep what we had.
    if derived == "upcoming" and not (open_date or close_date):
        return row
    row["status"] = derived
    return row


def merge_details(row, fallback, existing_row):
    """The company/issue detail blob, merged rather than replaced.

    Three sources feed one jsonb column and they fill DIFFERENT keys: NSE
    carries the issue mechanics, the fallback carries what the business
    actually is. A plain row.update() would let whichever ran last wipe the
    other, and a source being down for one run would erase what it found
    last week.

    NSE wins any key both supply — the rule is NSE first, others only to fill
    what it does not carry.
    """
    merged = dict((existing_row or {}).get("details") or {})
    merged.update(fallback or {})
    merged.update(row.get("details") or {})
    return merged or None


def compute_derived(row, gmp=None, existing_row=None):
    """Fill in values we can calculate rather than fetch.

    The price band and lot size fall back to what is already STORED when this
    run's scrape did not carry them, exactly as effective_gmp falls back.

    Reading only the fresh row was a real bug. NSE omits the band on some
    runs; on such a run `high` was None, so estimated_listing was left alone
    while gmp was written anyway. The two then drifted apart and stayed apart:
    Hy-Tech showed a ₹43 premium against a ₹53 band with an estimated listing
    of ₹98 — a figure that is 53 + 45, the premium from two days earlier.
    Nothing flagged it, because each number was individually plausible.
    """
    stored = existing_row or {}
    lot = row.get("lot_size") or stored.get("lot_size")
    high = row.get("price_band_high") or stored.get("price_band_high")
    board = row.get("board") or stored.get("board")
    # Recomputed every run, not just when the column is empty. It used to be
    # filled once and left alone, which meant a row carrying a figure from an
    # older rule kept it forever — exactly how every SME issue went on showing
    # a one-lot minimum after the rule became two. A locked column is still
    # safe: db.py strips those from the payload before it is sent.
    smallest = util.min_investment(lot, high, board)
    if smallest is not None:
        row["min_investment"] = smallest
    if gmp is not None and high and plausible_gmp(gmp, row, stored):
        row["estimated_listing"] = round(float(high) + float(gmp), 2)
    return row


def plausible_gmp(gmp, row, existing_row=None):
    """False for a "premium" that is really the issue's own price.

    This is the check that was missing between 17 and 21 Dec 2026. The source
    stopped publishing premiums and the value that came through in its place
    was the issue price, so 28 issues were stored with gmp == price_band_high
    and an estimated listing of exactly double. A premium that equals either
    end of the band to the rupee is that mistake, not a market reading, and
    one larger than the price itself is not something to publish unreviewed.
    """
    if gmp is None:
        return False
    stored = existing_row or {}
    low = row.get("price_band_low") or stored.get("price_band_low")
    high = row.get("price_band_high") or stored.get("price_band_high")
    try:
        value = float(gmp)
        bounds = [float(x) for x in (low, high) if x]
    except (TypeError, ValueError):
        return False
    if not bounds:
        return True
    if any(abs(value - bound) < 0.005 for bound in bounds):
        return False
    return abs(value) <= max(bounds)


# Columns that exist only to carry a grey market premium.
GMP_COLUMNS = ("gmp", "gmp_updated_at", "estimated_listing")


def retire_gmp(rows):
    """With GMP collection off, say so in the data rather than leaving the
    last stored value standing.

    Silence never blanks a column (db.apply_locks), which is right for an
    outage and wrong here: the stored premiums are known to be wrong, and a
    stale number in the database is one careless SELECT away from a page.
    A column an editor has locked is still theirs and is left alone.
    """
    for row in rows:
        for column in GMP_COLUMNS:
            row.pop(column, None)
        row["_clear"] = sorted(set(row.get("_clear") or ()) | set(GMP_COLUMNS))
    return rows


def run():
    """Execute one full scrape. Returns (ok, message, record_count)."""
    started = time.time()
    try:
        print("[1/9] Fetching from NSE (official)...")
        rows, fetch_failures = nse.fetch()
        print(f"      {len(rows)} IPOs")
        # Between seasons NSE's lists are truly empty, and the issues already
        # in flight still need their listing price, dates and status: from 30
        # Dec 2026 every run stopped here and all of them froze. Only an empty
        # answer after a failed request is an outage.
        if not rows and fetch_failures:
            message = "NSE returned no records"
            error_log.report("scrape", message)
            db.log_run("nse", False, 0, message,
                       int((time.time() - started) * 1000))
            return False, message, 0

        # NSE stops listing an IPO within a day or two of it closing, which
        # is usually BEFORE it lists. Pull those back in, or they freeze at
        # 'closed' forever with an empty timetable — every later stage works
        # from this list.
        try:
            carried = db.fetch_unfinished([row["slug"] for row in rows])
            if carried:
                print(f"      + {len(carried)} still in flight, no longer listed by NSE")
                rows.extend(carried)
        except requests.RequestException as error:
            # Enrichment, not the point of the run: NSE's own rows still write.
            print(f"      (could not read in-flight IPOs: {error})")

        # Issues NSE does not host. Added after the carry-forward so a BSE
        # SME row that was carried as a skeleton is replaced by its full row
        # while the list still shows it, and kept as the skeleton afterwards.
        try:
            extra, extra_ok = secondary_source.fetch(rows)
        except Exception as error:  # noqa: BLE001 - coverage, not the run
            print(f"      (secondary coverage unavailable: {error})")
            extra, extra_ok = [], False
        if not extra_ok:
            fetch_failures.append("secondary:list")
            error_log.report(
                "scrape / BSE SME coverage",
                "Secondary IPO list unavailable; BSE SME issues were not refreshed",
                level="warning",
            )
        if extra:
            fresh = {row["slug"] for row in extra}
            rows = [row for row in rows if row["slug"] not in fresh] + extra
            print(f"      + {len(extra)} BSE SME issues from the secondary list")

        print(f"[2/9] GMP source: {config.GMP_SOURCE}")
        gmp_by_slug = gmp_source.fetch(rows)
        for row in rows:
            if row["slug"] in gmp_by_slug:
                row["gmp"] = gmp_by_slug[row["slug"]]
                row["gmp_updated_at"] = row["updated_at"]

        # Read before the timetable fetch, not just before deriving: knowing
        # which IPOs already have their dates is what keeps that fetch down to
        # a handful of requests instead of one per IPO per run.
        print("[3/9] Reading existing rows (locks + stored GMP)...")
        existing = db.fetch_existing([row["slug"] for row in rows])
        locked_count = sum(1 for slug in existing if existing[slug]["locked"])
        print(f"      {locked_count} IPOs have locked columns (left untouched)")

        print("[4/9] Timetable + registrar (only for IPOs still missing it)...")
        timetable_by_slug = timetable_source.fetch(rows, existing)
        for row in rows:
            update = dict(timetable_by_slug.get(row["slug"], {}))
            # Pulled out before the update so it cannot overwrite what NSE
            # already put in row["details"] — see merge_details.
            fallback_details = update.pop("details", None)
            row.update(update)
            details = merge_details(row, fallback_details, existing.get(row["slug"]))
            if details:
                row["details"] = details
        print(f"      {len(timetable_by_slug)} IPOs gained timetable data")

        # After the registrar is known, because that is how the rows are
        # chosen. Two public static files per run however many issues KFin
        # holds; nothing identifying goes anywhere near it. An id, once
        # found, is kept — a run that cannot read the directory adds nothing
        # and erases nothing.
        print("[5/9] KFin lookup ids (from their own portal page)...")
        try:
            lookup_by_slug = kfin_source.fetch(rows, existing)
        except Exception as error:  # noqa: BLE001 - a convenience, not the run
            print(f"      (kfin unavailable: {error})")
            error_log.report("scrape / KFin lookup ids", f"KFin unavailable: {error}", level="warning")
            lookup_by_slug = {}
        for row in rows:
            lookup = lookup_by_slug.get(row["slug"])
            if lookup:
                merged = dict(row.get("details") or {})
                merged["lookup"] = lookup
                row["details"] = merged
        print(f"      {len(lookup_by_slug)} KFin issues carry a lookup id")

        # The registrars we cannot check FOR the reader still publish the name
        # they file each issue under, in the same list their own page loads
        # before any CAPTCHA exists. Reading it turns "pick the company" into
        # "pick THIS one" — no identifier sent, no challenge touched.
        try:
            handoff_by_slug = handoff_source.fetch(rows, existing)
        except Exception as error:  # noqa: BLE001 - a convenience, not the run
            print(f"      (handoff names unavailable: {error})")
            error_log.report("scrape / registrar names", f"Handoff names unavailable: {error}", level="warning")
            handoff_by_slug = {}
        for row in rows:
            named = handoff_by_slug.get(row["slug"])
            if named:
                merged = dict(row.get("details") or {})
                merged["handoff"] = named
                row["details"] = merged
        print(f"      {len(handoff_by_slug)} issues carry the registrar's own name")

        # Which issues the exchange's own bid verification still holds. The
        # allotment page offers NSE beside the registrar, and that offer is
        # only honest for an issue NSE can answer for -- anything else comes
        # back "not Bided / Processed from NSE", which reads like a verdict.
        # One list per run, read from the same endpoint their page uses to
        # fill its dropdown. A run that cannot read it leaves the flag alone
        # rather than withdrawing a link that worked.
        try:
            nse_bid_by_slug = nse_bid_source.fetch(rows)
        except Exception as error:  # noqa: BLE001 - a link, not the run
            print(f"      (nse bid list unavailable: {error})")
            error_log.report("scrape / NSE bid list", f"NSE bid list unavailable: {error}", level="warning")
            nse_bid_by_slug = {}
        for row in rows:
            if nse_bid_by_slug.get(row["slug"]):
                merged = dict(row.get("details") or {})
                merged["nse_bid"] = True
                row["details"] = merged
        print(f"      {len(nse_bid_by_slug)} issues are covered by NSE bid verification")

        # An issue already trading has listed, whatever the timetable source
        # did or did not say. Here, so the listing price below can be read too.
        for slug, day in fill_listing_dates(rows, existing).items():
            print(f"      {slug}: listed {day}, from its first trading day")

        # After the timetable, because it needs listing_date, and before the
        # derive step, because apply_listing_status reads the same column.
        print("[6/9] Listing price (only for IPOs that have already listed)...")
        listing_by_slug = listing_source.fetch(rows, existing)
        for row in rows:
            row.update(listing_by_slug.get(row["slug"], {}))
        print(f"      {len(listing_by_slug)} IPOs gained a listing price")
        for slug in listing_source.clear_wrong_gains(rows, existing):
            print(f"      {slug}: stored gain was not measured from its issue price, cleared")

        # After the listing price, because it shares the same archive and the
        # same listing_date, and before the write so the bars go out with the
        # rest of the row.
        print("[7/9] Daily prices for IPOs that have already listed...")
        try:
            prices_by_slug = prices_source.fetch(rows, existing)
        except Exception as error:  # noqa: BLE001 - a chart is not worth a run
            print(f"      (prices unavailable: {error})")
            error_log.report("scrape / daily prices", f"Prices unavailable: {error}", level="warning")
            prices_by_slug = {}
        for row in rows:
            bars = prices_by_slug.get(row["slug"])
            if bars:
                merged = dict(row.get("details") or {})
                merged["prices"] = bars
                row["details"] = merged
        print(f"      {len(prices_by_slug)} IPOs gained daily bars")

        print("[8/9] Computing derived fields from the effective GMP...")
        effective = {}
        observed = set()
        today = util.ist_today()
        gmp_on = config.GMP_SOURCE not in ("none", "")
        for row in rows:
            existing_row = existing.get(row["slug"])
            value = effective_gmp(row, existing_row) if gmp_on else None
            # A value that fails the sanity check is dropped here, before it
            # can reach the row, the estimate or the history table.
            if value is not None and not plausible_gmp(value, row, existing_row):
                print(f"      GMP for {row['slug']} rejected as implausible ({value})")
                row.pop("gmp", None)
                row.pop("gmp_updated_at", None)
                value = None
            effective[row["slug"]] = value
            if value is not None and gmp_is_observed(row, existing_row, today):
                observed.add(row["slug"])
            compute_derived(row, value, existing_row)
            apply_status(row, existing_row)
        if not gmp_on:
            retire_gmp(rows)

        print("[9/9] Writing to Supabase...")
        payload = db.apply_locks(rows, existing)
        written = db.upsert_ipos(payload)

        # History uses the effective GMP, so a hand-maintained value still
        # builds a trend and never disagrees with what the site displays.
        # Slugs whose premium was not actually observed this run are skipped,
        # so an outage leaves a gap in the chart rather than a fabricated
        # flat line — see gmp_is_observed.
        snapshots = [
            {"slug": slug, "gmp": value}
            for slug, value in effective.items()
            if value is not None and slug in observed
        ]
        gmp_written = db.append_gmp_history(snapshots)
        sub_written = db.append_subscription_history(rows)

        duration = int((time.time() - started) * 1000)
        message = (
            f"{written} IPOs, {gmp_written} GMP snapshots, "
            f"{sub_written} subscription snapshots"
        )
        if fetch_failures:
            # Surfaced in scrape_runs so a degraded run is visible rather
            # than looking identical to a clean one.
            message += f" ({len(fetch_failures)} enrichment failures)"
        print(f"Done in {duration / 1000:.1f}s — {message}")
        db.log_run("nse", True, written, message, duration)
        return True, message, written

    except Exception as error:  # noqa: BLE001 — the scheduler must not die
        duration = int((time.time() - started) * 1000)
        message = f"{type(error).__name__}: {error}"
        print("FAILED:", message)
        traceback.print_exc()
        error_log.report_exception("scrape", error)
        db.log_run("nse", False, 0, message, duration)
        return False, message, 0
