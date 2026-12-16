"""
Close today's IPOs at 5pm IST.

Bidding ends on the closing day at about 4:50pm, and the UPI mandate cut-off
is 5pm. The scraper's own ladder already knows this (util.CLOSE_HOUR_IST),
but it only writes a status when it runs, and GitHub hands it a run every
two hours at best. Until then the website and the app kept showing the
issue as Open, with a countdown, to people who could no longer apply.

This job does one thing and no scraping: it reads the issues still marked
'open' whose closing date has come, works their status out from their own
timetable with the same rule the scraper uses, and writes it back. It is
safe to run any number of times — a row it has already closed is no longer
'open', so the next run finds nothing.

Run by .github/workflows/close-at-5pm.yml at 17:02, 17:17 and 17:37 IST.
"""

import datetime
import sys
import time

import requests

import config
import db
import util

# Everything derive_status needs, plus the manual locks.
_COLUMNS = (
    "slug", "status", "locked",
    "open_date", "close_date", "allotment_date", "listing_date",
)


def plan(rows, today, hour):
    """[(slug, new_status)] for the open rows whose timetable says otherwise.

    A row whose status is locked by hand is left alone: the admin panel's
    lock is a promise that automation will not touch that column.
    """
    changes = []
    for row in rows:
        if row.get("status") != "open":
            continue
        if "status" in db.expand_locks(row.get("locked"), row.get("slug")):
            continue
        new = util.derive_status(
            row.get("open_date"),
            row.get("close_date"),
            row.get("listing_date"),
            row.get("allotment_date"),
            today=today,
            hour=hour,
        )
        if new != "open":
            changes.append((row["slug"], new))
    return changes


def fetch_open_due(today):
    """Rows still marked open whose closing date is today or earlier."""
    response = requests.get(
        config.supabase_url("ipos")
        + f"?select={','.join(_COLUMNS)}"
        + f"&status=eq.open&close_date=lte.{today}",
        headers=db._headers(),
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return response.json()


def write(slug, status):
    # Only while still 'open', so a scraper run that moved the row on in the
    # meantime is never wound back.
    response = requests.patch(
        config.supabase_url("ipos")
        + f'?slug=eq.{requests.utils.quote(slug)}&status=eq.open',
        headers=db._headers({"Prefer": "return=minimal"}),
        json={"status": status, "updated_at": util.utc_now()},
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()


def main():
    started = time.monotonic()
    now = datetime.datetime.now(util.IST)
    today = now.date().isoformat()
    if now.hour < util.CLOSE_HOUR_IST:
        # A run GitHub started early, or a manual one: nothing has closed yet.
        print(f"{now:%H:%M} IST is before {util.CLOSE_HOUR_IST}:00; nothing to do.")
        return 0

    try:
        changes = plan(fetch_open_due(today), today, now.hour)
        for slug, status in changes:
            write(slug, status)
            print(f"  {slug}: open -> {status}")
    except requests.RequestException as error:
        print(f"Failed: {error}")
        db.log_run("close-at-5pm", False, message=str(error))
        return 1

    print(f"Closed {len(changes)} IPO(s).")
    db.log_run(
        "close-at-5pm",
        True,
        records=len(changes),
        duration_ms=round((time.monotonic() - started) * 1000),
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
