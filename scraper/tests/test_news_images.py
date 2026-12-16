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
        self.headers = {"content-type": "application/json"}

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
    article = {"_image_prompt": "A modern ceiling fan in a bright living room.", "title": "x", "slug": "acme"}
    p = ni.prompt_for(article)
    room = ni.LAYOUTS[ni.layout_for("acme")]
    assert p.startswith(f"A modern ceiling fan in a bright living room. {room} Award-winning")
    assert "photorealistic" in p and "No text" in p


def test_each_article_keeps_one_layout_and_they_vary():
    assert ni.layout_for("acme-ipo") == ni.layout_for("acme-ipo")
    seen = {ni.layout_for(f"story-{i}") for i in range(40)}
    assert seen == set(ni.LAYOUTS)


def test_every_layout_draws_words_on_the_photo():
    from PIL import Image
    import io

    raw = io.BytesIO()
    Image.new("RGB", (1216, 640), (180, 140, 90)).save(raw, "PNG")
    for layout in ni.LAYOUTS:
        drawn = ni.add_text(
            raw.getvalue(), "Acme Polymers", "IPO opens 17 Dec", "Rs 3,700 Cr issue",
            "Entire issue is an offer for sale", layout,
        )
        assert drawn != raw.getvalue(), layout
        assert Image.open(io.BytesIO(drawn)).size == (1200, 632)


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
    assert rows[0]["image_url"].startswith(
        "https://db.example.co/storage/v1/object/public/news-images/acme-ipo-abc123-"
    )
    assert rows[0]["image_url"].endswith(".jpg")
    upload_url, upload = session.calls[1]
    assert "/storage/v1/object/news-images/acme-ipo-abc123-" in upload_url
    assert upload["data"] == b"\xff\xd8fake"  # unreadable: stored as it came


def test_a_failure_skips_one_row_and_a_spent_allowance_stops(monkeypatch):
    configure(monkeypatch)
    rows = [{"slug": s, "title": "t"} for s in ("a", "b", "c", "d")]
    log = []
    spent = '{"errors":[{"message":"AiError: 3036: Account limited: you have used up your daily free allocation of 10,000 neurons","code":3036}]}'
    session = Session([Resp(500), OK, Resp(429, text=spent)])
    assert ni.attach_images(rows, out=log.append, session=session) == 1
    assert "image_url" not in rows[0]
    assert "/news-images/b-" in rows[1]["image_url"]
    assert "image_url" not in rows[2] and "image_url" not in rows[3]
    assert any("allowance spent" in line for line in log)
    # Nothing asked of Cloudflare after the allowance ran out.
    assert sum("cloudflare" in url for url, _ in session.calls) == 3


def test_a_storage_error_leaves_the_row_without_an_image(monkeypatch):
    configure(monkeypatch)
    rows = [{"slug": "a", "title": "t"}]
    assert ni.attach_images(rows, out=lambda *_: None, session=Session([OK], store=500)) == 0
    assert "image_url" not in rows[0]


class BackfillSession(Session):
    """Supabase lists two articles; Gemini gives a scene for one of them."""

    def __init__(self):
        super().__init__([OK, OK])
        self.patches = []
        self.deletes = []
        self.rows = [
            {"slug": "a", "title": "Acme IPO opens", "summary": "Fans.", "image_url": None},
            {"slug": "b", "title": "Beta shares debut", "summary": "Listing.", "image_url": None},
        ]

    def get(self, url, **kwargs):
        self.calls.append((url, kwargs))
        return Resp(200, [dict(r) for r in self.rows])

    def post(self, url, **kwargs):
        if "generativelanguage" in url:
            # Split over two parts, as Gemini sometimes sends it.
            parts = [{"text": '[{"slug": "a", "image_prompt": '}, {"text": '"A ceiling fan in a bright room."}]'}]
            return Resp(200, {"candidates": [{"content": {"parts": parts}}]})
        return super().post(url, **kwargs)

    def patch(self, url, **kwargs):
        self.patches.append(kwargs)
        return Resp(204)

    def delete(self, url, **kwargs):
        self.deletes.append(kwargs["json"])
        return Resp(200)


def test_backfill_gives_the_newest_articles_a_photo(monkeypatch):
    configure(monkeypatch)
    monkeypatch.setattr(ni.config, "GEMINI_API_KEY", "g")
    session = BackfillSession()
    log = []
    assert ni.backfill(2, session=session, out=log.append) == 2
    query = session.calls[0][1]["params"]
    assert query["or"] == "(image_url.is.null,image_url.not.like.*-v2.jpg)" and query["limit"] == "2"
    prompts = [k["files"]["prompt"][1] for u, k in session.calls if "cloudflare" in u]
    assert prompts[0].startswith("A ceiling fan in a bright room.")
    assert prompts[1].startswith("the grand stone facade of a stock exchange")  # headline
    assert [p["params"]["slug"] for p in session.patches] == ["eq.a", "eq.b"]
    assert "/news-images/a-" in session.patches[0]["json"]["image_url"]
    assert session.patches[0]["json"]["image_url"].endswith("-v2.jpg")
    assert session.deletes == []  # nothing to replace


def test_words_stay_inside_the_band_the_website_shows():
    from PIL import Image, ImageChops
    import io

    raw = io.BytesIO()
    Image.new("RGB", (1216, 640), (90, 90, 90)).save(raw, "PNG")
    for layout in ni.LAYOUTS:
        drawn = Image.open(io.BytesIO(ni.add_text(
            raw.getvalue(), "Acme Polymers", "IPO opens 17 Dec", "Rs 3,700 Cr issue",
            "Entire issue is an offer for sale", layout,
        ))).convert("RGB")
        # Only the shade changes outside the band: no white or gold text,
        # bar the site's mark in its own corner (the app shows it there;
        # the website's crop leaves it out).
        corner = {
            "bottom-left": "bottom-right", "top-left": "bottom-right",
            "left-panel": "bottom-right", "right-panel": "bottom-left",
            "bottom-center": "top-right",
        }[layout]
        mark_x = (0, 320) if corner.endswith("left") else (880, 1200)
        for top_edge, band in ((True, (0, 0, 1200, ni.BAND)),
                               (False, (0, 632 - ni.BAND, 1200, 632))):
            strip = drawn.crop(band)
            for (x, _y), px in zip(
                ((x, y) for y in range(strip.height) for x in range(strip.width)),
                strip.getdata(),
            ):
                if corner.startswith("top") == top_edge and mark_x[0] <= x < mark_x[1]:
                    continue
                assert max(px) < 120, (layout, x)
        # The mark itself is drawn, low in its corner.
        y0 = 632 - 24 - 44 if corner.startswith("bottom") else 24
        mark = drawn.crop((mark_x[0], y0, mark_x[1], y0 + 44))
        assert max(max(px) for px in mark.getdata()) > 200, layout


def test_redo_replaces_and_deletes_the_old_photo(monkeypatch):
    configure(monkeypatch)
    monkeypatch.setattr(ni.config, "GEMINI_API_KEY", "g")
    session = BackfillSession()
    session.rows[0]["image_url"] = "https://db.example.co/storage/v1/object/public/news-images/a.jpg"
    assert ni.backfill(2, session=session, out=lambda *_: None, redo=True) == 2
    assert "image_url" not in session.calls[0][1]["params"]  # whatever they have
    assert session.deletes == [{"prefixes": ["a.jpg"]}]


def test_form_models_are_sent_as_multipart_fields(monkeypatch):
    configure(monkeypatch)
    session = Session([OK])
    ni.generate("a brewery", session, model="@cf/black-forest-labs/flux-2-klein-9b")
    url, request = session.calls[0]
    assert url.endswith("/ai/run/@cf/black-forest-labs/flux-2-klein-9b")
    assert request["files"]["prompt"] == (None, "a brewery")
    assert request["files"]["width"] == (None, "1216") and "json" not in request
    session = Session([OK])
    ni.generate("a brewery", session, model="@cf/leonardo/lucid-origin")
    assert session.calls[0][1]["json"]["height"] == 640


def test_compress_shrinks_a_real_image():
    from PIL import Image
    import io

    raw = io.BytesIO()
    Image.new("RGB", (2048, 1024), (40, 120, 160)).save(raw, "PNG")
    small = ni.compress(raw.getvalue())
    image = Image.open(io.BytesIO(small))
    assert image.format == "JPEG" and image.size == (1200, 600)


FACTS = "Acme IPO opens on December 17 to raise Rs 3,700 crore " + '{"price_band_low": 260.0, "price_band_high": 274}'


def test_image_words_keep_only_figures_in_the_facts():
    ok = ni.image_words(
        {"image_company": "Acme", "image_kicker": "IPO opens 17 Dec", "image_highlight": "Price band ₹260-274"},
        FACTS,
    )
    assert ok == {
        "_image_company": "Acme",
        "_image_kicker": "IPO opens 17 Dec",
        "_image_highlight": "Price band ₹260-274",
    }
    wrong = ni.image_words({"image_kicker": "IPO opens 18 Dec", "image_highlight": "₹4,100 Cr issue"}, FACTS)
    assert wrong == {}  # a date or figure not in the facts is never printed


def test_image_words_fall_back_to_our_company_name():
    words = ni.image_words({"image_company": "Acme Global"}, FACTS, company="Acme Polymers Private Limited")
    assert words == {"_image_company": "Acme Polymers"}
    too_long = ni.image_words({"image_kicker": "x" * 40}, FACTS)
    assert "_image_kicker" not in too_long


def test_add_text_draws_on_the_photo_and_keeps_its_shape():
    from PIL import Image, ImageChops
    import io

    raw = io.BytesIO()
    Image.new("RGB", (1216, 640), (180, 140, 90)).save(raw, "PNG")
    drawn = ni.add_text(raw.getvalue(), "Acme Polymers", "IPO opens 17 Dec", "₹3,700 Cr issue")
    image = Image.open(io.BytesIO(drawn)).convert("RGB")
    assert image.size == (1200, 632)
    plain = Image.new("RGB", (1200, 632), (180, 140, 90))
    assert ImageChops.difference(image, plain).getbbox() is not None
    assert ni.add_text(b"raw", None, None, None) == b"raw"  # nothing to write
    assert ni.add_text(b"not an image", "Acme", None, None) == b"not an image"


def test_redo_keeps_the_photos_when_the_model_gives_no_scenes(monkeypatch):
    configure(monkeypatch)
    monkeypatch.setattr(ni.config, "GEMINI_API_KEY", "")
    session = BackfillSession()
    for row in session.rows:
        row["image_url"] = f"https://db.example.co/storage/v1/object/public/news-images/{row['slug']}.jpg"
    log = []
    assert ni.backfill(2, session=session, out=log.append, redo=True) == 0
    assert session.patches == [] and session.deletes == []
    assert not [u for u, _ in session.calls if "cloudflare" in u]
    assert any("current photos stay" in line for line in log)


def test_the_picture_shows_the_rupee_sign():
    assert ni._rupee("Rs 3,700 Cr issue") == "\u20b93,700 Cr issue"
    assert ni._rupee("Price band Rs.260-274") == "Price band \u20b9260-274"


def test_a_missing_figure_comes_from_the_headline():
    assert ni.headline_figure("Carlsberg India sets December 17 launch date for Rs 3,700 crore IPO") == "Rs 3,700 Cr issue"
    assert ni.headline_figure("Marriott puts Rs 50 crore into Oyo parent PRISM public issue") == "Rs 50 Cr investment"
    assert ni.headline_figure("Veritas Finance IPO sees muted demand on day 2") is None
    words = ni.image_words({"title": "Acme opens Rs 1,329 crore IPO", "image_highlight": ""}, "Acme opens Rs 1,329 crore IPO")
    assert words["_image_highlight"] == "Rs 1,329 Cr issue"


BUSY = '{"errors":[{"message":"AiError: 3040: Capacity temporarily exceeded, please try again.","code":3040}]}'


def test_a_busy_model_is_waited_for_not_mistaken_for_a_spent_allowance(monkeypatch):
    configure(monkeypatch)
    rows = [{"slug": "a", "title": "t"}]
    log, waits = [], []
    session = Session([Resp(429, text=BUSY), OK])
    made = ni.attach_images(rows, out=log.append, session=session, sleep=waits.append)
    assert made == 1 and "/news-images/a-" in rows[0]["image_url"]
    assert waits == [15]
    assert not any("allowance spent" in line for line in log)


def test_a_model_that_stays_busy_hands_over_to_the_smaller_one(monkeypatch):
    configure(monkeypatch)
    rows = [{"slug": "a", "title": "t"}]
    log, waits = [], []
    session = Session([Resp(429, text=BUSY)] * 3 + [OK])
    assert ni.attach_images(rows, out=log.append, session=session, sleep=waits.append) == 1
    asked = [url for url, _ in session.calls if "cloudflare" in url]
    assert ni.MODEL in asked[0] and ni.FALLBACK_MODEL in asked[-1]
    assert waits == [15, 45]


def test_when_everything_is_busy_the_rest_use_the_card_and_the_log_says_why(monkeypatch):
    configure(monkeypatch)
    rows = [{"slug": s, "title": "t"} for s in ("a", "b")]
    log = []
    session = Session([Resp(429, text=BUSY)] * 4)
    assert ni.attach_images(rows, out=log.append, session=session, sleep=lambda s: None) == 0
    assert any("model busy" in line and "3040" in line for line in log)
    assert sum("cloudflare" in url for url, _ in session.calls) == 4  # row b not tried
