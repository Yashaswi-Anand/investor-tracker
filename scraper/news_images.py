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

import requests

import config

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
  hour) and the mood. Frame it wide, with the subject in the centre or on
  the right and a calm, darker lower third (a floor, table, water or sky),
  because the headline is printed there. Never computer screens, charts,
  documents, signs or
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
  "Rs 3,700 Cr issue", "Price band Rs 260-274", "GMP Rs 38 (unofficial)".
  Every number must appear in the facts, dates included. Empty if there is
  no figure worth showing."""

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


def image_words(article, allowed_text, company=None):
    """The model's image_company/kicker/highlight, kept only if they fit and
    EVERY number in them (dates too) is in `allowed_text`: a figure printed
    on a picture is read as fact. -> {"_image_company": ...}"""
    words = {}
    facts = allowed_text.lower()
    named = (article.get("image_company") or "").strip()
    if named and len(named) <= 32 and named.lower() in facts:
        words["_image_company"] = named
    elif company:
        words["_image_company"] = short_company(company)
    for key, limit in (("image_kicker", 26), ("image_highlight", 34)):
        text = " ".join((article.get(key) or "").split())
        if text and len(text) <= limit and _numbers(text) <= _numbers(allowed_text):
            words[f"_{key}"] = text
    return words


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
    return f"{scene_for(article).rstrip('.')}. {_STYLE}"


# --------------------------------------------------------------------------
# Drawing and storing
# --------------------------------------------------------------------------
class AllowanceSpent(Exception):
    """Cloudflare's daily free allowance is used up: stop asking today."""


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
        raise AllowanceSpent(response.text[:200])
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


def add_text(data, company=None, kicker=None, highlight=None):
    """The photo with the story's words on it: a tag (what happened), the
    company, one key figure, and the site's mark. Unchanged if there is
    nothing to write, no Pillow, or anything goes wrong."""
    company = (company or "").strip()
    kicker = _rupee((kicker or "").strip()).upper()
    highlight = _rupee((highlight or "").strip())
    if not (company or kicker or highlight):
        return data
    try:
        from PIL import Image, ImageDraw

        photo = Image.open(io.BytesIO(data)).convert("RGB")
        if photo.width != 1200:
            photo = photo.resize((1200, round(photo.height * 1200 / photo.width)), Image.LANCZOS)
        w, h = photo.size

        # A dark fade up from the bottom, so white text reads on any photo.
        shade = Image.new("L", (1, h))
        top = int(h * 0.38)
        for yy in range(h):
            t = 0 if yy < top else (yy - top) / (h - top)
            shade.putpixel((0, yy), round(235 * min(1, t ** 1.15 * 1.1)))
        scrim = Image.new("RGBA", (w, h), _NAVY + (0,))
        scrim.putalpha(shade.resize((w, h)))
        canvas = Image.alpha_composite(photo.convert("RGBA"), scrim)
        draw = ImageDraw.Draw(canvas)

        pad = 52
        width = w - 2 * pad
        y = h - pad

        # Bottom right: the site's mark and name.
        brand_font = _font("Bold", 22)
        brand = "IPO Investor"
        bw = draw.textlength(brand, font=brand_font)
        _logo(draw, w - pad - bw - 38, y - 30, 30, _WHITE)
        draw.text((w - pad - bw, y - 27), brand, font=brand_font, fill=_WHITE + (230,))
        text_width = width - bw - 70

        # Bottom up: the figure, the company, the tag.
        if highlight:
            font = _fit(draw, highlight, "Bold", 38, text_width, 26)
            box = draw.textbbox((0, 0), highlight, font=font)
            y -= box[3]
            draw.text((pad, y), highlight, font=font, fill=_GOLD)
            y -= 14
        if company:
            font = _fit(draw, company, "ExtraBold", 66, width, 40)
            company = _clip(draw, company, font, width)
            box = draw.textbbox((0, 0), company, font=font)
            y -= box[3]
            draw.text((pad, y), company, font=font, fill=_WHITE)
            y -= 18
        if kicker:
            font = _font("Bold", 22)
            kicker = _clip(draw, kicker, font, width - 36)
            box = draw.textbbox((0, 0), kicker, font=font)
            chip_h = box[3] + 18
            chip_w = draw.textlength(kicker, font=font) + 36
            y -= chip_h
            draw.rounded_rectangle([pad, y, pad + chip_w, y + chip_h], radius=chip_h // 2, fill=_TEAL)
            draw.text((pad + 18, y + 9 - box[1] / 2), kicker, font=font, fill=_WHITE)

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
    return f"{slug}-{int(time.time()):x}.jpg"


def attach_images(rows, out=print, session=requests):
    """Sets row["image_url"] on each published row it can illustrate.
    Returns how many got one. Never raises."""
    if not rows or not configured():
        return 0
    made = 0
    for row in rows:
        try:
            data = compress(add_text(
                generate(prompt_for(row), session),
                row.get("_image_company"),
                row.get("_image_kicker"),
                row.get("_image_highlight"),
            ))
            row["image_url"] = upload(_file_name(row["slug"]), data, session)
            made += 1
        except AllowanceSpent:
            out("news: image allowance spent for today; the rest use the card.")
            break
        except Exception as error:  # noqa: BLE001 - an image is never worth an article
            out(f"news: no image for {row['slug']} ({str(error)[:200]}).")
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
                    },
                    "required": ["slug", "image_prompt"],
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
        params["image_url"] = "is.null"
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
    article.update(image_words(scene, facts, company=article.get("company")))


def backfill(limit, session=requests, out=print, redo=False):
    """Photos for the `limit` newest published articles: those without one,
    or with `redo` the newest whatever they have (old photo deleted)."""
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
    if redo and not scenes:
        out("news-images: no scenes from the model, so the current photos stay.")
        return 0
    for article in articles:
        _apply_scene(article, scenes.get(article["slug"]) or {})
        out(
            f"news-images: {article['slug']}\n  scene: {scene_for(article)}\n"
            f"  text: {article.get('_image_kicker')} | {article.get('_image_company')}"
            f" | {article.get('_image_highlight')}"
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


if __name__ == "__main__":
    def _count(flag):
        position = sys.argv.index(flag)
        value = sys.argv[position + 1] if len(sys.argv) > position + 1 else "3"
        return max(1, min(int(value), 20))

    if "--sample" in sys.argv:
        sample()
    elif "--redo" in sys.argv:
        backfill(_count("--redo"), redo=True)
    elif "--backfill" in sys.argv:
        backfill(_count("--backfill"))
    else:
        print(__doc__)
