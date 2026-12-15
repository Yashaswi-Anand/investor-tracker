"""
Send the IPO notifications that are due. Runs after every scrape (see
.github/workflows/scrape.yml), so it needs no server of its own and keeps
working across restarts: all state is in Supabase and Firestore.

    python notify.py                  send what is due now
    python notify.py --dry-run        print what would be sent; write nothing
    python notify.py --test-device ID send one test push to one device only

HOW A RUN AVOIDS DUPLICATES
    1. notify_rules.due_events() lists events due right now (IST, daytime).
    2. Each event gets a row in notification_events — created once, by key.
    3. For each device that wants it, a notification_deliveries row is
       INSERTed before anything is sent. The (event_key, device_id) unique
       constraint means only one run can ever win that insert, so a second
       run, an overlapping run, or a resumed run skips the device.
    4. The outcome is recorded on that row. Temporary failures are retried
       on later runs (at most MAX_ATTEMPTS, and only while the event is still
       due); dead tokens are removed from Firestore; a run that died
       mid-send leaves rows that are marked 'unknown' and never resent.
    Once an event is marked sent, devices registered later do not get it:
    a "closes today" alert should reach the people subscribed this morning,
    not trickle out to every new install through the afternoon.
"""

import argparse
import datetime
import sys

import notify_rules as rules
import util
import error_log
from notify_store import MAX_ATTEMPTS, Store
from push import Firebase


def effective_settings(device, account_settings):
    """A signed-in reader's account settings win over the device copy."""
    uid = device.get("uid")
    if uid and uid in account_settings:
        return account_settings[uid]
    return {"enabled": device.get("enabled"), "prefs": device.get("prefs") or {}}


# Alerts go to the mobile apps only. Browsers that registered while the
# website offered notifications stay in Firestore but are skipped: the
# site no longer has a push handler, so Chrome would show its generic
# "this site has been updated in the background" message instead.
APP_PLATFORMS = frozenset({"android", "ios"})


def app_devices(devices):
    return [d for d in devices if d.get("platform") in APP_PLATFORMS]


def unique_tokens(devices):
    """One device per push token, the most recently updated.

    A browser that cleared its storage registers again under a new device
    id with the same token; sending to both would be a duplicate.
    """
    by_token = {}
    for device in devices:
        current = by_token.get(device["token"])
        if current is None or (device.get("update_time") or "") > (current.get("update_time") or ""):
            by_token[device["token"]] = device
    return list(by_token.values())


def prune_history(store, today, out=print):
    """Keep the alert history to the newest rules.HISTORY_KEEP, deleting
    only events that can no longer be due. A failure here never stops
    alerts from going out."""
    try:
        doomed = rules.history_to_delete(store.history(), today)
        if doomed:
            store.delete_events(doomed)
            out(f"notify: history — removed {len(doomed)} old alert(s).")
    except Exception as error:  # noqa: BLE001 — pruning is housekeeping
        out(f"notify: history cleanup skipped ({error}).")


def hidden_slugs(firebase, out=print):
    """IPOs the admin has hidden. If the list cannot be read, nothing is
    skipped: a missed hide is better than silencing every alert."""
    if not firebase.configured or not hasattr(firebase, "hidden_ipo_slugs"):
        return set()
    try:
        return firebase.hidden_ipo_slugs()
    except Exception as error:  # noqa: BLE001 - logged, run continues
        out(f"notify: could not read hidden IPOs ({error}); sending for all.")
        return set()


def run(store, firebase, now_ist, dry_run=False, out=print):
    """One pass. Returns {event_key: {"recipients", "delivered", "failed"}}."""
    summary = {}
    if not firebase.configured and not dry_run:
        out("notify: FIREBASE_SERVICE_ACCOUNT is not set — notifications are off.")
        return summary
    if not rules.in_send_window(now_ist):
        out(f"notify: {now_ist:%H:%M} IST is quiet hours — nothing is sent "
            f"before {rules.QUIET_UNTIL}:00 or from {rules.QUIET_FROM}:00.")
        return summary

    if not dry_run:
        prune_history(store, now_ist.date().isoformat(), out)

    ipos = store.ipos()
    hidden = hidden_slugs(firebase, out)
    if hidden:
        ipos = [ipo for ipo in ipos if ipo.get("slug") not in hidden]
    events = rules.due_events(ipos, now_ist)
    if not events:
        out("notify: nothing due.")
        return summary

    # A dry run without credentials still shows what is due; it just cannot
    # count subscribers.
    devices = unique_tokens(app_devices(firebase.devices())) if firebase.configured else []
    accounts = (
        firebase.user_settings([d["uid"] for d in devices if d.get("uid")])
        if firebase.configured else {}
    )
    if not dry_run:
        store.expire_stale()

    claims = []  # (event, device, delivery row) — what this run will send
    for event in events:
        title, body = rules.message(event, "en")
        wanting = [
            d for d in devices
            if rules.wants(effective_settings(d, accounts), event.type)
        ]
        if dry_run:
            out(f"[dry-run] {event.key}: {len(wanting)} device(s) — {title} | {body}")
            summary[event.key] = {"recipients": len(wanting), "delivered": 0, "failed": 0}
            continue

        stored = store.ensure_event(
            {
                "event_key": event.key,
                "slug": event.slug,
                "type": event.type,
                "event_date": event.event_date,
                "title": title,
                "body": body,
                "url": event.url,
            }
        )
        rows = store.deliveries(event.key)
        if stored["status"] != "sent":
            fresh = [d for d in wanting if d["id"] not in rows]
            won = store.claim_new(event.key, fresh)
            claims += [(event, d, won[d["id"]]) for d in fresh if d["id"] in won]
        by_id = {d["id"]: d for d in wanting}
        for device_id, row in rows.items():
            if row["status"] == "failed" and row["attempts"] < MAX_ATTEMPTS and device_id in by_id:
                retried = store.claim_retry(row)
                if retried:
                    claims.append((event, by_id[device_id], retried))

    if dry_run:
        return summary

    # One push per device per event type: five IPOs closing today is one
    # notification listing them, not five. Each event keeps its own
    # delivery row, so the duplicate guard is unchanged.
    groups = {}
    for event, device, row in claims:
        groups.setdefault((device["id"], event.type), []).append((event, device, row))
    dead = set()
    sent_now = {}  # event key -> devices reached by this run
    for (device_id, _), items in groups.items():
        device = items[0][1]
        if device_id in dead:
            status, detail = "invalid_token", "token removed earlier in this run"
        else:
            outcome = deliver(firebase, [event for event, _, _ in items], device)
            status = {
                "sent": "sent",
                "retry": "failed",
                "invalid_token": "invalid_token",
                "rejected": "rejected",
            }[outcome.outcome]
            detail = outcome.detail
            if status == "invalid_token":
                dead.add(device_id)
                firebase.remove_device(device)
        for event, _, row in items:
            store.finish(row["id"], status, detail)
            if status == "sent":
                sent_now[event.key] = sent_now.get(event.key, 0) + 1

    for event in events:
        final = store.deliveries(event.key)
        counts = {
            "recipients": len(final),
            "delivered": sum(1 for r in final.values() if r["status"] == "sent"),
            "failed": sum(1 for r in final.values() if r["status"] in ("failed", "rejected")),
        }
        store.close_event(event.key, **counts)
        summary[event.key] = counts
        # "sent now" is this run; the totals include earlier runs, so an
        # alert that went out yesterday reads "0 sent now, 2/2 in all".
        out(f"notify: {event.key} — {sent_now.get(event.key, 0)} sent now, "
            f"{counts['delivered']}/{counts['recipients']} delivered in all"
            f"{', ' + str(counts['failed']) + ' failed' if counts['failed'] else ''}.")
    return summary


def deliver(firebase, events, device):
    """One push to one device covering one or more events of one type."""
    title, body, url = rules.group_message(events, device.get("locale") or "en")
    first = events[0]
    if len(events) == 1:
        collapse = first.key
        data = {"url": url, "type": first.type, "slug": first.slug, "key": first.key}
    else:
        collapse = f"{first.type}:{first.event_date}"
        data = {"url": url, "type": first.type, "slug": "", "key": collapse}
    return firebase.send(
        device,
        title,
        body,
        data=data,
        ttl_seconds=rules.TTL_SECONDS[first.type],
        collapse_key=collapse,
    )


def send_test(firebase, device_id, out=print):
    """One test push to one device, for checking a setup end to end.
    Writes nothing to the notification log."""
    device = next((d for d in app_devices(firebase.devices()) if d["id"] == device_id), None)
    if device is None:
        out(f"notify: no registered app device {device_id!r}.")
        return False
    hindi = device.get("locale") == "hi"
    result = firebase.send(
        device,
        "टेस्ट नोटिफ़िकेशन" if hindi else "Test notification",
        "इस डिवाइस पर IPO Investor नोटिफ़िकेशन चालू हैं।" if hindi
        else "IPO Investor notifications are working on this device.",
        data={"url": "/settings/notifications", "type": "test", "slug": "", "key": "test"},
        ttl_seconds=3600,
        collapse_key="test",
    )
    out(f"notify: test to {device_id} — {result.outcome} {result.detail}".rstrip())
    return result.outcome == "sent"


def main(argv=None):
    # ₹ and Hindi in the log: a Windows console defaults to cp1252 and would
    # crash on the first rupee sign.
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--test-device", metavar="DEVICE_ID")
    args = parser.parse_args(argv)

    firebase = Firebase()
    if args.test_device:
        if not firebase.configured:
            print("notify: FIREBASE_SERVICE_ACCOUNT is not set.")
            return 1
        return 0 if send_test(firebase, args.test_device) else 1

    now_ist = datetime.datetime.now(util.IST)
    run(Store(), firebase, now_ist, dry_run=args.dry_run)
    return 0


if __name__ == "__main__":
    sys.exit(error_log.guard("notify.py")(main)())
