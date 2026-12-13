import datetime

import pytest

import allotment_nightly as an

TODAY = datetime.date(2026, 12, 14)


def ipo(slug, allot, registrar="Bigshare Services Pvt Ltd", **extra):
    return {"slug": slug, "name": f"{slug} limited", "allotment_date": allot,
            "registrar": registrar, **extra}


# -- which IPOs ----------------------------------------------------------------


def test_due_takes_allotments_already_out_within_the_week():
    rows = [
        ipo("today", "2026-12-14"),            # not out yet at 1 AM
        ipo("yesterday", "2026-12-13"),
        ipo("week", "2026-12-07"),
        ipo("old", "2026-12-06"),
        ipo("future", "2026-12-16"),
        ipo("nodate", None),
        ipo("mufg", "2026-12-13", registrar="MUFG Intime India"),
        ipo("maash", "2026-12-12", registrar="Maashitla Securities"),
    ]
    got = {r["slug"]: r["registrar_key"] for r in an.due(rows, TODAY)}
    assert got == {"yesterday": "bigshare", "week": "bigshare", "maash": "maashitla"}


def test_registrar_key_reads_the_url_too():
    assert an.registrar_key({"registrar_url": "https://ipo.bigshareonline.com"}) == "bigshare"
    assert an.registrar_key({"registrar": "KFin Technologies"}) is None


# -- Bigshare answers ------------------------------------------------------------


def test_bigshare_allotted():
    got = an.parse_bigshare({"d": {"Status": "OK", "APPLICATION_NO": "123",
                                   "Name": "SOMEONE", "APPLIED": "1,200", "ALLOTED": "600"}})
    assert got["state"] == "allotted" and got["via"] == "Bigshare"
    assert got["rows"] == [{"name": None, "application": "123", "applied": 1200,
                            "allotted": 600, "category": None}]


def test_bigshare_applied_not_allotted():
    got = an.parse_bigshare({"d": {"Status": "OK", "APPLIED": "600", "ALLOTED": "0"}})
    assert got["state"] == "applied"


def test_bigshare_several_applications_use_records():
    got = an.parse_bigshare({"d": {"Status": "OK", "MatchCount": 2, "APPLIED": "600",
                                   "ALLOTED": "0", "Records": [
                                       {"APPLICATION_NO": "1", "APPLIED": "600", "ALLOTED": "0"},
                                       {"APPLICATION_NO": "2", "APPLIED": "600", "ALLOTED": "600"}]}})
    assert got["state"] == "allotted" and len(got["rows"]) == 2


def test_bigshare_not_found_is_none():
    assert an.parse_bigshare({"d": {"Status": "NOTFOUND"}})["state"] == "none"


@pytest.mark.parametrize("status", ["RATELIMIT", "WARMING"])
def test_bigshare_busy_raises(status):
    with pytest.raises(an.Limited):
        an.parse_bigshare({"d": {"Status": status, "Message": "wait"}})


def test_bigshare_bad_input_is_no_answer():
    assert an.parse_bigshare({"d": {"Status": "OK", "DPID": "Please Enter Valid Pan No"}}) is None
    assert an.parse_bigshare({"d": {"Status": "INVALID"}}) is None


def test_applicant_name_is_never_kept():
    got = an.parse_bigshare({"d": {"Status": "OK", "Name": "A PERSON", "APPLIED": "1", "ALLOTED": "1"}})
    assert all(r["name"] is None for r in got["rows"])


# -- Maashitla answers -----------------------------------------------------------


def test_maashitla_answers():
    assert an.parse_maashitla(404, None)["state"] == "none"
    assert an.parse_maashitla(200, {"name": None})["state"] == "none"
    got = an.parse_maashitla(200, {"name": "X", "shares_applied": "2000", "shares_allotted": "2000"})
    assert got["state"] == "allotted" and got["via"] == "Maashitla"
    assert an.parse_maashitla(200, {"name": "X", "shares_applied": "2000",
                                    "shares_allotted": "0"})["state"] == "applied"


# -- what gets asked ------------------------------------------------------------


def test_plan_skips_final_answers_and_issues_without_an_id():
    issues = [dict(ipo("a", "2026-12-13"), registrar_key="bigshare"),
              dict(ipo("b", "2026-12-13"), registrar_key="bigshare")]
    ids = {"a": "612"}
    pans = [("u1", "AAAAA1111A"), ("u1", "BBBBB2222B"), ("u2", "CCCCC3333C")]
    stored = {"u1": {"a_AAAAA1111A": {"state": "allotted"},
                     "a_BBBBB2222B": {"state": "none"}}}
    work = an.plan_work(issues, ids, pans, stored)
    assert [(w[0]["slug"], w[3]) for w in work] == [("a", "BBBBB2222B"), ("a", "CCCCC3333C")]


def test_mask_never_shows_the_middle():
    assert an.mask("ABCDE1234F") == "ABCDE****F"
    assert an.mask("short") == "****"


# -- Firestore ------------------------------------------------------------------


class FakeResponse:
    def __init__(self, status=200, body=None):
        self.status_code = status
        self._body = body

    def json(self):
        return self._body

    def raise_for_status(self):
        if self.status_code >= 400:
            raise RuntimeError(self.status_code)


class FakeSession:
    def __init__(self, responses=None):
        self.calls = []
        self.responses = list(responses or [])

    def post(self, url, **kw):
        self.calls.append(("POST", url, kw))
        return self.responses.pop(0) if self.responses else FakeResponse(200, {})

    def get(self, url, **kw):
        self.calls.append(("GET", url, kw))
        return self.responses.pop(0) if self.responses else FakeResponse(200, {})


class FakeFirebase:
    configured = True
    _documents = "https://firestore.googleapis.com/v1/projects/p/databases/(default)/documents"

    def __init__(self, session):
        self._session = session

    def _headers(self):
        return {}


def doc(path, fields):
    return {"document": {"name": f"projects/p/databases/(default)/documents/{path}",
                         "fields": fields}}


def test_nightly_pans_only_takes_switched_on_pans():
    session = FakeSession([FakeResponse(200, [
        doc("users/u1/pans/AAAAA1111A", {"value": {"stringValue": "AAAAA1111A"},
                                         "nightly": {"booleanValue": True}}),
        doc("users/u1/pans/BBBBB2222B", {"value": {"stringValue": "BBBBB2222B"}}),
        doc("users/u2/pans/CCCCC3333C", {"value": {"stringValue": "CCCCC3333C"},
                                         "nightly": {"booleanValue": False}}),
        doc("other/x/pans/DDDDD4444D", {"value": {"stringValue": "DDDDD4444D"},
                                        "nightly": {"booleanValue": True}}),
        {"readTime": "x"},
    ])])
    assert an.Store(FakeFirebase(session)).nightly_pans() == [("u1", "AAAAA1111A")]


def test_save_writes_only_its_fields_and_server_time():
    session = FakeSession()
    an.Store(FakeFirebase(session)).save(
        "u1", "acme", "AAAAA1111A", {"state": "none", "rows": [], "via": "Bigshare", "at": 1})
    method, url, kw = session.calls[0]
    assert url.endswith("/databases/(default)/documents:commit")
    write = kw["json"]["writes"][0]
    assert write["update"]["name"] == "projects/p/databases/(default)/documents/users/u1/allotments/acme_AAAAA1111A"
    assert write["updateMask"] == {"fieldPaths": ["pan", "slug", "result"]}
    assert write["updateTransforms"] == [{"fieldPath": "updatedAt", "setToServerValue": "REQUEST_TIME"}]
    result = write["update"]["fields"]["result"]["mapValue"]["fields"]
    assert set(result) == {"state", "rows", "via", "at"}


# -- the run ------------------------------------------------------------------


def test_run_stops_a_registrar_when_it_is_busy(monkeypatch, capsys):
    issues = [dict(ipo("a", "2026-12-13"), details={"handoff": {"registrar": "bigshare", "id": "612"}})]
    monkeypatch.setattr(an, "fetch_ipos", lambda: issues)
    monkeypatch.setattr(an, "today_ist", lambda now=None: TODAY)
    monkeypatch.setattr(an, "Firebase", lambda: FakeFirebase(FakeSession()))

    pans = [("u1", "AAAAA1111A"), ("u1", "BBBBB2222B"), ("u2", "CCCCC3333C")]
    saved = []

    class FakeStore:
        def __init__(self, fb):
            pass

        def nightly_pans(self):
            return pans

        def stored(self, uid):
            return {}

        def save(self, uid, slug, pan, result):
            saved.append((uid, slug, pan, result["state"]))

    calls = []

    def lookup(session, cid, pan):
        calls.append(pan)
        if len(calls) == 2:
            raise an.Limited("RATELIMIT")
        return an.summarise([{"applied": 10, "allotted": 10}], "Bigshare")

    monkeypatch.setattr(an, "Store", FakeStore)
    monkeypatch.setitem(an.LOOKUPS, "bigshare", lookup)
    an.run(sleep=lambda s: None)

    assert calls == ["AAAAA1111A", "BBBBB2222B"]          # third never asked
    assert saved == [("u1", "a", "AAAAA1111A", "allotted")]
    out = capsys.readouterr().out
    assert "AAAAA1111A" not in out and "AAAAA****A" in out   # logs are masked


def test_plan_mode_sends_nothing(monkeypatch, capsys):
    issues = [dict(ipo("a", "2026-12-13"), details={"handoff": {"registrar": "bigshare", "id": "612"}})]
    monkeypatch.setattr(an, "fetch_ipos", lambda: issues)
    monkeypatch.setattr(an, "today_ist", lambda now=None: TODAY)
    monkeypatch.setattr(an, "Firebase", lambda: FakeFirebase(FakeSession()))

    class FakeStore:
        def __init__(self, fb):
            pass

        def nightly_pans(self):
            return [("u1", "AAAAA1111A")]

        def stored(self, uid):
            return {}

        def save(self, *a):
            raise AssertionError("plan mode must not save")

    monkeypatch.setattr(an, "Store", FakeStore)
    monkeypatch.setitem(an.LOOKUPS, "bigshare", lambda *a: (_ for _ in ()).throw(AssertionError("sent")))
    an.run(plan_only=True)
    assert "would ask bigshare about a for AAAAA****A" in capsys.readouterr().out
