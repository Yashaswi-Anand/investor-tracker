"""
Listing-day price, from NSE's daily bhavcopy archive.

WHY AN ARCHIVE AND NOT A QUOTE
    A live quote could only ever answer on the listing day itself, and the
    scraper is never looking on exactly that day — an IPO drops off NSE's
    lists before it lists, and the archive file for the listing date is not
    published until about 16:30 IST that evening. The bhavcopy is indexed by
    date, so a listing can be read back days or weeks later. Verified: a
    14-day-old listing returned its full OHLC.

WHY THE ISSUE PRICE COMES FROM THE SAME ROW
    On a listing day the row's PrvsClsgPric IS the final issue price
    (verified on 4 of 4 IPOs). That is not a convenience — it is the only
    correct source we have. Our price_band_high is the CAP, and a book-built
    issue may price below it; on DLF the cap gave -4.25% where the truth was
    +0.30%, and the error always runs one way, understating gains and
    manufacturing losses. NSE also reports no price band at all for several
    SME issues, which would make a cap-based percentage divide by nothing.
    Taking both numbers off one exchange row removes both problems.

    Not for every security, though: NDR InvIT Trust, sold at ₹144–145, had
    142.71 there on its listing day, and the site printed -1.7% for a loss of
    about 3%. No issue is priced outside its own band, so a figure outside it
    is not the issue price, and the gain is then left empty (outside_band).

WHAT THE NUMBER MEANS
    listing_gain_pct = (listing-day OPEN - final issue price) / issue price
    Open, not close: that is what Indian IPO sites publish as "listing gain",
    and it reconciles with theirs. It is the general category's price — a
    retail or employee discount is NOT applied, which is also the published
    convention.
"""

import csv
import datetime
import decimal
import io
import time
import zipfile

import requests

import config
import util
from sources.gmp import robots_allows
from sources.prices import first_traded

SOURCE_NAME = "listing"

# Columns this module can supply.
COLUMNS = ("listing_price", "listing_gain_pct")

# Bhavcopy column names, in the UDiFF format NSE publishes today.
COL_SYMBOL = "TckrSymb"
COL_OPEN = "OpnPric"
COL_PREV_CLOSE = "PrvsClsgPric"
COL_NAME = "FinInstrmNm"
COL_SERIES = "SctySrs"


# How far past the stored listing date the real one is looked for.
MAX_DAYS_LATE = 10


def _missing(existing_row):
    """True when this IPO still needs a listing price.

    A locked column is excluded: apply_locks would discard whatever we
    fetched, so spending a request on it is pure waste.
    """
    existing_row = existing_row or {}
    locked = set(existing_row.get("locked") or [])
    if "listing_price" in locked:
        return False
    return not existing_row.get("listing_price")


def is_readable(listing_date, today=None):
    """Whether the archive can possibly hold this date yet.

    The file is published once the trading day is over, so today's listing is
    not readable until this evening. Asking for it earlier just earns a 404,
    and asking for a future date is meaningless. Waiting for the next day
    costs nothing: the archive keeps the row indefinitely.
    """
    if not listing_date:
        return False
    today = today or util.ist_today()
    return str(listing_date) < str(today)


def parse_bhavcopy(payload):
    """{symbol: {open, prev_close, name, series}} from the downloaded ZIP.

    Values that will not parse as numbers are dropped rather than defaulted:
    a 0.0 here would be written to the database and rendered as a -100%
    listing, which is worse than showing nothing.
    """
    with zipfile.ZipFile(io.BytesIO(payload)) as archive:
        names = [n for n in archive.namelist() if n.lower().endswith(".csv")]
        if not names:
            return {}
        text = archive.read(names[0]).decode("utf-8", "replace")

    rows = {}
    for raw in csv.DictReader(io.StringIO(text)):
        # Some NSE CSVs pad their headers and values; strip both or every
        # lookup silently misses.
        row = {(k or "").strip(): (v or "").strip() for k, v in raw.items()}
        symbol = row.get(COL_SYMBOL)
        if not symbol:
            continue
        open_price = util.to_float(row.get(COL_OPEN))
        prev_close = util.to_float(row.get(COL_PREV_CLOSE))
        if open_price is None or not prev_close:
            continue
        rows[symbol.upper()] = {
            "open": open_price,
            "prev_close": prev_close,
            "name": row.get(COL_NAME, ""),
            "series": row.get(COL_SERIES, ""),
        }
    return rows


def gain_percent(listing_price, issue_price):
    """Listing gain as a percentage of the issue price, or None.

    Rounded half AWAY FROM ZERO, not with Python's built-in round(), which
    rounds half to even: a ₹160 issue opening at ₹185 is exactly 15.625%, and
    round() would report 15.62 while half the industry prints 15.63. Neither
    is wrong, but a rule nobody can predict is worse than either.

    Returns None rather than a number whenever an input is missing or the
    issue price is zero. That matters more than it looks: this feeds a
    percentage a reader may act on, and the alternatives are -100% (missing
    price) and Infinity (no issue price), both of which would render as
    confident nonsense.
    """
    if listing_price is None or not issue_price:
        return None
    exact = (decimal.Decimal(str(listing_price)) - decimal.Decimal(str(issue_price))) \
        / decimal.Decimal(str(issue_price)) * 100
    return float(exact.quantize(decimal.Decimal("0.01"), rounding=decimal.ROUND_HALF_UP))


def _fetch_day(source, listing_date):
    """One request: every security that traded on `listing_date`."""
    url = source["url_template"].format(yyyymmdd=str(listing_date).replace("-", ""))
    if not robots_allows(url, config.SCRAPER_USER_AGENT):
        print(f"  listing: robots.txt disallows {url}")
        return {}

    time.sleep(config.DELAY_SECONDS)
    response = requests.get(
        url,
        headers={"User-Agent": config.SCRAPER_USER_AGENT, "Accept": "*/*"},
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    # A 404 is expected and normal: the day's file is published in the
    # evening, and there is none at all for a holiday or a weekend.
    if response.status_code == 404:
        print(f"  listing: no bhavcopy published for {listing_date} yet")
        return {}
    response.raise_for_status()
    return parse_bhavcopy(response.content)


def outside_band(issue_price, row, existing_row=None):
    """True when this cannot be the issue price: it is not within the band.

    A band that is not known rules nothing out. The five paise cover an issue
    price worked back from a percentage rounded to two places.
    """
    existing_row = existing_row or {}
    low, high = (
        util.to_float(row.get(column)) or util.to_float(existing_row.get(column))
        for column in ("price_band_low", "price_band_high")
    )
    slack = max(0.05, issue_price * 0.0001)
    return bool(
        (low and issue_price < low - slack) or (high and issue_price > high + slack)
    )


def _priced(quote, row, existing_row):
    """What one exchange row answers, or None. The price it opened at stands
    even when the gain cannot be worked out."""
    gain = gain_percent(quote["open"], quote["prev_close"])
    if gain is None:
        return None
    if outside_band(quote["prev_close"], row, existing_row):
        print(
            f"  listing: '{row['slug']}' has {quote['prev_close']} as its issue "
            f"price, outside its band; no gain stored"
        )
        return {"listing_price": quote["open"]}
    return {"listing_price": quote["open"], "listing_gain_pct": gain}


def clear_wrong_gains(ipo_rows, existing):
    """Have the writer empty a stored gain measured from a price outside the
    band. Returns the slugs. A locked gain is the editor's and stays."""
    wrong = []
    for row in ipo_rows:
        stored = existing.get(row["slug"]) or {}
        price = util.to_float(stored.get("listing_price"))
        gain = util.to_float(stored.get("listing_gain_pct"))
        if not price or gain is None or gain <= -100:
            continue
        if set(stored.get("locked") or ()) & set(COLUMNS):
            continue
        if outside_band(price / (1 + gain / 100), row, stored):
            row["_clear"] = sorted({*(row.get("_clear") or ()), "listing_gain_pct"})
            wrong.append(row["slug"])
    return wrong


def _listed_later(source, row, existing_row, listing_date):
    """The real listing day of a share that did not trade on the stored one.

    A timetable date can be wrong (Green Asia was stored as listing the day it
    closed), and then the price is looked for in the wrong file on every run.
    The issue's own daily bars say when it was trading by; the archive is read
    forward to that day and the first file naming the symbol is the listing.
    The bars alone are not enough, since their first days may never have been
    read, and a later day's open is not a listing price.

    Returns {listing_date} and what _priced answers, or None. Raises
    what _fetch_day raises: a day that could not be read may be the listing
    day, so nothing past it is believed.
    """
    existing_row = existing_row or {}
    if "listing_date" in (existing_row.get("locked") or ()):
        return None
    traded_by = first_traded(
        (existing_row.get("details") or {}).get("prices"),
        row.get("close_date") or existing_row.get("close_date"),
    )
    if not traded_by or traded_by <= listing_date:
        return None

    symbol = str(row["symbol"]).upper()
    day = datetime.date.fromisoformat(listing_date)
    # first_traded allows ten days from the close; a stored date long before
    # the close is some other mistake, and not one to walk the archive for.
    if (datetime.date.fromisoformat(traded_by) - day).days > MAX_DAYS_LATE:
        return None
    while day.isoformat() < traded_by:
        day += datetime.timedelta(days=1)
        if day.weekday() >= 5:
            continue
        quote = _fetch_day(source, day.isoformat()).get(symbol)
        if quote:
            found = _priced(quote, row, existing_row)
            return found and {"listing_date": day.isoformat(), **found}
    return None


def fetch(ipo_rows, existing=None, today=None):
    """{slug: {listing_price, listing_gain_pct}} for IPOs that have listed.

    Carries listing_date too when the stored one proved wrong.

    Never raises: a missing listing price must not cost the run its GMP and
    subscription data.
    """
    if config.LISTING_SOURCE in ("none", ""):
        return {}
    source = config.LISTING_SOURCES.get(config.LISTING_SOURCE)
    if not source:
        return {}

    existing = existing or {}
    today = today or util.ist_today()

    # Group by date first: one request answers every IPO that listed that day.
    by_date = {}
    for row in ipo_rows:
        existing_row = existing.get(row["slug"])
        if not _missing(existing_row):
            continue
        listing_date = util.to_date(
            row.get("listing_date") or (existing_row or {}).get("listing_date")
        )
        if not is_readable(listing_date, today) or not row.get("symbol"):
            continue
        by_date.setdefault(listing_date, []).append(row)

    if not by_date:
        return {}  # steady state — not a single request

    results = {}
    corrected = False
    budget = config.LISTING_MAX_FETCHES_PER_RUN
    # Newest first: a just-listed IPO is what a reader is looking at today.
    for listing_date in sorted(by_date, reverse=True):
        if budget <= 0:
            break
        budget -= 1
        try:
            day = _fetch_day(source, listing_date)
        except (requests.RequestException, ValueError, zipfile.BadZipFile) as error:
            print(f"  listing: {listing_date} fetch failed: {error}")
            continue

        for row in by_date[listing_date]:
            quote = day.get(str(row.get("symbol", "")).upper())
            if not quote:
                print(
                    f"  listing: '{row['slug']}' not in the {listing_date} "
                    f"bhavcopy under symbol '{row.get('symbol')}'"
                )
                # One a run: it reads several days, and it never recurs.
                if corrected:
                    continue
                try:
                    found = _listed_later(
                        source, row, existing.get(row["slug"]), listing_date
                    )
                except (requests.RequestException, ValueError, zipfile.BadZipFile) as error:
                    print(f"  listing: '{row['slug']}' could not be traced: {error}")
                    continue
                if found:
                    corrected = True
                    results[row["slug"]] = found
                    print(
                        f"  listing: '{row['slug']}' listed {found['listing_date']}, "
                        f"not {listing_date}"
                    )
                continue
            found = _priced(quote, row, existing.get(row["slug"]))
            if found:
                results[row["slug"]] = found

    outstanding = sum(len(v) for v in by_date.values()) - len(results)
    if outstanding:
        print(
            f"  listing: {outstanding} IPOs still without a price "
            f"(cap {config.LISTING_MAX_FETCHES_PER_RUN} days/run)"
        )
    return results
