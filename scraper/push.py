"""
Firebase from the scheduler: read device registrations from Firestore and
send through Firebase Cloud Messaging (HTTP v1).

CREDENTIALS
    FIREBASE_SERVICE_ACCOUNT holds the service-account JSON, as a GitHub
    Actions secret. It never reaches the website or the app: browsers and
    phones only ever hold their own push token. Without the variable this
    module reports itself unconfigured and the scheduler skips sending —
    the scraper's own work is unaffected.

WHY REST AND NOT firebase-admin
    Two endpoints are used — list documents and send a message. google-auth
    mints the access token; requests does the rest. firebase-admin would
    pull in gRPC and a dozen packages to make the same two calls.

FIRESTORE LAYOUT (see firebase/firestore.rules)
    push_devices/{deviceId}             token, platform, enabled, prefs,
                                        uid (or null), locale, updatedAt
    users/{uid}/settings/notifications  enabled, prefs, updatedAt
    A signed-in reader's account settings win over the copy on the device,
    so changing them on one phone applies to all of theirs.
"""

import json
import logging
import os
import time

import requests

log = logging.getLogger("push")

SCOPES = (
    "https://www.googleapis.com/auth/firebase.messaging",
    "https://www.googleapis.com/auth/datastore",
)

# FCM error codes (google.firebase.fcm.v1.FcmError.ErrorCode).
TOKEN_DEAD = {"UNREGISTERED", "SENDER_ID_MISMATCH"}
RETRYABLE = {"UNAVAILABLE", "INTERNAL", "QUOTA_EXCEEDED"}

ANDROID_CHANNEL = "ipo_alerts"


class SendResult:
    """What happened to one push: sent, retry, invalid_token or rejected."""

    __slots__ = ("outcome", "detail")

    def __init__(self, outcome, detail=""):
        self.outcome = outcome
        self.detail = detail

    def __repr__(self):
        return f"SendResult({self.outcome}, {self.detail!r})"


class Firebase:
    """Firestore reads and FCM sends for one project."""

    def __init__(self, service_account_json=None, session=None):
        raw = service_account_json or os.environ.get("FIREBASE_SERVICE_ACCOUNT", "")
        self.configured = bool(raw.strip())
        self._session = session or requests.Session()
        self._credentials = None
        self.project_id = None
        if self.configured:
            info = json.loads(raw)
            self.project_id = info["project_id"]
            # Imported here so the scraper runs without google-auth installed
            # when notifications are not configured.
            from google.oauth2 import service_account

            self._credentials = service_account.Credentials.from_service_account_info(
                info, scopes=list(SCOPES)
            )

    # -- auth -----------------------------------------------------------------

    def _token(self):
        from google.auth.transport.requests import Request

        if not self._credentials.valid:
            self._credentials.refresh(Request())
        return self._credentials.token

    def _headers(self):
        return {"Authorization": f"Bearer {self._token()}"}

    @property
    def _documents(self):
        return (
            f"https://firestore.googleapis.com/v1/projects/{self.project_id}"
            "/databases/(default)/documents"
        )

    # -- Firestore ------------------------------------------------------------

    def devices(self):
        """Every registered device: [{id, token, platform, enabled, prefs,
        uid, locale, update_time}]."""
        out, page_token = [], None
        while True:
            params = {"pageSize": 300}
            if page_token:
                params["pageToken"] = page_token
            response = self._session.get(
                f"{self._documents}/push_devices",
                headers=self._headers(),
                params=params,
                timeout=30,
            )
            response.raise_for_status()
            body = response.json()
            for doc in body.get("documents", []):
                fields = decode_fields(doc.get("fields", {}))
                token = fields.get("token")
                if not isinstance(token, str) or not token:
                    continue
                out.append(
                    {
                        "id": doc["name"].rsplit("/", 1)[-1],
                        "token": token,
                        "platform": fields.get("platform") or "web",
                        "enabled": fields.get("enabled") is True,
                        "prefs": fields.get("prefs") or {},
                        "uid": fields.get("uid") or None,
                        "locale": fields.get("locale") or "en",
                        "update_time": doc.get("updateTime"),
                    }
                )
            page_token = body.get("nextPageToken")
            if not page_token:
                return out

    def hidden_ipo_slugs(self):
        """Slugs the site admin has hidden (site_config/hidden_ipos). An IPO
        hidden from the app and website gets no alerts either. A missing
        document hides nothing."""
        response = self._session.get(
            f"{self._documents}/site_config/hidden_ipos",
            headers=self._headers(),
            timeout=30,
        )
        if response.status_code == 404:
            return set()
        response.raise_for_status()
        slugs = decode_fields(response.json().get("fields", {})).get("slugs")
        if not isinstance(slugs, list):
            return set()
        return {s.strip() for s in slugs if isinstance(s, str) and s.strip()}

    def user_settings(self, uids):
        """{uid: {enabled, prefs}} for the uids that have saved settings."""
        uids = sorted({u for u in uids if u})
        found = {}
        prefix = f"projects/{self.project_id}/databases/(default)/documents"
        for start in range(0, len(uids), 100):
            chunk = uids[start:start + 100]
            response = self._session.post(
                f"{self._documents}:batchGet",
                headers=self._headers(),
                json={
                    "documents": [
                        f"{prefix}/users/{uid}/settings/notifications" for uid in chunk
                    ]
                },
                timeout=30,
            )
            response.raise_for_status()
            for item in response.json():
                doc = item.get("found")
                if not doc:
                    continue
                uid = doc["name"].split("/users/")[1].split("/")[0]
                fields = decode_fields(doc.get("fields", {}))
                found[uid] = {
                    "enabled": fields.get("enabled") is True,
                    "prefs": fields.get("prefs") or {},
                }
        return found

    def remove_device(self, device):
        """Delete a device whose token FCM rejected — but only if it has not
        been re-registered with a fresh token since we read it."""
        params = {}
        if device.get("update_time"):
            params["currentDocument.updateTime"] = device["update_time"]
        response = self._session.delete(
            f"{self._documents}/push_devices/{device['id']}",
            headers=self._headers(),
            params=params,
            timeout=30,
        )
        # 400/409/412: the precondition failed — the device refreshed its
        # token after we read it, so it is alive. Leave it.
        return response.status_code == 200

    # -- FCM ------------------------------------------------------------------

    def send(self, device, title, body, data, ttl_seconds, collapse_key):
        """One push to one device. Retries temporary failures briefly."""
        message = build_message(device, title, body, data, ttl_seconds, collapse_key)
        url = f"https://fcm.googleapis.com/v1/projects/{self.project_id}/messages:send"
        delay = 1.0
        for attempt in range(3):
            try:
                response = self._session.post(
                    url, headers=self._headers(), json={"message": message}, timeout=30
                )
            except requests.RequestException as error:
                result = SendResult("retry", f"network: {error}")
            else:
                result = classify(response)
            if result.outcome != "retry" or attempt == 2:
                return result
            time.sleep(delay)
            delay *= 2
        return result


def build_message(device, title, body, data, ttl_seconds, collapse_key):
    """The FCM v1 message for one device.

    Web gets a data-only message: the site's own service worker (sw.js)
    draws the notification, so there is exactly one code path for showing
    it and no second Firebase service worker competing for the site's root
    scope. Android and iOS get a notification block too, so the system shows
    it while the app is closed.
    """
    data = {k: str(v) for k, v in data.items()}
    data.update({"title": title, "body": body})
    message = {"token": device["token"], "data": data}
    if device.get("platform") == "web":
        message["webpush"] = {
            "headers": {"TTL": str(ttl_seconds), "Urgency": "high"},
        }
    else:
        message["notification"] = {"title": title, "body": body}
        message["android"] = {
            "priority": "HIGH",
            "ttl": f"{ttl_seconds}s",
            "collapse_key": collapse_key,
            "notification": {"channel_id": ANDROID_CHANNEL, "tag": collapse_key},
        }
        message["apns"] = {
            "headers": {
                "apns-priority": "10",
                "apns-collapse-id": collapse_key[:64],
                "apns-expiration": str(int(time.time()) + ttl_seconds),
            }
        }
    return message


def classify(response):
    """Map an FCM HTTP response to an outcome."""
    if response.status_code == 200:
        return SendResult("sent")
    code = ""
    status = ""
    try:
        error = response.json().get("error", {})
        status = error.get("status", "")
        for detail in error.get("details", []):
            if detail.get("errorCode"):
                code = detail["errorCode"]
    except ValueError:
        pass
    label = f"{response.status_code} {code or status}".strip()
    if code in TOKEN_DEAD or (response.status_code == 404 and not code):
        return SendResult("invalid_token", label)
    if code in RETRYABLE or response.status_code in (429, 500, 502, 503, 504):
        return SendResult("retry", label)
    return SendResult("rejected", label)


def decode_fields(fields):
    """Firestore REST typed values -> plain Python."""
    return {key: _decode(value) for key, value in fields.items()}


def _decode(value):
    if "nullValue" in value:
        return None
    if "stringValue" in value:
        return value["stringValue"]
    if "booleanValue" in value:
        return value["booleanValue"]
    if "integerValue" in value:
        return int(value["integerValue"])
    if "doubleValue" in value:
        return value["doubleValue"]
    if "timestampValue" in value:
        return value["timestampValue"]
    if "mapValue" in value:
        return decode_fields(value["mapValue"].get("fields", {}))
    if "arrayValue" in value:
        return [_decode(v) for v in value["arrayValue"].get("values", [])]
    return None
