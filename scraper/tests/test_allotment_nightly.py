import datetime

import pytest

import allotment_nightly as an

@pytest.fixture(autouse=True)
def _job_switched_on(monkeypatch):
    """The job ships paused; these tests are about what it does when on."""
    monkeypatch.setattr(an, "ENABLED", True)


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
    # Public logs: no character of a PAN, masked or not, and no outcome.
    assert "AAAAA" not in out and "1111" not in out and "BBBBB" not in out
    assert "pan#1 saved" in out
    assert "allotted" not in out


def test_an_account_cannot_queue_more_than_ten_pans():
    entries = [("mallory", f"AAAAA{i:04d}A", f"2026-12-{(i % 28) + 1:02d}") for i in range(500)]
    entries += [("alice", "BBBBB2222B", "2026-12-01"), ("alice", "CCCCC3333C", None)]
    pans, dropped = an.cap_per_account(entries)
    assert dropped == 490
    assert sum(1 for uid, _ in pans if uid == "mallory") == an.MAX_PANS_PER_ACCOUNT
    # Another account is untouched by the first one's excess.
    assert [p for uid, p in pans if uid == "alice"] == ["CCCCC3333C", "BBBBB2222B"]


def test_log_references_carry_no_pan_characters():
    ref = an.Refs()
    assert ref("ABCDE1234F") == "pan#1"
    assert ref("ZZZZZ9999Z") == "pan#2"
    assert ref("ABCDE1234F") == "pan#1"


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
    out = capsys.readouterr().out
    assert "would ask bigshare about a for pan#1" in out
    assert "AAAAA" not in out


# -- MAS and Purva ------------------------------------------------------------


class _Page:
    def __init__(self, text, status=200):
        self.text = text
        self.status_code = status

    def raise_for_status(self):
        if self.status_code >= 400:
            raise an.requests.HTTPError(str(self.status_code))


class _PageSession:
    def __init__(self, pages):
        self.pages = pages

    def get(self, url, **_):
        return _Page(self.pages[url])


MAS_OPT = """
<FONT><b><U>IPO - SHREE SIDDHIVINAYAK GREENTECH INDUSTRIES LIMITED ALLOTMENT STATUS</U></b></FONT>
<form name="form2"><a href="asearch.asp">Search on PAN No </a></form>
<FONT><b><U>IPO - SHREE BALAJEE TAPES AND PACKAGING LIMITED ALLOTMENT STATUS</U></b></FONT>
<form name="form2"><a href="ipo_asearch.asp">Search on PAN No </a></form>
<!-- <FONT><U>IPO - OLD COMPANY LIMITED ALLOTMENT STATUS</U></FONT>
<a href="old_asearch.asp">Search on PAN No</a> -->
"""


def test_registrar_key_knows_mas_and_purva_only_by_name_or_site():
    assert an.registrar_key({"registrar": "Mas Services Limited"}) == "mas"
    assert an.registrar_key({"registrar_url": "https://www.masserv.com/opt.asp"}) == "mas"
    assert an.registrar_key({"registrar": "Purva Sharegistry (India) Pvt Ltd"}) == "purva"
    # Integrated and Cameo ask for a CAPTCHA: not asked.
    assert an.registrar_key({"registrar": "Integrated Registry Management Services"}) is None
    assert an.registrar_key({"registrar": "Cameo Corporate Services Limited"}) is None


def test_mas_directory_lists_open_issues_and_skips_commented_ones():
    session = _PageSession({an.MAS_DIRECTORY: MAS_OPT})
    assert an.mas_directory(session) == [
        {"client_id": "asearch.asp", "name": "SHREE SIDDHIVINAYAK GREENTECH INDUSTRIES LIMITED"},
        {"client_id": "ipo_asearch.asp", "name": "SHREE BALAJEE TAPES AND PACKAGING LIMITED"},
    ]


def test_mas_unknown_pan_is_not_applied():
    page = '<td>"PAN NO. ENTERED BY YOU IS NOT CORRECT. PLEASE CHECK THE PAN NO."</td>'
    assert an.parse_mas(page) == {"state": "none", "rows": [], "via": "MAS"}


def test_mas_counts_when_both_are_named():
    page = "<tr><td>Shares Applied</td><td>4,000</td></tr><tr><td>Shares Allotted</td><td>2000</td></tr>"
    got = an.parse_mas(page)
    assert got["state"] == "allotted"
    assert got["rows"][0]["applied"] == 4000 and got["rows"][0]["allotted"] == 2000


def test_mas_applied_but_not_allotted():
    page = "<td>Shares Applied</td><td>2000</td><td>Shares Allotted</td><td>0</td>"
    assert an.parse_mas(page)["state"] == "applied"


def test_mas_page_it_cannot_read_saves_nothing():
    # MAS's own footer talks about allotment dates: never a count.
    page = "STATUS OF VARIOUS ACTIVITIES 1. Despatch of Allotment Advice : 19/11/2007"
    assert an.parse_mas(page) is None


def test_purva_directory_reads_the_company_list():
    page = ('<select name="company_id" id="company_id" required>'
            '<option value="" selected disabled>Choose a company...</option>'
            '<option value="95" > Mother Agri Food Ltd </option></select>')
    session = _PageSession({an.PURVA_PAGE: page})
    assert an.purva_directory(session) == [{"client_id": "95", "name": "Mother Agri Food Ltd"}]


def test_purva_no_record_is_not_applied_and_odd_pages_save_nothing():
    assert an.parse_purva("<div>No record found. Please re-check your PAN.</div>")["state"] == "none"
    assert an.parse_purva("<h2>IPO Allotment Query</h2>") is None
    got = an.parse_purva("<td>Applied</td><td>300</td><td>Allotted</td><td>0</td>")
    assert got["state"] == "applied"


# --------------------------------------------------------------------------
# The pause switch (23 Dec 2026)
# --------------------------------------------------------------------------
def test_the_job_ships_paused():
    import importlib
    import os

    assert os.environ.get("ALLOTMENT_NIGHTLY") is None, "test assumes no override"
    assert importlib.reload(an).ENABLED is False


def test_paused_means_no_pan_is_read_and_no_registrar_is_asked(monkeypatch, capsys):
    monkeypatch.setattr(an, "ENABLED", False)

    def never(*args, **kwargs):
        raise AssertionError("a paused run must not touch Firestore, Supabase or a registrar")

    monkeypatch.setattr(an, "Firebase", never)
    monkeypatch.setattr(an, "Store", never)
    monkeypatch.setattr(an, "fetch_ipos", never)
    for key in list(an.LOOKUPS):
        monkeypatch.setitem(an.LOOKUPS, key, never)

    assert an.run() == 0
    assert an.run(plan_only=True) == 0
    assert "paused" in capsys.readouterr().out
