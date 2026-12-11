"""The sending pass: duplicates, retries, dead tokens, preferences.

The store and Firebase here are in-memory fakes with the same contract as
notify_store.Store and push.Firebase — including the (event_key, device_id)
uniqueness the real table enforces — so these tests exercise exactly the
claiming logic that keeps a device from hearing the same thing twice.
"""

import datetime
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import notify  # noqa: E402
import push  # noqa: E402

IST = datetime.timezone(datetime.timedelta(hours=5, minutes=30))
NOW = datetime.datetime(2026, 12, 9, 9, 7, tzinfo=IST)

OPENING = {
    "slug": "abc-limited",
    "name": "ABC Limited",
    "short_name": "ABC",
    "status": "open",
    "price_band_low": 95,
    "price_band_high": 100,
    "open_date": "2026-12-09",
    "close_date": "2026-12-11",
    "created_at": "2026-11-20T00:00:00Z",
}
KEY = "abc-limited:ipo_open:2026-12-09"


class FakeStore:
    def __init__(self, ipos):
        self._ipos = ipos
        self.events = {}
        self.rows = {}  # (event_key, device_id) -> row
        self._next = 1
        self.expired = 0

    def ipos(self):
        return self._ipos

    def ensure_event(self, row):
        self.events.setdefault(row["event_key"], {**row, "status": "sending"})
        return self.events[row["event_key"]]

    def deliveries(self, key):
        return {d: r for (k, d), r in self.rows.items() if k == key}

    def claim_new(self, key, devices):
        won = {}
        for device in devices:
            if (key, device["id"]) in self.rows:  # the unique constraint
                continue
            row = {"id": self._next, "device_id": device["id"], "status": "sending", "attempts": 1}
            self._next += 1
            self.rows[(key, device["id"])] = row
            won[device["id"]] = row
        return won

    def claim_retry(self, row):
        if row["status"] != "failed":
            return None
        row.update(status="sending", attempts=row["attempts"] + 1)
        return row

    def finish(self, row_id, status, error=None):
        for row in self.rows.values():
            if row["id"] == row_id:
                row.update(status=status, error=error)

    def close_event(self, key, recipients, delivered, failed, error=None):
        status = "sent" if delivered or not failed else "failed"
        self.events[key].update(
            status=status, recipients=recipients, delivered=delivered, failed=failed,
        )
        if status == "sent" and not self.events[key].get("sent_at"):
            self.events[key]["sent_at"] = "2026-12-09T03:37:00+00:00"  # like the real store

    def history(self):
        return [
            {"event_key": k, "status": e["status"], "event_date": e["event_date"],
             "sent_at": e.get("sent_at")}
            for k, e in self.events.items()
        ]

    def delete_events(self, keys):
        for key in keys:
            self.events.pop(key, None)
            for pair in [p for p in self.rows if p[0] == key]:
                del self.rows[pair]

    def expire_stale(self, now=None):
        for row in self.rows.values():
            if row["status"] == "sending":
                row["status"] = "unknown"
                self.expired += 1


class FakeFirebase:
    configured = True

    def __init__(self, devices, accounts=None, outcomes=None):
        self._devices = devices
        self._accounts = accounts or {}
        self.outcomes = outcomes or {}  # device id -> list of outcomes to return
        self.sent = []  # (device id, title, body)
        self.removed = []

    def devices(self):
        return [dict(d) for d in self._devices]

    def user_settings(self, uids):
        return {u: s for u, s in self._accounts.items() if u in uids}

    def send(self, device, title, body, data, ttl_seconds, collapse_key):
        queue = self.outcomes.get(device["id"])
        outcome = queue.pop(0) if queue else "sent"
        if outcome == "sent":
            self.sent.append((device["id"], title, body))
        return push.SendResult(outcome, "" if outcome == "sent" else outcome)

    def remove_device(self, device):
        self.removed.append(device["id"])
        return True


def device(id_, **fields):
    base = {
        "id": id_,
        "token": f"token-{id_}",
        "platform": "android",
        "enabled": True,
        "prefs": {},
        "uid": None,
        "locale": "en",
        "update_time": "2026-12-01T00:00:00Z",
    }
    base.update(fields)
    return base


def silent(*_):
    pass


def test_browsers_are_skipped_only_the_apps_get_alerts():
    store = FakeStore([OPENING])
    fb = FakeFirebase(
        [device("phone"), device("iphone", platform="ios"), device("chrome", platform="web")]
    )
    notify.run(store, fb, NOW, out=silent)
    assert sorted(d for d, _, _ in fb.sent) == ["iphone", "phone"]
    assert ("abc-limited:ipo_open:2026-12-09", "chrome") not in store.rows
    assert notify.send_test(fb, "chrome", out=silent) is False


def test_the_log_tells_this_runs_sends_from_the_running_total():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a"), device("b")])
    first, second = [], []
    notify.run(store, fb, NOW, out=first.append)
    notify.run(store, fb, NOW.replace(hour=11), out=second.append)
    assert f"notify: {KEY} — 2 sent now, 2/2 delivered in all." in first
    assert f"notify: {KEY} — 0 sent now, 2/2 delivered in all." in second


def test_sends_once_and_never_again_on_repeated_runs():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a"), device("b")])
    notify.run(store, fb, NOW, out=silent)
    notify.run(store, fb, NOW, out=silent)
    notify.run(store, fb, NOW.replace(hour=11), out=silent)
    assert sorted(d for d, _, _ in fb.sent) == ["a", "b"]
    assert store.events[KEY]["status"] == "sent"


def test_overlapping_runs_cannot_both_claim_a_device():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")])
    first = store.claim_new(KEY, [device("a")])
    second = store.claim_new(KEY, [device("a")])
    assert list(first) == ["a"] and second == {}


def test_master_switch_and_individual_switches():
    store = FakeStore([OPENING])
    fb = FakeFirebase(
        [
            device("off", enabled=False),
            device("no-open", prefs={"ipo_open": False}),
            device("yes", prefs={"ipo_open": True, "listing": False}),
        ]
    )
    notify.run(store, fb, NOW, out=silent)
    assert [d for d, _, _ in fb.sent] == ["yes"]


def test_account_settings_win_over_the_device_copy():
    store = FakeStore([OPENING])
    fb = FakeFirebase(
        [device("phone", uid="u1", enabled=True), device("laptop", uid="u1", enabled=True)],
        accounts={"u1": {"enabled": False, "prefs": {}}},
    )
    notify.run(store, fb, NOW, out=silent)
    assert fb.sent == []


def test_every_device_of_a_user_gets_it_but_one_token_only_once():
    store = FakeStore([OPENING])
    fb = FakeFirebase(
        [
            device("phone", uid="u1"),
            device("laptop", uid="u1"),
            # Same browser, re-registered after its storage was cleared.
            device("laptop-again", uid="u1", token="token-laptop",
                   update_time="2026-12-05T00:00:00Z"),
        ]
    )
    notify.run(store, fb, NOW, out=silent)
    assert sorted(d for d, _, _ in fb.sent) == ["laptop-again", "phone"]


def test_temporary_failure_is_retried_on_a_later_run_with_a_limit():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")], outcomes={"a": ["retry", "retry", "retry", "sent"]})
    for hour in (9, 11, 13, 15):
        notify.run(store, fb, NOW.replace(hour=hour), out=silent)
    row = store.rows[(KEY, "a")]
    # Three attempts, then it stops: a fourth would have succeeded but the
    # policy is limited by design.
    assert row["attempts"] == 3 and row["status"] == "failed"
    assert fb.sent == []


def test_retry_succeeds_without_a_duplicate():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")], outcomes={"a": ["retry", "sent"]})
    notify.run(store, fb, NOW, out=silent)
    notify.run(store, fb, NOW.replace(hour=11), out=silent)
    notify.run(store, fb, NOW.replace(hour=13), out=silent)
    assert [d for d, _, _ in fb.sent] == ["a"]
    assert store.rows[(KEY, "a")]["status"] == "sent"


def test_dead_token_is_removed_and_not_retried():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")], outcomes={"a": ["invalid_token"]})
    notify.run(store, fb, NOW, out=silent)
    notify.run(store, fb, NOW.replace(hour=11), out=silent)
    assert fb.removed == ["a"]
    assert store.rows[(KEY, "a")]["status"] == "invalid_token"


def test_permanent_rejection_is_not_retried():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")], outcomes={"a": ["rejected", "sent"]})
    notify.run(store, fb, NOW, out=silent)
    notify.run(store, fb, NOW.replace(hour=11), out=silent)
    assert fb.sent == []


def test_a_crashed_run_is_never_resent():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")])
    # A previous run claimed the device and died before recording a result.
    store.ensure_event({"event_key": KEY})
    store.claim_new(KEY, [device("a")])
    notify.run(store, fb, NOW, out=silent)
    assert fb.sent == []
    assert store.rows[(KEY, "a")]["status"] == "unknown"


def test_a_resumed_run_reaches_devices_the_crashed_one_had_not():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a"), device("b")])
    store.ensure_event({"event_key": KEY})
    store.claim_new(KEY, [device("a")])  # died after claiming only "a"
    notify.run(store, fb, NOW, out=silent)
    assert [d for d, _, _ in fb.sent] == ["b"]


def test_devices_registered_after_the_event_went_out_do_not_get_it():
    store = FakeStore([OPENING])
    notify.run(store, FakeFirebase([device("a")]), NOW, out=silent)
    late = FakeFirebase([device("a"), device("late")])
    notify.run(store, late, NOW.replace(hour=12), out=silent)
    assert late.sent == []


def test_several_events_of_one_type_become_one_push():
    other = dict(OPENING, slug="xyz-limited", name="XYZ Limited", short_name="XYZ")
    third = dict(OPENING, slug="pqr-limited", name="PQR Limited", short_name="PQR",
                 open_date="2026-12-08", close_date="2026-12-09")
    store = FakeStore([OPENING, other, third])
    fb = FakeFirebase([device("a")])
    notify.run(store, fb, NOW, out=silent)
    # Two openings in one push, the closing in its own.
    assert sorted(t for _, t, _ in fb.sent) == ["2 IPOs open today", "PQR IPO closes today"]
    opening = next(b for _, t, b in fb.sent if t == "2 IPOs open today")
    assert opening == "ABC and XYZ. Bidding has started."
    # Each event still has its own delivery row, all marked sent.
    assert all(r["status"] == "sent" for r in store.rows.values()) and len(store.rows) == 3
    # And a second run sends nothing.
    notify.run(store, fb, NOW.replace(hour=11), out=silent)
    assert len(fb.sent) == 2


def test_hindi_devices_get_hindi():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a", locale="hi")])
    notify.run(store, fb, NOW, out=silent)
    assert fb.sent[0][1] == "ABC IPO आज खुल गया"


def test_dry_run_writes_and_sends_nothing():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")])
    lines = []
    notify.run(store, fb, NOW, dry_run=True, out=lines.append)
    assert fb.sent == [] and store.events == {} and store.rows == {}
    assert any(KEY in line for line in lines)


def test_unconfigured_or_quiet_hours_do_nothing():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")])
    fb.configured = False
    notify.run(store, fb, NOW, out=silent)
    fb.configured = True
    notify.run(store, fb, NOW.replace(hour=23), out=silent)
    assert fb.sent == [] and store.events == {}


# -- FCM response handling ------------------------------------------------------


class Resp:
    def __init__(self, status, body=None):
        self.status_code = status
        self._body = body or {}

    def json(self):
        return self._body


def fcm_error(status, code):
    return Resp(status, {"error": {"status": "x", "details": [
        {"@type": "type.googleapis.com/google.firebase.fcm.v1.FcmError", "errorCode": code}
    ]}})


def test_classify():
    assert push.classify(Resp(200)).outcome == "sent"
    assert push.classify(fcm_error(404, "UNREGISTERED")).outcome == "invalid_token"
    assert push.classify(fcm_error(403, "SENDER_ID_MISMATCH")).outcome == "invalid_token"
    assert push.classify(fcm_error(503, "UNAVAILABLE")).outcome == "retry"
    assert push.classify(fcm_error(429, "QUOTA_EXCEEDED")).outcome == "retry"
    assert push.classify(fcm_error(400, "INVALID_ARGUMENT")).outcome == "rejected"


def test_web_gets_data_only_and_apps_get_a_notification():
    web = push.build_message(device("w", platform="web"), "T", "B", {"url": "/x"}, 600, "k")
    assert "notification" not in web and web["data"]["title"] == "T"
    assert web["webpush"]["headers"]["TTL"] == "600"
    app = push.build_message(device("p", platform="android"), "T", "B", {"url": "/x"}, 600, "k")
    assert app["notification"] == {"title": "T", "body": "B"}
    assert app["android"]["notification"]["channel_id"] == "ipo_alerts"
    assert app["data"]["url"] == "/x"


def test_firestore_values_decode():
    fields = {
        "token": {"stringValue": "t"},
        "enabled": {"booleanValue": True},
        "uid": {"nullValue": None},
        "prefs": {"mapValue": {"fields": {"listing": {"booleanValue": False}}}},
    }
    assert push.decode_fields(fields) == {
        "token": "t", "enabled": True, "uid": None, "prefs": {"listing": False}
    }


def test_history_keeps_15_and_never_deletes_an_alert_still_due():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")])
    # 20 old alerts from November, already sent.
    for i in range(20):
        store.events[f"old-{i}:ipo_open:2026-11-{i + 1:02d}"] = {
            "status": "sent", "event_date": f"2026-11-{i + 1:02d}",
            "sent_at": f"2026-11-{i + 1:02d}T05:00:00+00:00",
        }
    out = []
    notify.run(store, fb, NOW, out=out.append)
    # Pruning runs first: 20 old ones become 15, then today's is added.
    assert "notify: history — removed 5 old alert(s)." in out
    assert KEY in store.events and store.events[KEY]["status"] == "sent"
    # The next run prunes to 15 again, today's alert among them, and does
    # not send it a second time. (That a still-due alert is never deleted
    # even outside the newest 15 is tested in test_notify_rules.py.)
    notify.run(store, fb, NOW.replace(hour=11), out=silent)
    assert KEY in store.events and len(store.events) == 15
    assert [d for d, _, _ in fb.sent] == ["a"]



def test_an_ipo_the_admin_hid_gets_no_alert():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")])
    fb.hidden_ipo_slugs = lambda: {OPENING["slug"]}
    notify.run(store, fb, NOW, out=silent)
    assert fb.sent == []


def test_an_unreadable_hidden_list_still_sends():
    store = FakeStore([OPENING])
    fb = FakeFirebase([device("a")])

    def broken():
        raise RuntimeError("firestore down")

    fb.hidden_ipo_slugs = broken
    log = []
    notify.run(store, fb, NOW, out=log.append)
    assert [d for d, _, _ in fb.sent] == ["a"]
    assert any("could not read hidden IPOs" in line for line in log)
