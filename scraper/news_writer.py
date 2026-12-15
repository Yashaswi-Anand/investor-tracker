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
     it: price band, lot, dates, GMP, subscription, listing result.
  4. Sends all new stories to Gemini in ONE request, asking for an original
     article per story written from those facts.
  5. Checks every article before it is published:
       * no run of 8+ words copied from the source headline or summary,
       * a headline that is not a light reword of the source headline,
       * every number in it is a number the source or our data contains,
       * sane length and shape.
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

What is never stored or shown: the publisher's text, its images, its links.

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
# Matching a story to an IPO (same rules as web/lib/news.js nameTokens)
# --------------------------------------------------------------------------
_STOPWORDS = {
    "limited", "ltd", "india", "indian", "private", "pvt", "company", "co",
    "industries", "enterprises", "group", "the", "and", "of", "services",
    "solutions", "technologies", "tech", "projects", "international",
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


def match_ipo(story, ipos):
    """The IPO this story is about, or None.

    The company's leading distinctive word must appear as a whole word, and
    its second one too where the name has one (unless the first is long
    enough to be unambiguous). A wrong match would put another company's
    figures into an article, so ambiguity means no match.
    """
    hay = f"{story['title']} {story['summary']}"
    hits = []
    for ipo in ipos:
        tokens = name_tokens(ipo)
        if not tokens or not _whole(tokens[0]).search(hay):
            continue
        if len(tokens) > 1 and not (
            _whole(tokens[1]).search(hay) or len(tokens[0]) >= 6
        ):
            continue
        hits.append(ipo)
    return hits[0] if len(hits) == 1 else None


_IPO_COLUMNS = (
    "slug,name,short_name,board,status,price_band_low,price_band_high,"
    "lot_size,min_investment,issue_size,gmp,estimated_listing,open_date,"
    "close_date,allotment_date,listing_date,subscription_total,"
    "subscription_retail,subscription_qib,subscription_nii,listing_price,"
    "listing_gain_pct"
)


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


def ipo_facts(ipo):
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
        "gmp_rupees": _num(ipo.get("gmp")),
        "estimated_listing_price_rupees": _num(ipo.get("estimated_listing")),
        "opens_on": ipo.get("open_date"),
        "closes_on": ipo.get("close_date"),
        "allotment_on": ipo.get("allotment_date"),
        "listing_on": ipo.get("listing_date"),
        "subscription_total_times": _num(ipo.get("subscription_total")),
        "subscription_retail_times": _num(ipo.get("subscription_retail")),
        "subscription_qib_times": _num(ipo.get("subscription_qib")),
        "subscription_nii_times": _num(ipo.get("subscription_nii")),
        "listing_price_rupees": _num(ipo.get("listing_price")),
        "listing_gain_percent": _num(ipo.get("listing_gain_pct")),
    }
    # Worked out here so the model never has to: the prompt asks for the
    # money one lot needs, and a figure the model multiplies itself is a
    # figure the number check cannot find in the facts.
    lot, high, gmp = ipo.get("lot_size"), _num(ipo.get("price_band_high")), _num(ipo.get("gmp"))
    if lot and high and not facts.get("minimum_investment_rupees"):
        facts["one_lot_costs_rupees"] = _num(float(lot) * float(high))
    if gmp and high:
        facts["gmp_percent_of_upper_price"] = round(float(gmp) / float(high) * 100, 1)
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
  do not calculate new ones. our_data already has the cost of one lot and
  GMP as a percentage where they can be known.
- Where our_data is given, weave the useful figures in (price band, lot,
  dates, GMP, subscription) and say GMP is an unofficial grey-market
  indicator when you mention it.
- Do not mention any newspaper, website, agency or "reports". Write as a
  neutral explainer of what is happening.
- No investment advice: never tell readers to apply, buy, sell or avoid.
- Plain, simple English for retail investors in India. Use the rupee sign
  (Rs or the symbol) and Indian number style (lakh, crore) as in the facts.
- 3 to 5 paragraphs, 180 to 320 words in total, and never under 90 words. Open with what happened,
  then give the details: every useful figure from the facts and our_data
  (issue size, price band, lot size and the money one lot needs, the dates
  it opens, closes, is allotted and lists, GMP, subscription by category).
  Close with what it means for a retail investor following the IPO. You may
  explain an IPO term in plain words (an offer for sale, a DRHP, an anchor
  investor, GMP), but add nothing about the company beyond the facts and
  our_data; if the facts are thin, write less rather than pad.
- summary: one or two sentences, at most 220 characters.
- tags: 1 to 4 lowercase keywords (e.g. "mainboard", "sme", "listing",
  "gmp", "subscription", "allotment", "drhp").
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
    bad = unsupported_numbers(text, allowed)
    if bad:
        shown = ", ".join(f"{n:g}" for n in bad[:5])
        return (
            f"unsupported numbers {bad[:5]}",
            f"It used figures that are not in the facts or our_data: {shown}."
            " Use only the figures given, exactly as given.",
        )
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


def insert_rows(rows):
    if not rows:
        return
    rows = _columns_only(rows)
    try:
        _post_rows(rows)
    except requests.HTTPError as exc:
        # The image_url column comes from database/news_images.sql. Until it
        # is run, store the articles without their images rather than lose
        # them.
        text = getattr(exc.response, "text", "") or ""
        if "image_url" not in text:
            raise
        print("news: news_posts has no image_url column yet; storing without images.")
        _post_rows([{k: v for k, v in row.items() if k != "image_url"} for row in rows])


def _post_rows(rows):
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


def build_rows(stories, articles):
    """Model output -> (published rows, rejected rows, reasons)."""
    by_id = {a.get("id"): a for a in articles if isinstance(a, dict)}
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
            rejected.append(
                {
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
            )
            continue
        title = article["title"].strip()
        tags = [
            t.strip().lower()
            for t in (article.get("tags") or [])
            if isinstance(t, str) and t.strip()
        ][:4]
        when = story["published"] if story["published"] and story["published"] <= now else now
        published.append(
            {
                "slug": make_slug(title, story["key"]),
                "source_key": story["key"],
                "status": "published",
                "title": title,
                "summary": article["summary"].strip(),
                "body": [p.strip() for p in article["paragraphs"] if p and p.strip()],
                "company": (story["ipo"] or {}).get("name"),
                "ipo_slug": (story["ipo"] or {}).get("slug"),
                "tags": tags,
                "published_at": when.isoformat(),
                # Not columns: read by news_images, removed before insert.
                "_image_prompt": (article.get("image_prompt") or "").strip()[:500],
                **news_images.image_words(
                    article,
                    f"{story['title']} {story['summary']} "
                    + json.dumps(story.get("our_data") or {}, ensure_ascii=False),
                    company=(story["ipo"] or {}).get("name"),
                ),
            }
        )
        notes.append(f"#{story['id']}: ok -> {title}")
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


def second_try(stories, request, rejected):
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
    published, still, notes = build_rows(again, articles)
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

    published, rejected, notes = build_rows(stories, articles)
    for line in notes:
        print("news:", line)

    if rejected:
        published2, rejected = second_try(stories, request, rejected)
        published += published2

    if dry_run:
        print(json.dumps(published, indent=2, ensure_ascii=False))
        return 0

    made = news_images.attach_images(published)
    if published and news_images.configured():
        print(f"news: {made} of {len(published)} articles got an AI image.")
    # One bulk insert needs the same keys on every row.
    if any("image_url" in row for row in published):
        for row in published:
            row.setdefault("image_url", None)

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

    message = f"{len(published)} published, {len(rejected)} rejected"
    print(f"news: {message}.")
    db.log_run("news", True, len(published), message, int((time.time() - started) * 1000))
    return 0


if __name__ == "__main__":
    sys.exit(error_log.guard("news_writer.py")(run)(dry_run="--dry-run" in sys.argv))
