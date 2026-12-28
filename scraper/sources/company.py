"""
Company-level detail: what the business is, its financials, its strengths.

PURE PARSING — no requests. Everything here reads the per-IPO page that
sources/timetable.py has already downloaded for the timetable and registrar,
so none of this costs an extra request.

NSE carries none of it. Its ipo-detail payload is entirely issue mechanics —
price band, lot, bank, cut-off times — and never says what the company does,
what it earns, or who runs it. That is why this is the fallback the brief
asked for: NSE first for everything it has, this only for what it does not.
"""

import html as html_module
import re

# The page is a Next.js app. Long strings are not inlined — a field holds a
# reference like "$26" and the text lives in a separate flight chunk keyed by
# that id. Reading the field alone stores the literal "$26", which is exactly
# what happened before this existed.
_REF = re.compile(r"^\$([0-9a-f]+)$")
_TEXT_CHUNK = re.compile(r"^T[0-9a-f]+,")
_TAGS = re.compile(r"<[^>]+>")


# Backslashes left over from the source's own escaping. Its markup ends
# lines with a literal backslash pair (a hard break in the editor it was
# written in), which survived into the stored text at the end of every
# bullet. Company copy has no use for a backslash, so any run of them goes.
_STRAY_BACKSLASHES = re.compile(r"\\+")


def _clean(text):
    """HTML fragment -> readable plain text."""
    text = _TAGS.sub(" ", text or "")
    text = html_module.unescape(html_module.unescape(text))
    text = _STRAY_BACKSLASHES.sub(" ", text)
    return re.sub(r"\s+", " ", text).replace(" ", " ").strip()


# A record starts at the beginning of the stream or just after a newline.
_RECORD = re.compile(r"(?:^|\n)([0-9a-f]{1,4}):")


def chunk_index(flight):
    """{id: offset} — where each record's payload begins in the stream.

    Offsets rather than slices, because a text record declares its own length
    and that length is the only reliable end marker. A record is written
    `27:T7bf,` and the 0x7bf characters that follow contain newlines and
    arrive across several push() calls, so neither "to end of line" nor "to
    the next record header" finds the right end: the first truncates at the
    opening tag, the second swallows everything after it.
    """
    return {m.group(1): m.end() for m in _RECORD.finditer(flight)}


def resolve(value, flight, offsets):
    """Follow a "$26"-style reference to the text it stands for.

    Returns None when the reference cannot be resolved — some are loaded
    lazily by the browser and are genuinely absent from the server response.
    Storing the unresolved "$26" would print it on the page as though it were
    the company description, which is exactly what happened before this
    existed.
    """
    if not value:
        return None
    match = _REF.match(str(value).strip())
    if not match:
        return str(value)

    start = offsets.get(match.group(1))
    if start is None:
        return None

    header = _TEXT_CHUNK.match(flight[start:start + 12])
    if not header:
        # Not a text record; take the line and let the caller clean it.
        end = flight.find("\n", start)
        return flight[start: end if end > 0 else len(flight)]

    body = start + header.end()
    # The declared length is in UTF-8 bytes, so measure in bytes and decode
    # back — counting characters overshoots on any page with a rupee sign.
    length = int(header.group(0)[1:-1], 16)
    raw = flight[body:].encode("utf-8", "surrogatepass")[:length]
    return raw.decode("utf-8", "ignore")


def trim(text, limit=2000):
    """Shorten to `limit`, ending on a sentence if one is close enough.

    A hard slice ends mid-word — "including DIN-me" — which reads as a bug
    rather than an excerpt. Prefer the last full stop, fall back to the last
    space, and only cut mid-word if the text has neither.
    """
    text = (text or "").strip()
    if len(text) <= limit:
        return text

    window = text[:limit]
    # Only accept a sentence break in the last quarter; an early one would
    # throw away most of the description to save a few characters.
    stop = max(window.rfind(". "), window.rfind("? "), window.rfind("! "))
    if stop >= limit * 0.75:
        return window[: stop + 1]

    space = window.rfind(" ")
    return (window[:space] if space > 0 else window).rstrip(" ,;:-") + "…"


def unescape_page(raw_html):
    """Undo the \\u003c-style escaping the page uses for embedded markup."""
    return (
        raw_html.replace("\\u003c", "<")
        .replace("\\u003e", ">")
        .replace("\\u0026", "&")
        .replace("\\u0027", "'")
        .replace('\\"', '"')
    )


# Row label on the page -> the key we store it under. Their wording is kept
# out of our schema deliberately: "Total Income" is what a reader recognises
# as revenue, and "NET Worth" is inconsistently capitalised at the source.
FINANCIAL_ROWS = {
    "total income": "revenue",
    "profit after tax": "profit",
    "assets": "assets",
    "ebitda": "ebitda",
    "net worth": "net_worth",
    "total borrowing": "borrowing",
}


def parse_financials(raw_html):
    """Year-wise financials: {"periods": [...], "rows": {key: [...]}} or None.

    The figures are in ₹ crore, newest period first, exactly as published.
    A period with no value for a row gets None rather than a zero — a missing
    figure and a genuine zero are different facts and a chart must not
    conflate them.
    """
    page = unescape_page(raw_html)
    anchor = page.find("Period Ended")
    if anchor < 0:
        return None

    start = page.rfind("<table", 0, anchor)
    end = page.find("</table>", anchor)
    if start < 0 or end < 0:
        return None
    table = page[start:end]

    rows = []
    for chunk in re.split(r"</tr>", table, flags=re.I):
        cells = [_clean(c) for c in re.findall(r"<t[dh][^>]*>(.*?)(?=<t[dh]|$)", chunk, re.I | re.S)]
        # Only the empties at the ends go. An empty cell BETWEEN figures is a
        # year the issuer left blank, and dropping it slides every later
        # figure one year older — a wrong number under a real year, with
        # nothing to show anything went wrong.
        while cells and not cells[0]:
            cells.pop(0)
        while cells and not cells[-1]:
            cells.pop()
        if cells:
            rows.append(cells)

    periods, values = [], {}
    for cells in rows:
        label = cells[0].lower().strip(": ")
        if label.startswith("period"):
            periods = cells[1:]
            continue
        key = FINANCIAL_ROWS.get(label)
        if not key:
            continue
        values[key] = [_number(c) for c in cells[1:]]

    if not periods or not values:
        return None
    # Every series ends up exactly as long as the period list — trimmed if a
    # stray footer cell made it longer, padded if the issuer published fewer
    # figures than periods. The chart pairs the two by index, so a length
    # mismatch would put each figure under the wrong year.
    return {
        "periods": periods,
        "rows": {
            k: (v + [None] * len(periods))[: len(periods)] for k, v in values.items()
        },
        "unit": "cr",
    }


def _number(text):
    cleaned = re.sub(r"[^\d.\-]", "", text or "")
    try:
        return float(cleaned)
    except ValueError:
        return None


# The source spells it "Competitve" on some pages, so match the stem only.
_STRENGTH_HEAD = re.compile(r"Competit\w*\s+Strength", re.I)
_RISK_HEAD = re.compile(r"(?:Risk Factors?|Weakness(?:es)?|Key Risks?)\b", re.I)


_LIST_ITEM = re.compile(r"<li[^>]*>(.*?)</li>", re.I | re.S)


def _bullets(markup, limit=8):
    """The <li> items in a list.

    Parsed as a list rather than split on whitespace: the source publishes
    these as a real <ul>, and collapsing the markup to text first destroys the
    only boundary there is between one point and the next.
    """
    out = []
    for match in _LIST_ITEM.finditer(markup):
        item = _clean(match.group(1))
        if 8 <= len(item) <= 240:
            out.append(item)
        if len(out) >= limit:
            break
    return out


def parse_highlights(raw_html):
    """{"strengths": [...], "risks": [...]} - either list may be absent.

    These are the ISSUER's claims about itself, republished verbatim. They are
    not our assessment, and the page that shows them says so.
    """
    page = unescape_page(raw_html)
    found = {}
    for key, pattern in (("strengths", _STRENGTH_HEAD), ("risks", _RISK_HEAD)):
        match = pattern.search(page)
        if not match:
            continue
        # Bounded to the first list after the heading, so a heading with no
        # list of its own cannot borrow the next section's bullets.
        window = page[match.end(): match.end() + 2000]
        end = window.find("</ul>")
        items = _bullets(window[: end + 5] if end > 0 else window)
        if items:
            found[key] = items
    return found or None


# --------------------------------------------------------------------------
# Key performance indicators and peer comparison
# --------------------------------------------------------------------------
# Row label on the page -> (key, unit). "%" rows are percentages; "x" rows
# are ratios. Debt / Equity is a ratio even though the source prints a "%"
# after it — 0.01% debt to equity would be a meaningless figure.
KPI_ROWS = {
    "roe": ("roe", "%"),
    "roce": ("roce", "%"),
    "ronw": ("ronw", "%"),
    "debt / equity": ("debt_equity", "x"),
    "debt/equity": ("debt_equity", "x"),
    "pat margin": ("pat_margin", "%"),
    "ebitda margin": ("ebitda_margin", "%"),
    "price to book value": ("price_to_book", "x"),
}

# Pre/post-issue metric label -> key.
VALUATION_ROWS = {
    "eps": "eps",
    "p/e": "pe",
    "promoter holding": "promoter_holding",
}

# Peer chip label -> key.
PEER_FIELDS = {
    "eps basic": "eps_basic",
    "eps diluted": "eps_diluted",
    "nav": "nav",
    "p/e": "pe",
    "ronw": "ronw",
}

_KPI_TABLE = re.compile(r'<table class="kpi-table">(.*?)</table>', re.S)
_ROW = re.compile(r"<tr>(.*?)</tr>", re.S)
_CELL = re.compile(r"<t[dh][^>]*>(.*?)</t[dh]>", re.S)


def _cells(row):
    return [_clean(cell) for cell in _CELL.findall(row)]


def _figure(text):
    """A published figure: a number, "negative" for the source's "-ve", or None.

    "-ve" is kept: a negative post-issue EPS is a fact a reader should see,
    and showing a dash would hide it.
    """
    text = (text or "").strip()
    if text.lower() in ("-ve", "negative"):
        return "negative"
    # The first number in the cell: "₹24485.35 Cr." ends in a full stop that
    # would otherwise be read as part of the figure.
    match = re.search(r"-?\d[\d,]*(?:\.\d+)?", text)
    return float(match.group(0).replace(",", "")) if match else None


def _label_key(label, table):
    label = re.sub(r"\s*\(.*?\)\s*", "", label.lower()).strip(" :")
    return table.get(label)


def _section(page, anchor_id):
    """The server-rendered markup of one d-card section, or None.

    The page streams each section twice — once as escaped RSC data and once
    as HTML. Only the HTML copy is read, so nothing here depends on the
    shape of the flight records.
    """
    start = page.find(f'id="{anchor_id}"')
    if start < 0:
        return None
    end = page.find('class="d-card"', start + 10)
    return page[start: end if end > 0 else start + 30000]


def parse_kpis(raw_html):
    """{"periods": [...], "rows": [...], "valuation": {...}} or None.

    rows: [{"key", "unit", "values": [per period]}] in the source's order.
    valuation: {"eps": [pre, post], "pe": [pre, post],
                "promoter_holding": [pre, post], "market_cap_cr": n}.
    """
    section = _section(raw_html, "kpi")
    if not section:
        return None

    periods, rows, valuation = [], [], {}
    for table in _KPI_TABLE.findall(section):
        lines = [_cells(row) for row in _ROW.findall(table)]
        lines = [cells for cells in lines if cells]
        if not lines:
            continue
        head = [cell.lower() for cell in lines[0]]
        if head and head[0] == "kpi":
            periods = lines[0][1:]
            for cells in lines[1:]:
                found = _label_key(cells[0], {k: v for k, v in KPI_ROWS.items()})
                if not found:
                    continue
                key, unit = found
                values = [_figure(c) for c in cells[1:]]
                values = (values + [None] * len(periods))[: len(periods)]
                if any(v is not None for v in values):
                    rows.append({"key": key, "unit": unit, "values": values})
        elif head and head[0] == "metric":
            for cells in lines[1:]:
                label = cells[0].lower()
                if label.startswith("market cap"):
                    cap = _figure(cells[1]) if len(cells) > 1 else None
                    if isinstance(cap, float) and cap > 0:
                        valuation["market_cap_cr"] = cap
                    continue
                key = _label_key(cells[0], VALUATION_ROWS)
                if key:
                    pair = [_figure(c) for c in cells[1:3]]
                    pair = (pair + [None, None])[:2]
                    if any(v is not None for v in pair):
                        valuation[key] = pair

    if not rows and not valuation:
        return None
    return {"periods": periods, "rows": rows, "valuation": valuation}


_PEER_CARD = re.compile(r'<div class="peer-card(?P<cls>[^"]*)">(?P<body>.*?)(?=<div class="peer-card[ "]|$)', re.S)
_PEER_NAME = re.compile(r'<div class="peer-company-name">(.*?)</div>', re.S)
_PEER_BASIS = re.compile(r'<span class="peer-fs-link">(.*?)</span>', re.S)
_PEER_CHIP = re.compile(
    r'<span class="peer-chip-lbl">(.*?)</span>\s*<span class="peer-chip-val">(.*?)</span>',
    re.S,
)


_LEGAL_SUFFIX = re.compile(r"(?:\s+(?:limited|ltd|private|pvt))+$")


def _name_key(name):
    """'Acme & Sons (India) Ltd.' and 'ACME AND SONS INDIA LIMITED' -> one key."""
    text = (name or "").lower().replace("&", " and ")
    text = " ".join(re.sub(r"[^\w\s]", " ", text).split())
    return _LEGAL_SUFFIX.sub("", text).replace(" ", "")


def _subject_index(cards, company_name):
    """Which of [(name, marked by the source)] is the issuer, or None.

    The name decides. The source has badged a listed peer as the subject
    (Asm Technologies on Conceptia Technologies' page), which put "This IPO"
    beside another company's P/E. Its mark counts only when no name matches,
    as when it misspells the issuer, and only if it marked a single card.
    """
    key = _name_key(company_name)
    marked = [i for i, (_, mark) in enumerate(cards) if mark]
    named = [i for i, (name, _) in enumerate(cards) if key and _name_key(name) == key]
    if named:
        return next((i for i in named if i in marked), named[0])
    return marked[0] if len(marked) == 1 else None


def parse_peers(raw_html, company_name=None, limit=8):
    """[{"name", "basis", "subject", eps_basic, eps_diluted, nav, pe, ronw}]

    The listed companies the issuer compares itself with in its RHP, plus
    the issuer itself (subject: True) so a reader can line them up. Figures
    are as the RHP states them; nothing here is ours. `company_name` is the
    IPO's own name, which settles who the issuer is — see _subject_index.
    """
    section = _section(raw_html, "peers")
    if not section:
        return None
    grid_end = section.find("Compare on more parameters")
    if grid_end > 0:
        section = section[:grid_end]

    cards = []
    for match in _PEER_CARD.finditer(section):
        body = match.group("body")
        name_html = _PEER_NAME.search(body)
        if not name_html:
            continue
        raw_name = name_html.group(1)
        marked = "subject" in match.group("cls") or "peer-subject-badge" in raw_name
        name = _clean(re.sub(r'<span class="peer-subject-badge">.*?</span>', "", raw_name))
        if name:
            cards.append((name, marked, body))

    # Settled over every card, before any is dropped below: an issuer with no
    # figures of its own must not hand the label to a mis-marked peer.
    subject = _subject_index([(name, marked) for name, marked, _ in cards], company_name)

    peers = []
    for index, (name, _, body) in enumerate(cards):
        peer = {"name": trim(name, 120), "subject": index == subject}
        basis = _PEER_BASIS.search(body)
        if basis:
            text = _clean(basis.group(1))
            text = re.sub(r"(?i)^financial statements\s*-\s*", "", text)
            if text:
                peer["basis"] = text[:40]
        for label, value in _PEER_CHIP.findall(body):
            key = _label_key(_clean(label), PEER_FIELDS)
            figure = _figure(_clean(value))
            if key and figure is not None:
                peer[key] = figure
        if len(peer) > 2:
            peers.append(peer)
        if len(peers) >= limit:
            break
    # A comparison with nothing to compare against is not one.
    if not any(not p["subject"] for p in peers):
        return None
    return peers
