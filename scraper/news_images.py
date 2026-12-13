"""
One AI illustration per news article, made once when the article is
published, stored in Supabase Storage, and linked from news_posts.image_url.

    Cloudflare Workers AI, FLUX.1 [schnell]  ->  JPEG
    Supabase Storage, public bucket "news-images"  ->  permanent URL

Free: Cloudflare gives every account a daily allowance (10,000 "Neurons",
about 170 images at the default size) that resets at 00:00 UTC. Past it,
requests fail rather than bill, so a busy day simply leaves the rest of the
articles without an image.

Never blocks an article. No credentials, a spent allowance, a refused prompt,
a storage error: the article is published without image_url, and the
website and the app show its branded card instead (web/lib/news.js).

The picture is a realistic photo of a generic scene: what the company does,
or the market moment. Never the company's real product, office or logo, and
no text or faces: image models misspell names and invent logos, which on a
financial site reads as a fact that is not one. The site labels it
"AI image".
"""

import base64
import os

import requests

import config

ACCOUNT_ID = os.environ.get("CLOUDFLARE_ACCOUNT_ID", "").strip()
API_TOKEN = os.environ.get("CLOUDFLARE_API_TOKEN", "").strip()

# One setting to change if Cloudflare retires this model.
MODEL = os.environ.get("NEWS_IMAGE_MODEL", "@cf/black-forest-labs/flux-1-schnell").strip()
STEPS = 4  # FLUX schnell's sweet spot; more costs more of the daily allowance.

BUCKET = "news-images"
TIMEOUT_SECONDS = 90

def configured():
    return bool(ACCOUNT_ID and API_TOKEN and config.SUPABASE_URL and config.SUPABASE_SERVICE_KEY)


# When the article came without a scene of its own: one from its headline.
_THEMES = (
    (("listing", "lists", "listed", "debut", "debuts"), "the facade of a stock exchange building in Mumbai at dawn"),
    (("subscribed", "subscription", "bids", "oversubscribed"), "a trading desk with several screens showing green rising charts, people out of focus in the background"),
    (("gmp", "grey market", "premium"), "a close-up of a smartphone on an office desk showing a rising market chart"),
    (("sebi", "drhp", "files", "filing", "approval"), "a neat stack of official documents and a fountain pen on a wooden desk"),
    (("price band", "opens", "launch", "launches", "open"), "a modern Indian city business district skyline at sunrise"),
)
_DEFAULT_SCENE = "a trading screen showing stock market charts in a dim modern office"

# The same look on every picture, so the news reads as one publication.
_STYLE = (
    "Professional editorial news photograph, photorealistic, shot on a "
    "full-frame camera, natural lighting, shallow depth of field, sharp "
    "focus, realistic colours, landscape composition. Not a cartoon, not an "
    "illustration, not a 3D render. No text, letters, numbers, words, "
    "logos, brand names, signage or watermarks anywhere; screens show only "
    "abstract charts. No faces: any people only from behind or out of focus."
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


class AllowanceSpent(Exception):
    """Cloudflare's daily free allowance is used up: stop asking today."""


def generate(prompt, session=requests):
    """JPEG bytes from Cloudflare, or raises."""
    response = session.post(
        f"https://api.cloudflare.com/client/v4/accounts/{ACCOUNT_ID}/ai/run/{MODEL}",
        headers={"Authorization": f"Bearer {API_TOKEN}"},
        json={"prompt": prompt, "steps": STEPS},
        timeout=TIMEOUT_SECONDS,
    )
    if response.status_code == 429:
        raise AllowanceSpent(response.text[:200])
    response.raise_for_status()
    body = response.json()
    image = (body.get("result") or {}).get("image")
    if not body.get("success", True) or not image:
        raise ValueError(f"no image in the answer: {str(body)[:200]}")
    return base64.b64decode(image)


def upload(name, data, session=requests):
    """Stores the image and returns its public URL."""
    base = config.SUPABASE_URL.rstrip("/")
    response = session.post(
        f"{base}/storage/v1/object/{BUCKET}/{name}",
        headers={
            "Authorization": f"Bearer {config.SUPABASE_SERVICE_KEY}",
            "apikey": config.SUPABASE_SERVICE_KEY,
            "Content-Type": "image/jpeg",
            "Cache-Control": "max-age=31536000",
            "x-upsert": "true",
        },
        data=data,
        timeout=TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return f"{base}/storage/v1/object/public/{BUCKET}/{name}"


def attach_images(rows, out=print, session=requests):
    """Sets row["image_url"] on each published row it can illustrate.
    Returns how many got one. Never raises."""
    if not rows or not configured():
        return 0
    made = 0
    for row in rows:
        try:
            data = generate(prompt_for(row), session)
            row["image_url"] = upload(f"{row['slug']}.jpg", data, session)
            made += 1
        except AllowanceSpent:
            out("news: image allowance spent for today; the rest use the card.")
            break
        except Exception as error:  # noqa: BLE001 - an image is never worth an article
            out(f"news: no image for {row['slug']} ({str(error)[:160]}).")
    return made
