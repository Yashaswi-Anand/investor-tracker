"""
IPO news in our own words.

    python news_writer.py            # write and publish new articles
    python news_writer.py --dry-run  # write, check and print; store nothing

What one run does:
  1. Reads the IPO news feed for the FACTS of the day's stories: headline and
     the short summary the feed carries. The article pages themselves are
     never fetched.
  2. Drops stories already handled (sha256 of the story URL, stored in
     news_posts.source_key) and stories older than NEWS_MAX_AGE_HOURS.
  3. Matches each story to an IPO in our database and attaches OUR data for
     it: price band, lot, dates, exchange subscription (with which exchanges
     it covers and the time the exchange stamped it) and the listing result.
     Grey market premium is never attached and never written about as a
     figure: see GMP_POLICY below.
  4. Sends all new stories to Gemini in ONE request, asking for an original
     article per story written from those facts.
  5. Checks every article before it is published:
       * no run of 8+ words copied from the source headline or summary,
       * a headline that is not a light reword of the source headline,
       * every number in it is a number the source or our data contains,
         and every rupee amount, percentage and "x times" figure is checked
         with no allowance for being small,
       * no grey market premium, no predicted listing price or gain, no
         advice to apply, buy, sell or avoid, no promise of allotment,
       * it is not a second article about the same event for the same IPO,
       * sane length and shape.
     A story that is ABOUT the grey market (a regulator's action on it, say)
     is legitimate news and is not thrown away, but it is never published
     unread: it is stored as status='review' for a person to release.
     An article that fails gets ONE more try in the same run: the model is
     told exactly what was wrong (the phrase it copied, the number that is
     not in the facts, the length). Only a second failure is stored as
     rejected.
     A failure is stored as status='rejected' (no text), so the story is not
     sent to the model again on every run.
  6. Gives each published article a realistic AI photo when Cloudflare is
     set up (news_images.py); the model's image_prompt describes the scene.
     No image never holds an article back: the site shows its branded card.
  7. Inserts the rest as published rows. The website and the app read them.

What is never stored or shown: the publisher's text or its images. The link
to the report the facts came from IS stored (news_posts.sources) and shown as
attribution, beside the official documents we hold for the issue.

Failure is quiet by design. No key, an exhausted free-tier quota or a feed
that will not answer all end the run with "nothing published"; the stories
are simply tried again next run. News is never worth a red workflow.
"""

import datetime
import hashlib
import html
import json
import re
import sys
import time

import requests

import config
import db
import error_log
import news_images
import util

# --------------------------------------------------------------------------
# Feed
# --------------------------------------------------------------------------
_ITEM = re.compile(r"<item[\s>][\s\S]*?</item>", re.I)
_CDATA = re.compile(r"^\s*<!\[CDATA\[([\s\S]*?)\]\]>\s*$")
_TAGS = re.compile(r"<[^>]+>")


def _tag(xml, name):
    match = re.search(rf"<{name}[^>]*>([\s\S]*?)</{name}>", xml, re.I)
    if not match:
        return ""
    inner = match.group(1)
    cdata = _CDATA.match(inner)
    text = (cdata.group(1) if cdata else inner)
    text = html.unescape(_TAGS.sub(" ", text))
    return re.sub(r"\s+", " ", text).strip()


def _parse_date(text):
    try:
        from email.utils import parsedate_to_datetime

        when = parsedate_to_datetime(text)
        if when.tzinfo is None:
            when = when.replace(tzinfo=datetime.timezone.utc)
        return when.astimezone(datetime.timezone.utc)
    except (TypeError, ValueError, IndexError):
        return None


def parse_feed(xml):
    """RSS -> [{title, summary, link, published}] newest first, unique by link."""
    out, seen = [], set()
    for item in _ITEM.findall(xml or ""):
        title = _tag(item, "title")
        link = _tag(item, "link")
        if not title or not re.match(r"^https?://", link, re.I) or link in seen:
            continue
        seen.add(link)
        out.append(
            {
                "title": title,
                "summary": _tag(item, "description"),
                "link": link,
                "published": _parse_date(_tag(item, "pubDate")),
            }
        )
    epoch = datetime.datetime.min.replace(tzinfo=datetime.timezone.utc)
    out.sort(key=lambda s: s["published"] or epoch, reverse=True)
    return out


def source_key(link):
    return hashlib.sha256(link.strip().encode("utf-8")).hexdigest()


def fetch_feed():
    response = requests.get(
        config.NEWS_FEED_URL,
        headers={
            "User-Agent": config.NEWS_USER_AGENT,
            "Accept": "application/rss+xml, application/xml, text/xml",
        },
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return parse_feed(response.text)


# --------------------------------------------------------------------------
# Matching a story to an IPO (same rules as web/lib/news-match.js)
# --------------------------------------------------------------------------
_STOPWORDS = {
    "limited", "ltd", "india", "indian", "private", "pvt", "company", "co",
    "industries", "enterprises", "group", "the", "and", "of", "services",
    "solutions", "technologies", "tech", "projects", "international",
}


# Places and everyday words that also start a company's name. "Plants in
# Gujarat" is not a story about Gujarat Victory Forgings, and "National Stock
# Exchange" in passing is not one about its IPO. Same list in
# web/lib/news-match.js and the app's news_matching.dart.
_COMMON_LEADS = {
    "ahmedabad", "andhra", "bengal", "bharat", "bombay", "chennai", "deccan",
    "delhi", "gujarat", "himalayan", "hyderabad", "karnataka", "kerala", "kolkata",
    "madras", "maharashtra", "mumbai", "punjab", "rajasthan", "asset", "bench",
    "cloud", "crystal", "digital", "energy", "finance", "global", "german",
    "glass", "green", "mother", "national", "orient", "power", "priority",
    "purple", "shree", "shriram", "social", "steel",
}


def name_tokens(ipo):
    raw = f"{ipo.get('short_name') or ''} {ipo.get('name') or ''}".lower()
    words = re.sub(r"[^a-z0-9\s-]", " ", raw).split()
    out = []
    for w in words:
        if len(w) > 2 and w not in _STOPWORDS and w not in out:
            out.append(w)
    return out


def _whole(word):
    return re.compile(rf"(^|[^a-z0-9]){re.escape(word)}([^a-z0-9]|$)", re.I)


def _names(story, tokens):
    if not tokens:
        return False
    title = story["title"]
    hay = f"{title} {story['summary']}"
    lead = _whole(tokens[0])
    if len(tokens) == 1:
        return bool(lead.search(hay))
    second = _whole(tokens[1])
    if tokens[0] in _COMMON_LEADS:
        return bool(lead.search(title) and second.search(title))
    if lead.search(hay) and second.search(hay):
        return True
    return len(tokens[0]) >= 6 and bool(lead.search(title))


def match_ipo(story, ipos):
    """The IPO this story is about, or None.

    The company's leading distinctive word must appear as a whole word, and
    its second one too where the name has one. The first is enough alone only
    if it is long, not an everyday word, and in the HEADLINE: a summary also
    names places, rivals and lead managers. A name that starts with a place or
    an everyday word needs both words in the headline. A wrong match would put
    another company's figures into an article, so ambiguity means no match.
    """
    hits = [ipo for ipo in ipos if _names(story, name_tokens(ipo))]
    return hits[0] if len(hits) == 1 else None


# No gmp, no estimated_listing: what is not read cannot be written about.
# The two jsonb paths bring only the subscription book and the prospectus
# link out of `details`, not the whole blob.
_IPO_COLUMNS = (
    "slug,name,short_name,board,status,price_band_low,price_band_high,"
    "lot_size,min_investment,issue_size,open_date,"
    "close_date,allotment_date,listing_date,subscription_total,"
    "listing_price,listing_gain_pct,registrar,"
    "book:details->category_bids,rhp_url:details->>rhp_url"
)

# A subscription figure older than this is not news about an open issue.
SUBSCRIPTION_STALE_HOURS = 30

_SCOPE_WORDS = {
    "all": "NSE and BSE combined",
    "nse": "NSE only",
}


def fetch_ipos():
    """IPOs a story today could be about: live ones and recent listings."""
    query = (
        f"select={_IPO_COLUMNS}"
        f"&or=(status.in.(upcoming,open,closed),listing_date.gte.{util.days_ago(45)})"
        "&limit=300"
    )
    response = requests.get(
        f"{config.supabase_url('ipos')}?{query}",
        headers=db._headers(),
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return response.json()


def subscription_facts(ipo, now=None):
    """Exchange subscription for the model, or {} when it should say nothing.

    Every figure comes from one book (the one the site prints), with the
    exchanges it covers and the time the exchange put on it. A figure with
    no time on it, or an old one for an issue that is still open, is left
    out: "subscribed 0.1 times" written at 9am from the previous evening's
    book is a stale number wearing today's date.
    """
    if not ipo:
        return {}
    book = ipo.get("book") if isinstance(ipo.get("book"), dict) else None
    if not book:
        # Rows written before the book existed keep only the headline, which
        # came from NSE's issue list and carries no time.
        total = _num(ipo.get("subscription_total"))
        if total and ipo.get("status") in ("closed", "allotment", "listed"):
            return {"subscription_total_times": total, "subscription_covers": "NSE only"}
        return {}

    at_iso = book.get("at_iso")
    if ipo.get("status") == "open":
        if not at_iso:
            return {}
        try:
            seen = datetime.datetime.fromisoformat(at_iso)
        except ValueError:
            return {}
        now = now or datetime.datetime.now(datetime.timezone.utc)
        if now - seen > datetime.timedelta(hours=SUBSCRIPTION_STALE_HOURS):
            return {}

    by_key = {row.get("key"): row.get("times") for row in book.get("rows") or []}
    facts = {
        "subscription_total_times": _num((book.get("total") or {}).get("times")),
        "subscription_qib_times": _num(by_key.get("qib")),
        "subscription_nii_times": _num(by_key.get("nii")),
        "subscription_retail_times": _num(by_key.get("retail")),
        "subscription_employee_times": _num(by_key.get("employee")),
        "subscription_covers": _SCOPE_WORDS.get(book.get("scope")),
        "subscription_as_of": book.get("at"),
    }
    if facts["subscription_total_times"] is None:
        return {}
    return {k: v for k, v in facts.items() if v not in (None, "")}


def ipo_facts(ipo, now=None):
    """Our data for one IPO, as the model sees it. Empty fields are left out."""
    if not ipo:
        return None
    facts = {
        "company": ipo.get("name"),
        "board": ipo.get("board"),
        "status": ipo.get("status"),
        "price_band_rupees": (
            f"{_num(ipo.get('price_band_low'))} to {_num(ipo.get('price_band_high'))}"
            if ipo.get("price_band_low") and ipo.get("price_band_high")
            else None
        ),
        "lot_size_shares": ipo.get("lot_size"),
        "minimum_investment_rupees": _num(ipo.get("min_investment")),
        "issue_size": ipo.get("issue_size"),
        "opens_on": ipo.get("open_date"),
        "closes_on": ipo.get("close_date"),
        "allotment_on": ipo.get("allotment_date"),
        "listing_on": ipo.get("listing_date"),
        "registrar": ipo.get("registrar"),
        "listing_price_rupees": _num(ipo.get("listing_price")),
        "listing_gain_percent": _num(ipo.get("listing_gain_pct")),
        **subscription_facts(ipo, now),
    }
    # Worked out here so the model never has to: the prompt asks for the
    # money one lot needs, and a figure the model multiplies itself is a
    # figure the number check cannot find in the facts.
    lot, high = ipo.get("lot_size"), _num(ipo.get("price_band_high"))
    if lot and high and not facts.get("minimum_investment_rupees"):
        facts["one_lot_costs_rupees"] = _num(float(lot) * float(high))
    return {k: v for k, v in facts.items() if v not in (None, "", 0)}


def _num(value):
    if value in (None, ""):
        return None
    try:
        f = float(value)
    except (TypeError, ValueError):
        return None
    return int(f) if f.is_integer() else round(f, 2)


# --------------------------------------------------------------------------
# The model
# --------------------------------------------------------------------------
SYSTEM_PROMPT = """You are a staff writer for IPO Investor, an Indian IPO tracking site.
For each story you are given the FACTS of a news report (a headline and a
short summary) and sometimes our own data about the IPO. Write an ORIGINAL
news article from those facts.

Rules:
- Write entirely in your own words. Do not reuse the source's sentences or
  phrasing; never copy more than four words in a row from the source. The
  company's name is fine; everything around it must be your own: change
  the order of the facts, the verbs and the sentence structure.
- The headline must be newly written, not a light rewording of the source
  headline. Clear and specific, at most 90 characters, no clickbait.
- Use ONLY facts present in the source or in our_data. Never invent numbers,
  dates, names, quotes or reasons. If a fact is not given, leave it out.
  Write every figure as given (you may round it to one decimal place);
  do not calculate new ones. our_data already has the cost of one lot where
  it can be known.
- NEVER mention grey market premium, GMP, the grey market, kostak or
  "subject to sauda" rates, and never give or imply an expected, estimated
  or likely listing price, listing gain or return. This holds even when the
  source reports one: leave that part of the source out. SEBI has advised
  against publishing these figures because they create misleading
  expectations.
- No predictions and no investment advice: never say or suggest that readers
  should apply, subscribe, buy, sell, hold or avoid, never call an issue
  attractive, strong, safe or a good opportunity in your own voice, and
  never say or imply that an applicant will receive shares.
- A subscription figure is only ever a snapshot. When you give one, say what
  it covers and when, using subscription_covers and subscription_as_of from
  our_data (for example "2.3 times on NSE and BSE combined as of 3 pm").
  If our_data has no subscription fields, use only what the source states.
- If the source mentions a risk, weakness, concern or criticism (falling
  profit, high valuation, debt, litigation, an offer that is entirely a
  sale by existing holders), include it with the same weight as any
  strength. Do not add risks or strengths that are not in the facts.
- Where our_data is given, weave the useful figures in (price band, lot,
  dates, subscription).
- Do not mention any newspaper, website, agency or "reports". Write as a
  neutral explainer of what is happening.
- Plain, simple English for retail investors in India. Use the rupee sign
  (Rs or the symbol) and Indian number style (lakh, crore) as in the facts.
- 3 to 5 paragraphs, 180 to 320 words in total, and never under 90 words. Open with what happened,
  then give the details: every useful figure from the facts and our_data
  (issue size, price band, lot size and the money one lot needs, the dates
  it opens, closes, is allotted and lists, subscription by category).
  Close with the next dated step in the process for someone following the
  IPO, not with an opinion. You may explain an IPO term in plain words (an
  offer for sale, a DRHP, an anchor investor), but add nothing about the
  company beyond the facts and our_data; if the facts are thin, write less
  rather than pad.
- summary: one or two sentences, at most 220 characters.
- tags: 1 to 4 lowercase keywords (e.g. "mainboard", "sme", "listing",
  "subscription", "allotment", "drhp", "anchor"). Never "gmp".
{scene_rule}
If a story carries "fix", an earlier article for it was refused for the
reason given there: write a completely new one that avoids that problem.
Return one object per story with the same id.""".replace(
    "{scene_rule}", news_images.SCENE_RULE + "\n" + news_images.TEXT_RULE
)

RESPONSE_SCHEMA = {
    "type": "ARRAY",
    "items": {
        "type": "OBJECT",
        "properties": {
            "id": {"type": "INTEGER"},
            "title": {"type": "STRING"},
            "summary": {"type": "STRING"},
            "paragraphs": {"type": "ARRAY", "items": {"type": "STRING"}},
            "tags": {"type": "ARRAY", "items": {"type": "STRING"}},
            "image_prompt": {"type": "STRING"},
            "image_company": {"type": "STRING"},
            "image_kicker": {"type": "STRING"},
            "image_highlight": {"type": "STRING"},
            "image_tagline": {"type": "STRING"},
        },
        "required": ["id", "title", "summary", "paragraphs"],
    },
}


class QuotaExhausted(Exception):
    """The free-tier quota (or rate limit) said no. Try again next run."""


RETRY_STATUSES = {500, 502, 503, 504}
RETRY_WAIT_SECONDS = 20


def call_model(stories):
    """[{id, headline, summary, our_data}] -> [{id, title, summary, paragraphs, tags}]"""
    payload = {
        "systemInstruction": {"parts": [{"text": SYSTEM_PROMPT}]},
        "contents": [
            {
                "role": "user",
                "parts": [{"text": json.dumps({"stories": stories}, ensure_ascii=False)}],
            }
        ],
        "generationConfig": {
            "temperature": 0.8,
            "responseMimeType": "application/json",
            "responseSchema": RESPONSE_SCHEMA,
        },
    }
    # 500/502/503/504 from Google mean the model is briefly overloaded, not
    # that anything is wrong here: wait and ask again, three tries in all.
    # Anything else (and 429, the daily quota) is final for this run.
    for attempt in range(3):
        response = requests.post(
            config.GEMINI_URL.format(model=config.GEMINI_MODEL),
            headers={"x-goog-api-key": config.GEMINI_API_KEY, "Content-Type": "application/json"},
            json=payload,
            timeout=120,
        )
        if response.status_code not in RETRY_STATUSES or attempt == 2:
            break
        print(f"news: model busy (HTTP {response.status_code}), retrying")
        time.sleep(RETRY_WAIT_SECONDS * (attempt + 1))
    if response.status_code == 429:
        raise QuotaExhausted(response.text[:300])
    response.raise_for_status()
    body = response.json()
    try:
        text = body["candidates"][0]["content"]["parts"][0]["text"]
        data = json.loads(text)
    except (KeyError, IndexError, TypeError, ValueError) as exc:
        raise ValueError(f"unreadable model answer: {str(body)[:300]}") from exc
    return data if isinstance(data, list) else []


# --------------------------------------------------------------------------
# Checks
# --------------------------------------------------------------------------
_WORD = re.compile(r"[a-z0-9]+")


def _words(text):
    return _WORD.findall((text or "").lower())


def _collapse_name(words, name_words):
    """Each stretch of the company's own name becomes one word.

    "Atomberg Technologies Limited" is a name, not phrasing: counted word by
    word it turned an honest sentence into a "copied run" of nine.
    """
    if not name_words:
        return words
    out = []
    for w in words:
        if w in name_words:
            if not out or out[-1] != "\x00name":
                out.append("\x00name")
        else:
            out.append(w)
    return out


def shared_phrase(a, b, name_words=()):
    """The longest run of consecutive words shared by a and b, as words."""
    wa = _collapse_name(_words(a), set(name_words))
    wb = _collapse_name(_words(b), set(name_words))
    best, end = 0, 0
    prev = [0] * (len(wb) + 1)
    for i in range(1, len(wa) + 1):
        cur = [0] * (len(wb) + 1)
        for j in range(1, len(wb) + 1):
            if wa[i - 1] == wb[j - 1]:
                cur[j] = prev[j - 1] + 1
                if cur[j] > best:
                    best, end = cur[j], i
        prev = cur
    return [w if w != "\x00name" else "(name)" for w in wa[end - best : end]]


def longest_shared_run(a, b, name_words=()):
    """Length of the longest run of consecutive words shared by a and b."""
    return len(shared_phrase(a, b, name_words))


def company_words(ipo):
    """Every word of the company's name, for _collapse_name."""
    if not ipo:
        return set()
    return set(_words(f"{ipo.get('short_name') or ''} {ipo.get('name') or ''}"))


def title_similarity(a, b):
    """Jaccard similarity of the two headlines' word sets (0..1)."""
    sa, sb = set(_words(a)), set(_words(b))
    if not sa or not sb:
        return 0.0
    return len(sa & sb) / len(sa | sb)


_NUMBER = re.compile(r"\d[\d,]*(?:\.\d+)?")


def _numbers(text):
    out = set()
    for raw in _NUMBER.findall(text or ""):
        clean = raw.replace(",", "").rstrip(".")
        try:
            f = float(clean)
        except ValueError:
            continue
        out.add(round(f, 2))
    return out


def unsupported_numbers(article_text, allowed_text):
    """Numbers in the article that neither the source nor our data contain.

    Small numbers (days of the month, counts like "two") and years are let
    through: the risk this guards against is an invented price, GMP or
    subscription figure, and those are never that small.
    """
    allowed = _numbers(allowed_text)
    # The same figure written another way is not an invented one: rounded
    # (7.46 times -> 7.5 times) or in another unit (Rs 7,500 million ->
    # Rs 750 crore; Rs 1.2 billion -> Rs 120 crore).
    near = set(allowed)
    for a in allowed:
        near.update({round(a, 1), round(a), a / 10, a * 10, a * 100, a / 100})
    near = {round(x, 2) for x in near}
    bad = []
    for n in _numbers(article_text):
        if n <= 31 or 2000 <= n <= 2100 or n in near:
            continue
        bad.append(n)
    return bad


# Figures a reader acts on. For these there is no "small numbers are fine":
# "a premium of Rs 2", "listing gain of 21%" and "subscribed 9 times" are
# all under the day-of-the-month allowance and all exactly the kind of
# number that must not be invented.
_TYPED = (
    re.compile(r"(?:Rs\.?|INR|\u20b9)\s*(\d[\d,]*(?:\.\d+)?)", re.I),
    re.compile(r"(\d[\d,]*(?:\.\d+)?)\s*(?:%|per\s?cent\b)", re.I),
    re.compile(r"(\d[\d,]*(?:\.\d+)?)\s*(?:x\b|times\b)", re.I),
)


def unsupported_typed_numbers(article_text, allowed_text):
    """Rupee amounts, percentages and multiples that the facts do not contain.

    Dates are taken out of the facts first. "closes_on: 2026-12-09" does not
    make "subscribed 9 times" a supported figure, and with the dates left in
    every day and month of the timetable was a free pass.
    """
    allowed = _numbers(re.sub(r"\d{4}-\d{2}-\d{2}(?:T[\d:.+-]+)?", " ", allowed_text or ""))
    near = set(allowed)
    for a in allowed:
        near.update({round(a, 1), round(a), a / 10, a * 10, a * 100, a / 100})
    near = {round(x, 2) for x in near}
    bad = []
    for pattern in _TYPED:
        for raw in pattern.findall(article_text or ""):
            try:
                n = round(float(raw.replace(",", "").rstrip(".")), 2)
            except ValueError:
                continue
            if n not in near and n not in bad:
                bad.append(n)
    return bad


# --------------------------------------------------------------------------
# What an article may not say (GMP_POLICY)
#
# SEBI, PR No. 75/2026 of 23 Nov 2026: grey market premium "may be
# discontinued across the securities market", and investors should not treat
# it as an indicator of listing price or returns. SEBI advisory of 16 Dec
# 2026 to exchanges and intermediaries: do not publish it or associate with
# anyone who does, because it "creates misleading expectations".
#
# This site is not a SEBI-registered adviser and publishes no premium, no
# predicted listing price and no advice. A disclaimer under a prediction
# does not make it something else, so the rule is on the content itself.
# --------------------------------------------------------------------------
_GMP_TERMS = re.compile(
    r"\bgmp\b|gr[ae]y[\s-]*market|\bkostak\b|subject\s+to\s+sauda"
    r"|unofficial\s+(?:market\s+)?premium|pre[\s-]*listing\s+premium",
    re.I,
)
_PREDICTION = re.compile(
    r"(?:estimated|expected|likely|potential|possible|projected|implied|indicative)"
    r"\s+listing\s+(?:price|value|gains?|pop|premium|returns?)"
    r"|listing\s+(?:gains?|pop)\s+of"
    r"|(?:expected|likely|set|poised|tipped)\s+to\s+(?:list|debut|open)\s+(?:at|near|around|above|below)"
    r"|(?:could|may|might|will|should)\s+list\s+(?:at|near|around|above|below)",
    re.I,
)
_ADVICE = re.compile(
    r"\b(?:investors?|readers?|applicants?|you|one)\s+(?:should|must|ought\s+to|may\s+want\s+to|can\s+consider|are\s+advised\s+to)"
    r"\s+(?:apply|subscribe|buy|sell|hold|avoid|skip|invest|bid)\b"
    r"|\b(?:apply|subscribe|avoid|buy|sell)\s+(?:rating|recommendation|call)\b"
    r"|\b(?:must[\s-]apply|should\s+you\s+(?:apply|subscribe|invest))\b"
    r"|\b(?:guaranteed?|assured|sure[\s-]shot|certain)\s+(?:allotment|returns?|listing|gains?|profit)"
    r"|\b(?:will|are\s+sure\s+to|are\s+certain\s+to)\s+(?:get|receive|be\s+allotted)\s+(?:an?\s+)?(?:allotment|shares|at\s+least\s+one\s+lot)",
    re.I,
)
_REGULATOR = re.compile(
    r"\bsebi\b|\bregulator|\badvisor(?:y|ies)\b|\bcircular\b|\bban(?:s|ned)?\b"
    r"|\bcrackdown\b|\bwarn(?:s|ed|ing)?\b|\bprohibit|\bdirect(?:s|ed|ive)\b",
    re.I,
)

REVIEW = "review"


def story_kind(story):
    """How a source story relates to the grey market.

      'plain'    does not mention it. Written and checked as usual.
      'about'    is news ABOUT it — a regulator's action, a rule. Legitimate
                 reporting, so it is written, but held for a person to read.
      'led'      reports a premium for an issue. Not written at all: the
                 fact the story exists to carry is one this site does not
                 publish, and an article with it removed is about nothing.
    """
    text = f"{story.get('title') or ''} {story.get('summary') or ''}"
    if not _GMP_TERMS.search(text):
        return "plain"
    if _REGULATOR.search(text):
        return "about"
    # Mentioned in passing in the summary is not the same as leading with it.
    return "led" if _GMP_TERMS.search(story.get("title") or "") else "plain"


def policy_problem(text, kind="plain"):
    """(reason, fix) for content this site does not publish, else (None, None)."""
    if kind != "about" and _GMP_TERMS.search(text):
        found = _GMP_TERMS.search(text).group(0)
        return (
            f"mentions grey market premium ({found!r})",
            "It mentioned the grey market or GMP. Do not mention grey market"
            " premium, GMP or any unofficial premium at all, even to dismiss it.",
        )
    if _PREDICTION.search(text):
        found = _PREDICTION.search(text).group(0)
        return (
            f"predicts a listing price or gain ({found!r})",
            "It gave or implied an expected listing price or gain. Report only"
            " what has happened and the dated steps ahead; no predictions.",
        )
    if _ADVICE.search(text):
        found = _ADVICE.search(text).group(0)
        return (
            f"advice or a promise ({found!r})",
            "It told readers what to do or promised an outcome. Remove all"
            " advice and any statement that an applicant will get shares.",
        )
    return None, None


# --------------------------------------------------------------------------
# One article per event
# --------------------------------------------------------------------------
_TOPICS = (
    ("anchor", r"\banchor"),
    ("allotment", r"\ballot"),
    ("listing", r"\blist(?:s|ed|ing)\b|\bdebut"),
    ("close", r"\bclos(?:es|ed|ing)\b|\bconclud|\bfinal day\b|\bday (?:3|three)\b|\bends?\b"),
    ("subscription", r"\bsubscri|\bbooked\b|\bbooking\b|\bdemand\b|\bbids?\b|\bday (?:1|2|one|two)\b|\bcoverage\b"),
    ("open", r"\bopens?\b|\blaunch|\bkicks? off\b|\brolls? out\b|\bstarts?\b|\bprice band\b"),
    ("filing", r"\bdrhp\b|\bfiles?\b|\bfiling\b|\bapproval\b|\bnod\b"),
)
DUPLICATE_TITLE_SIMILARITY = 0.6
RECENT_NEWS_DAYS = 7


def topic_of(text):
    """The event a headline reports, or None when it is not one of the
    recurring ones. Order matters: 'allotment after the issue closes' is an
    allotment story."""
    for name, pattern in _TOPICS:
        if re.search(pattern, text or "", re.I):
            return name
    return None


def _ist_day(when):
    if isinstance(when, str):
        try:
            when = datetime.datetime.fromisoformat(when.replace("Z", "+00:00"))
        except ValueError:
            return None
    if not isinstance(when, datetime.datetime):
        return None
    if when.tzinfo is None:
        when = when.replace(tzinfo=datetime.timezone.utc)
    return when.astimezone(util.IST).date().isoformat()


def find_duplicate(title, ipo_slug, when, recent, name_words=()):
    """The slug of an already-published article this one repeats, or None.

    Two tests. For an IPO: the same event on the same Indian calendar day
    (the feed carries the same "opens today" story from three desks, and
    three near-identical articles went out for Svatantra on 16 Dec and for
    Sagar Defence on 22 Dec). For anything: a headline that shares most of
    its words with one already published.
    """
    words = set(_collapse_name(_words(title), set(name_words)))
    topic, day = topic_of(title), _ist_day(when)
    for post in recent or []:
        other = post.get("title") or ""
        same_ipo = bool(ipo_slug) and post.get("ipo_slug") == ipo_slug
        if same_ipo and topic and topic == topic_of(other) and day and day == _ist_day(post.get("published_at")):
            return post.get("slug")
        if post.get("ipo_slug") and ipo_slug and not same_ipo:
            continue
        theirs = set(_collapse_name(_words(other), set(name_words)))
        if words and theirs and len(words & theirs) / len(words | theirs) >= DUPLICATE_TITLE_SIMILARITY:
            return post.get("slug")
    return None


MIN_WORDS = 50


def check_article(article, story):
    """None if the article may be published, else the reason it may not."""
    return review_article(article, story)[0]


def review_article(article, story):
    """(reason, fix) — reason None when it may be published; fix is what the
    model is told on its second try."""
    title = (article.get("title") or "").strip()
    summary = (article.get("summary") or "").strip()
    paragraphs = [p.strip() for p in article.get("paragraphs") or [] if p and p.strip()]
    text = " ".join([title, summary, *paragraphs])
    words = len(_words(" ".join(paragraphs)))

    if not (15 <= len(title) <= 110):
        return f"title length {len(title)}", "The headline must be 15 to 110 characters."
    if not (20 <= len(summary) <= 260):
        return f"summary length {len(summary)}", "The summary must be 20 to 260 characters."
    if not (2 <= len(paragraphs) <= 5) or not (MIN_WORDS <= words <= 400):
        return (
            f"shape: {len(paragraphs)} paragraphs, {words} words",
            f"It had {len(paragraphs)} paragraphs and {words} words. Write 3 to 5"
            " paragraphs and at least 90 words, using every figure in the facts"
            " and our_data and explaining any IPO term in plain words.",
        )

    source_text = f"{story['title']} {story['summary']}"
    phrase = shared_phrase(text, source_text, company_words(story.get("ipo")))
    if len(phrase) >= 8:
        return (
            f"copied run of {len(phrase)} words",
            f'It copied this run of words from the source: "{" ".join(phrase)}".'
            " Rewrite every sentence with new wording and structure.",
        )
    if title_similarity(title, story["title"]) >= 0.6:
        return (
            "headline too close to the source",
            "The headline was too close to the source headline. Write a new one"
            " with different words and a different angle.",
        )

    allowed = source_text + " " + json.dumps(story.get("our_data") or {})
    bad = unsupported_numbers(text, allowed) or unsupported_typed_numbers(text, allowed)
    if bad:
        shown = ", ".join(f"{n:g}" for n in bad[:5])
        return (
            f"unsupported numbers {bad[:5]}",
            f"It used figures that are not in the facts or our_data: {shown}."
            " Use only the figures given, exactly as given.",
        )

    tags = " ".join(t for t in article.get("tags") or [] if isinstance(t, str))
    reason, fix = policy_problem(f"{text} {tags}", story.get("kind") or story_kind(story))
    if reason:
        return reason, fix
    return None, None


# --------------------------------------------------------------------------
# Storage
# --------------------------------------------------------------------------
def known_keys(keys):
    if not keys:
        return set()
    response = requests.get(
        f"{config.supabase_url('news_posts')}?select=source_key"
        f"&source_key=in.({db._in_list(keys)})",
        headers=db._headers(),
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return {row["source_key"] for row in response.json()}


def make_slug(title, key):
    base = util.slugify(title)[:70].strip("-") or "ipo-news"
    return f"{base}-{key[:6]}"


def _columns_only(rows):
    """Rows as stored: working fields (leading underscore) dropped."""
    return [{k: v for k, v in row.items() if not k.startswith("_")} for row in rows]


# Columns added after the table was first created. A database that has not
# had the migration yet simply does not store them; the article still goes
# out. See database/migrations/2026-12-23_news_trust.sql.
OPTIONAL_COLUMNS = ("image_url", "sources", "updated_at", "review_note")


def insert_rows(rows):
    if not rows:
        return
    rows = _columns_only(rows)
    for _ in range(len(OPTIONAL_COLUMNS) + 1):
        try:
            _post_rows(rows)
            return
        except requests.HTTPError as exc:
            text = getattr(exc.response, "text", "") or ""
            missing = next(
                (c for c in OPTIONAL_COLUMNS if c in text and any(c in row for row in rows)),
                None,
            )
            if missing:
                print(f"news: news_posts has no {missing} column yet; storing without it.")
                rows = [{k: v for k, v in row.items() if k != missing} for row in rows]
                continue
            # 'review' needs the widened status check from the same
            # migration. Without it the article is kept, unpublished, as a
            # refusal that says why — never silently published instead.
            if "status" in text and any(row.get("status") == REVIEW for row in rows):
                print("news: news_posts does not allow status 'review' yet; holding as rejected.")
                rows = [
                    {
                        **row,
                        "status": "rejected",
                        "reject_reason": ("needs review: " + (row.get("review_note") or ""))[:300],
                    }
                    if row.get("status") == REVIEW
                    else row
                    for row in rows
                ]
                continue
            raise


def _post_rows(rows):
    # One bulk insert needs the same keys on every row.
    keys = set().union(*(row.keys() for row in rows))
    rows = [{key: row.get(key) for key in keys} for row in rows]
    response = requests.post(
        config.supabase_url("news_posts"),
        # A concurrent run may have inserted the same story a moment ago;
        # the unique source_key turns that into a no-op instead of a crash.
        headers=db._headers({"Prefer": "return=minimal,resolution=ignore-duplicates"}),
        params={"on_conflict": "source_key"},
        json=rows,
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()


_PUBLISHERS = {
    "economictimes.indiatimes.com": "The Economic Times",
    "m.economictimes.com": "The Economic Times",
}


def article_sources(story):
    """Where an article's facts came from, for the reader to check.

    Only links we actually hold: the report the story came from, the offer
    document NSE publishes for the issue, and our own page for the figures.
    Nothing is constructed from a guessed URL pattern.
    """
    sources = []
    ipo = story.get("ipo") or {}
    if ipo.get("rhp_url"):
        sources.append({
            "label": f"{ipo.get('short_name') or ipo.get('name')} red herring prospectus (NSE)",
            "url": ipo["rhp_url"],
            "kind": "filing",
        })
    if ipo.get("slug"):
        book = ipo.get("book") if isinstance(ipo.get("book"), dict) else {}
        note = None
        if book.get("at"):
            note = f"Subscription: {_SCOPE_WORDS.get(book.get('scope'), 'exchange')} as of {book['at']}"
        sources.append({
            "label": "Issue terms and subscription from exchange data on IPO Investor",
            "path": f"/ipo/{ipo['slug']}",
            "kind": "data",
            **({"note": note} if note else {}),
        })
    link = story.get("link") or ""
    host = re.sub(r"^https?://(?:www\.)?", "", link).split("/")[0].lower()
    if host:
        sources.append({
            "label": f"News report: {_PUBLISHERS.get(host, host)}",
            "url": link,
            "kind": "report",
        })
    return sources


def fetch_recent_posts():
    """Published articles of the last few days, for the duplicate check."""
    since = (
        datetime.datetime.now(datetime.timezone.utc)
        - datetime.timedelta(days=RECENT_NEWS_DAYS)
    ).isoformat()
    response = requests.get(
        f"{config.supabase_url('news_posts')}?select=slug,title,ipo_slug,published_at"
        f"&status=eq.published&published_at=gte.{requests.utils.quote(since)}"
        "&order=published_at.desc&limit=300",
        headers=db._headers(),
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return response.json()


def _refusal(story, reason, fix=None):
    return {
        "slug": f"rejected-{story['key'][:16]}",
        "source_key": story["key"],
        "status": "rejected",
        "title": "(rejected)",
        "summary": "",
        "reject_reason": reason[:300],
        # Working fields, dropped before storing.
        "_story_id": story["id"],
        "_fix": fix,
    }


def build_rows(stories, articles, recent=None):
    """Model output -> (rows to store as written, refused rows, notes).

    The first list holds published rows and rows held for review; the status
    column tells them apart. `recent` is extended as articles are accepted,
    so two stories about one event in the same batch do not both go out.
    """
    by_id = {a.get("id"): a for a in articles if isinstance(a, dict)}
    recent = recent if recent is not None else []
    published, rejected, notes = [], [], []
    now = datetime.datetime.now(datetime.timezone.utc)
    for story in stories:
        article = by_id.get(story["id"])
        if article is None:
            notes.append(f"#{story['id']}: no answer, retry next run")
            continue
        reason, fix = review_article(article, story)
        if reason:
            notes.append(f"#{story['id']}: rejected ({reason})")
            rejected.append(_refusal(story, reason, fix))
            continue
        title = article["title"].strip()
        when = story["published"] if story["published"] and story["published"] <= now else now
        ipo = story.get("ipo") or {}
        repeat = find_duplicate(title, ipo.get("slug"), when, recent, company_words(ipo))
        if repeat:
            # No second try: a rewrite of a duplicate is still a duplicate.
            notes.append(f"#{story['id']}: duplicate of {repeat}")
            rejected.append(_refusal(story, f"duplicate of {repeat}"))
            continue
        tags = [
            t.strip().lower()
            for t in (article.get("tags") or [])
            if isinstance(t, str) and t.strip() and not _GMP_TERMS.search(t)
        ][:4]
        held = (story.get("kind") or story_kind(story)) == "about"
        row = {
            "slug": make_slug(title, story["key"]),
            "source_key": story["key"],
            "status": REVIEW if held else "published",
            "title": title,
            "summary": article["summary"].strip(),
            "body": [p.strip() for p in article["paragraphs"] if p and p.strip()],
            "company": ipo.get("name"),
            "ipo_slug": ipo.get("slug"),
            "tags": tags,
            "published_at": when.isoformat(),
            "sources": article_sources(story),
            "review_note": (
                "Reports on the grey market as a subject; read before publishing."
                if held else None
            ),
            # Not columns: read by news_images, removed before insert.
            "_image_prompt": (article.get("image_prompt") or "").strip()[:500],
            **news_images.image_words(
                article,
                f"{story['title']} {story['summary']} "
                + json.dumps(story.get("our_data") or {}, ensure_ascii=False),
                company=ipo.get("name"),
            ),
        }
        published.append(row)
        if not held:
            recent.append({
                "slug": row["slug"], "title": title,
                "ipo_slug": row["ipo_slug"], "published_at": row["published_at"],
            })
        notes.append(f"#{story['id']}: {'held for review' if held else 'ok'} -> {title}")
    return published, rejected, notes


# --------------------------------------------------------------------------
# Run
# --------------------------------------------------------------------------
def select_new(feed, known, now=None):
    now = now or datetime.datetime.now(datetime.timezone.utc)
    cutoff = now - datetime.timedelta(hours=config.NEWS_MAX_AGE_HOURS)
    fresh = []
    for story in feed:
        if story["published"] and story["published"] < cutoff:
            continue
        key = source_key(story["link"])
        if key in known:
            continue
        fresh.append({**story, "key": key})
    return fresh[: config.NEWS_MAX_PER_RUN]


def second_try(stories, request, rejected, recent=None):
    """One more article for each refused story, told what was wrong.

    -> (newly published rows, rows still rejected). Any trouble with the
    model keeps the first refusals as they are: the story is not lost, it
    is just not retried.
    """
    fixes = {row["_story_id"]: row["_fix"] for row in rejected if row.get("_fix")}
    if not fixes:
        return [], rejected
    retry = [dict(item, fix=fixes[item["id"]]) for item in request if item["id"] in fixes]
    try:
        articles = call_model(retry)
    except (QuotaExhausted, requests.RequestException, ValueError) as exc:
        print(f"news: second try unavailable ({str(exc)[:120]})")
        return [], rejected
    again = [s for s in stories if s["id"] in fixes]
    published, still, notes = build_rows(again, articles, recent)
    for line in notes:
        print("news: second try", line)
    settled = {row["source_key"] for row in published + still}
    untouched = [row for row in rejected if row["source_key"] not in settled]
    return published, still + untouched


def run(dry_run=False):
    started = time.time()
    if not config.GEMINI_API_KEY:
        print("news: GEMINI_API_KEY is not set — news writing is off.")
        return 0

    try:
        feed = fetch_feed()
    except requests.RequestException as exc:
        print(f"news: feed unavailable ({exc}); nothing to do.")
        error_log.report("news writer", f"News feed unavailable: {exc}", level="warning")
        return 0
    if not feed:
        print("news: the feed had no stories.")
        return 0

    try:
        known = set() if dry_run else known_keys([source_key(s["link"]) for s in feed])
        ipos = fetch_ipos() if config.SUPABASE_URL else []
        recent = fetch_recent_posts() if config.SUPABASE_URL else []
    except requests.RequestException as exc:
        print(f"news: database unavailable ({exc}); nothing published.")
        error_log.report("news writer", f"Database unavailable: {exc}")
        return 0

    stories = select_new(feed, known)
    if not stories:
        print("news: no new stories.")
        return 0

    for i, story in enumerate(stories, start=1):
        story["id"] = i
        story["ipo"] = match_ipo(story, ipos)
        story["our_data"] = ipo_facts(story["ipo"])
        story["kind"] = story_kind(story)

    # Settled before the model is asked, so no quota is spent on a story that
    # could never be published: one that exists to report a premium, and one
    # about an event already covered today.
    skipped, wanted = [], []
    for story in stories:
        ipo = story["ipo"] or {}
        if story["kind"] == "led":
            print(f"news: #{story['id']}: skipped (the story reports a grey market premium)")
            skipped.append(_refusal(story, "source story reports a grey market premium"))
            continue
        repeat = find_duplicate(
            story["title"], ipo.get("slug"), story["published"], recent, company_words(ipo)
        ) if ipo.get("slug") and topic_of(story["title"]) else None
        if repeat:
            print(f"news: #{story['id']}: skipped (same event as {repeat})")
            skipped.append(_refusal(story, f"duplicate of {repeat}"))
            continue
        wanted.append(story)
    stories = wanted
    if not stories:
        if not dry_run:
            try:
                insert_rows(skipped)
            except requests.RequestException as exc:
                print(f"news: could not store skipped stories ({exc}).")
        print("news: nothing new worth writing.")
        return 0

    request = [
        {
            "id": s["id"],
            "headline": s["title"],
            "summary": s["summary"],
            **({"our_data": s["our_data"]} if s["our_data"] else {}),
        }
        for s in stories
    ]

    try:
        articles = call_model(request)
    except QuotaExhausted as exc:
        print(f"news: model quota exhausted (HTTP 429), retry next run: {str(exc)[:160]}")
        error_log.report("news writer", "Gemini quota exhausted (HTTP 429)", str(exc), level="warning")
        db.log_run("news", False, 0, "quota exhausted", int((time.time() - started) * 1000))
        return 0
    except (requests.RequestException, ValueError) as exc:
        print(f"news: model call failed ({exc}); nothing published.")
        error_log.report("news writer", f"Model call failed: {type(exc).__name__}: {str(exc)[:300]}")
        db.log_run("news", False, 0, str(exc), int((time.time() - started) * 1000))
        return 0

    published, rejected, notes = build_rows(stories, articles, recent)
    for line in notes:
        print("news:", line)

    if rejected:
        published2, rejected = second_try(stories, request, rejected, recent)
        published += published2
    rejected += skipped

    if dry_run:
        print(json.dumps(published, indent=2, ensure_ascii=False))
        return 0

    live = [row for row in published if row["status"] == "published"]
    made = news_images.attach_images(live)
    if live and news_images.configured():
        print(f"news: {made} of {len(live)} articles got an AI image.")

    try:
        # Separate posts: PostgREST wants every row of one bulk insert to
        # carry the same keys, and rejected rows have no body.
        insert_rows(published)
        insert_rows(rejected)
    except requests.RequestException as exc:
        print(f"news: could not store articles ({exc}).")
        error_log.report("news writer", f"Could not store articles: {exc}")
        db.log_run("news", False, 0, str(exc), int((time.time() - started) * 1000))
        return 0

    held = len(published) - len(live)
    message = f"{len(live)} published, {held} held for review, {len(rejected)} rejected"
    print(f"news: {message}.")
    db.log_run("news", True, len(live), message, int((time.time() - started) * 1000))
    return 0


if __name__ == "__main__":
    sys.exit(error_log.guard("news_writer.py")(run)(dry_run="--dry-run" in sys.argv))
