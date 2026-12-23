import pytest

import error_log


class FakeResponse:
    def __init__(self, status=200, text="{}"):
        self.status_code = status
        self.text = text


class FakeSession:
    def __init__(self, status=200):
        self.calls = []
        self.status = status

    def post(self, url, json=None, headers=None, timeout=None):
        self.calls.append((url, json))
        return FakeResponse(self.status)


class FakeFirebase:
    configured = True
    project_id = "demo-project"

    def __init__(self, status=200):
        self._session = FakeSession(status)
        self._documents = "https://firestore.example/v1/projects/demo-project/databases/(default)/documents"

    def _headers(self):
        return {"Authorization": "Bearer test"}


@pytest.fixture(autouse=True)
def fresh_dedupe():
    error_log._sent.clear()
    yield
    error_log._sent.clear()


def test_scrub_masks_personal_data():
    text = (
        "PAN ABCDE1234F failed for user@example.com, phone 9876543210, "
        "url https://x.test/?key=SECRET123&slug=a Bearer abc.def-ghi"
    )
    out = error_log.scrub(text)
    assert "ABCDE1234F" not in out and "[PAN]" in out
    assert "user@example.com" not in out and "[email]" in out
    assert "9876543210" not in out and "[phone]" in out
    assert "[number]" in error_log.scrub("application 123456789012 not found")
    assert "SECRET123" not in out and "key=[hidden]" in out
    assert "abc.def-ghi" not in out and "Bearer [hidden]" in out
    assert "slug=a" in out


def test_same_failure_with_different_numbers_is_one_entry():
    a = error_log.log_id("backend", "Timeout after 30s on page 4", "scrape")
    b = error_log.log_id("backend", "Timeout after 45s on page 9", "scrape")
    c = error_log.log_id("backend", "Connection refused", "scrape")
    assert a == b
    assert a != c
    assert a.startswith("backend-") and len(a) == len("backend-") + 16


def test_commit_body_increments_count_and_stamps_server_time():
    doc_id, body = error_log.commit_body(
        "demo", "backend", "error", "x" * 900, "scrape", "detail", "abc1234"
    )
    write = body["writes"][0]
    fields = write["update"]["fields"]
    assert write["update"]["name"].endswith(f"/error_logs/{doc_id}")
    assert len(fields["message"]["stringValue"]) == error_log.LIMITS["message"]
    assert fields["resolved"] == {"booleanValue": False}
    assert set(write["updateMask"]["fieldPaths"]) == set(fields)
    transforms = {t["fieldPath"]: t for t in write["updateTransforms"]}
    assert transforms["count"]["increment"] == {"integerValue": "1"}
    assert transforms["lastAt"]["setToServerValue"] == "REQUEST_TIME"


def test_report_sends_once_per_kind_per_run():
    firebase = FakeFirebase()
    assert error_log.report("scrape", "KFin unavailable: 503", client=firebase) is True
    assert error_log.report("scrape", "KFin unavailable: 502", client=firebase) is False
    assert len(firebase._session.calls) == 1
    url, body = firebase._session.calls[0]
    assert url.endswith("documents:commit")
    assert body["writes"][0]["update"]["fields"]["source"]["stringValue"] == "backend"


def test_report_never_raises_and_says_why_it_failed(capsys):
    firebase = FakeFirebase(status=403)
    assert error_log.report("scrape", "boom", client=firebase) is False
    assert "403" in capsys.readouterr().out


def test_report_is_off_in_tests_without_an_explicit_client():
    assert error_log.report("scrape", "should not leave the machine") is False


def test_guard_reports_and_reraises(monkeypatch):
    seen = []
    monkeypatch.setattr(error_log, "report", lambda *a, **k: seen.append((a, k)) or True)

    @error_log.guard("demo.py")
    def broken():
        raise ValueError("bad input 42")

    with pytest.raises(ValueError):
        broken()
    (args, kwargs), = seen
    assert args[0] == "demo.py"
    assert args[1] == "ValueError: bad input 42"
    assert "Traceback" in args[2]


def test_guard_lets_a_normal_exit_through(monkeypatch):
    monkeypatch.setattr(error_log, "report", lambda *a, **k: pytest.fail("reported an exit"))

    @error_log.guard("demo.py")
    def leave():
        raise SystemExit(1)

    with pytest.raises(SystemExit):
        leave()


def test_action_failed_names_the_workflow_and_links_the_run(monkeypatch):
    seen = []
    monkeypatch.setattr(error_log, "report", lambda *a, **k: seen.append((a, k)) or True)
    env = {
        "GITHUB_WORKFLOW": "scrape",
        "GITHUB_JOB": "scrape",
        "GITHUB_SERVER_URL": "https://github.com",
        "GITHUB_REPOSITORY": "owner/repo",
        "GITHUB_RUN_ID": "123",
        "GITHUB_EVENT_NAME": "schedule",
    }
    assert error_log.action_failed(env) is True
    (args, kwargs), = seen
    assert args[0] == "scrape / scrape"
    assert args[1] == "GitHub Actions: scrape failed"
    assert "https://github.com/owner/repo/actions/runs/123" in args[2]
    assert kwargs["source"] == "action"


def test_a_pan_inside_an_allotment_document_id_is_scrubbed():
    import error_log

    text = error_log.scrub("write failed: users/Xy12abCDef34/allotments/acme-limited_ABCDE1234F")
    assert "ABCDE1234F" not in text and "[PAN]" in text
    assert "Xy12abCDef34" not in text and "users/[uid]" in text
    # Ordinary words that merely contain the shape are left alone.
    assert error_log.scrub("XABCDE1234FX") == "XABCDE1234FX"


def test_phone_numbers_are_scrubbed():
    import error_log

    for raw in ("+91 98765 43210", "9876543210", "91-9876543210", "+919876543210"):
        assert "[phone]" in error_log.scrub(f"callback to {raw} failed"), raw
    # A price or a share count is not a phone number.
    assert error_log.scrub("issue size 12345678 shares at 1250") == "issue size 12345678 shares at 1250"
