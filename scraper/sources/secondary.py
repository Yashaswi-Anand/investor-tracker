"""
Secondary coverage — issues the exchange feed we read does not carry.

WHY THIS EXISTS. Every row on the site used to come from NSE's own lists, so
an issue that is offered only on BSE's SME platform was simply never seen:
on 23 Dec 2026 Neptune Holidays and Maharaja Polyfab were both open for
bidding and neither existed in the database. NSE cannot tell us about an
issue it does not host.

WHY NOT BSE ITSELF. BSE is the right source and it is not available to us on
honest terms: www.bseindia.com and api.bseindia.com answer our identified
bot with 403 on robots.txt, and www.bsesme.com serves a script challenge in
place of one. Getting past either means presenting ourselves as a browser,
which this project does not do (AGENTS.md, rule 5). If BSE grants access or
publishes a feed, replace this module with it.

WHAT IS READ INSTEAD. The IPO list the timetable source already uses, one
request, robots.txt honoured. It labels each issue with the platform it is
offered on, and only rows labelled "BSE SME" are taken: a mainboard issue is
on NSE's list anyway, and an NSE SME issue is NSE's to describe.

WHAT A ROW FROM HERE IS AND IS NOT.
  * It is an aggregator's reading of the offer document, not an exchange
    record. `source` says so and details.coverage carries the label the site
    prints beside it.
  * It carries the issue's terms only: name, price, lot, size and dates.
    No subscription figure is taken — the site's subscription numbers are
    exchange numbers, and one borrowed from an aggregator would sit in the
    same column looking exactly like them.
  * Only the upper price is published, so only price_band_high is set.
"""

import datetime
import html
import re
import time

import requests

import config
import util
from sources.gmp import fiscal_year, robots_allows

SOURCE_NAME = "investorgain"

# The platform badge is the first pill after the name link.
_BADGE = re.compile(r"<span[^>]*badge[^>]*>\s*([^<]+?)\s*</span>", re.I)
_TAGS = re.compile(r"<[^>]+>")

BSE_SME = "bse sme"


def platform(row):
    """'BSE SME', 'NSE SME' or 'IPO' — as the list labels the issue."""
    match = _BADGE.search(str(row.get("Name") or ""))
    return html.unescape(match.group(1)).strip() if match else ""


def _text(value):
    return re.sub(r"\s+", " ", html.unescape(_TAGS.sub(" ", str(value or "")))).strip()


def normalize(row, today=None, hour=None):
    """One list row -> one of our rows, or None if it is not ours to take."""
    if platform(row).lower() != BSE_SME:
        return None
    name = _text(row.get("~ipo_name"))
    slug = util.slugify(name)
    if not name or len(slug) < 4:
        return None

    open_date = util.to_date(row.get("~Srt_Open"))
    close_date = util.to_date(row.get("~Srt_Close"))
    # Without its dates an issue cannot be placed on the timeline at all,
    # and a guessed status is worse than a missing row.
    if not (open_date and close_date):
        return None
    allotment_date = util.to_date(row.get("~Srt_BoA_Dt"))
    listing_date = util.to_date(row.get("~Str_Listing"))

    price = util.to_float(_text(row.get("Price (₹)")))
    lot = util.to_int(_text(row.get("Lot")))
    size = _text(row.get("IPO Size")) or None

    path = str(row.get("~urlrewrite_folder_name") or "")
    out = {
        "slug": slug,
        "name": name,
        "short_name": util.short_name(name),
        "board": "SME",
        "status": util.derive_status(
            open_date, close_date, listing_date, allotment_date,
            today=today, hour=hour,
        ),
        "open_date": open_date,
        "close_date": close_date,
        "allotment_date": allotment_date,
        "listing_date": listing_date,
        "price_band_high": price if price and price > 0 else None,
        "lot_size": lot if lot and lot > 0 else None,
        "issue_size": size,
        "source": SOURCE_NAME,
        "updated_at": util.utc_now(),
        "details": {
            "exchanges": ["BSE"],
            "coverage": {
                "source": "secondary",
                "name": "investorgain.com",
                **({"path": path} if path.startswith("/") else {}),
            },
        },
    }
    smallest = util.min_investment(out["lot_size"], out["price_band_high"], "SME")
    if smallest is not None:
        out["min_investment"] = smallest
    return {key: value for key, value in out.items() if value is not None}


def _same_issue(slug, known):
    """True when `slug` names an issue we already hold under another spelling.

    'acme-foods' and 'acme-foods-limited' are one company. Checked both ways,
    because either list may be the one that dropped the suffix.
    """
    for other in known:
        if other == slug or other.startswith(slug + "-") or slug.startswith(other + "-"):
            return True
    return False


def select(list_rows, known_slugs, today=None, hour=None):
    """The BSE SME issues in `list_rows` that are not already in `known_slugs`.

    Idempotent by construction: the slug is the list's own name for the
    issue, so the same issue produces the same row on every run and the
    upsert merges into it.
    """
    known = set(known_slugs or ())
    out, seen = [], set()
    for raw in list_rows or []:
        row = normalize(raw, today=today, hour=hour)
        if not row or row["slug"] in seen:
            continue
        if _same_issue(row["slug"], known - {row["slug"]}):
            continue
        seen.add(row["slug"])
        out.append(row)
    return out


def fetch(known_rows):
    """BSE SME issues the exchange feed did not carry. Never raises.

    Returns (rows, ok). ok is False when the list could not be read, which
    is not the same as "there are none" and is reported as a failure.
    """
    if config.SECONDARY_SOURCE in ("none", ""):
        return [], True
    source = config.TIMETABLE_SOURCES.get(config.SECONDARY_SOURCE)
    if not source:
        return [], True

    today = datetime.date.today()
    url = source["list_url_template"].format(
        month=today.month, year=today.year, fiscal=fiscal_year(today)
    )
    if not robots_allows(url, config.SCRAPER_USER_AGENT):
        print("  secondary: robots.txt disallows the list endpoint")
        return [], False
    try:
        time.sleep(config.DELAY_SECONDS)
        response = requests.get(
            url,
            headers={
                "User-Agent": config.SCRAPER_USER_AGENT,
                "Accept": "application/json, text/plain, */*",
                "Referer": source["referer"],
                "Origin": source["origin"],
            },
            timeout=config.REQUEST_TIMEOUT_SECONDS,
        )
        response.raise_for_status()
        list_rows = response.json().get("reportTableData") or []
    except (requests.RequestException, ValueError) as error:
        print(f"  secondary: list fetch failed: {error}")
        return [], False

    # Slugs written by this module on an earlier run are "known" too, and
    # must still be refreshed — only OTHER sources' rows block a name.
    known = {
        row["slug"] for row in known_rows or []
        if row.get("source") != SOURCE_NAME
    }
    return select(list_rows, known), True
