"""Which IPO notifications are due, and exactly what they say."""

import datetime
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import notify_rules as rules  # noqa: E402

IST = datetime.timezone(datetime.timedelta(hours=5, minutes=30))


def at(date, hour=9, minute=0):
    y, m, d = map(int, date.split("-"))
    return datetime.datetime(y, m, d, hour, minute, tzinfo=IST)


def ipo(**fields):
    base = {
        "slug": "abc-limited",
        "name": "ABC Limited",
        "short_name": "ABC",
        "status": "upcoming",
        "price_band_low": 95,
        "price_band_high": 100,
        "created_at": "2026-12-01T04:00:00+00:00",
    }
    base.update(fields)
    return base


def keys(events):
    return sorted(e.key for e in events)


# -- when -------------------------------------------------------------------


def test_nothing_in_quiet_hours():
    row = ipo(open_date="2026-12-09")
    assert rules.due_events([row], at("2026-12-09", 7, 59)) == []
    assert rules.due_events([row], at("2026-12-09", 21, 0)) == []
    assert keys(rules.due_events([row], at("2026-12-09", 8, 0))) == [
        "abc-limited:ipo_open:2026-12-09"
    ]


def test_each_calendar_event_fires_only_on_its_own_day():
    row = ipo(
        status="open",
        open_date="2026-12-07",
        close_date="2026-12-09",
        allotment_date="2026-12-10",
        listing_date="2026-12-12",
    )
    assert keys(rules.due_events([row], at("2026-12-09"))) == [
        "abc-limited:ipo_closing:2026-12-09"
    ]
    assert keys(rules.due_events([row], at("2026-12-10"))) == [
        "abc-limited:allotment:2026-12-10"
    ]
    assert keys(rules.due_events([row], at("2026-12-12"))) == [
        "abc-limited:listing:2026-12-12"
    ]
    assert rules.due_events([row], at("2026-12-11")) == []


def test_past_dates_never_fire():
    # An old IPO imported or corrected today announces nothing.
    row = ipo(
        status="listed",
        created_at="2026-12-09T03:00:00+00:00",
        open_date="2026-01-05",
        close_date="2026-01-07",
        listing_date="2026-01-12",
    )
    assert rules.due_events([row], at("2026-12-09")) == []


def test_missing_dates_are_simply_skipped():
    row = ipo(created_at="2026-10-01T00:00:00Z", open_date=None, listing_date=None)
    assert rules.due_events([row], at("2026-12-09")) == []


def test_a_moved_date_is_a_new_event():
    before = rules.due_events([ipo(open_date="2026-12-09")], at("2026-12-09"))
    after = rules.due_events([ipo(open_date="2026-12-11")], at("2026-12-11"))
    assert before[0].key != after[0].key


def test_new_ipo_is_keyed_once_ever_and_needs_a_future_issue():
    fresh = ipo(created_at="2026-12-08T10:00:00Z", open_date="2026-12-12")
    events = rules.due_events([fresh], at("2026-12-09"))
    assert keys(events) == ["abc-limited:new_ipo"]
    # The same row a day later gives the same key, so it cannot send twice.
    assert keys(rules.due_events([fresh], at("2026-12-10"))) == ["abc-limited:new_ipo"]
    # Older than the window: not new any more.
    assert rules.due_events([fresh], at("2026-12-12", 9)) != [] and all(
        e.type != "new_ipo" for e in rules.due_events([fresh], at("2026-12-12"))
    )
    # Already listed when first seen: never "new".
    listed = ipo(status="listed", created_at="2026-12-09T03:00:00Z")
    assert all(e.type != "new_ipo" for e in rules.due_events([listed], at("2026-12-09")))


def test_new_ipo_date_is_the_ist_day_of_creation():
    # 20:00 UTC on the 8th is 01:30 IST on the 9th.
    row = ipo(created_at="2026-12-08T20:00:00+00:00", open_date="2026-12-15")
    event = rules.due_events([row], at("2026-12-09"))[0]
    assert event.event_date == "2026-12-09"


# -- listing result -----------------------------------------------------------


def listed(price, pct, listing_date="2026-12-08"):
    return ipo(
        status="listed",
        listing_date=listing_date,
        listing_price=price,
        listing_gain_pct=pct,
        created_at="2026-11-20T00:00:00Z",
    )


def test_listing_result_waits_for_a_real_listing_price():
    assert rules.due_events([listed(None, None)], at("2026-12-09")) == []
    assert rules.due_events([listed(150, None)], at("2026-12-09")) == []
    assert keys(rules.due_events([listed(150, 50)], at("2026-12-09"))) == [
        "abc-limited:listing_result"
    ]


def test_listing_result_is_only_for_recent_listings():
    assert rules.due_events([listed(150, 50, "2026-11-20")], at("2026-12-09")) == []
    assert rules.due_events([listed(150, 50, "2026-12-05")], at("2026-12-09")) == []
    assert rules.due_events([listed(150, 50, "2026-12-06")], at("2026-12-09")) != []


def test_an_ipo_first_seen_on_its_opening_day_gets_one_alert_not_two():
    row = ipo(status="open", created_at="2026-12-09T03:00:00Z", open_date="2026-12-09")
    assert keys(rules.due_events([row], at("2026-12-09"))) == [
        "abc-limited:ipo_open:2026-12-09"
    ]


def test_grouped_wording():
    def ev(name, type_="ipo_closing", **extra):
        return rules.Event(type_, name.lower(), "2026-12-09",
                           ipo(short_name=name, **extra))
    title, body, url = rules.group_message([ev("A"), ev("B"), ev("C")])
    assert (title, body, url) == ("3 IPOs close today",
                                  "A, B and C. Today is the last day to apply.", "/ipo")
    title, body, _ = rules.group_message([ev(n) for n in "ABCDE"])
    assert body == "A, B, C and 2 more. Today is the last day to apply."
    assert rules.group_message([ev("A"), ev("B")], "hi")[1] == "A और B। आवेदन का आज आखिरी दिन है।"
    results = [ev("A", "listing_result", listing_price=150, listing_gain_pct=50),
               ev("B", "listing_result", listing_price=85, listing_gain_pct=-15)]
    assert rules.group_message(results)[:2] == ("2 IPO listings", "A +50%, B −15%.")
    single = rules.group_message([ev("A", "allotment")])
    assert single[2] == "/allotment"


def test_issue_price_is_recovered_only_when_it_is_a_whole_rupee():
    gain = rules.listing_result(listed(150, 50))
    assert gain == {"listing": 150.0, "pct": 50.0, "issue": 100, "per_share": 50.0}
    loss = rules.listing_result(listed(85, -15))
    assert loss["issue"] == 100 and loss["per_share"] == -15.0
    # 185 on a 160 issue is exactly 15.625%, stored rounded to 15.63.
    assert rules.listing_result(listed(185, 15.63))["issue"] == 160
    # Numbers that do not come from a whole-rupee issue: no rupee figure.
    odd = rules.listing_result(listed(150, 33.3333))
    assert odd["issue"] is None and odd["pct"] == 33.3333


def test_listing_result_rejects_nonsense():
    assert rules.listing_result(listed(0, 10)) is None
    assert rules.listing_result(listed(100, -100)) is None
    assert rules.listing_result(listed("abc", 5)) is None


def test_listing_messages_say_gain_or_loss_from_real_numbers():
    gain = rules.due_events([listed(150, 50)], at("2026-12-09"))[0]
    assert rules.message(gain) == (
        "ABC listed at ₹150",
        "Issue price ₹100. Listing gain: +50% (+₹50 per share).",
    )
    loss = rules.due_events([listed(85, -15)], at("2026-12-09"))[0]
    assert rules.message(loss) == (
        "ABC listed at ₹85",
        "Issue price ₹100. Listing loss: −15% (−₹15 per share).",
    )
    pct_only = rules.due_events([listed(150, 33.3333)], at("2026-12-09"))[0]
    assert rules.message(pct_only)[1] == "Listing gain: +33.33%."


# -- wording ------------------------------------------------------------------


def test_messages_use_only_known_facts():
    event = rules.Event("new_ipo", "abc-limited", "2026-12-09",
                        ipo(open_date="2026-12-12"))
    assert rules.message(event) == (
        "New IPO: ABC",
        "ABC IPO is now on IPO Investor. Price band ₹95–100. Opens 12 Dec.",
    )
    bare = rules.Event("new_ipo", "abc-limited", "2026-12-09",
                       ipo(price_band_low=None, price_band_high=None))
    assert rules.message(bare)[1] == "ABC IPO is now on IPO Investor."


def test_hindi_wording():
    event = rules.Event("ipo_closing", "abc-limited", "2026-12-09", ipo())
    assert rules.message(event, "hi") == ("ABC IPO आज बंद होगा", "आवेदन करने का आज आखिरी दिन है।")


def test_indian_grouping():
    assert rules._inr(225600) == "₹2,25,600"
    assert rules._inr(94.5) == "₹94.5"
    assert rules._inr(1000) == "₹1,000"


def test_allotment_links_to_the_checker():
    event = rules.Event("allotment", "abc-limited", "2026-12-10", ipo())
    assert event.url == "/allotment"
    assert rules.Event("listing", "abc-limited", "2026-12-12", ipo()).url == "/ipo/abc-limited"


# -- preferences ----------------------------------------------------------------


def test_master_switch_overrides_and_restores_choices():
    prefs = {"ipo_open": False}
    assert not rules.wants({"enabled": False, "prefs": {}}, "listing")
    assert not rules.wants({"enabled": True, "prefs": prefs}, "ipo_open")
    assert rules.wants({"enabled": True, "prefs": prefs}, "listing")
    assert not rules.wants(None, "listing")


def test_history_to_delete_keeps_newest_and_anything_still_due():
    today = "2026-12-10"
    rows = [
        # 20 sent today — far more than 15, but all still due today.
        *({"event_key": f"t{i}", "status": "sent", "event_date": today,
           "sent_at": f"2026-12-10T05:{i:02d}:00Z"} for i in range(20)),
        # A listing result from 3 days ago can still be due: kept.
        {"event_key": "r3", "status": "sent", "event_date": "2026-12-07",
         "sent_at": "2026-12-07T15:00:00Z"},
        # 4 days old: no longer due, but kept for a day of margin.
        {"event_key": "r4", "status": "sent", "event_date": "2026-12-06",
         "sent_at": "2026-12-06T15:00:00Z"},
        # 5 days old and beyond the newest 15: deleted.
        {"event_key": "r5", "status": "sent", "event_date": "2026-12-05",
         "sent_at": "2026-12-05T15:00:00Z"},
        {"event_key": "f9", "status": "failed", "event_date": "2026-12-01",
         "sent_at": None},
    ]
    assert sorted(rules.history_to_delete(rows, today)) == ["f9", "r5"]


def test_history_to_delete_keeps_old_alerts_while_there_are_few():
    rows = [{"event_key": "old", "status": "sent", "event_date": "2026-01-01",
             "sent_at": "2026-01-01T05:00:00Z"}]
    assert rules.history_to_delete(rows, "2026-12-10") == []

