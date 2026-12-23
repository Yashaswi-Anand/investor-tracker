"""
Central configuration for the IPO scraper.

RULES
  * Every URL / endpoint path lives in THIS file only.
  * Secrets come from environment variables, never from code.
  * See .env.example for the full list of variables.
"""

import os

# ---------------------------------------------------------------------------
# Supabase (destination database, written via the REST API)
# ---------------------------------------------------------------------------
SUPABASE_URL = os.environ.get("SUPABASE_URL", "").rstrip("/")
SUPABASE_SERVICE_KEY = os.environ.get("SUPABASE_SERVICE_KEY", "")

SUPABASE_ENDPOINTS = {
    "ipos": "/rest/v1/ipos",
    "gmp_history": "/rest/v1/gmp_history",
    "subscription_history": "/rest/v1/subscription_history",
    "scrape_runs": "/rest/v1/scrape_runs",
    "news_posts": "/rest/v1/news_posts",
}

# ---------------------------------------------------------------------------
# NSE — official exchange source. No API key required.
# Supplies: name, symbol, board, dates, price band, issue size, face value,
#           LOT SIZE and QIB/NII/Retail/total subscription.
# ---------------------------------------------------------------------------
NSE_BASE_URL = "https://www.nseindia.com"

NSE_ENDPOINTS = {
    "home": "/",                                            # cookie warm-up
    "upcoming": "/api/all-upcoming-issues?category=ipo",
    "current": "/api/ipo-current-issue",
    "detail": "/api/ipo-detail?symbol={symbol}&series={series}",
    "active_category": "/api/ipo-active-category?symbol={symbol}",
}

# NSE rejects requests that do not look like a browser.
NSE_HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
        "(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
    ),
    "Accept": "application/json, text/plain, */*",
    "Accept-Language": "en-US,en;q=0.9",
    "Referer": "https://www.nseindia.com/market-data/all-upcoming-issues-ipo",
}

# ---------------------------------------------------------------------------
# GMP sources — grey market premium is unofficial, so no exchange publishes
# it. We read one PRIMARY source and fall back to others only for IPOs the
# primary does not cover (gap-filling), so a single site being incomplete
# never leaves an IPO blank.
#
#   GMP_SOURCE   = primary source (default 'investorgain')
#   GMP_FALLBACKS = comma-separated fallbacks tried in order for gaps
#                   (default 'ipowatch,ipocentral')
#   GMP_SOURCE = 'none' disables GMP entirely (enter it by hand; protect
#   with `locked`).
#
# Source types:
#   * investorgain -> JSON API (webnodejs.investorgain.com data-read). Clean
#     per-IPO GMP with a per-row 'Updated-On'; the richest, freshest source.
#   * ipowatch / ipocentral -> server-rendered HTML tables, parsed by their
#     header row (so a "Name | Price | GMP" history table is never mistaken
#     for the live one). robots.txt is honoured before each HTML request.
#
# GMP is unofficial and is shown with a disclaimer. Check each site's terms
# before relying on it commercially.
# ---------------------------------------------------------------------------
#
# OFF BY DEFAULT SINCE 23 DEC 2026. Two things happened in the same week:
#
#   * SEBI advised that publishing grey market premium "may be discontinued
#     across the securities market" (PR No. 75/2026, 23 Nov 2026) and told
#     regulated entities not to publish it or associate with sites that do
#     (advisory dated 16 Dec 2026). The sources below stopped carrying it.
#   * From the run of 17 Dec the value stored as each issue's premium was its
#     own issue price, so every page and article derived from it promised a
#     listing at exactly double. 28 issues were affected before it was seen.
#
# The site no longer shows a premium or anything derived from one. Setting
# GMP_SOURCE back to a source name re-enables collection only; the website
# and app have their own switch (FEATURES.gmp) and it should stay off.
GMP_SOURCE = os.environ.get("GMP_SOURCE", "none").lower()
GMP_FALLBACKS = [
    s.strip().lower()
    for s in os.environ.get("GMP_FALLBACKS", "ipowatch,ipocentral").split(",")
    if s.strip()
]

GMP_SOURCES = {
    "investorgain": {
        "type": "investorgain_api",
        # {month}/{year}/{fiscal} are filled at run time from today's date.
        #
        # NOTE, measured 26 Aug 2026: these placeholders are INERT. Requesting
        # month 7, 8, 9 or even Dec 2025 all return the identical 30 rows —
        # this is a live rolling window (roughly two weeks back, two weeks
        # forward), not a monthly archive. Harmless for GMP, but it means a
        # past month cannot be re-queried: once an IPO ages out of the window
        # its data is unrecoverable from here. Anything that needs history
        # must capture it while the IPO is in the window.
        "url_template": (
            "https://webnodejs.investorgain.com/cloud/v2/report/data-read/"
            "331/1/{month}/{year}/{fiscal}/0/all?search=&v=1-1"
        ),
        "referer": "https://www.investorgain.com/report/ipo-gmp-live/331/",
        "origin": "https://www.investorgain.com",
    },
    "ipowatch": {
        "type": "html",
        "base_url": "https://ipowatch.in",
        "path": "/ipo-grey-market-premium-latest-ipo-gmp/",
    },
    "ipocentral": {
        "type": "html",
        "base_url": "https://ipocentral.in",
        "path": "/ipo-discussion/",
    },
}

# ---------------------------------------------------------------------------
# Timetable sources — allotment / refund / demat / listing dates and the
# registrar. No exchange API publishes these: NSE's ipo-detail carries the
# registrar NAME but no dates at all, and BSE's public issue JSON carries
# neither (its robots.txt also answers 403, so it is not used).
#
# The dates come from the issuer's RHP timetable, republished on investorgain's
# per-IPO page. They are SCHEDULED dates, not facts — before allotment happens
# the date is a plan, and it can move. Treat them as such in the UI.
#
# Request budget: a detail page is fetched only for IPOs whose timetable is
# still missing (see db.TIMETABLE_COLUMNS and sources/timetable.py). In steady
# state that is zero requests per run; a new IPO costs one. TIMETABLE_MAX_
# FETCHES_PER_RUN caps the burst when many IPOs are new at once, so a cold
# start spreads over several runs instead of arriving as a spike.
# ---------------------------------------------------------------------------
TIMETABLE_SOURCE = os.environ.get("TIMETABLE_SOURCE", "investorgain").lower()

TIMETABLE_SOURCES = {
    "investorgain": {
        "type": "investorgain_detail",
        "base_url": "https://www.investorgain.com",
        # The GMP list payload already carries each IPO's own detail path in
        # '~urlrewrite_folder_name' (e.g. '/gmp/rays-of-belief-ipo/2041/'),
        # so no id is ever guessed or constructed.
        "list_url_template": (
            "https://webnodejs.investorgain.com/cloud/v2/report/data-read/"
            "331/1/{month}/{year}/{fiscal}/0/all?search=&v=1-1"
        ),
        "referer": "https://www.investorgain.com/report/ipo-gmp-live/331/",
        "origin": "https://www.investorgain.com",
    },
}

# ---------------------------------------------------------------------------
# Secondary coverage — BSE SME issues, which NSE's lists never carry.
# Reads the same list as the timetable source (one request per run). See
# sources/secondary.py for why BSE itself is not read. 'none' switches it off.
# ---------------------------------------------------------------------------
SECONDARY_SOURCE = os.environ.get("SECONDARY_SOURCE", "investorgain").lower()

TIMETABLE_MAX_FETCHES_PER_RUN = int(
    os.environ.get("TIMETABLE_MAX_FETCHES_PER_RUN", "6")
)

# ---------------------------------------------------------------------------
# Listing-day price — NSE's daily bhavcopy archive.
#
# This is a DATE-INDEXED ARCHIVE, not a live quote, which is the only reason
# the feature works at all: an IPO's listing day can be read back weeks later
# (verified — a 14-day-old listing returned its full OHLC). A live quote
# endpoint could only ever answer on the listing day itself, and the scraper
# is never looking on exactly that day.
#
# Each row also carries PrvsClsgPric, which on a listing day IS the final
# issue price (verified on 4 of 4 IPOs). That matters more than convenience:
# our price_band_high is the CAP, and a book-built issue may price below it —
# on DLF the cap gave -4.25% where the truth was +0.30%. Taking both numbers
# from the same exchange row removes that whole class of error, and works for
# SME issues whose price band NSE reports as null.
#
# The file is published once a day at roughly 11:03 UTC (16:33 IST), so a
# listing date is only readable AFTER its trading day has finished.
#
# archives.nseindia.com serves no robots.txt (404 = nothing disallowed) and
# applies no bot protection; it answers our honest User-Agent directly.
# ---------------------------------------------------------------------------
LISTING_SOURCE = os.environ.get("LISTING_SOURCE", "nse_bhavcopy").lower()

LISTING_SOURCES = {
    "nse_bhavcopy": {
        "type": "nse_bhavcopy",
        # {yyyymmdd} is the IPO's listing date. Returns a ZIP holding one CSV.
        "url_template": (
            "https://archives.nseindia.com/content/cm/"
            "BhavCopy_NSE_CM_0_0_0_{yyyymmdd}_F_0000.csv.zip"
        ),
    },
}

# One request covers every IPO that listed on the same day, so this caps
# distinct DATES, not IPOs.
LISTING_MAX_FETCHES_PER_RUN = int(
    os.environ.get("LISTING_MAX_FETCHES_PER_RUN", "3")
)

SCRAPER_USER_AGENT = os.environ.get(
    "SCRAPER_USER_AGENT",
    "IPOTrackerBot/1.0 (personal IPO dashboard; contact via site)",
)

# ---------------------------------------------------------------------------
# Behaviour
# ---------------------------------------------------------------------------
REQUEST_TIMEOUT_SECONDS = int(os.environ.get("REQUEST_TIMEOUT_SECONDS", "30"))
DELAY_SECONDS = float(os.environ.get("DELAY_SECONDS", "1.5"))
MAX_RETRIES = int(os.environ.get("MAX_RETRIES", "3"))

# Scheduler interval (minutes) used by scheduler.py. Matches the hourly
# cron in .github/workflows/scrape.yml, which is what actually runs in
# production; scheduler.py is the always-on alternative.
INTERVAL_MINUTES = int(os.environ.get("INTERVAL_MINUTES", "60"))

# Fetch per-IPO detail (lot size etc). One extra request per IPO.
FETCH_DETAILS = os.environ.get("FETCH_DETAILS", "true").lower() == "true"


# ---------------------------------------------------------------------------
# News writer (news_writer.py) — IPO news in our own words.
#
# The feed supplies only the FACTS of the day's stories (headline and a short
# summary). An AI model writes an original article from those facts plus our
# own IPO data; nothing from the publisher is shown. Free-tier Gemini
# Flash-Lite allows a few hundred requests a day and each run makes ONE
# request (all new stories in a single call), so twelve runs a day stay far
# below it. When the quota is exhausted the run publishes nothing and the
# stories are tried again on the next run.
#
#   GEMINI_API_KEY        = AI Studio key (GitHub secret). Unset -> news off.
#   GEMINI_MODEL          = model id; the -latest alias follows Google's
#                           current Flash-Lite so a retired model name never
#                           silently stops the news.
#   NEWS_MAX_PER_RUN      = stories written per run (one request either way)
#   NEWS_MAX_AGE_HOURS    = older stories are skipped as stale
# ---------------------------------------------------------------------------
NEWS_FEED_URL = os.environ.get(
    "NEWS_FEED_URL",
    "https://economictimes.indiatimes.com/markets/ipos/fpos/rssfeeds/14655708.cms",
)
NEWS_USER_AGENT = (
    "InvestorTracker/1.0 (+https://investor.socialriser.com; contact via site)"
)
# .strip(): a key pasted into a GitHub secret often brings a trailing newline,
# which is not a legal HTTP header value.
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY", "").strip()
GEMINI_MODEL = os.environ.get("GEMINI_MODEL", "gemini-flash-lite-latest")
GEMINI_URL = (
    "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
)
NEWS_MAX_PER_RUN = int(os.environ.get("NEWS_MAX_PER_RUN", "6"))
NEWS_MAX_AGE_HOURS = int(os.environ.get("NEWS_MAX_AGE_HOURS", "48"))


# ---------------------------------------------------------------------------
# URL builders
# ---------------------------------------------------------------------------
def supabase_url(key):
    return SUPABASE_URL + SUPABASE_ENDPOINTS[key]


def nse_url(key, **kwargs):
    return NSE_BASE_URL + NSE_ENDPOINTS[key].format(**kwargs)


def _placeholder(value):
    return not value or value.startswith("your-") or "example.com" in value


def validate():
    """Fail fast with a readable message instead of a stack trace."""
    problems = []
    if _placeholder(SUPABASE_URL):
        problems.append("SUPABASE_URL is not set (see scraper/.env)")
    if _placeholder(SUPABASE_SERVICE_KEY):
        problems.append("SUPABASE_SERVICE_KEY is not set (see scraper/.env)")
    for name in [GMP_SOURCE, *GMP_FALLBACKS]:
        if name not in ("none",) and name not in GMP_SOURCES:
            problems.append(
                f"GMP source '{name}' is unknown. "
                f"Use 'none' or one of: {', '.join(GMP_SOURCES)}"
            )
    if TIMETABLE_SOURCE not in ("none",) and TIMETABLE_SOURCE not in TIMETABLE_SOURCES:
        problems.append(
            f"Timetable source '{TIMETABLE_SOURCE}' is unknown. "
            f"Use 'none' or one of: {', '.join(TIMETABLE_SOURCES)}"
        )
    if problems:
        raise SystemExit("Cannot start:\n  - " + "\n  - ".join(problems))
