"""Regression tests for the 23 Dec 2026 audit.

Each block names the live defect it pins down:

  * Carlsberg India — a 43.54x total printed over a 0.81x QIB row, because
    the total came from NSE's list and the categories from a stale combined
    table.
  * Sagar Defence — one 5pm book stored four times, the last dated the next
    day.
  * Neptune Holidays / Maharaja Polyfab — open on BSE SME, absent from the
    database.
  * 28 issues — the issue price stored as the grey market premium.
"""

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import config  # noqa: E402
import db  # noqa: E402
import pipeline  # noqa: E402
import util  # noqa: E402
from sources import nse, secondary  # noqa: E402


# --------------------------------------------------------------------------
# Fixtures shaped like NSE's ipo-detail response (figures from Sagar Defence,
# 23 Dec 2026 14:18 IST).
# --------------------------------------------------------------------------
def _detail(nse_stamp="As on 23-Dec-2026 14:18:02 IST", cat_stamp="Updated as on 23-Dec-2026 14:18:00"):
    return {
        "demandGraph": {
            "timestamp": nse_stamp,
            "TOTAL_BIDS": "25127190",
            "totalBidRecieved": "25127190",
            "totalIssueSize": "204458873",
        },
        "demandGraphALL": {
            "TOTAL_BIDS": "42578370",
            "totalIssueSize": "204458873",
        },
        "bidDetails": [
            {"srNo": "1", "category": "Qualified Institutional Buyers(QIBs)", "noOfsharesBid": "21726", "noOfSharesOffered": "112598278"},
            {"srNo": "1(d)", "category": "Others", "noOfsharesBid": "21726", "noOfSharesOffered": ""},
            {"srNo": "2", "category": "Non Institutional Investors", "noOfsharesBid": "7729866", "noOfSharesOffered": "54955643"},
            {"srNo": "2.1", "category": "NII (more than Ten Lakh)", "noOfsharesBid": "4156398", "noOfSharesOffered": "36637096"},
            {"srNo": "2.2", "category": "NII (Two to Ten Lakh)", "noOfsharesBid": "3573468", "noOfSharesOffered": "18318547"},
            {"srNo": "3", "category": "Retail Individual Investors(RIIs)", "noOfsharesBid": "17107083", "noOfSharesOffered": "36637095"},
            {"srNo": "4", "category": "Employees", "noOfsharesBid": "268515", "noOfSharesOffered": "267857"},
            {"srNo": None, "category": "Total", "noOfsharesBid": "2.512719E7", "noOfSharesOffered": "2.04458873E8"},
        ],
        "activeCat": {
            "updateTime": cat_stamp,
            "dataList": [
                {"srNo": "Sr.No.", "category": "Category", "noOfSharesBid": "No. of shares bid for", "noOfShareOffered": "No.of shares offered/reserved"},
                {"srNo": "1", "category": "Qualified Institutional Buyers(QIBs)", "noOfSharesBid": "42228", "noOfShareOffered": "112598278", "noOfTotalMeant": "3.75E-4"},
                {"srNo": "2", "category": "Non Institutional Investors", "noOfSharesBid": "12189051", "noOfShareOffered": "54955643", "noOfTotalMeant": "0.22"},
                {"srNo": "2.1", "category": "NII (more than Ten Lakh)", "noOfSharesBid": "6265503", "noOfShareOffered": "36637096"},
                {"srNo": "2.2", "category": "NII (Two to Ten Lakh)", "noOfSharesBid": "5923548", "noOfShareOffered": "18318547"},
                {"srNo": "3", "category": "Retail Individual Investors(RIIs)", "noOfSharesBid": "29742282", "noOfShareOffered": "36637095", "noOfTotalMeant": "0.81"},
                {"srNo": "4", "category": "Employees", "noOfSharesBid": "546822", "noOfShareOffered": "267857"},
                {"srNo": None, "category": "Total", "noOfSharesBid": "4.2520383E7", "noOfShareOffered": "2.04458873E8", "noOfTotalMeant": "0.2079"},
            ],
        },
    }


# --------------------------------------------------------------------------
# Subscription: one book, raw quantities, labelled scope
# --------------------------------------------------------------------------
def test_combined_book_total_is_shares_bid_over_shares_offered():
    detail = _detail()
    book = nse.parse_book(detail, detail["activeCat"])
    assert book["scope"] == "all"
    assert book["total"] == {"bid": 42520383, "offered": 204458873, "times": 0.21}
    # The other scope is reported beside it, labelled, never blended in.
    assert book["other"]["scope"] == "nse"
    assert book["other"]["times"] == 0.12
    assert book["other"]["bid"] == 25127190


def test_multiples_are_never_added_or_averaged():
    detail = _detail()
    book = nse.parse_book(detail, detail["activeCat"])
    times = [row["times"] for row in book["rows"] if row["key"] in ("qib", "nii", "retail", "employee")]
    # QIB 0.00, NII 0.22, retail 0.81, employee 2.04. Their sum is 3.07 and
    # their mean 0.77; the issue is 0.21 times subscribed.
    assert round(sum(times), 2) == 3.07
    assert book["total"]["times"] == 0.21
    assert book["total"]["times"] not in (round(sum(times), 2), round(sum(times) / len(times), 2))


def test_nii_sub_rows_are_not_double_counted_when_the_total_row_is_missing():
    detail = _detail()
    detail["bidDetails"] = [r for r in detail["bidDetails"] if r["category"] != "Total"]
    detail["demandGraph"].pop("TOTAL_BIDS")
    detail["demandGraph"].pop("totalBidRecieved")
    book = nse.parse_book(detail, None)
    # 21726 + 7729866 + 17107083 + 268515; the 2.1 and 2.2 rows are inside 2.
    assert book["total"]["bid"] == 25127190
    assert book["total"]["offered"] == 112598278 + 54955643 + 36637095 + 267857


def test_every_column_comes_from_the_same_book():
    detail = _detail()
    book = nse.parse_book(detail, detail["activeCat"])
    assert nse.subscription_from_book(book) == {
        "subscription_qib": 0.0,
        "subscription_nii": 0.22,
        "subscription_retail": 0.81,
        "subscription_emp": 2.04,
        "subscription_total": 0.21,
    }


def test_nse_only_book_is_labelled_nse_and_uses_its_own_total():
    book = nse.parse_book(_detail(), None)
    assert book["scope"] == "nse"
    assert book["total"]["times"] == 0.12
    figures = nse.subscription_from_book(book)
    assert figures["subscription_total"] == 0.12
    assert figures["subscription_retail"] == 0.47
    assert "other" not in book


def test_a_stale_combined_table_never_supplies_the_columns():
    # The Carlsberg case: the combined table stopped on the 20th while NSE's
    # own book ran on to the close on the 21st.
    detail = _detail(nse_stamp="As on 21-Dec-2026 19:00:43 IST", cat_stamp="Updated as on 20-Dec-2026 17:00:00")
    book = nse.parse_book(detail, detail["activeCat"])
    assert book["scope"] == "nse"
    figures = nse.subscription_from_book(book)
    # Total and categories agree with each other, whichever book it is.
    assert figures["subscription_total"] == book["total"]["times"]
    assert figures["subscription_qib"] == round(21726 / 112598278, 2)


def test_source_time_is_kept_as_an_ist_instant():
    detail = _detail()
    book = nse.parse_book(detail, detail["activeCat"])
    assert book["at"] == "23-Dec-2026 14:18:00 IST"
    assert book["at_iso"] == "2026-12-23T14:18:00+05:30"


def test_ist_stamp_to_iso():
    assert util.ist_stamp_to_iso("22-Dec-2026 17:00:00 IST") == "2026-12-22T17:00:00+05:30"
    assert util.ist_stamp_to_iso("As on 23-Dec-2026 14:18:02 IST") == "2026-12-23T14:18:02+05:30"
    assert util.ist_stamp_to_iso("07-Sep-2026 12:42") == "2026-09-07T12:42:00+05:30"
    for junk in (None, "", "null", "Updated as on null", "23-Dec-2026", "31-Foo-2026 10:00:00"):
        assert util.ist_stamp_to_iso(junk) is None


def test_fetch_fills_columns_scope_and_source_time(monkeypatch):
    detail = _detail()
    listing = [{
        "companyName": "Sagar Defence Engineering Limited", "symbol": "SDE", "series": "EQ",
        "issueStartDate": "22-Dec-2026", "issueEndDate": "24-Dec-2026",
        "issuePrice": "Rs.93 to Rs.98", "noOfTime": "0.1228", "status": "Active",
    }]

    def fake_json(session, url):
        if "all-upcoming-issues" in url:
            return []
        if "ipo-current-issue" in url:
            return listing
        if "ipo-detail" in url:
            return detail
        raise AssertionError(f"unexpected request: {url}")

    monkeypatch.setattr(nse, "_get_json", fake_json)
    monkeypatch.setattr(nse, "make_session", lambda: None)
    monkeypatch.setattr(nse.time, "sleep", lambda *_: None)
    monkeypatch.setattr(nse, "derive_status", lambda *a, **k: "open")

    rows, failures = nse.fetch()
    row = rows[0]
    assert not failures
    # The list said 0.12 (NSE alone); the book in hand is the combined one.
    assert row["subscription_total"] == 0.21
    assert row["subscription_retail"] == 0.81
    assert row["_subscription_scope"] == "all"
    assert row["_subscription_at"] == "2026-12-23T14:18:00+05:30"
    assert row["details"]["category_bids"]["scope"] == "all"
    # The combined table rode in with the detail: no second request was made.


def test_fetch_clears_categories_the_book_cannot_price(monkeypatch):
    detail = _detail()
    detail["activeCat"] = None
    detail["bidDetails"] = [r for r in detail["bidDetails"] if r["srNo"] not in ("1", "1(d)", "4")]
    listing = [{
        "companyName": "Acme Limited", "symbol": "ACME", "series": "EQ",
        "issueStartDate": "20-Dec-2026", "issueEndDate": "22-Dec-2026",
        "issuePrice": "Rs.93 to Rs.98", "noOfTime": "0.12", "status": "Active",
    }]
    monkeypatch.setattr(nse, "_get_json", lambda s, url: [] if "upcoming" in url else listing if "current" in url else detail)
    monkeypatch.setattr(nse, "make_session", lambda: None)
    monkeypatch.setattr(nse.time, "sleep", lambda *_: None)
    monkeypatch.setattr(nse, "derive_status", lambda *a, **k: "closed")

    row = nse.fetch()[0][0]
    assert "subscription_qib" not in row
    assert set(row["_clear"]) == {"subscription_qib", "subscription_emp"}
    assert row["_subscription_scope"] == "nse"


# --------------------------------------------------------------------------
# History: observation time, not ingestion time; no repeats
# --------------------------------------------------------------------------
def _row(at="2026-12-22T17:00:00+05:30", total=0.1, scope="all"):
    return {
        "slug": "sagar-defence-engineering-limited",
        "subscription_qib": 0.0, "subscription_nii": 0.1, "subscription_retail": 0.4,
        "subscription_emp": 1.54, "subscription_total": total,
        "_subscription_scope": scope, "_subscription_at": at,
    }


def test_snapshot_carries_scope_and_source_time():
    snap = db.build_subscription_snapshots([_row()])[0]
    assert snap["source_at"] == "2026-12-22T17:00:00+05:30"
    assert snap["scope"] == "all"
    assert snap["emp"] == 1.54
    assert "recorded_at" not in snap  # the database stamps ingestion time


def test_the_same_source_book_is_one_observation():
    snap = db.build_subscription_snapshots([_row()])[0]
    stored = {**snap, "source_at": "2026-12-22T11:30:00+00:00"}  # same instant, as Postgres returns it
    assert db.is_repeat_snapshot(snap, stored)
    # A later book is a new observation even when no figure moved.
    later = db.build_subscription_snapshots([_row(at="2026-12-23T10:00:00+05:30")])[0]
    assert not db.is_repeat_snapshot(later, stored)


def test_without_source_times_unchanged_figures_are_a_repeat():
    snap = db.build_subscription_snapshots([_row(at=None, scope=None)])[0]
    legacy = {"qib": 0.0, "nii": 0.1, "retail": 0.4, "emp": 1.54, "total": 0.1}
    assert db.is_repeat_snapshot(snap, legacy)
    assert not db.is_repeat_snapshot(snap, {**legacy, "total": 0.2})
    assert not db.is_repeat_snapshot(snap, None)


def test_a_change_of_scope_is_never_a_repeat():
    snap = db.build_subscription_snapshots([_row(at=None, scope="all")])[0]
    stored = {"qib": 0.0, "nii": 0.1, "retail": 0.4, "emp": 1.54, "total": 0.1, "scope": "nse"}
    assert not db.is_repeat_snapshot(snap, stored)


class _Resp:
    def __init__(self, status=201, body=None, text=""):
        self.status_code, self._body, self.text = status, body, text

    def json(self):
        return self._body or []

    def raise_for_status(self):
        if self.status_code >= 400:
            raise db.requests.HTTPError(str(self.status_code))


def test_history_is_idempotent_across_runs(monkeypatch):
    stored, posts = [], []

    def fake_get(url, **kwargs):
        return _Resp(200, sorted(stored, key=lambda r: r["recorded_at"], reverse=True))

    def fake_post(url, json=None, **kwargs):
        posts.append(json)
        for i, snap in enumerate(json):
            stored.append({**snap, "recorded_at": f"2026-12-22T12:0{len(stored)}:00+00:00"})
        return _Resp(201)

    monkeypatch.setattr(db.requests, "get", fake_get)
    monkeypatch.setattr(db.requests, "post", fake_post)

    assert db.append_subscription_history([_row()]) == 1
    # Three more runs against a book the exchange has not touched.
    for _ in range(3):
        assert db.append_subscription_history([_row()]) == 0
    assert len(stored) == 1
    # The book moves: one more row, stamped with the source's time.
    assert db.append_subscription_history([_row(at="2026-12-23T11:00:00+05:30", total=0.21)]) == 1
    assert [r["source_at"] for r in stored] == ["2026-12-22T17:00:00+05:30", "2026-12-23T11:00:00+05:30"]


def test_history_still_writes_before_the_migration_is_applied(monkeypatch):
    posts = []

    def fake_post(url, json=None, **kwargs):
        posts.append(json)
        if "source_at" in json[0]:
            return _Resp(400, text="Could not find the 'source_at' column of 'subscription_history' in the schema cache")
        return _Resp(201)

    monkeypatch.setattr(db.requests, "get", lambda url, **k: _Resp(200, []))
    monkeypatch.setattr(db.requests, "post", fake_post)
    assert db.append_subscription_history([_row()]) == 1
    assert set(posts[-1][0]) == {"slug", "qib", "nii", "retail", "total"}


def test_an_unreadable_history_table_does_not_stop_the_write(monkeypatch):
    def broken_get(url, **kwargs):
        raise db.requests.ConnectionError("down")

    monkeypatch.setattr(db.requests, "get", broken_get)
    monkeypatch.setattr(db.requests, "post", lambda url, json=None, **k: _Resp(201))
    assert db.append_subscription_history([_row()]) == 1


# --------------------------------------------------------------------------
# Coverage: BSE SME issues from the secondary list
# --------------------------------------------------------------------------
def _listed(name, badge, **extra):
    return {
        "~ipo_name": name,
        "Name": f'<a href="/gmp/x/1/" title="{name}">{name}</a> <span class="badge rounded-pill bg-secondary d-inline ms-2">{badge}</span><span class="badge rounded-pill bg-success d-inline ms-2">O</span>',
        "Price (₹)": "84", "Lot": "1600", "IPO Size": "&#8377;47.47 Cr",
        "Sub": "0.73x",
        "~Srt_Open": "2026-12-22", "~Srt_Close": "2026-12-24",
        "~Srt_BoA_Dt": "2026-12-28", "~Str_Listing": "2026-12-30",
        "~urlrewrite_folder_name": "/gmp/x/1/",
        **extra,
    }


def test_bse_sme_issue_becomes_a_labelled_row():
    row = secondary.normalize(_listed("Maharaja Polyfab", "BSE SME"), today="2026-12-23", hour=12)
    assert row["slug"] == "maharaja-polyfab"
    assert row["board"] == "SME"
    assert row["status"] == "open"
    assert row["source"] == "investorgain"
    assert row["details"]["exchanges"] == ["BSE"]
    assert row["details"]["coverage"]["source"] == "secondary"
    assert row["price_band_high"] == 84.0 and "price_band_low" not in row
    assert row["lot_size"] == 1600
    assert row["issue_size"] == "₹47.47 Cr"
    # SME: the smallest application is two lots.
    assert row["min_investment"] == 2 * 1600 * 84
    assert (row["open_date"], row["close_date"], row["listing_date"]) == ("2026-12-22", "2026-12-24", "2026-12-30")


def test_aggregator_subscription_and_premium_are_never_taken():
    row = secondary.normalize(_listed("Maharaja Polyfab", "BSE SME", GMP="₹<b>12</b>"), today="2026-12-23", hour=12)
    assert not any(key.startswith("subscription") or "gmp" in key for key in row)


def test_only_bse_sme_rows_are_taken():
    assert secondary.normalize(_listed("Sagar Defence Engineering", "IPO")) is None
    assert secondary.normalize(_listed("Eco Fuel Systems India", "NSE SME")) is None
    assert secondary.normalize(_listed("No Badge", "")) is None


def test_a_row_without_dates_is_not_guessed_at():
    assert secondary.normalize(_listed("Dateless Co", "BSE SME", **{"~Srt_Open": "", "~Srt_Close": ""})) is None


def test_an_issue_held_under_another_spelling_is_not_duplicated():
    rows = [_listed("Maharaja Polyfab", "BSE SME"), _listed("Neptune Holidays", "BSE SME")]
    got = secondary.select(rows, {"maharaja-polyfab-limited"}, today="2026-12-23", hour=12)
    assert [r["slug"] for r in got] == ["neptune-holidays"]
    # A different company that merely shares a first word is not "the same".
    got = secondary.select(rows, {"neptune-petrochem-limited"}, today="2026-12-23", hour=12)
    assert [r["slug"] for r in got] == ["maharaja-polyfab", "neptune-holidays"]


def test_coverage_is_idempotent():
    rows = [_listed("Maharaja Polyfab", "BSE SME")] * 2
    first = secondary.select(rows, set(), today="2026-12-23", hour=12)
    assert len(first) == 1
    # Next run: our own earlier row is in the database under the same slug.
    again = secondary.select(rows, set(), today="2026-12-24", hour=12)
    assert [r["slug"] for r in again] == ["maharaja-polyfab"]


def test_fetch_reports_an_outage_as_a_failure_not_as_no_issues(monkeypatch):
    monkeypatch.setattr(secondary, "robots_allows", lambda *a: True)
    monkeypatch.setattr(secondary.time, "sleep", lambda *_: None)

    def down(*a, **k):
        raise secondary.requests.ConnectionError("down")

    monkeypatch.setattr(secondary.requests, "get", down)
    assert secondary.fetch([]) == ([], False)
    monkeypatch.setattr(config, "SECONDARY_SOURCE", "none")
    assert secondary.fetch([]) == ([], True)


def test_fetch_respects_robots(monkeypatch):
    monkeypatch.setattr(config, "SECONDARY_SOURCE", "investorgain")
    monkeypatch.setattr(secondary, "robots_allows", lambda *a: False)

    def never(*a, **k):
        raise AssertionError("must not request a disallowed URL")

    monkeypatch.setattr(secondary.requests, "get", never)
    assert secondary.fetch([]) == ([], False)


# --------------------------------------------------------------------------
# GMP: off by default, sanity-checked, retired from stored rows
# --------------------------------------------------------------------------
def test_gmp_collection_is_off_by_default():
    assert os.environ.get("GMP_SOURCE") is None, "test assumes no override"
    assert config.GMP_SOURCE == "none"


def test_the_issue_price_is_not_a_premium():
    band = {"price_band_low": 404, "price_band_high": 425}
    assert not pipeline.plausible_gmp(425, band)       # Carlsberg, 17 Dec
    assert not pipeline.plausible_gmp(404.0, band)
    assert not pipeline.plausible_gmp(900, band)       # more than the price itself
    assert not pipeline.plausible_gmp(None, band)
    assert pipeline.plausible_gmp(90, band)            # Carlsberg, 16 Dec
    assert pipeline.plausible_gmp(0, band)
    assert pipeline.plausible_gmp(-12, band)
    # The band may only be known from the stored row.
    assert not pipeline.plausible_gmp(98, {}, {"price_band_low": 93, "price_band_high": 98})


def test_an_implausible_premium_never_becomes_an_estimate():
    row = {"slug": "x", "price_band_low": 404, "price_band_high": 425, "lot_size": 35, "board": "Mainboard"}
    pipeline.compute_derived(row, 425, None)
    assert "estimated_listing" not in row
    pipeline.compute_derived(row, 90, None)
    assert row["estimated_listing"] == 515


def test_retiring_gmp_clears_stored_values_but_respects_locks():
    rows = [
        {"slug": "carlsberg-india-limited", "name": "Carlsberg India Limited", "gmp": 425, "estimated_listing": 850, "_clear": ["subscription_emp"]},
        {"slug": "hand-kept", "name": "Hand Kept Limited"},
    ]
    pipeline.retire_gmp(rows)
    existing = {"hand-kept": {"locked": ["gmp"]}}
    payload = {row["slug"]: row for row in db.apply_locks(rows, existing)}
    carlsberg = payload["carlsberg-india-limited"]
    assert carlsberg["gmp"] is None and carlsberg["estimated_listing"] is None and carlsberg["gmp_updated_at"] is None
    assert carlsberg["subscription_emp"] is None  # an earlier _clear survives
    # An editor's lock still wins, and takes its derived columns with it.
    assert not {"gmp", "estimated_listing", "gmp_updated_at"} & set(payload["hand-kept"])


def test_headerless_table_is_no_longer_guessed_at():
    from sources import gmp

    html = "<table><tr><td>Acme Polymers</td><td>274</td><td>12</td></tr></table>"
    # The first numeric cell is the price. With no header naming a GMP
    # column there is nothing to say which cell is the premium.
    assert gmp.parse_gmp_table(html) == {}


# --------------------------------------------------------------------------
# Issue types: debentures and ZCZP instruments are not IPOs
# --------------------------------------------------------------------------
def test_debt_and_zczp_issues_are_not_stored_as_ipos():
    base = {"issueStartDate": "09-Dec-2026", "issueEndDate": "11-Dec-2026", "issuePrice": "Rs.1000", "series": "EQ"}
    assert nse.normalize_list_item({**base, "companyName": "Adani Enterprises Limited", "symbol": "AELNCD4"}) is None
    assert nse.normalize_list_item({**base, "companyName": "Grace Cancer Foundation - ZCZP", "symbol": "GCFZCZP"}) is None
    assert nse.normalize_list_item({**base, "companyName": "Some Finance Limited NCD", "symbol": "SOMEFIN"}) is None


def test_a_bond_is_recognised_by_its_issue_size_when_the_symbol_is_silent():
    # SMCG04, October 2026.
    assert nse.is_debt_issue({"issue_size": "Public Issue of secured, rated, listed, redeemable, non-convertible debentures of face value of Rs.1,000 each"})
    assert nse.is_debt_issue({"issue_size": "Zero Coupon Zero Principal (ZCZP) NPO of Rs. 10 each"})
    assert not nse.is_debt_issue({"issue_size": "Fresh Issue of upto 28,19,200 Equity Shares"})
    assert not nse.is_debt_issue({"issue_size": "Offer of Equity Shares; proceeds repay non-convertible debentures"})
    assert not nse.is_debt_issue({})


def test_ordinary_issues_are_kept_including_lookalike_names():
    base = {"issueStartDate": "22-Dec-2026", "issueEndDate": "24-Dec-2026", "issuePrice": "Rs.93 to Rs.98", "series": "EQ"}
    for name, symbol in (
        ("Sagar Defence Engineering Limited", "SDE"),
        ("Eco Fuel Systems (India) Limited", "ECOFUEL"),
        ("NDR InvIT Trust", "NDRINVIT"),
        ("Zincdale Metals Limited", "ZINCDALE"),   # contains "NCD" mid-symbol
        ("Vancd Labs Limited", "VANCDLABS"),
    ):
        row = nse.normalize_list_item({**base, "companyName": name, "symbol": symbol})
        assert row and row["symbol"] == symbol, name
