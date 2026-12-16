"""close_today.plan: which open issues the 5pm job closes."""

import close_today


def _row(slug, close, status="open", locked=None, allotment=None):
    return {
        "slug": slug,
        "status": status,
        "locked": locked or [],
        "open_date": "2026-12-14",
        "close_date": close,
        "allotment_date": allotment,
        "listing_date": None,
    }


def test_closes_todays_issues_from_five_pm():
    rows = [_row("today", "2026-12-16"), _row("tomorrow", "2026-12-17")]
    assert close_today.plan(rows, "2026-12-16", 17) == [("today", "closed")]


def test_nothing_closes_before_five():
    rows = [_row("today", "2026-12-16")]
    assert close_today.plan(rows, "2026-12-16", 16) == []


def test_a_stuck_issue_moves_to_where_its_dates_say():
    # Closed days ago and allotment already out: not merely 'closed'.
    rows = [_row("old", "2026-12-12", allotment="2026-12-15")]
    assert close_today.plan(rows, "2026-12-16", 17) == [("old", "allotment")]


def test_a_hand_locked_status_is_left_alone():
    rows = [_row("pinned", "2026-12-16", locked=["status"])]
    assert close_today.plan(rows, "2026-12-16", 18) == []


def test_only_open_rows_are_touched():
    rows = [_row("done", "2026-12-16", status="closed")]
    assert close_today.plan(rows, "2026-12-16", 18) == []
