"""news_images: prompts, and that an image never costs an article."""

import base64
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import news_images as ni  # noqa: E402


class Resp:
    def __init__(self, status, body=None, text=""):
        self.status_code = status
        self._body = body or {}
        self.text = text

    def json(self):
        return self._body

    def raise_for_status(self):
        if self.status_code >= 400:
            raise RuntimeError(f"HTTP {self.status_code}")


class Session:
    """Answers Cloudflare with `ai` replies in turn and Storage with `store`."""

    def __init__(self, ai, store=200):
        self.ai = list(ai)
        self.store = store
        self.calls = []

    def post(self, url, **kwargs):
        self.calls.append((url, kwargs))
        if "api.cloudflare.com" in url:
            return self.ai.pop(0)
        return Resp(self.store)


JPEG = base64.b64encode(b"\xff\xd8fake").decode()
OK = Resp(200, {"success": True, "result": {"image": JPEG}})


def configure(monkeypatch):
    monkeypatch.setattr(ni, "ACCOUNT_ID", "acct")
    monkeypatch.setattr(ni, "API_TOKEN", "token")
    monkeypatch.setattr(ni.config, "SUPABASE_URL", "https://db.example.co")
    monkeypatch.setattr(ni.config, "SUPABASE_SERVICE_KEY", "service")


def test_prompt_uses_the_articles_own_scene_in_photo_style():
    p = ni.prompt_for({"_image_prompt": "A modern ceiling fan in a bright living room.", "title": "x"})
    assert p.startswith("A modern ceiling fan in a bright living room. Professional editorial news photograph")
    assert "Not a cartoon" in p and "No text" in p and "No faces" in p


def test_prompt_falls_back_to_a_scene_from_the_headline():
    assert "stock exchange" in ni.scene_for({"title": "Acme shares debut at 20% premium"})
    assert ni.scene_for({"title": "Something else"}) == ni._DEFAULT_SCENE


def test_not_configured_does_nothing(monkeypatch):
    monkeypatch.setattr(ni, "API_TOKEN", "")
    rows = [{"slug": "a"}]
    assert ni.attach_images(rows, out=lambda *_: None, session=Session([])) == 0
    assert "image_url" not in rows[0]


def test_each_row_gets_a_stored_public_image(monkeypatch):
    configure(monkeypatch)
    rows = [{"slug": "acme-ipo-abc123", "title": "t"}]
    session = Session([OK])
    assert ni.attach_images(rows, out=lambda *_: None, session=session) == 1
    assert rows[0]["image_url"] == (
        "https://db.example.co/storage/v1/object/public/news-images/acme-ipo-abc123.jpg"
    )
    upload_url, upload = session.calls[1]
    assert upload_url.endswith("/storage/v1/object/news-images/acme-ipo-abc123.jpg")
    assert upload["data"] == b"\xff\xd8fake"


def test_a_failure_skips_one_row_and_a_spent_allowance_stops(monkeypatch):
    configure(monkeypatch)
    rows = [{"slug": s, "title": "t"} for s in ("a", "b", "c", "d")]
    log = []
    session = Session([Resp(500), OK, Resp(429, text="daily limit")])
    assert ni.attach_images(rows, out=log.append, session=session) == 1
    assert "image_url" not in rows[0]
    assert rows[1]["image_url"].endswith("/b.jpg")
    assert "image_url" not in rows[2] and "image_url" not in rows[3]
    assert any("allowance spent" in line for line in log)
    # Nothing asked of Cloudflare after the allowance ran out.
    assert sum("cloudflare" in url for url, _ in session.calls) == 3


def test_a_storage_error_leaves_the_row_without_an_image(monkeypatch):
    configure(monkeypatch)
    rows = [{"slug": "a", "title": "t"}]
    assert ni.attach_images(rows, out=lambda *_: None, session=Session([OK], store=500)) == 0
    assert "image_url" not in rows[0]
