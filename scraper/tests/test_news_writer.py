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
        "shares. The offer was open to institutional, non-institutional and retail "
        "investors, each bidding in its own reserved portion of the issue.",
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


def test_match_ipo_place_name_in_passing_is_not_a_match():
    # Published 26 Dec 2026 under Gujarat Victory Forgings.
    gujarat = {"slug": "gvf", "name": "Gujarat Victory Forgings Limited"}
    nse = {"slug": "nse", "name": "National Stock Exchange of India Limited"}
    jakson = {
        "title": "Diesel generator manufacturer Jakson Powergen confidentially files IPO papers",
        "summary": "Plants in Gujarat and Maharashtra support production. "
                   "Shares will list on the National Stock Exchange.",
    }
    assert nw.match_ipo(jakson, [gujarat, nse]) is None
    own = {"title": "Gujarat Victory Forgings IPO opens", "summary": ""}
    assert nw.match_ipo(own, [gujarat, nse]) is gujarat


def test_match_ipo_long_lead_alone_must_be_in_the_headline():
    sagar = {"slug": "sagar", "name": "Sagarika Defence Engineering Limited"}
    assert nw.match_ipo({"title": "Sagarika IPO opens", "summary": ""}, [sagar]) is sagar
    assert nw.match_ipo({"title": "Zeta IPO opens", "summary": "Rival Sagarika fell."}, [sagar]) is None
    assert nw.match_ipo(
        {"title": "SME issue opens", "summary": "Sagarika Defence opens today."}, [sagar]) is sagar


def test_ipo_facts_drops_empty_fields():
    facts = nw.ipo_facts(ACME)
    assert facts["price_band_rupees"] == "260 to 274"
    # ACME carries a stored gmp; it must never reach the model.
    assert not any("gmp" in key or "estimated" in key for key in facts)
    assert "38" not in str(facts.values())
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
    # Nothing from the source is stored except the link that credits it.
    for key, value in row.items():
        if key != "sources":
            assert "example.com" not in str(value)
    report = [x for x in row["sources"] if x["kind"] == "report"]
    assert report and report[0]["url"] == "https://example.com/a1.cms"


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


def test_lot_cost_is_given_to_the_model_and_gmp_percent_is_not():
    facts = nw.ipo_facts(ACME)
    assert facts["one_lot_costs_rupees"] == 54 * 274
    assert "gmp_percent_of_upper_price" not in facts
    text = {**GOOD, "paragraphs": GOOD["paragraphs"] + ["One lot needs Rs 14,796 at the upper price."]}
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


# --------------------------------------------------------------------------
# Grey market premium, predictions and advice (23 Dec 2026)
# --------------------------------------------------------------------------
def _with(paragraph, **extra):
    return {**GOOD, "paragraphs": GOOD["paragraphs"] + [paragraph], **extra}


def test_an_article_that_mentions_gmp_is_refused():
    for line in (
        "In the unofficial grey market the shares carried a premium.",
        "The GMP is an unofficial indicator of sentiment.",
        "Kostak rates were also quoted by dealers.",
        "Gray-market activity points to steady interest.",
    ):
        reason = nw.check_article(_with(line), story())
        assert reason and "grey market premium" in reason, line


def test_the_gmp_tag_alone_is_enough_to_refuse():
    reason = nw.check_article({**GOOD, "tags": ["mainboard", "gmp"]}, story())
    assert reason and "grey market premium" in reason


def test_a_predicted_listing_price_is_refused_even_without_the_word_gmp():
    for line in (
        "That points to an estimated listing price near the upper band.",
        "The shares are expected to list at a healthy level.",
        "Observers see a potential listing gain for early applicants.",
        "The stock could list above its issue price.",
    ):
        reason = nw.check_article(_with(line), story())
        assert reason and "predicts" in reason, line


def test_advice_and_allotment_promises_are_refused():
    for line in (
        "Retail investors should apply at the cut-off price.",
        "With the issue undersubscribed, every retail applicant will get an allotment.",
        "Guaranteed allotment is likely for those who bid early.",
        "Should you subscribe? The numbers say yes.",
    ):
        reason = nw.check_article(_with(line), story())
        assert reason and "advice" in reason, line


def test_ordinary_ipo_language_is_not_mistaken_for_advice():
    for line in (
        "The offer includes an offer for sale, in which existing holders sell shares.",
        "Investors can bid for a minimum of one lot and in multiples after that.",
        "Allotment of shares is expected to be finalised after the issue closes.",
        "The shares are scheduled to list on the exchanges next week.",
    ):
        assert nw.check_article(_with(line), story()) is None, line


def test_small_typed_figures_are_no_longer_waved_through():
    # Each of these was under the "small numbers are fine" allowance.
    assert "unsupported numbers" in nw.check_article(
        _with("Demand from employees reached 9 times the reserved shares."), story())
    assert "unsupported numbers" in nw.check_article(
        _with("That is a rise of 21% over the previous day."), story())
    assert "unsupported numbers" in nw.check_article(
        _with("A discount of Rs 2 per share applies to staff."), story())
    # A plain date or count still passes.
    assert nw.check_article(_with("Bidding ran for 3 days and ended on 9 December 2026."), story()) is None


def test_story_kind_sorts_gmp_stories():
    assert nw.story_kind({"title": "Acme IPO subscribed 3 times", "summary": "Bids came in."}) == "plain"
    assert nw.story_kind({"title": "Acme IPO GMP jumps ahead of listing", "summary": ""}) == "led"
    assert nw.story_kind({
        "title": "SEBI asks intermediaries to stop sharing grey market premium",
        "summary": "The regulator issued an advisory.",
    }) == "about"
    # A passing mention in the summary does not make the story unusable...
    passing = {"title": "Acme IPO opens today", "summary": "Price band fixed; GMP also tracked."}
    assert nw.story_kind(passing) == "plain"
    # ...but the article written from it still may not repeat it.
    assert nw.policy_problem("The GMP stood firm.", "plain")[0]


def test_a_story_about_gmp_regulation_is_held_for_review_not_published():
    s = {
        **story(),
        "title": "SEBI advises market participants to stop publishing grey market premium",
        "summary": "The regulator said such figures create misleading expectations.",
        "ipo": None,
        "our_data": None,
    }
    s["kind"] = nw.story_kind(s)
    article = {
        "id": 1,
        "title": "Regulator asks intermediaries to drop grey market figures",
        "summary": "SEBI has advised regulated entities against publishing grey market premium for IPOs.",
        "paragraphs": [
            "The market regulator has advised exchanges and registered intermediaries not to publish "
            "grey market premium figures for upcoming public issues, saying they are unregulated.",
            "According to the advisory, such figures can create misleading expectations about how a "
            "share will trade once it lists, and they carry none of the protections of the exchange.",
            "Investors are asked to rely on the offer document filed for each issue instead.",
        ],
        "tags": ["sebi", "gmp"],
    }
    published, rejected, notes = nw.build_rows([s], [article])
    assert not rejected
    assert published[0]["status"] == "review"
    assert published[0]["review_note"]
    assert "gmp" not in published[0]["tags"]
    assert "held for review" in notes[0]


def test_review_rows_are_held_as_rejected_when_the_database_predates_the_status(monkeypatch):
    calls = []

    class _HTTPError(nw.requests.HTTPError):
        pass

    def fake_post(rows):
        calls.append(rows)
        if any(r.get("status") == "review" for r in rows):
            err = _HTTPError("400")
            err.response = type("R", (), {"text": 'violates check constraint "news_posts_status_check"'})()
            raise err

    monkeypatch.setattr(nw, "_post_rows", fake_post)
    nw.insert_rows([{"slug": "a", "status": "review", "review_note": "read first", "title": "t"}])
    assert calls[-1][0]["status"] == "rejected"
    assert calls[-1][0]["reject_reason"].startswith("needs review")


def test_missing_optional_columns_do_not_lose_the_article(monkeypatch):
    calls = []

    def fake_post(rows):
        calls.append(rows)
        for column in ("sources", "review_note"):
            if any(column in r for r in rows):
                err = nw.requests.HTTPError("400")
                err.response = type("R", (), {"text": f"Could not find the '{column}' column"})()
                raise err

    monkeypatch.setattr(nw, "_post_rows", fake_post)
    nw.insert_rows([{"slug": "a", "status": "published", "sources": [], "review_note": None}])
    assert set(calls[-1][0]) == {"slug", "status"}


# --------------------------------------------------------------------------
# Subscription facts: one book, labelled, never stale
# --------------------------------------------------------------------------
BOOK = {
    "scope": "all",
    "at": "23-Dec-2026 14:18:00 IST",
    "at_iso": "2026-12-23T14:18:00+05:30",
    "rows": [
        {"key": "qib", "times": 0.0},
        {"key": "nii", "times": 0.22},
        {"key": "retail", "times": 0.81},
    ],
    "total": {"bid": 42520383, "offered": 204458873, "times": 0.21},
}
NOW = datetime.datetime(2026, 12, 23, 10, 0, tzinfo=UTC)  # 15:30 IST


def test_subscription_facts_carry_scope_and_time():
    facts = nw.subscription_facts({"status": "open", "book": BOOK, "subscription_total": 43.5}, NOW)
    # From the book, not from the column that once disagreed with it.
    assert facts["subscription_total_times"] == 0.21
    assert facts["subscription_retail_times"] == 0.81
    assert facts["subscription_covers"] == "NSE and BSE combined"
    assert facts["subscription_as_of"] == "23-Dec-2026 14:18:00 IST"


def test_a_stale_book_is_not_given_to_the_model_for_an_open_issue():
    later = NOW + datetime.timedelta(hours=40)
    assert nw.subscription_facts({"status": "open", "book": BOOK}, later) == {}
    # Once bidding has closed the same book is the final figure, not a stale one.
    assert nw.subscription_facts({"status": "closed", "book": BOOK}, later)["subscription_total_times"] == 0.21


def test_an_open_issue_without_a_timed_book_says_nothing():
    untimed = {k: v for k, v in BOOK.items() if k != "at_iso"}
    assert nw.subscription_facts({"status": "open", "book": untimed}, NOW) == {}
    assert nw.subscription_facts({"status": "open", "subscription_total": 2.5}, NOW) == {}


# --------------------------------------------------------------------------
# One article per event
# --------------------------------------------------------------------------
def _post(title, slug="acme-polymers-limited", at="2026-12-09T06:00:00+00:00"):
    return {"slug": "p-" + title[:12], "title": title, "ipo_slug": slug, "published_at": at}


def test_same_event_same_day_for_one_ipo_is_a_duplicate():
    recent = [_post("Acme Polymers public issue opens for bidding")]
    when = datetime.datetime(2026, 12, 9, 9, 0, tzinfo=UTC)
    assert nw.find_duplicate("Acme Polymers launches its share sale today", "acme-polymers-limited", when, recent)
    # A different event the same day is not.
    assert nw.find_duplicate("Acme Polymers raises money from anchor investors", "acme-polymers-limited", when, recent) is None
    # The same event on another day is not.
    next_day = when + datetime.timedelta(days=1)
    assert nw.find_duplicate("Acme Polymers launches its share sale today", "acme-polymers-limited", next_day, recent) is None
    # Another company opening the same day is not.
    assert nw.find_duplicate("Zeta Foods launches its share sale today", "zeta-foods-limited", when, recent) is None


def test_the_indian_calendar_day_decides_not_utc():
    # 20:00 UTC on the 8th is already the 9th in India.
    recent = [_post("Acme Polymers issue opens", at="2026-12-08T20:00:00+00:00")]
    when = datetime.datetime(2026, 12, 9, 4, 0, tzinfo=UTC)
    assert nw.find_duplicate("Acme Polymers share sale opens", "acme-polymers-limited", when, recent)


def test_a_near_identical_headline_is_a_duplicate_without_an_ipo():
    recent = [_post("Individual investors drive the 2026 IPO boom", slug=None)]
    when = datetime.datetime(2026, 12, 12, tzinfo=UTC)
    assert nw.find_duplicate("Individual investors drive 2026 IPO boom", None, when, recent)
    assert nw.find_duplicate("Regulator tightens rules for SME listings", None, when, recent) is None


def test_two_stories_about_one_event_in_a_batch_publish_once():
    s1 = story()
    s2 = {**story(), "id": 2, "key": "b" * 64}
    second = {**GOOD, "id": 2, "title": "Acme Polymers closes its offer with heavy institutional bids"}
    published, rejected, notes = nw.build_rows([s1, s2], [GOOD, second], recent=[])
    assert len(published) == 1
    assert rejected[0]["reject_reason"].startswith("duplicate of")
    assert not rejected[0]["_fix"]  # never retried


def test_sources_list_only_links_we_hold():
    s = story()
    s["ipo"] = {**ACME, "rhp_url": "https://nsearchives.nseindia.com/content/ipo/RHP_ACME.zip", "book": BOOK}
    kinds = {x["kind"]: x for x in nw.article_sources(s)}
    assert kinds["filing"]["url"].endswith("RHP_ACME.zip")
    assert kinds["data"]["path"] == "/ipo/acme-polymers-limited"
    assert "NSE and BSE combined as of 23-Dec-2026 14:18:00 IST" in kinds["data"]["note"]
    assert kinds["report"]["url"] == "https://example.com/a1.cms"
    # No prospectus on file -> no filing link is invented.
    s["ipo"] = ACME
    assert "filing" not in {x["kind"] for x in nw.article_sources(s)}
