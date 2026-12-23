"""
    python news_images.py --backfill 3   # photos for the 3 newest articles
                                         # that have none
    python news_images.py --redo 3       # new photos for the 3 newest
                                         # articles, replacing their old ones
    python news_images.py --sample       # the newest article drawn by every
                                         # model in SAMPLE_MODELS, to compare

One AI photo per news article, made once when the article is published,
stored in Supabase Storage, and linked from news_posts.image_url.

    Gemini writes the scene  ->  Cloudflare Workers AI draws it
    ->  resized and compressed  ->  Supabase Storage, bucket "news-images"

Free: Cloudflare gives every account a daily allowance of 10,000 "Neurons"
that resets at 00:00 UTC (5:30 AM IST). Past it, requests fail rather than
bill, so a busy day simply leaves the rest of the articles without a photo.

Never blocks an article. No credentials, a spent allowance, a refused prompt,
a storage error: the article is published without image_url, and the
website and the app show its branded card instead (web/lib/news.js).

The picture is a realistic photo of a generic scene: the company's line of
business, or the market moment. Never the company's real product, logo or
people, and nothing with writing on it: image models misspell names and
invent logos, which on a financial site reads as a fact that is not one.
The site labels it "AI image".
"""

import base64
import io
import json
import os
import re
import sys
import time
import zlib

import requests

import config
import error_log

ACCOUNT_ID = os.environ.get("CLOUDFLARE_ACCOUNT_ID", "").strip()
API_TOKEN = os.environ.get("CLOUDFLARE_API_TOKEN", "").strip()

# How each Workers AI model wants to be asked. "json": a JSON body;
# "form": multipart form fields (the FLUX.2 family).
MODELS = {
    "@cf/black-forest-labs/flux-1-schnell": {"body": "json", "fields": {"steps": 8}},
    "@cf/black-forest-labs/flux-2-klein-4b": {"body": "form", "fields": {}},
    "@cf/black-forest-labs/flux-2-klein-9b": {"body": "form", "fields": {}},
    "@cf/black-forest-labs/flux-2-dev": {"body": "form", "fields": {"steps": 20}},
    "@cf/leonardo/lucid-origin": {"body": "json", "fields": {"steps": 20, "guidance": 4.5}},
    "@cf/leonardo/phoenix-1.0": {"body": "json", "fields": {"num_steps": 20, "guidance": 4}},
}
# One setting to change to switch models (or if Cloudflare retires one).
MODEL = os.environ.get("NEWS_IMAGE_MODEL", "@cf/black-forest-labs/flux-2-klein-9b").strip()
# Tried once when MODEL stays busy: its smaller sibling, a separate model
# with its own capacity.
FALLBACK_MODEL = os.environ.get(
    "NEWS_IMAGE_FALLBACK_MODEL", "@cf/black-forest-labs/flux-2-klein-4b"
).strip()
# Waits before asking a busy model again, then the fallback gets one try.
BUSY_WAITS = (15, 45)
SAMPLE_MODELS = (
    "@cf/black-forest-labs/flux-2-klein-4b",
    "@cf/black-forest-labs/flux-2-klein-9b",
    "@cf/black-forest-labs/flux-2-dev",
    "@cf/leonardo/phoenix-1.0",
    "@cf/leonardo/lucid-origin",
)

# Wide, like the cards it sits in. Multiples of 16, which every model takes.
WIDTH, HEIGHT = 1216, 640
JPEG_QUALITY = 82

BUCKET = "news-images"
TIMEOUT_SECONDS = 120


def configured():
    return bool(ACCOUNT_ID and API_TOKEN and config.SUPABASE_URL and config.SUPABASE_SERVICE_KEY)


# --------------------------------------------------------------------------
# The scene
# --------------------------------------------------------------------------
# What the writing model is told about image_prompt. news_writer.py puts it
# in its own instructions; the backfill sends it on its own.
SCENE_RULE = """- image_prompt: one or two sentences, at most 400 characters, describing
  a striking, realistic editorial PHOTOGRAPH for the story, the kind a
  business magazine runs as its lead picture. Make the SUBJECT the company's
  real-world business as the facts describe it: what it makes, the place
  where the work happens, or its customers. For example a brewer: sunlit
  copper brewing tanks with a frosted glass of lager in front; a hotel
  group: a warm boutique hotel room at dusk with city lights in the window;
  a small-loans lender: a woman arranging goods in her village shop. Use a
  market scene (the exchange building at golden hour, a city skyline) only
  when the story is purely about listing or market moves. Name one clear
  subject, the setting, the light (golden hour, soft window light, blue
  hour) and the mood. Frame it wide; do not say where things sit in the
  frame (left, right, foreground), that is decided separately so the
  headline has room. Never computer screens, charts, documents, signs or
  anything with writing on it. Generic: never the company's actual logo,
  branded product or real people. People may appear naturally and candidly,
  faces turned away or softly out of focus; never a real or famous person."""

# The words printed on the photo. Each is checked against the story's facts
# (image_words) before it is used; anything that fails is left off.
TEXT_RULE = """- image_company: the company's short name as the facts write it, at most
  26 characters, without "Limited" or "Ltd" (e.g. "Carlsberg India").
  Empty if the story is not about one company.
- image_kicker: what happened, 2 to 4 words, at most 22 characters, e.g.
  "IPO opens 17 Dec", "Price band fixed", "Lists today", "Files DRHP",
  "Subscribed 12.5x". Only facts given.
- image_highlight: the single most striking figure in the facts with a few
  words, at most 30 characters, money written as "Rs" and "Cr", e.g.
  "Rs 3,700 Cr issue", "Price band Rs 260-274", "Lot of 54 shares".
  Every number must appear in the facts, dates included. Never a grey
  market premium or an expected listing price. Empty if there is no figure
  worth showing.
- image_tagline: one short hook that makes a reader want to open the story,
  at most 44 characters, from the facts only and WITHOUT a figure (the
  figure goes in image_highlight). Say something specific about this
  company or deal, e.g. "Entire issue is an offer for sale", "Backed by
  Marriott International", "Sachin Bansal keeps majority stake", "Money
  goes to paying off debt". Never a bland label like "Mainboard public
  issue", "IPO update" or "Bidding status". Empty if nothing stands out.
Fill every field; write "" when a field has nothing true to say."""

_SUFFIX = re.compile(r"\s*(?:\(india\)\s*)?(?:private\s+)?(?:limited|ltd\.?)\s*$", re.I)


def short_company(name):
    return _SUFFIX.sub("", (name or "").strip()).strip()[:32]


_NUMBER = re.compile(r"\d[\d,]*(?:\.\d+)?")


def _numbers(text):
    """Every number in `text`, commas and a trailing .0 removed."""
    found = set()
    for raw in _NUMBER.findall(text or ""):
        value = raw.replace(",", "").rstrip(".")
        if "." in value:
            value = value.rstrip("0").rstrip(".")
        found.add(value)
    return found


_NO_GMP = re.compile(
    r"\bgmp\b|gr[ae]y[\s-]*market|\bpremium\b|listing\s+(?:gain|price|pop)", re.I
)


def image_words(article, allowed_text, company=None):
    """The model's image_company/kicker/highlight/tagline, kept only if they fit and
    EVERY number in them (dates too) is in `allowed_text`: a figure printed
    on a picture is read as fact. -> {"_image_company": ...}"""
    words = {}
    facts = allowed_text.lower()
    named = (article.get("image_company") or "").strip()
    if named and len(named) <= 32 and named.lower() in facts:
        words["_image_company"] = named
    elif company:
        words["_image_company"] = short_company(company)
    for key, limit in (("image_kicker", 26), ("image_highlight", 34), ("image_tagline", 48)):
        text = " ".join((article.get(key) or "").split())
        # Words printed on a picture are read as fact and cannot be corrected
        # once shared, so the premium ban is applied here as well as to the
        # article (news_writer.policy_problem).
        if _NO_GMP.search(text):
            continue
        if text and len(text) <= limit and _numbers(text) <= _numbers(allowed_text):
            words[f"_{key}"] = text
    if "_image_highlight" not in words:
        figure = headline_figure(article.get("title") or "")
        if figure:
            words["_image_highlight"] = figure
    return words


_CRORE = re.compile(r"\b(?:Rs\.?|INR|₹)\s?([\d,]+(?:\.\d+)?)[\s-]*(?:crore|cr)\b", re.I)


def headline_figure(title):
    """The rupee figure in a headline, when the model gave none:
    "... for Rs 3,700 crore IPO" -> "Rs 3,700 Cr issue"."""
    match = _CRORE.search(title or "")
    if not match:
        return None
    amount = f"Rs {match.group(1)} Cr"
    deal = re.search(r"\b(ipo|issue|offering|share sale|offer)\b", title, re.I)
    invest = re.search(r"\b(puts|invests|into|stake|anchor)\b", title, re.I)
    if invest:
        return f"{amount} investment"
    return f"{amount} issue" if deal else amount


# When the article came without a scene of its own: one from its headline.
_THEMES = (
    (("listing", "lists", "listed", "debut", "debuts"),
     "the grand stone facade of a stock exchange building in Mumbai at golden hour, seen from street level"),
    (("subscribed", "subscription", "bids", "oversubscribed"),
     "the Mumbai business district skyline at blue hour, office towers glowing with warm lights"),
    (("gmp", "grey market", "premium"),
     "a busy Mumbai street at dusk with soft light trails, office towers behind"),
    (("sebi", "drhp", "files", "filing", "approval"),
     "a calm modern boardroom with a long wooden table and morning light through tall windows"),
    (("price band", "opens", "launch", "launches", "open"),
     "a modern Indian city business district skyline at sunrise, warm golden light on glass towers"),
)
_DEFAULT_SCENE = "the Mumbai skyline at sunrise over the Arabian Sea, warm golden light on the towers"

# The same look on every picture, so the news reads as one publication.
_STYLE = (
    "Award-winning editorial photograph, photorealistic, shot on a full-frame "
    "camera with a 35mm lens, natural light, rich true-to-life colours, crisp "
    "detail, shallow depth of field, cinematic composition with one clear "
    "subject, magazine quality. No text, letters, numbers, logos, signage or "
    "watermarks anywhere."
)


def scene_for(article):
    """The model's own scene for the story, or one from its headline."""
    scene = (article.get("_image_prompt") or "").strip()
    if scene:
        return scene
    title = (article.get("title") or "").lower()
    for words, theme in _THEMES:
        if any(w in title for w in words):
            return theme
    return _DEFAULT_SCENE


def prompt_for(article):
    """Scene, where to leave room for the words, and the house style."""
    layout = LAYOUTS[layout_for(article.get("slug"))]
    return f"{scene_for(article).rstrip('.')}. {layout} {_STYLE}"


# --------------------------------------------------------------------------
# Drawing and storing
# --------------------------------------------------------------------------
class AllowanceSpent(Exception):
    """Cloudflare's daily free allowance is used up: stop asking today."""


class ModelBusy(Exception):
    """Cloudflare is out of capacity for the model just now: ask again soon.

    Cloudflare answers HTTP 429 for both this and a spent allowance. Until
    14 Dec 2026 every 429 was read as "allowance spent", so a busy model
    cost a whole day of photos and the log never said which it was.
    """


def _is_daily_limit(text):
    """True when Cloudflare's 429 says the daily free neurons are used up
    (error 3036), not that the model is briefly out of capacity (3040)."""
    low = (text or "").lower()
    return "3036" in low or "daily free" in low or "neurons" in low


def generate(prompt, session=requests, model=None):
    """Image bytes from Cloudflare, or raises."""
    model = model or MODEL
    spec = MODELS.get(model, {"body": "json", "fields": {}})
    fields = {"prompt": prompt, "width": WIDTH, "height": HEIGHT, **spec["fields"]}
    if model.endswith("flux-1-schnell"):  # takes no size: square only
        fields.pop("width")
        fields.pop("height")
    request = {
        "headers": {"Authorization": f"Bearer {API_TOKEN}"},
        "timeout": TIMEOUT_SECONDS,
    }
    if spec["body"] == "form":
        request["files"] = {k: (None, str(v)) for k, v in fields.items()}
    else:
        request["json"] = fields
    response = session.post(
        f"https://api.cloudflare.com/client/v4/accounts/{ACCOUNT_ID}/ai/run/{model}",
        **request,
    )
    if response.status_code == 429:
        message = (response.text or "")[:300]
        if _is_daily_limit(message):
            raise AllowanceSpent(message)
        raise ModelBusy(message)
    if response.status_code in (502, 503, 504):
        raise ModelBusy(f"HTTP {response.status_code}: {(response.text or '')[:200]}")
    if response.status_code >= 400:
        raise ValueError(f"HTTP {response.status_code}: {response.text[:300]}")
    if (response.headers.get("content-type") or "").startswith("image/"):
        return response.content
    body = response.json()
    result = body.get("result") or {}
    image = result.get("image") if isinstance(result, dict) else None
    if not body.get("success", True) or not image:
        raise ValueError(f"no image in the answer: {str(body)[:200]}")
    return base64.b64decode(image)


def compress(data):
    """A web-sized JPEG: the card's width at most, quality 82. A raw model
    image is 0.5-2 MB; this is about a tenth. Unchanged without Pillow."""
    try:
        from PIL import Image
    except ImportError:
        return data
    try:
        image = Image.open(io.BytesIO(data)).convert("RGB")
        if image.width > 1200:
            image = image.resize((1200, round(image.height * 1200 / image.width)), Image.LANCZOS)
        out = io.BytesIO()
        image.save(out, "JPEG", quality=JPEG_QUALITY, optimize=True, progressive=True)
        return out.getvalue()
    except Exception:  # noqa: BLE001 - an image Pillow cannot read is stored as it came
        return data


# --------------------------------------------------------------------------
# Text on the photo
# --------------------------------------------------------------------------
# Drawn by us, not by the image model: a model misspells names and invents
# figures, and on a financial site a wrong figure in a picture is a wrong
# fact. Everything here comes from the article, checked against its facts.
FONTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fonts")
_NAVY = (8, 20, 26)
_TEAL = (26, 143, 179)
_GOLD = (247, 197, 84)
_WHITE = (255, 255, 255)


def _font(weight, size):
    from PIL import ImageFont

    return ImageFont.truetype(os.path.join(FONTS, f"PlusJakartaSans-{weight}.ttf"), size)


def _fit(draw, text, weight, size, max_width, min_size):
    """The largest font from `size` down at which `text` fits on one line."""
    while size > min_size:
        font = _font(weight, size)
        if draw.textlength(text, font=font) <= max_width:
            return font
        size -= 2
    return _font(weight, min_size)


def _clip(draw, text, font, max_width):
    if draw.textlength(text, font=font) <= max_width:
        return text
    while text and draw.textlength(text + "…", font=font) > max_width:
        text = text[:-1]
    return text.rstrip() + "…"


def _logo(draw, x, y, size, fill):
    """The site's mark: three rising candlesticks (app/components/Logo.jsx)."""
    k = size / 32
    for (wx, w0, w1, rx, ry, rh, alpha) in (
        (7.08, 16.6, 29.1, 4.38, 19.17, 7.35, 0.45),
        (16.0, 10.7, 24.7, 13.3, 13.28, 8.83, 0.72),
        (24.92, 2.9, 19.7, 22.23, 5.48, 11.68, 1.0),
    ):
        colour = fill + (round(255 * alpha),)
        draw.line([(x + wx * k, y + w0 * k), (x + wx * k, y + w1 * k)], fill=colour, width=max(2, round(1.8 * k)))
        draw.rounded_rectangle(
            [x + rx * k, y + ry * k, x + (rx + 5.39) * k, y + (ry + rh) * k],
            radius=1.3 * k, fill=colour,
        )


_RS = re.compile(r"\b(?:Rs\.?|INR)\s?(?=\d)", re.I)


def _rupee(text):
    """"Rs 3,700" -> "₹3,700": the model writes Rs, the picture shows ₹."""
    return _RS.sub("\u20b9", text)


# Every word stays inside the middle band of the picture: the website shows
# it at a wider, shorter shape (cropping BAND pixels off the top and the
# bottom), the app shows it whole. A file named with VERSION_MARK was drawn
# this way; the website crops only those, and older ones get redrawn.
BAND = 66
VERSION_MARK = "-v2"

# Where the words go. Each article keeps one layout (picked from its slug),
# and its photo is asked to leave that part of the frame calm, so the words
# sit on quiet space and the news page does not look like one template.
LAYOUTS = {
    "bottom-left": "Keep the lower third of the frame calm and darker (a floor, table, "
                   "water or shadow), with the subject in the upper two-thirds.",
    "top-left": "Keep the upper-left part of the frame calm and simple (sky, a plain "
                "wall or soft shadow), with the subject lower and to the right.",
    "left-panel": "Place the subject in the right half of the frame and keep the left "
                  "half calm, darker and uncluttered.",
    "right-panel": "Place the subject in the left half of the frame and keep the right "
                   "half calm, darker and uncluttered.",
    "bottom-center": "Symmetrical composition, the subject centred in the upper part of "
                     "the frame, with a calm, darker lower third.",
}


def layout_for(slug):
    """The article's layout: the same every time it is drawn."""
    names = list(LAYOUTS)
    return names[zlib.crc32((slug or "").encode("utf-8")) % len(names)]


def _wrap(draw, text, font, max_width, max_lines):
    """`text` in at most `max_lines` lines of `max_width`; the last clipped."""
    lines, line = [], ""
    for word in text.split():
        trial = f"{line} {word}".strip()
        if draw.textlength(trial, font=font) <= max_width or not line:
            line = trial
        else:
            lines.append(line)
            line = word
    if line:
        lines.append(line)
    if len(lines) > max_lines:
        lines = lines[:max_lines - 1] + [" ".join(lines[max_lines - 1:])]
    return [_clip(draw, l, font, max_width) for l in lines]


def _scrim(size, layout):
    """A dark fade behind where the words go, so white text reads on any photo."""
    from PIL import Image

    w, h = size
    horizontal = layout in ("left-panel", "right-panel")
    length = w if horizontal else h
    reach = 0.62 if horizontal else (0.58 if layout == "top-left" else 0.62)
    ramp = Image.new("L", (length, 1))
    for i in range(length):
        t = max(0.0, 1 - i / (length * reach))  # 1 at the edge, 0 past `reach`
        ramp.putpixel((i, 0), round(235 * min(1.0, t ** 1.2 * 1.15)))
    if layout in ("right-panel",) or layout.startswith("bottom"):
        ramp = ramp.transpose(Image.FLIP_LEFT_RIGHT)
    if not horizontal:
        ramp = ramp.rotate(-90, expand=True)  # top -> bottom
    mask = ramp.resize((w, h))
    scrim = Image.new("RGBA", (w, h), _NAVY + (0,))
    scrim.putalpha(mask)
    return scrim


def _brand(canvas, corner, pad, pad_y):
    """The site's mark and name on a soft dark pill in `corner`."""
    from PIL import Image, ImageDraw

    font = _font("Bold", 21)
    name = "IPO Investor"
    probe = ImageDraw.Draw(canvas)
    pill_w = round(probe.textlength(name, font=font)) + 30 + 14 + 26
    pill_h = 44
    w, h = canvas.size
    x = pad if corner.endswith("left") else w - pad - pill_w
    y = pad_y if corner.startswith("top") else h - pad_y - pill_h
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    draw.rounded_rectangle([x, y, x + pill_w, y + pill_h], radius=pill_h // 2, fill=_NAVY + (150,))
    _logo(draw, x + 14, y + 8, 28, _WHITE)
    draw.text((x + 14 + 30 + 6, y + 10), name, font=font, fill=_WHITE + (240,))
    return Image.alpha_composite(canvas, layer)


def add_text(data, company=None, kicker=None, highlight=None, tagline=None, layout="bottom-left"):
    """The photo with the story's words on it: a tag (what happened), the
    company, a gold rule, one key figure, a one-line hook, and the site's
    mark, placed by `layout`. Unchanged if there is nothing to write, no
    Pillow, or anything goes wrong."""
    company = (company or "").strip()
    kicker = _rupee((kicker or "").strip()).upper()
    highlight = _rupee((highlight or "").strip())
    tagline = _rupee((tagline or "").strip())
    if not (company or kicker or highlight or tagline):
        return data
    layout = layout if layout in LAYOUTS else "bottom-left"
    try:
        from PIL import Image, ImageDraw

        photo = Image.open(io.BytesIO(data)).convert("RGB")
        if photo.width != 1200:
            photo = photo.resize((1200, round(photo.height * 1200 / photo.width)), Image.LANCZOS)
        w, h = photo.size
        pad = 52
        canvas = Image.alpha_composite(photo.convert("RGBA"), _scrim((w, h), layout))
        corner = {
            "bottom-left": "bottom-right", "top-left": "bottom-right",
            "left-panel": "bottom-right", "right-panel": "bottom-left",
            "bottom-center": "top-right",
        }[layout]
        # The mark sits right in the corner, below the band: the app shows
        # it whole there, and the website's crop leaves it out.
        canvas = _brand(canvas, corner, 28, 24)
        draw = ImageDraw.Draw(canvas)

        panel = layout in ("left-panel", "right-panel")
        width = 560 if panel else (w - 2 * pad - (230 if layout == "bottom-left" else 0))
        align = {"right-panel": "right", "bottom-center": "center"}.get(layout, "left")

        # The block, top to bottom: (kind, text, font, height, gap after).
        items = []
        if kicker:
            font = _font("Bold", 20)
            items.append(("chip", _clip(draw, kicker, font, width - 36), font, 40, 18))
        if company:
            font = _fit(draw, company, "ExtraBold", 72 if panel else 68, width, 46)
            lines = _wrap(draw, company, font, width, 2) if panel else [_clip(draw, company, font, width)]
            for i, line in enumerate(lines):
                items.append(("company", line, font, round(font.size * 1.08), 4 if i < len(lines) - 1 else 16))
        if highlight or tagline:
            items.append(("rule", "", None, 5, 16))
        if highlight:
            font = _fit(draw, highlight, "Bold", 38, width, 26)
            items.append(("highlight", highlight, font, round(font.size * 1.15), 10))
        if tagline:
            font = _font("SemiBold", 24)
            for line in _wrap(draw, tagline, font, width, 2):
                items.append(("tagline", line, font, 32, 2))
        total = sum(item[3] + item[4] for item in items) - items[-1][4]

        if layout == "top-left":
            y = BAND + 30
        elif panel:
            y = (h - total) // 2
        else:
            y = h - BAND - 30 - total
        for kind, text, font, height, gap in items:
            if kind == "chip":
                item_w = draw.textlength(text, font=font) + 36
            elif kind == "rule":
                item_w = 72
            else:
                item_w = draw.textlength(text, font=font)
            if align == "right":
                x = w - pad - item_w
            elif align == "center":
                x = (w - item_w) / 2
            else:
                x = pad
            if kind == "chip":
                draw.rounded_rectangle([x, y, x + item_w, y + height], radius=height // 2, fill=_TEAL)
                box = draw.textbbox((0, 0), text, font=font)
                draw.text((x + 18, y + (height - (box[3] + box[1])) / 2), text, font=font, fill=_WHITE)
            elif kind == "rule":
                draw.rounded_rectangle([x, y, x + item_w, y + height], radius=2, fill=_GOLD)
            elif kind == "company":
                draw.text((x, y), text, font=font, fill=_WHITE)
            elif kind == "highlight":
                draw.text((x, y), text, font=font, fill=_GOLD)
            else:
                draw.text((x, y), text, font=font, fill=_WHITE + (225,))
            y += height + gap

        out = io.BytesIO()
        canvas.convert("RGB").save(out, "PNG")  # compress() makes the JPEG
        return out.getvalue()
    except Exception:  # noqa: BLE001 - a photo without words beats no photo
        return data


def _storage(path):
    return f"{config.SUPABASE_URL.rstrip('/')}/storage/v1/object/{path}"


def _storage_headers(extra=None):
    return {
        "Authorization": f"Bearer {config.SUPABASE_SERVICE_KEY}",
        "apikey": config.SUPABASE_SERVICE_KEY,
        **(extra or {}),
    }


def upload(name, data, session=requests):
    """Stores the image and returns its public URL."""
    response = session.post(
        _storage(f"{BUCKET}/{name}"),
        headers=_storage_headers({
            "Content-Type": "image/jpeg",
            "Cache-Control": "max-age=31536000",
            "x-upsert": "true",
        }),
        data=data,
        timeout=TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return _storage(f"public/{BUCKET}/{name}")


def remove(url, session=requests):
    """Deletes a stored photo by its public URL. Quiet if it is not ours."""
    marker = f"/storage/v1/object/public/{BUCKET}/"
    if not url or marker not in url:
        return
    name = url.split(marker, 1)[1]
    try:
        session.delete(
            _storage(BUCKET),
            headers=_storage_headers({"Content-Type": "application/json"}),
            json={"prefixes": [name]},
            timeout=config.REQUEST_TIMEOUT_SECONDS,
        )
    except requests.RequestException:
        pass


def _file_name(slug):
    # A new name per drawing: the URL is cached for a year, so a redrawn
    # photo under the old name would not show for anyone who saw the first.
    return f"{slug}-{int(time.time()):x}{VERSION_MARK}.jpg"


def generate_patiently(prompt, session=requests, sleep=None, out=print):
    """generate(), riding out a busy model: two waits, then FALLBACK_MODEL.
    Raises AllowanceSpent at once; ModelBusy if every try was busy."""
    sleep = sleep or time.sleep
    last = None
    for wait in (*BUSY_WAITS, None):
        try:
            return generate(prompt, session)
        except ModelBusy as busy:
            last = busy
            if wait is not None:
                out(f"news-images: model busy ({str(busy)[:160]}); waiting {wait}s")
                sleep(wait)
    if FALLBACK_MODEL and FALLBACK_MODEL != MODEL:
        out(f"news-images: still busy; trying {FALLBACK_MODEL.rsplit('/', 1)[1]}")
        return generate(prompt, session, model=FALLBACK_MODEL)
    raise last


def attach_images(rows, out=print, session=requests, sleep=None):
    """Sets row["image_url"] on each published row it can illustrate.
    Returns how many got one. Never raises."""
    if not rows or not configured():
        return 0
    made = 0
    for row in rows:
        try:
            data = compress(add_text(
                generate_patiently(prompt_for(row), session, sleep=sleep, out=out),
                row.get("_image_company"),
                row.get("_image_kicker"),
                row.get("_image_highlight"),
                row.get("_image_tagline"),
                layout_for(row.get("slug")),
            ))
            row["image_url"] = upload(_file_name(row["slug"]), data, session)
            made += 1
        except AllowanceSpent as spent:
            out(f"news: image allowance spent for today; the rest use the card. Cloudflare: {str(spent)[:200]}")
            error_log.report("news images", "Cloudflare image allowance spent for today", str(spent), level="warning")
            break
        except ModelBusy as busy:
            out(f"news: image model busy, the rest use the card this run. Cloudflare: {str(busy)[:200]}")
            error_log.report("news images", "Cloudflare image model busy", str(busy), level="warning")
            break
        except Exception as error:  # noqa: BLE001 - an image is never worth an article
            out(f"news: no image for {row['slug']} ({str(error)[:200]}).")
            error_log.report("news images", f"No image: {type(error).__name__}: {str(error)[:300]}",
                             f"Article: {row['slug']}", level="warning")
    return made


# --------------------------------------------------------------------------
# Backfill, redo and model samples, for articles already published.
# --------------------------------------------------------------------------
def write_scenes(articles, session=requests):
    """{slug: {image_prompt, image_company, ...}} from Gemini for already
    published articles; {} if it cannot (scenes then come from headlines)."""
    if not config.GEMINI_API_KEY:
        return {}
    payload = {
        "systemInstruction": {"parts": [{"text": (
            "You pick the lead photo for IPO news articles on an Indian site. "
            "For each article write:\n" + SCENE_RULE + "\n" + TEXT_RULE +
            "\nReturn one object per article with the same slug."
        )}]},
        "contents": [{"role": "user", "parts": [{"text": json.dumps(
            [{"slug": a["slug"], "title": a["title"], "summary": a.get("summary") or ""}
             for a in articles], ensure_ascii=False)}]}],
        "generationConfig": {
            "temperature": 0.8,
            "maxOutputTokens": 4096,
            "responseMimeType": "application/json",
            "responseSchema": {
                "type": "ARRAY",
                "items": {
                    "type": "OBJECT",
                    "properties": {
                        "slug": {"type": "STRING"},
                        "image_prompt": {"type": "STRING"},
                        "image_company": {"type": "STRING"},
                        "image_kicker": {"type": "STRING"},
                        "image_highlight": {"type": "STRING"},
                        "image_tagline": {"type": "STRING"},
                    },
                    "required": [
                        "slug", "image_prompt", "image_company",
                        "image_kicker", "image_highlight", "image_tagline",
                    ],
                    "propertyOrdering": [
                        "slug", "image_prompt", "image_company",
                        "image_kicker", "image_highlight", "image_tagline",
                    ],
                },
            },
        },
    }
    error = None
    for _attempt in range(2):  # an unreadable answer is usually fine on a retry
        try:
            response = session.post(
                config.GEMINI_URL.format(model=config.GEMINI_MODEL),
                headers={"x-goog-api-key": config.GEMINI_API_KEY, "Content-Type": "application/json"},
                json=payload,
                timeout=120,
            )
            response.raise_for_status()
            candidate = response.json()["candidates"][0]
            # The answer can arrive split over several parts.
            text = "".join(part.get("text", "") for part in candidate["content"]["parts"])
            try:
                items = json.loads(text)
            except ValueError as bad:
                raise ValueError(f"{bad}; finishReason={candidate.get('finishReason')}") from bad
            return {
                item["slug"]: item
                for item in items
                if isinstance(item, dict) and item.get("slug") and item.get("image_prompt")
            }
        except Exception as caught:  # noqa: BLE001 - retry once, then headline scenes
            error = caught
    print(f"news-images: no scenes from the model ({str(error)[:200]}); using headlines.")
    return {}


def _rest_headers(extra=None):
    return {
        "apikey": config.SUPABASE_SERVICE_KEY,
        "Authorization": f"Bearer {config.SUPABASE_SERVICE_KEY}",
        "Content-Type": "application/json",
        **(extra or {}),
    }


def newest_articles(limit, only_without_photo=True, session=requests):
    params = {
        "select": "slug,title,summary,body,company,image_url",
        "status": "eq.published",
        "order": "published_at.desc",
        "limit": str(limit),
    }
    if only_without_photo:
        # No photo yet, or one drawn before the current layout.
        params["or"] = f"(image_url.is.null,image_url.not.like.*{VERSION_MARK}.jpg)"
    response = session.get(
        config.supabase_url("news_posts"),
        headers=_rest_headers(),
        params=params,
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return response.json()


def _apply_scene(article, scene):
    """Puts the model's scene and checked words on an already published
    article. Numbers are checked against the article's own text."""
    article["_image_prompt"] = (scene.get("image_prompt") or "").strip()[:500]
    facts = " ".join([
        article.get("title") or "",
        article.get("summary") or "",
        *(article.get("body") or []),
        article.get("company") or "",
    ])
    words = {**scene, "title": article.get("title") or ""}  # title: figure fallback
    article.update(image_words(words, facts, company=article.get("company")))


def backfill(limit, session=requests, out=print, redo=False):
    """Photos for the `limit` newest published articles: those without one
    or with one in an older layout, or with `redo` the newest whatever they
    have. A replaced photo is deleted once the new one is saved."""
    if not configured():
        out("news-images: Cloudflare or Supabase credentials missing; nothing to do.")
        return 0
    articles = newest_articles(limit, only_without_photo=not redo, session=session)
    if not articles:
        out("news-images: every recent article already has a photo.")
        return 0
    old = {a["slug"]: a.get("image_url") for a in articles}
    for article in articles:
        article.pop("image_url", None)
    scenes = write_scenes(articles, session)
    if not scenes:
        # Headline scenes are plainer: fine for a story with no photo, not
        # worth replacing one that has a photo already.
        articles = [a for a in articles if not old.get(a["slug"])]
        if not articles:
            out("news-images: no scenes from the model, so the current photos stay.")
            return 0
    for article in articles:
        _apply_scene(article, scenes.get(article["slug"]) or {})
        out(
            f"news-images: {article['slug']}\n  scene: {scene_for(article)}\n"
            f"  text: {article.get('_image_kicker')} | {article.get('_image_company')}"
            f" | {article.get('_image_highlight')} | {article.get('_image_tagline')}"
            f" [{layout_for(article['slug'])}]"
        )
    attach_images(articles, out=out, session=session)
    made = 0
    for article in articles:
        url = article.get("image_url")
        if not url:
            continue
        saved = session.patch(
            config.supabase_url("news_posts"),
            headers=_rest_headers({"Prefer": "return=minimal"}),
            params={"slug": f"eq.{article['slug']}"},
            json={"image_url": url},
            timeout=config.REQUEST_TIMEOUT_SECONDS,
        )
        saved.raise_for_status()
        remove(old.get(article["slug"]), session)
        made += 1
        out(f"news-images: saved {url}")
    out(f"news-images: {made} of {len(articles)} articles got a photo ({MODEL}).")
    return made


def plan(limit, session=requests, out=print):
    """The words and layout the newest articles would get, with what the
    model proposed: no image is drawn, so no allowance is spent."""
    articles = newest_articles(limit, only_without_photo=False, session=session)
    scenes = write_scenes(articles, session)
    for article in articles:
        raw = scenes.get(article["slug"]) or {}
        _apply_scene(article, raw)
        out(f"news-images: {article['slug']} [{layout_for(article['slug'])}]")
        for key in ("image_company", "image_kicker", "image_highlight", "image_tagline"):
            kept = article.get(f"_{key}")
            out(f"  {key[6:]}: {raw.get(key)!r}" + ("" if kept else "  -> left off"))
    return len(articles)


def sample(session=requests, out=print):
    """The newest article drawn by every model in SAMPLE_MODELS, stored
    under samples/ (not linked from any article), to compare by eye."""
    if not configured():
        out("news-images: Cloudflare or Supabase credentials missing; nothing to do.")
        return 0
    articles = newest_articles(1, only_without_photo=False, session=session)
    if not articles:
        out("news-images: no articles.")
        return 0
    article = articles[0]
    _apply_scene(article, write_scenes([article], session).get(article["slug"]) or {})
    prompt = prompt_for(article)
    out(f"news-images: sample for {article['slug']}\n  prompt: {prompt}")
    made = 0
    for model in SAMPLE_MODELS:
        short = model.rsplit("/", 1)[1]
        started = time.time()
        try:
            data = compress(add_text(
                generate(prompt, session, model=model),
                article.get("_image_company"),
                article.get("_image_kicker"),
                article.get("_image_highlight"),
                article.get("_image_tagline"),
                layout_for(article.get("slug")),
            ))
            url = upload(f"samples/{short}-{int(time.time()):x}.jpg", data, session)
            made += 1
            out(f"news-images: {short}: {len(data) // 1024} KB in {time.time() - started:.0f}s -> {url}")
        except AllowanceSpent:
            out(f"news-images: {short}: daily allowance spent, stopping.")
            break
        except Exception as error:  # noqa: BLE001 - report and try the next model
            out(f"news-images: {short}: failed ({str(error)[:300]})")
    return made


@error_log.guard("news_images.py")
def _main(argv):
    def _count(flag):
        position = argv.index(flag)
        value = argv[position + 1] if len(argv) > position + 1 else "3"
        return max(1, min(int(value), 20))

    if "--sample" in argv:
        sample()
    elif "--plan" in argv:
        plan(_count("--plan"))
    elif "--redo" in argv:
        backfill(_count("--redo"), redo=True)
    elif "--backfill" in argv:
        backfill(_count("--backfill"))
    else:
        print(__doc__)


if __name__ == "__main__":
    _main(sys.argv)
