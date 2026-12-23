"""
Error reports from the scraper and from GitHub Actions, into the admin error
log (Firestore error_logs, read on the website at /configuration?tab=errors).

The website's copy of these rules is web/lib/error-log.js, which explains the
collection. In short: one document per kind of error, its id a hash of the
source, the message and where it happened with numbers blanked out, so the
same failure every half hour is one entry whose `count` goes up. Personal
data (PANs, email addresses, long numbers, tokens) is masked before sending.

Written with the service account (FIREBASE_SERVICE_ACCOUNT), the same one
notify.py uses. Without it nothing is sent and nothing fails: a report is a
convenience, never a reason for a run to stop.

    report("news_images", "Cloudflare refused", detail, level="warning")

    @guard("notify")              # an uncaught exception is reported, then
    def main(): ...               # raised again so the run still fails

    python error_log.py action-failed   # from a workflow's `if: failure()` step
"""

import functools
import hashlib
import os
import re
import sys
import traceback


LIMITS = {"message": 500, "where": 300, "detail": 4000, "version": 60}

_sent = set()
_firebase = None


def scrub(text):
    """Replace anything that could identify a person."""
    text = str(text if text is not None else "")
    text = re.sub(r"eyJ[\w-]{8,}\.[\w-]{8,}\.[\w-]{8,}", "[token]", text)
    text = re.sub(r"Bearer\s+[\w.~+/=-]+", "Bearer [hidden]", text, flags=re.I)
    text = re.sub(
        r"\b(key|token|apikey|api_key|access_token|secret|password|pan)=([^&\s\"'<>]+)",
        r"\1=[hidden]",
        text,
        flags=re.I,
    )
    text = re.sub(r"[\w.+-]+@[\w-]+(\.[\w-]+)+", "[email]", text)
    # Not \b: "_" is a word character, so \b never fires inside
    # "some-slug_ABCDE1234F" — which is exactly how an allotment document is
    # named, and the one place a PAN is most likely to turn up in an error.
    text = re.sub(
        r"(?<![A-Za-z0-9])[A-Z]{5}[0-9]{4}[A-Z](?![A-Za-z0-9])", "[PAN]", text, flags=re.I
    )
    text = re.sub(r"\busers/[A-Za-z0-9_-]{6,}", "users/[uid]", text)
    text = re.sub(r"(?<!\d)(?:\+?91[\s-]?)?[6-9]\d{4}[\s-]?\d{5}(?!\d)", "[phone]", text)
    text = re.sub(r"\b\d{10,}\b", "[number]", text)
    return text


def clip(text, limit):
    value = scrub(text).strip()
    return value if len(value) <= limit else value[: limit - 1] + "…"


def log_id(source, message, where):
    """Same failure, same id. Numbers do not make it a different failure."""
    shape = f"{source}|{message}|{where}".lower()
    shape = re.sub(r"[0-9a-f]{8,}", "#", shape)
    shape = re.sub(r"\d+", "#", shape)
    return f"{source}-{hashlib.sha256(shape.encode()).hexdigest()[:16]}"


def commit_body(project, source, level, message, where, detail, version):
    """The Firestore commit that adds one to an entry, creating it if new."""
    fields = {
        "source": source,
        "level": "warning" if level == "warning" else "error",
        "message": clip(message, LIMITS["message"]) or "Unknown error",
        "where": clip(where, LIMITS["where"]),
        "detail": clip(detail, LIMITS["detail"]),
        "version": clip(version, LIMITS["version"]),
    }
    doc_id = log_id(source, fields["message"], fields["where"])
    encoded = {name: {"stringValue": value} for name, value in fields.items()}
    encoded["resolved"] = {"booleanValue": False}
    return doc_id, {
        "writes": [
            {
                "update": {
                    "name": f"projects/{project}/databases/(default)/documents/error_logs/{doc_id}",
                    "fields": encoded,
                },
                "updateMask": {"fieldPaths": list(encoded)},
                "updateTransforms": [
                    {"fieldPath": "count", "increment": {"integerValue": "1"}},
                    {"fieldPath": "lastAt", "setToServerValue": "REQUEST_TIME"},
                ],
            }
        ]
    }


def _client():
    global _firebase
    if _firebase is None:
        try:
            from push import Firebase

            _firebase = Firebase()
        except Exception:  # noqa: BLE001 - no reporting is better than a crash
            _firebase = False
    return _firebase or None


def _version():
    sha = os.environ.get("GITHUB_SHA", "")
    return sha[:7]


def report(where, message, detail="", level="error", source="backend", client=None):
    """Send one report. Returns True when Firestore took it. Never raises."""
    try:
        if client is None and os.environ.get("PYTEST_CURRENT_TEST"):
            return False  # tests never write to the real log
        firebase = client or _client()
        if not firebase or not firebase.configured:
            return False
        doc_id, body = commit_body(
            firebase.project_id, source, level, message, where, detail, _version()
        )
        if doc_id in _sent:
            return False
        _sent.add(doc_id)
        response = firebase._session.post(
            f"{firebase._documents}:commit",
            json=body,
            headers=firebase._headers(),
            timeout=15,
        )
        if response.status_code != 200:
            print(f"error-log: Firestore said {response.status_code}: {response.text[:200]}")
            return False
        return True
    except Exception as exc:  # noqa: BLE001 - reporting must never fail a run
        print(f"error-log: could not send ({type(exc).__name__}: {str(exc)[:160]})")
        return False


def report_exception(where, exc, level="error"):
    """Report an exception with its traceback."""
    return report(
        where,
        f"{type(exc).__name__}: {exc}",
        "".join(traceback.format_exception(type(exc), exc, exc.__traceback__)),
        level=level,
    )


def guard(where):
    """Decorator: report an uncaught exception, then let it propagate."""

    def wrap(fn):
        @functools.wraps(fn)
        def inner(*args, **kwargs):
            try:
                return fn(*args, **kwargs)
            except SystemExit:
                raise
            except Exception as exc:
                report_exception(where, exc)
                raise

        return inner

    return wrap


def action_failed(env=None):
    """Called by a workflow's last step when an earlier step failed."""
    env = env if env is not None else os.environ
    workflow = env.get("GITHUB_WORKFLOW", "workflow")
    job = env.get("GITHUB_JOB", "")
    server = env.get("GITHUB_SERVER_URL", "https://github.com")
    repo = env.get("GITHUB_REPOSITORY", "")
    run_id = env.get("GITHUB_RUN_ID", "")
    event = env.get("GITHUB_EVENT_NAME", "")
    link = f"{server}/{repo}/actions/runs/{run_id}" if repo and run_id else ""
    detail = "\n".join(
        line
        for line in (
            f"Workflow: {workflow}",
            f"Job: {job}" if job else "",
            f"Triggered by: {event}" if event else "",
            f"Run: {link}" if link else "",
        )
        if line
    )
    return report(
        f"{workflow}{' / ' + job if job else ''}",
        f"GitHub Actions: {workflow} failed",
        detail,
        source="action",
    )


if __name__ == "__main__":
    if sys.argv[1:2] == ["action-failed"]:
        sent = action_failed()
        print("error-log: failure reported" if sent else "error-log: failure not reported")
    else:
        print(__doc__)
    sys.exit(0)
