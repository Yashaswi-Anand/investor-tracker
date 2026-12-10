"""
The notification log in Supabase: which events exist and which device has
received which. Written with the service-role key; see
database/migrations/2026-12-09_ipo_notifications.sql for the tables.

Every claim here is an INSERT that only one caller can win, or a PATCH
filtered on the state it expects, so two scheduler runs at once — or a run
resuming one that crashed — can never deliver the same event to the same
device twice.
"""

import datetime

import requests

import config

MAX_ATTEMPTS = 3

# A delivery left "sending" this long belonged to a run that died.
STALE_AFTER = datetime.timedelta(minutes=30)


class Store:
    def __init__(self, url=None, key=None, session=None):
        self.url = (url or config.SUPABASE_URL).rstrip("/") + "/rest/v1"
        self.key = key or config.SUPABASE_SERVICE_KEY
        self.session = session or requests.Session()

    def _headers(self, prefer=None):
        headers = {
            "apikey": self.key,
            "Authorization": f"Bearer {self.key}",
            "Content-Type": "application/json",
        }
        if prefer:
            headers["Prefer"] = prefer
        return headers

    def _check(self, response):
        if response.status_code >= 400:
            raise RuntimeError(
                f"Supabase {response.request.method} {response.url} -> "
                f"{response.status_code}: {response.text[:300]}"
            )
        return response

    # -- reads ----------------------------------------------------------------

    def ipos(self):
        response = self.session.get(
            f"{self.url}/ipos",
            headers=self._headers(),
            params={
                "select": "slug,name,short_name,status,price_band_low,price_band_high,"
                "open_date,close_date,allotment_date,listing_date,"
                "listing_price,listing_gain_pct,created_at",
                "limit": "1000",
            },
            timeout=30,
        )
        return self._check(response).json()

    def event(self, key):
        response = self.session.get(
            f"{self.url}/notification_events",
            headers=self._headers(),
            params={"event_key": f"eq.{key}", "select": "*"},
            timeout=30,
        )
        rows = self._check(response).json()
        return rows[0] if rows else None

    def deliveries(self, key):
        """{device_id: row} for one event."""
        response = self.session.get(
            f"{self.url}/notification_deliveries",
            headers=self._headers(),
            params={"event_key": f"eq.{key}", "select": "*", "limit": "100000"},
            timeout=60,
        )
        return {row["device_id"]: row for row in self._check(response).json()}

    # -- claims ---------------------------------------------------------------

    def ensure_event(self, row):
        """Create the event if it does not exist; return the stored row."""
        response = self.session.post(
            f"{self.url}/notification_events",
            headers=self._headers("resolution=ignore-duplicates,return=minimal"),
            params={"on_conflict": "event_key"},
            json=row,
            timeout=30,
        )
        self._check(response)
        return self.event(row["event_key"])

    def claim_new(self, key, devices):
        """Insert a 'sending' row per device; return the ids we won.

        ignore-duplicates + return=representation hands back only the rows
        this call actually inserted, so a device another run claimed first
        is simply absent from the answer.
        """
        if not devices:
            return {}
        payload = [
            {
                "event_key": key,
                "device_id": d["id"],
                "user_id": d.get("uid"),
                "platform": d.get("platform"),
                "status": "sending",
                "attempts": 1,
            }
            for d in devices
        ]
        won = {}
        for start in range(0, len(payload), 500):
            response = self.session.post(
                f"{self.url}/notification_deliveries",
                headers=self._headers("resolution=ignore-duplicates,return=representation"),
                params={"on_conflict": "event_key,device_id"},
                json=payload[start:start + 500],
                timeout=60,
            )
            for row in self._check(response).json():
                won[row["device_id"]] = row
        return won

    def claim_retry(self, row):
        """Take a failed delivery for another attempt, if nobody else has."""
        response = self.session.patch(
            f"{self.url}/notification_deliveries",
            headers=self._headers("return=representation"),
            params={
                "id": f"eq.{row['id']}",
                "status": "eq.failed",
                "attempts": f"eq.{row['attempts']}",
            },
            json={"status": "sending", "attempts": row["attempts"] + 1},
            timeout=30,
        )
        rows = self._check(response).json()
        return rows[0] if rows else None

    def finish(self, row_id, status, error=None):
        body = {"status": status, "error": (error or None)}
        if status == "sent":
            body["sent_at"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
        response = self.session.patch(
            f"{self.url}/notification_deliveries",
            headers=self._headers("return=minimal"),
            params={"id": f"eq.{row_id}"},
            json=body,
            timeout=30,
        )
        self._check(response)

    def close_event(self, key, recipients, delivered, failed, error=None):
        """Record the outcome. An event counts as sent once anything was
        delivered, or when nothing failed (including "nobody subscribed").
        sent_at keeps the first time it went out, across resumed runs."""
        status = "sent" if delivered or not failed else "failed"
        self._check(
            self.session.patch(
                f"{self.url}/notification_events",
                headers=self._headers("return=minimal"),
                params={"event_key": f"eq.{key}"},
                json={
                    "status": status,
                    "recipients": recipients,
                    "delivered": delivered,
                    "failed": failed,
                    "error": error,
                },
                timeout=30,
            )
        )
        if status == "sent":
            self._check(
                self.session.patch(
                    f"{self.url}/notification_events",
                    headers=self._headers("return=minimal"),
                    params={"event_key": f"eq.{key}", "sent_at": "is.null"},
                    json={
                        "sent_at": datetime.datetime.now(datetime.timezone.utc).isoformat()
                    },
                    timeout=30,
                )
            )

    def history(self):
        """Every event, small columns only — for pruning."""
        response = self.session.get(
            f"{self.url}/notification_events",
            headers=self._headers(),
            params={"select": "event_key,status,event_date,sent_at", "limit": "5000"},
            timeout=30,
        )
        self._check(response)
        return response.json()

    def delete_events(self, keys):
        """Delete events (their delivery rows go with them, ON DELETE CASCADE)."""
        for start in range(0, len(keys), 50):
            chunk = keys[start:start + 50]
            quoted = ",".join('"' + key.replace('"', "") + '"' for key in chunk)
            response = self.session.delete(
                f"{self.url}/notification_events",
                headers=self._headers("return=minimal"),
                params={"event_key": f"in.({quoted})"},
                timeout=30,
            )
            self._check(response)

    def expire_stale(self, now=None):
        """Mark deliveries stuck in 'sending' as 'unknown' — never resent."""
        now = now or datetime.datetime.now(datetime.timezone.utc)
        cutoff = (now - STALE_AFTER).isoformat()
        response = self.session.patch(
            f"{self.url}/notification_deliveries",
            headers=self._headers("return=minimal"),
            params={"status": "eq.sending", "updated_at": f"lt.{cutoff}"},
            json={"status": "unknown", "error": "run ended before the result was recorded"},
            timeout=30,
        )
        self._check(response)
