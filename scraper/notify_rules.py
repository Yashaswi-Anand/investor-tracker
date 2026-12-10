"""
Which IPO notifications are due, and what they say. Pure functions only —
no network, no clock reads — so every rule here is unit-tested in
tests/test_notify_rules.py.

THE SIX EVENTS, AND WHEN EACH IS DUE
    new_ipo         the IPO row was created in the last NEW_IPO_DAYS days and
                    the issue opens after today. Keyed by slug alone: an IPO
                    is new once, ever. One first seen on its opening day gets
                    the ipo_open alert instead — two pushes saying the same
                    thing is one too many.
    ipo_open        today (IST) is open_date
    ipo_closing     today is close_date
    allotment       today is allotment_date
    listing         today is listing_date
    listing_result  the real listing price is in the database (written by
                    sources/listing.py from NSE's bhavcopy, the evening of
                    the listing day or later) and the listing was within the
                    last RESULT_DAYS days. Keyed by slug alone: sent once.

WHY NOTHING HISTORICAL CAN FIRE
    The calendar events fire only when the date IS today, never when it has
    passed, so importing or correcting old rows cannot announce anything.
    new_ipo needs a freshly created row whose issue is still ahead;
    listing_result needs a listing in the last few days.

WHY ONLY IN DAYTIME
    Nothing is sent between QUIET_FROM and QUIET_UNTIL IST. A run at 02:37
    leaves today's events for the first daytime run, which is soon enough for
    something that happens during market hours.

DATES
    Every date column is a calendar date ('YYYY-MM-DD') compared as a string
    against today's IST date. No datetime is ever built from them, so no
    timezone can shift one by a day.
"""

import datetime

TYPES = (
    "new_ipo",
    "ipo_open",
    "ipo_closing",
    "allotment",
    "listing",
    "listing_result",
)

# The Firestore preference key for each type is the type itself.
DEFAULT_PREFS = {t: True for t in TYPES}

NEW_IPO_DAYS = 3
RESULT_DAYS = 3
QUIET_UNTIL = 8    # first hour (IST) a notification may go out
QUIET_FROM = 21    # first hour (IST) none may

# How long FCM should keep trying to reach an offline device. A "closes
# today" alert that arrives tomorrow is worse than none.
TTL_SECONDS = {
    "new_ipo": 2 * 24 * 3600,
    "ipo_open": 12 * 3600,
    "ipo_closing": 10 * 3600,
    "allotment": 12 * 3600,
    "listing": 10 * 3600,
    "listing_result": 2 * 24 * 3600,
}

CALENDAR_FIELDS = {
    "ipo_open": "open_date",
    "ipo_closing": "close_date",
    "allotment": "allotment_date",
    "listing": "listing_date",
}


class Event:
    """One notification due now for one IPO."""

    __slots__ = ("type", "slug", "event_date", "ipo")

    def __init__(self, type_, slug, event_date, ipo):
        self.type = type_
        self.slug = slug
        self.event_date = event_date  # 'YYYY-MM-DD', IST
        self.ipo = ipo

    @property
    def key(self):
        if self.type in ("new_ipo", "listing_result"):
            return f"{self.slug}:{self.type}"
        return f"{self.slug}:{self.type}:{self.event_date}"

    @property
    def url(self):
        return "/allotment" if self.type == "allotment" else f"/ipo/{self.slug}"

    def __repr__(self):
        return f"Event({self.key})"


def in_send_window(now_ist):
    return QUIET_UNTIL <= now_ist.hour < QUIET_FROM


# The app shows the newest HISTORY_KEEP alerts. Older ones are deleted, but
# only once they can never be due again: notification_events is also the
# duplicate guard, and deleting a row that is still due would send it twice.
# The longest window is NEW_IPO_DAYS / RESULT_DAYS after event_date, so an
# event dated more than that (plus a day of margin) before today is safe.
HISTORY_KEEP = 15


def history_to_delete(rows, today, keep=HISTORY_KEEP):
    """Keys of events to delete: everything except the newest `keep` sent
    ones, and only if dated before the last day any event could be due.

    rows: [{event_key, status, event_date, sent_at}], any order.
    """
    cutoff = _days_before(today, max(NEW_IPO_DAYS, RESULT_DAYS) + 1)
    sent = sorted(
        (r for r in rows if r.get("status") == "sent"),
        key=lambda r: r.get("sent_at") or "",
        reverse=True,
    )
    kept = {r["event_key"] for r in sent[:keep]}
    return [
        r["event_key"]
        for r in rows
        if r["event_key"] not in kept and (_date(r.get("event_date")) or today) < cutoff
    ]


def _date(value):
    return str(value)[:10] if value else None


def _days_before(today, days):
    return (datetime.date.fromisoformat(today) - datetime.timedelta(days=days)).isoformat()


def _ist_date_of(timestamp):
    """The IST calendar date of a timestamptz string, or None."""
    if not timestamp:
        return None
    try:
        moment = datetime.datetime.fromisoformat(str(timestamp).replace("Z", "+00:00"))
    except ValueError:
        return None
    if moment.tzinfo is None:
        moment = moment.replace(tzinfo=datetime.timezone.utc)
    ist = datetime.timezone(datetime.timedelta(hours=5, minutes=30))
    return moment.astimezone(ist).date().isoformat()


def listing_result(ipo):
    """The real listing numbers, or None if they are not all known.

    listing_gain_pct is computed by sources/listing.py against the FINAL
    issue price NSE reports on the listing row — not the top of the band,
    which overstates the issue price of anything priced below its cap. The
    issue price itself is not stored, so it is recovered from the two stored
    numbers and shown only when it comes out as a whole rupee (Indian issue
    prices are whole rupees): if it does not, the percentage is still exact
    but the rupee figures are left out rather than guessed.

    Returns {listing, pct, issue, per_share} — issue and per_share may be
    None; listing and pct never are.
    """
    listing = _number(ipo.get("listing_price"))
    pct = _number(ipo.get("listing_gain_pct"))
    if listing is None or pct is None or listing <= 0 or pct <= -100:
        return None
    implied = listing / (1 + pct / 100)
    issue = round(implied)
    if issue <= 0 or abs(implied - issue) > 0.05:
        return {"listing": listing, "pct": pct, "issue": None, "per_share": None}
    return {
        "listing": listing,
        "pct": pct,
        "issue": issue,
        "per_share": round(listing - issue, 2),
    }


def _number(value):
    if value is None or isinstance(value, bool):
        return None
    try:
        number = float(value)
    except (TypeError, ValueError):
        return None
    return number if number == number else None  # drop NaN


def due_events(ipos, now_ist):
    """Every event due right now, across all IPOs.

    `now_ist` is a timezone-aware datetime in IST, passed in so tests can
    stand on any day at any hour.
    """
    if not in_send_window(now_ist):
        return []
    today = now_ist.date().isoformat()
    events = []
    for ipo in ipos:
        slug = ipo.get("slug")
        if not slug or not ipo.get("name"):
            continue
        status = (ipo.get("status") or "").lower()

        created = _ist_date_of(ipo.get("created_at"))
        open_date = _date(ipo.get("open_date"))
        if (
            created
            and created >= _days_before(today, NEW_IPO_DAYS)
            and status in ("upcoming", "open")
            and (open_date is None or open_date > today)
        ):
            events.append(Event("new_ipo", slug, created, ipo))

        for type_, field in CALENDAR_FIELDS.items():
            if _date(ipo.get(field)) == today:
                events.append(Event(type_, slug, today, ipo))

        listing_date = _date(ipo.get("listing_date"))
        if (
            status == "listed"
            and listing_date
            and _days_before(today, RESULT_DAYS) <= listing_date <= today
            and listing_result(ipo) is not None
        ):
            events.append(Event("listing_result", slug, listing_date, ipo))
    return events


def wants(settings, type_):
    """Whether a device's effective settings accept this type.

    The master switch overrides everything without erasing the individual
    choices, so turning it back on restores them. A type missing from the
    stored prefs counts as on: the defaults are all on, and a preference
    added in a later release should not be silently off for everyone.
    """
    if not settings or not settings.get("enabled"):
        return False
    prefs = settings.get("prefs") or {}
    value = prefs.get(type_, DEFAULT_PREFS.get(type_, False))
    return value is True


# ---------------------------------------------------------------------------
# Wording
# ---------------------------------------------------------------------------


def _name(ipo):
    return (ipo.get("short_name") or ipo.get("name") or "").strip()


def _inr(value):
    """₹ with Indian grouping: 225600 -> '₹2,25,600', 94.5 -> '₹94.5'."""
    number = float(value)
    whole = number == int(number)
    integer = int(abs(number))
    text = str(integer)
    if len(text) > 3:
        head, tail = text[:-3], text[-3:]
        groups = []
        while len(head) > 2:
            groups.insert(0, head[-2:])
            head = head[:-2]
        if head:
            groups.insert(0, head)
        text = ",".join(groups + [tail])
    if not whole:
        text += f"{abs(number) - integer:.2f}"[1:].rstrip("0").rstrip(".")
    return ("-" if number < 0 else "") + "₹" + text


def _band(ipo):
    low = _number(ipo.get("price_band_low"))
    high = _number(ipo.get("price_band_high"))
    if high is None:
        return None
    if low is None or low == high:
        return _inr(high)
    return f"{_inr(low)}–{_inr(high)[1:]}"


_MONTHS_EN = ("Jan", "Feb", "Mar", "Apr", "May", "Jun",
              "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
_MONTHS_HI = ("जन॰", "फ़र॰", "मार्च", "अप्रैल", "मई", "जून",
              "जुल॰", "अग॰", "सित॰", "अक्टू॰", "नव॰", "दिस॰")


def _day(value, locale):
    date = _date(value)
    if not date:
        return None
    year, month, day = date.split("-")
    months = _MONTHS_HI if locale == "hi" else _MONTHS_EN
    return f"{int(day)} {months[int(month) - 1]}"


def message(event, locale="en"):
    """(title, body) for an event, in English or Hindi.

    Only facts the database holds go in. A missing figure drops its clause;
    nothing is estimated, and GMP-based "expected gains" never appear.
    """
    ipo = event.ipo
    name = _name(ipo)
    band = _band(ipo)
    hi = locale == "hi"

    if event.type == "new_ipo":
        opens = _day(ipo.get("open_date"), locale)
        if hi:
            title = f"नया IPO: {name}"
            parts = [f"{name} IPO की जानकारी अब उपलब्ध है।"]
            if band:
                parts.append(f"प्राइस बैंड {band}।")
            if opens:
                parts.append(f"{opens} को खुलेगा।")
        else:
            title = f"New IPO: {name}"
            parts = [f"{name} IPO is now on IPO Investor."]
            if band:
                parts.append(f"Price band {band}.")
            if opens:
                parts.append(f"Opens {opens}.")
        return title, " ".join(parts)

    if event.type == "ipo_open":
        closes = _day(ipo.get("close_date"), locale)
        if hi:
            title = f"{name} IPO आज खुल गया"
            parts = ["बोली अब शुरू है।"]
            if closes:
                parts.append(f"{closes} तक आवेदन करें।")
            if band:
                parts.append(f"प्राइस बैंड {band}।")
        else:
            title = f"{name} IPO is now open"
            parts = ["Bidding has started."]
            if closes:
                parts.append(f"Apply by {closes}.")
            if band:
                parts.append(f"Price band {band}.")
        return title, " ".join(parts)

    if event.type == "ipo_closing":
        if hi:
            return f"{name} IPO आज बंद होगा", "आवेदन करने का आज आखिरी दिन है।"
        return f"{name} IPO closes today", "Today is the last day to apply."

    if event.type == "allotment":
        if hi:
            return (f"{name} IPO अलॉटमेंट आज",
                    "आज अलॉटमेंट तय होने की तारीख है। अपना स्टेटस देखें।")
        return (f"{name} IPO allotment today",
                "Allotment is scheduled to be finalised today. Check your status.")

    if event.type == "listing":
        if hi:
            return (f"{name} आज लिस्ट होगा",
                    "शेयर आज लिस्ट होने वाले हैं। लिस्टिंग IPO Investor पर देखें।")
        return (f"{name} lists today",
                "Shares are scheduled to list today. Follow the listing on IPO Investor.")

    if event.type == "listing_result":
        result = listing_result(ipo)
        listing = _inr(result["listing"])
        pct = abs(result["pct"])
        pct_text = f"{pct:.2f}".rstrip("0").rstrip(".")
        if result["pct"] > 0:
            word_en, word_hi, sign = "Listing gain", "लिस्टिंग गेन", "+"
        elif result["pct"] < 0:
            word_en, word_hi, sign = "Listing loss", "लिस्टिंग लॉस", "−"
        else:
            word_en, word_hi, sign = None, None, ""
        if hi:
            title = f"{name} {listing} पर लिस्ट हुआ"
        else:
            title = f"{name} listed at {listing}"
        if result["issue"] is None:
            # Percentage only: exact, without inventing a rupee figure.
            if word_en is None:
                body = "इश्यू प्राइस पर फ़्लैट लिस्टिंग।" if hi else "Listed flat at the issue price."
            elif hi:
                body = f"{word_hi}: {sign}{pct_text}%।"
            else:
                body = f"{word_en}: {sign}{pct_text}%."
            return title, body
        issue = _inr(result["issue"])
        per_share = _inr(abs(result["per_share"]))
        if word_en is None:
            body = (f"इश्यू प्राइस {issue}। फ़्लैट लिस्टिंग।" if hi
                    else f"Issue price {issue}. Listed flat.")
        elif hi:
            body = f"इश्यू प्राइस {issue}। {word_hi}: {sign}{pct_text}% ({sign}{per_share} प्रति शेयर)।"
        else:
            body = f"Issue price {issue}. {word_en}: {sign}{pct_text}% ({sign}{per_share} per share)."
        return title, body

    raise ValueError(f"unknown event type {event.type}")


# ---------------------------------------------------------------------------
# Several events of one type in one run: one push, not five
# ---------------------------------------------------------------------------

GROUP_URL = {
    "new_ipo": "/ipo",
    "ipo_open": "/ipo",
    "ipo_closing": "/ipo",
    "allotment": "/allotment",
    "listing": "/ipo",
    "listing_result": "/ipo",
}


def _names(events, locale, limit=3):
    names = [_name(e.ipo) for e in events]
    if len(names) <= limit:
        shown, rest = names, 0
    else:
        shown, rest = names[:limit], len(names) - limit
    if locale == "hi":
        if rest:
            return ", ".join(shown) + f" और {rest} अन्य"
        return " और ".join([", ".join(shown[:-1]), shown[-1]]) if len(shown) > 1 else shown[0]
    if rest:
        return ", ".join(shown) + f" and {rest} more"
    return " and ".join([", ".join(shown[:-1]), shown[-1]]) if len(shown) > 1 else shown[0]


def _result_brief(event):
    result = listing_result(event.ipo)
    pct = result["pct"]
    if pct == 0:
        return f"{_name(event.ipo)} flat"
    text = f"{abs(pct):.2f}".rstrip("0").rstrip(".")
    return f"{_name(event.ipo)} {'+' if pct > 0 else '−'}{text}%"


def group_message(events, locale="en"):
    """(title, body, url) for one push covering every event in `events`,
    all of one type. A single event keeps its own wording and link."""
    if len(events) == 1:
        title, body = message(events[0], locale)
        return title, body, events[0].url
    type_ = events[0].type
    count = len(events)
    names = _names(events, locale)
    hi = locale == "hi"
    if type_ == "new_ipo":
        title = f"{count} नए IPO" if hi else f"{count} new IPOs"
        body = f"{names} की जानकारी अब उपलब्ध है।" if hi else f"{names} are now on IPO Investor."
    elif type_ == "ipo_open":
        title = f"आज {count} IPO खुले" if hi else f"{count} IPOs open today"
        body = f"{names}। बोली शुरू है।" if hi else f"{names}. Bidding has started."
    elif type_ == "ipo_closing":
        title = f"आज {count} IPO बंद होंगे" if hi else f"{count} IPOs close today"
        body = f"{names}। आवेदन का आज आखिरी दिन है।" if hi else f"{names}. Today is the last day to apply."
    elif type_ == "allotment":
        title = f"आज {count} IPO का अलॉटमेंट" if hi else f"Allotment today for {count} IPOs"
        body = f"{names}। अपना स्टेटस देखें।" if hi else f"{names}. Check your status."
    elif type_ == "listing":
        title = f"आज {count} IPO लिस्ट होंगे" if hi else f"{count} IPOs list today"
        body = f"{names}।" if hi else f"{names}."
    elif type_ == "listing_result":
        title = f"{count} IPO की लिस्टिंग" if hi else f"{count} IPO listings"
        briefs = [_result_brief(e) for e in events[:4]]
        more = count - len(briefs)
        body = ", ".join(briefs)
        if more:
            body += f" और {more} अन्य" if hi else f" and {more} more"
        body += "।" if hi else "."
    else:
        raise ValueError(f"unknown event type {type_}")
    return title, body, GROUP_URL[type_]

