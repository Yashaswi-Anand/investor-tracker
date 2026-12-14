"""news_writer: feed parsing, matching, and the checks every article must pass."""

import datetime
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import news_writer as nw  # noqa: E402

UTC = datetime.timezone.utc

FEED = """<?xml version="1.0"?><rss><channel>
<item>
  <title><![CDATA[Acme Polymers IPO subscribed 12.5 times on final day]]></title>
  <link>https://example.com/a1.cms</link>
  <description><![CDATA[<a href="x"><img src="y"/></a>The Rs 410 crore issue of Acme Polymers drew bids for 12.5 times the shares on offer, led by institutions.]]></description>
  <pubDate>Wed, 09 Dec 2026 10:30:00 +0530</pubDate>
</item>
<item>
  <title>Older story &amp; more</title>
  <link>https://example.com/a0.cms</link>
  <description>Something else.</description>
  <pubDate>Mon, 07 Dec 2026 09:00:00 +0530</pubDate>
</item>
<item>
  <title>Bad link</title>
  <link>javascript:alert(1)</link>
</item>
</channel></rss>"""

ACME = {
    "slug": "acme-polymers-limited",
    "name": "Acme Polymers Limited",
    "short_name": "Acme Polymers",
    "board": "Mainboard",
    "price_band_low": 260,
    "price_band_high": 274,
    "lot_size": 54,
    "gmp": 38,
    "subscription_total": 12.5,
    "close_date": "2026-12-09",
}
OTHER = {"slug": "zeta-foods-limited", "name": "Zeta Foods Limited", "short_name": "Zeta Foods"}


def story():
    s = nw.parse_feed(FEED)[0]
    return {**s, "id": 1, "key": nw.source_key(s["link"]), "ipo": ACME, "our_data": nw.ipo_facts(ACME)}


GOOD = {
    "id": 1,
    "title": "Institutions lead strong demand as Acme Polymers closes bidding",
    "summary": "Acme Polymers wrapped up its Rs 410 crore offer with bids worth 12.5 times the shares available.",
    "paragraphs": [
        "Bidding for Acme Polymers ended with the Rs 410 crore offer covered 12.5 times "
        "over, and institutional investors made up the bulk of the demand on the closing day.",
        "The company priced its shares between Rs 260 and Rs 274, with each lot holding 54 "
        "shares. In the unofficial grey market the shares carried a premium of about Rs 38, "
        "a figure that can change quickly and is not a guarantee of listing gains.",
        "Allotment of shares is the next step, after which the stock moves towards listing "
        "on the exchanges.",
    ],
    "tags": ["mainboard", "subscription"],
}


def test_parse_feed_unwraps_and_filters():
    items = nw.parse_feed(FEED)
    assert [i["link"] for i in items] == ["https://example.com/a1.cms", "https://example.com/a0.cms"]
    assert items[0]["summary"].startswith("The Rs 410 crore issue")
    assert items[1]["title"] == "Older story & more"
    assert items[0]["published"] == datetime.datetime(2026, 12, 9, 5, 0, tzinfo=UTC)


def test_match_ipo_whole_words_and_ambiguity():
    s = nw.parse_feed(FEED)[0]
    assert nw.match_ipo(s, [ACME, OTHER]) is ACME
    assert nw.match_ipo({"title": "Zeta Foods IPO", "summary": ""}, [ACME, OTHER]) is OTHER
    # "acmes" is not "acme"
    assert nw.match_ipo({"title": "Acmes Polymerss news", "summary": ""}, [ACME]) is None
    # Two IPOs matching is ambiguity, not a match.
    twin = {**ACME, "slug": "acme-polymers-sme"}
    assert nw.match_ipo(s, [ACME, twin]) is None


def test_ipo_facts_drops_empty_fields():
    facts = nw.ipo_facts(ACME)
    assert facts["price_band_rupees"] == "260 to 274"
    assert facts["gmp_rupees"] == 38
    assert "listing_price_rupees" not in facts
    assert nw.ipo_facts(None) is None


def test_good_article_passes():
    assert nw.check_article(GOOD, story()) is None


def test_copied_run_is_rejected():
    copied = {**GOOD, "paragraphs": GOOD["paragraphs"] + [
        "The Rs 410 crore issue of Acme Polymers drew bids for 12.5 times the shares on "
        "offer, led by institutions, and that is the story of the day for this company."
    ]}
    assert "copied run" in nw.check_article(copied, story())


def test_reworded_headline_is_rejected():
    close = {**GOOD, "title": "Acme Polymers IPO gets subscribed 12.5 times on closing day"}
    assert nw.check_article(close, story()) == "headline too close to the source"


def test_invented_number_is_rejected():
    invented = {**GOOD, "paragraphs": GOOD["paragraphs"] + [
        "Analysts expect the shares to list near Rs 355 apiece next week."
    ]}
    assert "unsupported numbers" in nw.check_article(invented, story())


def test_shape_limits():
    assert "shape" in nw.check_article({**GOOD, "paragraphs": ["Too short."]}, story())
    assert "title length" in nw.check_article({**GOOD, "title": "Short"}, story())


def test_unsupported_numbers_allows_small_and_years():
    assert nw.unsupported_numbers("On 12 December 2026, two lots", "nothing") == []
    assert nw.unsupported_numbers("Rs 1,250 per lot", "1250") == []
    assert nw.unsupported_numbers("Rs 999 GMP", "100") == [999.0]


def test_select_new_skips_known_and_stale():
    feed = nw.parse_feed(FEED)
    now = datetime.datetime(2026, 12, 9, 12, 0, tzinfo=UTC)
    fresh = nw.select_new(feed, set(), now=now)
    assert [s["link"] for s in fresh] == ["https://example.com/a1.cms"]  # a0 is > 48h old
    assert nw.select_new(feed, {nw.source_key(feed[0]["link"])}, now=now) == []


def test_build_rows_publishes_rejects_and_retries():
    s1 = story()
    s2 = {**story(), "id": 2, "key": "b" * 64}
    s3 = {**story(), "id": 3, "key": "c" * 64}
    bad = {**GOOD, "id": 2, "title": "Acme Polymers IPO subscribed 12.5 times on final day"}
    published, rejected, notes = nw.build_rows([s1, s2, s3], [GOOD, bad])
    assert len(published) == 1 and len(rejected) == 1
    row = published[0]
    assert row["ipo_slug"] == "acme-polymers-limited"
    assert row["slug"].startswith("institutions-lead-strong-demand")
    assert row["slug"].endswith(s1["key"][:6])
    assert len(row["body"]) == 3
    assert rejected[0]["status"] == "rejected" and rejected[0]["summary"] == ""
    assert any("#3: no answer" in n for n in notes)
    # Nothing from the source is stored.
    for value in row.values():
        assert "example.com" not in str(value)


class _Resp:
    def __init__(self, status, body=None):
        self.status_code = status
        self._body = body or {}
        self.text = ""

    def json(self):
        return self._body

    def raise_for_status(self):
        if self.status_code >= 400:
            raise RuntimeError(f"HTTP {self.status_code}")


def test_call_model_retries_when_google_is_busy(monkeypatch):
    import json as _json

    answer = {"candidates": [{"content": {"parts": [{"text": _json.dumps([GOOD])}]}}]}
    replies = [_Resp(503), _Resp(503), _Resp(200, answer)]
    calls = []
    monkeypatch.setattr(nw.time, "sleep", lambda s: None)
    monkeypatch.setattr(nw.requests, "post", lambda *a, **k: calls.append(1) or replies.pop(0))
    assert nw.call_model([{"id": 1}]) == [GOOD]
    assert len(calls) == 3


def test_call_model_gives_up_after_three_tries(monkeypatch):
    import pytest

    monkeypatch.setattr(nw.time, "sleep", lambda s: None)
    monkeypatch.setattr(nw.requests, "post", lambda *a, **k: _Resp(503))
    with pytest.raises(RuntimeError):
        nw.call_model([{"id": 1}])


def test_the_image_scene_is_kept_for_the_image_step_but_never_stored(monkeypatch):
    article = {**GOOD, "image_prompt": "A factory floor making plastic granules."}
    published, _, _ = nw.build_rows([story()], [article])
    assert published[0]["_image_prompt"] == "A factory floor making plastic granules."
    sent = []
    monkeypatch.setattr(nw, "_post_rows", sent.append)
    nw.insert_rows(published)
    assert "_image_prompt" not in sent[0][0]


def test_rows_are_kept_when_the_image_column_is_missing(monkeypatch):
    import requests

    attempts = []

    def post(rows):
        attempts.append(rows)
        if len(attempts) == 1:
            error = requests.HTTPError("400")
            error.response = type("R", (), {"text": 'column "image_url" does not exist'})()
            raise error

    monkeypatch.setattr(nw, "_post_rows", post)
    nw.insert_rows([{"slug": "a", "image_url": "https://x/a.jpg"}])
    assert attempts[1] == [{"slug": "a"}]


def test_words_for_the_photo_are_checked_against_the_facts():
    article = {
        **GOOD,
        "image_company": "Acme Polymers",
        "image_kicker": "Subscribed 12.5x",
        "image_highlight": "₹999 Cr issue",
    }
    row = nw.build_rows([story()], [article])[0][0]
    assert row["_image_company"] == "Acme Polymers"
    assert row["_image_kicker"] == "Subscribed 12.5x"
    assert "_image_highlight" not in row  # 999 is in no fact


# -- fewer needless refusals ----------------------------------------------------


def test_company_name_does_not_make_a_copied_run():
    src = "Acme Polymers Limited IPO opens for subscription today"
    ours = "Bids open today for Acme Polymers Limited IPO opens for investors"
    # "acme polymers limited ipo opens for": 6 words; with the name as one, 4.
    assert nw.longest_shared_run(ours, src) == 6
    assert nw.longest_shared_run(ours, src, nw.company_words(ACME)) == 4


def test_a_real_copy_is_still_caught_and_named():
    s = story()
    copied = {
        **GOOD,
        "paragraphs": GOOD["paragraphs"]
        + ["The Rs 410 crore issue drew bids for 12.5 times the shares on offer, led by institutions."],
    }
    reason, fix = nw.review_article(copied, s)
    assert reason.startswith("copied run")
    assert "drew bids for 12 5 times the shares on offer" in fix


def test_rounded_or_converted_figures_are_not_invented():
    assert nw.unsupported_numbers("bids 7.5 times", "7.46 times") == []
    assert nw.unsupported_numbers("Rs 750 crore", "Rs 7,500 million") == []
    assert nw.unsupported_numbers("Rs 120 crore", "Rs 1.2 billion") == []
    assert nw.unsupported_numbers("Rs 999 GMP", "100") == [999.0]


def test_lot_cost_and_gmp_percent_are_given_to_the_model():
    facts = nw.ipo_facts(ACME)
    assert facts["one_lot_costs_rupees"] == 54 * 274
    assert facts["gmp_percent_of_upper_price"] == 13.9
    text = {**GOOD, "paragraphs": GOOD["paragraphs"] + ["One lot needs Rs 14,796, a premium of 13.9%."]}
    assert nw.check_article(text, story()) is None


def test_a_short_honest_article_passes():
    short = {**GOOD, "paragraphs": GOOD["paragraphs"][:2]}
    assert nw.check_article(short, story()) is None


def test_second_try_publishes_the_fixed_article(monkeypatch):
    s1 = story()
    s2 = {**story(), "id": 2, "key": "b" * 64}
    bad = {**GOOD, "id": 2, "title": "Acme Polymers IPO subscribed 12.5 times on final day"}
    published, rejected, _ = nw.build_rows([s1, s2], [GOOD, bad])
    assert len(rejected) == 1 and rejected[0]["_fix"]

    sent = []

    def model(items):
        sent.extend(items)
        return [{**GOOD, "id": 2}]

    monkeypatch.setattr(nw, "call_model", model)
    request = [{"id": 1, "headline": "h", "summary": "s"}, {"id": 2, "headline": "h", "summary": "s"}]
    again, still = nw.second_try([s1, s2], request, rejected)
    assert [i["id"] for i in sent] == [2] and "copied" in sent[0]["fix"]
    assert len(again) == 1 and again[0]["source_key"] == "b" * 64
    assert still == []


def test_second_try_keeps_the_refusal_when_the_model_is_out(monkeypatch):
    s2 = {**story(), "id": 2, "key": "b" * 64}
    bad = {**GOOD, "id": 2, "title": "Acme Polymers IPO subscribed 12.5 times on final day"}
    _, rejected, _ = nw.build_rows([s2], [bad])

    def out(items):
        raise nw.QuotaExhausted("429")

    monkeypatch.setattr(nw, "call_model", out)
    again, still = nw.second_try([s2], [{"id": 2}], rejected)
    assert again == [] and still == rejected
    # Working fields never reach the database.
    assert all(not k.startswith("_") for k in nw._columns_only(still)[0])
