"""
The overnight allotment check: for every IPO whose allotment came out in the
last week, ask its registrar about every PAN whose holder switched the nightly
check on, and save the answer where the allotment page already reads it.

WHAT THIS CHANGES ABOUT A PAN. Everywhere else in this project a PAN goes
from the reader's own browser to the registrar, or nowhere. This job is the
one exception, and it runs only for a PAN whose document carries
`nightly: true` — a separate yes the holder gives per PAN on the allotment
page (web/app/components/PanModal.jsx, and the switch under "Manage saved
PANs"). /privacy says what is sent, to whom and when. A PAN without the flag
is never read here.

WHICH REGISTRARS. Only the ones whose public lookup takes a plain request
with no CAPTCHA and nothing built to stop a script:
    Bigshare   POST Data.aspx/FetchIpodetails (JSON). It throttles on the
               server and says so (Status RATELIMIT/WARMING, HTTP 429/503);
               we stop asking it for the night when it does.
    Maashitla  GET .../prod/check/{company}?pan=... (404 = no application).
    MAS        POST the PAN form of the issue's own page on masserv.com
               (one page per open issue, listed on opt.asp).
    Purva      POST /investor-service/ipo-query with the page's own CSRF
               token and the issue's company_id.
For MAS and Purva only two replies are trusted: "no record" (not applied),
and a page that names both the shares applied and the shares allotted. Any
other reply is logged and nothing is saved, so a changed page can never
write a wrong answer.
Not here, on purpose: MUFG Intime (its lookup needs a token made by
obfuscated code in its page — rebuilding that would be getting round a
protection), Cameo, Integrated and NSE (CAPTCHA), KFin (it now refuses scripts the list
of issue ids its lookup needs). Those keep the reader's "Copy PAN & open".

HOW POLITE. One request at a time, a few seconds apart per registrar, a cap
per registrar per night, and a full stop for that registrar the first time it
says it is busy. A PAN that already has a final answer (allotted, or applied
and not allotted) is never asked again: allotment does not change.

WHAT IS STORED. users/{uid}/allotments/{slug}_{PAN} — the same document the
page writes for a KFin check — with result = {state, at, rows, via}. The
applicant's name the registrar returns is NOT kept; the counts and the
application number are what the page needs. updatedAt is the server's clock.

LOGS. A full PAN is never printed: ABCDE****F at most.

Run:  python allotment_nightly.py            (check and save)
      python allotment_nightly.py --plan     (who would be asked; sends nothing)
"""

import argparse
import os
import datetime
import html as html_lib
import json
import re
import sys
import time
import urllib.parse

import requests

import config
import error_log
from push import Firebase, decode_fields
from sources.kfin import match as match_name

# Allotment is decided once and the registrars keep the lookup up for weeks;
# a week covers a late-loading registrar and a run GitHub skipped.
WINDOW_DAYS = 7

# Seconds between two lookups at the same registrar, and the most we ask one
# registrar for in a night.
GAP_SECONDS = 4
MAX_PER_REGISTRAR = 400

IST = datetime.timezone(datetime.timedelta(hours=5, minutes=30))

FINAL = {"allotted", "applied"}

BIGSHARE_PAGE = "https://ipo.bigshareonline.com/IPO_Status.html"
BIGSHARE_LOOKUP = "https://ipo.bigshareonline.com/Data.aspx/FetchIpodetails"
MAASHITLA_DIRECTORY = "https://api.maashitla.com/api/company-directory"
MAASHITLA_LOOKUP = "https://z1dpqsxxrj.execute-api.ap-south-1.amazonaws.com/prod/check/"
MAS_BASE = "https://www.masserv.com/"
MAS_DIRECTORY = MAS_BASE + "opt.asp"
PURVA_PAGE = "https://www.purvashare.com/investor-service/ipo-query"


class Limited(Exception):
    """The registrar said it is busy: stop asking it tonight."""


def mask(pan):
    pan = str(pan or "")
    return f"{pan[:5]}****{pan[9:]}" if len(pan) == 10 else "****"


# The website lets an account save ten PANs, but that limit lives in the
# browser: Firestore rules cannot count documents, so anyone signed in can
# write as many as they like straight through the SDK. Enforced here it
# cannot be skipped, and without it this job is a free bulk PAN lookup run
# from our address against four registrars.
MAX_PANS_PER_ACCOUNT = 10


def cap_per_account(entries, limit=MAX_PANS_PER_ACCOUNT):
    """[(uid, pan, created)] -> [(uid, pan)], at most `limit` per account,
    the earliest-saved first. Returns the list and how many were left out."""
    by_uid = {}
    for uid, pan, created in entries:
        by_uid.setdefault(uid, []).append((str(created or ""), pan))
    out, dropped = [], 0
    for uid in sorted(by_uid):
        ranked = sorted(by_uid[uid])
        dropped += max(0, len(ranked) - limit)
        out.extend((uid, pan) for _, pan in ranked[:limit])
    return out, dropped


class Refs:
    """Names for PANs in a log: 'pan#1', 'pan#2' ... in order of first use.

    This repository is public and so are its workflow logs. The old masked
    form kept six of a PAN's ten characters, including the holder type and
    the surname initial, beside the issue and the outcome — "ABCDE****F
    allotted in X" is information about a person. A number that means
    nothing outside the run says which lookup a line is about and no more.
    """

    def __init__(self):
        self._seen = {}

    def __call__(self, pan):
        return f"pan#{self._seen.setdefault(pan, len(self._seen) + 1)}"


def today_ist(now=None):
    return (now or datetime.datetime.now(IST)).astimezone(IST).date()


def registrar_key(row):
    blob = f"{row.get('registrar') or ''} {row.get('registrar_url') or ''}".lower()
    if "bigshare" in blob:
        return "bigshare"
    if "maashitla" in blob:
        return "maashitla"
    if "masserv" in blob or blob.strip().startswith("mas services"):
        return "mas"
    if "purva" in blob:
        return "purva"
    return None


def due(rows, today):
    """IPOs whose allotment is out (the date has passed) within the window,
    at a registrar this job can ask."""
    since = today - datetime.timedelta(days=WINDOW_DAYS)
    out = []
    for row in rows:
        raw = row.get("allotment_date")
        try:
            date = datetime.date.fromisoformat(str(raw)[:10])
        except ValueError:
            continue
        if not (since <= date < today):
            continue
        key = registrar_key(row)
        if key:
            out.append({**row, "registrar_key": key})
    return out


def summarise(rows_in, via):
    """Registrar rows -> the result shape the page reads."""
    rows = [
        {
            "name": None,  # the applicant's name is not kept
            "application": str(r.get("application") or "") or None,
            "applied": int(r.get("applied") or 0),
            "allotted": int(r.get("allotted") or 0),
            "category": r.get("category") or None,
        }
        for r in rows_in
    ][:20]
    if any(r["allotted"] > 0 for r in rows):
        state = "allotted"
    elif any(r["applied"] > 0 for r in rows):
        state = "applied"
    else:
        state = "none"
    return {"state": state, "rows": rows, "via": via}


def _number(value):
    try:
        return int(float(str(value or "0").replace(",", "").strip() or 0))
    except ValueError:
        return 0


# -- Bigshare ---------------------------------------------------------------


def parse_bigshare(payload):
    """data.d from FetchIpodetails -> result, or raise Limited, or None when
    the answer says nothing about the PAN (bad input, odd reply)."""
    comp = (payload or {}).get("d") or {}
    status = str(comp.get("Status") or "OK").upper()
    if status in {"RATELIMIT", "WARMING"}:
        raise Limited(status)
    if status == "NOTFOUND":
        return summarise([], "Bigshare")
    if status != "OK":
        return None
    dpid = str(comp.get("DPID") or "")
    if dpid.startswith("Please Enter"):
        return None
    records = comp.get("Records") if _number(comp.get("MatchCount")) > 1 else None
    source = records or [comp]
    rows = [
        {
            "application": r.get("APPLICATION_NO"),
            "applied": _number(r.get("APPLIED")),
            "allotted": _number(r.get("ALLOTED")),
        }
        for r in source
    ]
    return summarise(rows, "Bigshare")


def lookup_bigshare(session, company_id, pan):
    response = session.post(
        BIGSHARE_LOOKUP,
        data=json.dumps(
            {
                "Applicationno": "",
                "Company": str(company_id),
                "SelectionType": "PN",
                "PanNo": pan,
                "txtcsdl": "",
                "txtDPID": "",
                "txtClId": "",
                "ddlType": "0",
                "lang": "en",
            }
        ),
        headers={
            "User-Agent": config.SCRAPER_USER_AGENT,
            "Content-Type": "application/json; charset=utf-8",
            "Accept": "application/json",
            "Referer": BIGSHARE_PAGE,
        },
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    if response.status_code in (429, 503):
        raise Limited(str(response.status_code))
    response.raise_for_status()
    return parse_bigshare(response.json())


# -- Maashitla --------------------------------------------------------------


def maashitla_directory(session):
    """[{client_id: company_slug, name}] from their public company list."""
    response = session.get(
        MAASHITLA_DIRECTORY,
        headers={"User-Agent": config.SCRAPER_USER_AGENT, "Accept": "application/json"},
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return [
        {"client_id": c["company_slug"], "name": c.get("company_name") or ""}
        for c in (response.json() or {}).get("companies", [])
        if c.get("company_slug")
    ]


def parse_maashitla(status_code, payload):
    if status_code == 404:
        return summarise([], "Maashitla")
    if not payload or payload.get("name") is None:
        return summarise([], "Maashitla")
    return summarise(
        [
            {
                "applied": _number(payload.get("shares_applied")),
                "allotted": _number(payload.get("shares_allotted")),
            }
        ],
        "Maashitla",
    )


def lookup_maashitla(session, company_slug, pan):
    url = (
        MAASHITLA_LOOKUP
        + urllib.parse.quote(str(company_slug), safe="")
        + "?"
        + urllib.parse.urlencode({"pan": pan})
    )
    response = session.get(
        url,
        headers={"User-Agent": config.SCRAPER_USER_AGENT, "Accept": "application/json"},
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    if response.status_code in (429, 503):
        raise Limited(str(response.status_code))
    if response.status_code == 404:
        return parse_maashitla(404, None)
    response.raise_for_status()
    try:
        payload = response.json()
    except ValueError:
        return None
    return parse_maashitla(response.status_code, payload)


# -- MAS and Purva (HTML pages) ---------------------------------------------


def _text(html):
    """Visible words of a page, one space between them; comments, scripts
    and styles dropped (MAS keeps old issues inside HTML comments)."""
    html = re.sub(r"<!--.*?-->", " ", html or "", flags=re.S)
    html = re.sub(r"<(script|style)[^>]*>.*?</\1>", " ", html, flags=re.S | re.I)
    html = re.sub(r"<[^>]+>", " ", html)
    html = html_lib.unescape(html)
    return re.sub(r"\s+", " ", html).strip()


_APPLIED = re.compile(r"\bapplied\b[^0-9]{0,40}?([0-9][0-9,]*)", re.I)
_ALLOTTED = re.compile(r"\ballott?ed\b[^0-9]{0,40}?([0-9][0-9,]*)", re.I)


def _counts(text, via):
    """A result only when the page names both counts; None otherwise."""
    applied = _APPLIED.search(text)
    allotted = _ALLOTTED.search(text)
    if not (applied and allotted):
        return None
    return summarise(
        [{"applied": _number(applied.group(1)), "allotted": _number(allotted.group(1))}],
        via,
    )


def _get(session, url, **kwargs):
    response = session.get(
        url,
        headers={"User-Agent": config.SCRAPER_USER_AGENT, **kwargs.pop("headers", {})},
        timeout=config.REQUEST_TIMEOUT_SECONDS,
        **kwargs,
    )
    if response.status_code in (429, 503):
        raise Limited(str(response.status_code))
    response.raise_for_status()
    return response


def mas_directory(session):
    """[{client_id: the issue's PAN-search page, name}] from opt.asp, which
    lists each open issue as "IPO - NAME ALLOTMENT STATUS" with its own
    "Search on PAN No" link."""
    html = re.sub(r"<!--.*?-->", " ", _get(session, MAS_DIRECTORY).text, flags=re.S)
    out = []
    pattern = re.compile(
        r"IPO\s*-\s*(.+?)\s+ALLOTMENT STATUS.*?href=\"?([^\"\s>]+)\"?[^>]*>\s*Search on PAN",
        re.S | re.I,
    )
    for m in pattern.finditer(html):
        name = _text(m.group(1))
        page = m.group(2).strip()
        if name and re.fullmatch(r"[A-Za-z0-9_\-]+\.asp", page):
            out.append({"client_id": page, "name": name})
    return out


def parse_mas(html):
    text = _text(html)
    if "PAN NO. ENTERED BY YOU IS NOT CORRECT" in text.upper():
        return summarise([], "MAS")
    return _counts(text, "MAS")


def lookup_mas(session, page, pan):
    """The issue's PAN page names its own form (action and field); read it
    each time rather than assume, then post the PAN to it."""
    form_page = _get(session, MAS_BASE + page).text
    action = re.search(r"<form[^>]*action=\"?([A-Za-z0-9_\-]+\.asp)", form_page, re.I)
    field = re.search(r"<input[^>]*name=\"?([A-Za-z0-9_]+)\"?[^>]*maxLength=\"?10", form_page, re.I) or \
        re.search(r"<input[^>]*maxLength=\"?10\"?[^>]*name=\"?([A-Za-z0-9_]+)", form_page, re.I)
    button = re.search(r"<input[^>]*type=\"?submit\"?[^>]*name=\"?([A-Za-z0-9_]+)", form_page, re.I)
    if not (action and field):
        return None
    data = {field.group(1): pan}
    if button:
        data[button.group(1)] = "Search"
    response = session.post(
        MAS_BASE + action.group(1),
        data=data,
        headers={"User-Agent": config.SCRAPER_USER_AGENT, "Referer": MAS_BASE + page},
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    if response.status_code in (429, 503):
        raise Limited(str(response.status_code))
    response.raise_for_status()
    return parse_mas(response.text)


def purva_directory(session):
    """[{client_id: company_id, name}] from the query page's company list."""
    html = _get(session, PURVA_PAGE).text
    select = re.search(r"<select[^>]*name=\"company_id\".*?</select>", html, re.S | re.I)
    if not select:
        return []
    return [
        {"client_id": value, "name": _text(name)}
        for value, name in re.findall(r"<option value=\"(\d+)\"[^>]*>(.*?)</option>", select.group(0), re.S)
    ]


def parse_purva(html):
    text = _text(html)
    if "no record found" in text.lower():
        return summarise([], "Purva")
    return _counts(text, "Purva")


def lookup_purva(session, company_id, pan):
    """The page's own CSRF token (a cookie and a form field, as for any
    visitor), then the query."""
    page = _get(session, PURVA_PAGE).text
    token = re.search(r"name=\"csrfmiddlewaretoken\" value=\"([^\"]+)\"", page)
    if not token:
        return None
    response = session.post(
        PURVA_PAGE,
        data={
            "csrfmiddlewaretoken": token.group(1),
            "company_id": str(company_id),
            "applicationNumber": "",
            "panNumber": pan,
        },
        headers={"User-Agent": config.SCRAPER_USER_AGENT, "Referer": PURVA_PAGE},
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    if response.status_code in (429, 503):
        raise Limited(str(response.status_code))
    response.raise_for_status()
    return parse_purva(response.text)


LOOKUPS = {
    "bigshare": lookup_bigshare,
    "maashitla": lookup_maashitla,
    "mas": lookup_mas,
    "purva": lookup_purva,
}


# -- Firestore --------------------------------------------------------------


def _encode(value):
    if value is None:
        return {"nullValue": None}
    if isinstance(value, bool):
        return {"booleanValue": value}
    if isinstance(value, int):
        return {"integerValue": str(value)}
    if isinstance(value, float):
        return {"doubleValue": value}
    if isinstance(value, str):
        return {"stringValue": value}
    if isinstance(value, dict):
        return {"mapValue": {"fields": {k: _encode(v) for k, v in value.items()}}}
    if isinstance(value, (list, tuple)):
        return {"arrayValue": {"values": [_encode(v) for v in value]}}
    raise TypeError(f"cannot encode {type(value)!r}")


class Store:
    """The three Firestore calls this job makes, over REST with the
    scheduler's service account (the same one notify.py uses)."""

    def __init__(self, firebase):
        self.fb = firebase

    def nightly_pans(self):
        """[(uid, PAN)] for every PAN with nightly == true.

        A collection-group read with no filter, filtered here: a filtered
        collection-group query needs an index someone has to create by hand,
        and the whole collection is at most ten PANs per account.
        """
        response = self.fb._session.post(
            f"{self.fb._documents}:runQuery",
            headers=self.fb._headers(),
            json={
                "structuredQuery": {
                    "from": [{"collectionId": "pans", "allDescendants": True}],
                }
            },
            timeout=60,
        )
        response.raise_for_status()
        out = []
        for item in response.json():
            doc = item.get("document")
            if not doc:
                continue
            parts = doc["name"].split("/documents/", 1)[-1].split("/")
            # users/{uid}/pans/{PAN}
            if len(parts) != 4 or parts[0] != "users" or parts[2] != "pans":
                continue
            fields = decode_fields(doc.get("fields", {}))
            if fields.get("nightly") is True and fields.get("value") == parts[3]:
                out.append((parts[1], parts[3], fields.get("createdAt")))
        pans, dropped = cap_per_account(out)
        if dropped:
            print(
                f"allotment: {dropped} PAN(s) over the {MAX_PANS_PER_ACCOUNT}-per-account"
                " limit were left out"
            )
        return pans

    def stored(self, uid):
        """{doc id: result} already saved for this account."""
        out, page = {}, None
        while True:
            params = {"pageSize": 300}
            if page:
                params["pageToken"] = page
            response = self.fb._session.get(
                f"{self.fb._documents}/users/{uid}/allotments",
                headers=self.fb._headers(),
                params=params,
                timeout=30,
            )
            if response.status_code == 404:
                return out
            response.raise_for_status()
            body = response.json()
            for doc in body.get("documents", []):
                fields = decode_fields(doc.get("fields", {}))
                out[doc["name"].rsplit("/", 1)[-1]] = fields.get("result")
            page = body.get("nextPageToken")
            if not page:
                return out

    def save(self, uid, slug, pan, result):
        """Writes pan, slug and result, keeps any note the reader made
        (mark), and stamps updatedAt with the server's clock."""
        name = f"{self.fb._documents.split('/v1/', 1)[1]}/users/{uid}/allotments/{slug}_{pan}"
        body = {
            "writes": [
                {
                    "update": {
                        "name": name,
                        "fields": {
                            "pan": _encode(pan),
                            "slug": _encode(slug),
                            "result": _encode(result),
                        },
                    },
                    "updateMask": {"fieldPaths": ["pan", "slug", "result"]},
                    "updateTransforms": [
                        {"fieldPath": "updatedAt", "setToServerValue": "REQUEST_TIME"}
                    ],
                }
            ]
        }
        response = self.fb._session.post(
            f"{self.fb._documents.rsplit('/documents', 1)[0]}/documents:commit",
            headers=self.fb._headers(),
            json=body,
            timeout=30,
        )
        response.raise_for_status()


# -- the run ----------------------------------------------------------------


def fetch_ipos():
    since = (today_ist() - datetime.timedelta(days=WINDOW_DAYS + 1)).isoformat()
    response = requests.get(
        config.supabase_url("ipos")
        + "?select=slug,name,short_name,board,status,allotment_date,"
        + "registrar,registrar_url,details"
        + f"&allotment_date=gte.{since}&limit=200",
        headers={
            "apikey": config.SUPABASE_SERVICE_KEY,
            "Authorization": f"Bearer {config.SUPABASE_SERVICE_KEY}",
        },
        timeout=config.REQUEST_TIMEOUT_SECONDS,
    )
    response.raise_for_status()
    return response.json()


def company_ids(issues, session):
    """{slug: the registrar's own id for the issue}, or no entry when it
    cannot be told for certain — a wrong id would answer for another IPO."""
    out = {}
    directories = {}
    readers = {"maashitla": maashitla_directory, "mas": mas_directory, "purva": purva_directory}
    for issue in issues:
        key = issue["registrar_key"]
        if key == "bigshare":
            handoff = (issue.get("details") or {}).get("handoff") or {}
            if handoff.get("registrar") == "bigshare" and handoff.get("id"):
                out[issue["slug"]] = handoff["id"]
        elif key in readers:
            if key not in directories:
                try:
                    directories[key] = readers[key](session)
                except (requests.RequestException, ValueError, Limited) as error:
                    print(f"  {key}: company list unavailable ({type(error).__name__})")
                    directories[key] = []
            hit = match_name(issue, directories[key])
            if hit:
                out[issue["slug"]] = hit["client_id"]
    return out


def plan_work(issues, ids, pans, stored_by_uid):
    """[(issue, company_id, uid, pan)] still to ask, in registrar order."""
    work = []
    for issue in issues:
        cid = ids.get(issue["slug"])
        if not cid:
            continue
        for uid, pan in pans:
            saved = (stored_by_uid.get(uid) or {}).get(f"{issue['slug']}_{pan}")
            if isinstance(saved, dict) and saved.get("state") in FINAL:
                continue
            work.append((issue, cid, uid, pan))
    work.sort(key=lambda w: w[0]["registrar_key"])
    return work


# PAUSED since 23 Dec 2026, with the website's saved-PAN tab
# (FEATURES.myPanTab in web/lib/config.js). The answers this job saves are
# shown only on that tab; with it hidden, running would send people's PANs to
# registrars every night to produce results nobody can see. Off means off:
# no PAN is read from Firestore and no registrar is contacted.
#
# To resume, set ALLOTMENT_NIGHTLY to "on" in
# .github/workflows/allotment-nightly.yml — and turn the tab back on in the
# same change, with the privacy policy, which says this job is paused.
ENABLED = os.environ.get("ALLOTMENT_NIGHTLY", "off").strip().lower() in ("on", "true", "1")


def run(plan_only=False, sleep=time.sleep):
    if not ENABLED:
        print(
            "allotment: the nightly check is paused (ALLOTMENT_NIGHTLY is not 'on'). "
            "No PAN was read and no registrar was contacted."
        )
        return 0

    firebase = Firebase()
    if not firebase.configured:
        print("allotment: FIREBASE_SERVICE_ACCOUNT is not set — nothing to do.")
        return 0

    issues = due(fetch_ipos(), today_ist())
    print(f"allotment: {len(issues)} IPO(s) with allotment out at a registrar we can ask")
    if not issues:
        return 0

    store = Store(firebase)
    pans = store.nightly_pans()
    print(f"allotment: {len(pans)} PAN(s) with the nightly check on")
    if not pans:
        return 0

    session = requests.Session()
    ids = company_ids(issues, session)
    for issue in issues:
        if issue["slug"] not in ids:
            print(f"  {issue['slug']}: no {issue['registrar_key']} id for this issue — skipped")

    stored_by_uid = {uid: store.stored(uid) for uid in {u for u, _ in pans}}
    work = plan_work(issues, ids, pans, stored_by_uid)
    print(f"allotment: {len(work)} lookup(s) to make")

    ref = Refs()
    if plan_only:
        for issue, _, _, pan in work:
            print(f"  would ask {issue['registrar_key']} about {issue['slug']} for {ref(pan)}")
        return 0

    stopped = set()
    asked = {}
    saved = failed = 0
    last = {}
    for issue, cid, uid, pan in work:
        key = issue["registrar_key"]
        if key in stopped or asked.get(key, 0) >= MAX_PER_REGISTRAR:
            continue
        wait = GAP_SECONDS - (time.monotonic() - last.get(key, -1e9))
        if wait > 0:
            sleep(wait)
        last[key] = time.monotonic()
        asked[key] = asked.get(key, 0) + 1
        try:
            result = LOOKUPS[key](session, cid, pan)
        except Limited as why:
            print(f"  {key}: busy ({why}) — no more {key} lookups tonight")
            stopped.add(key)
            continue
        except (requests.RequestException, ValueError) as error:
            failed += 1
            print(f"  {key}: {issue['slug']} {ref(pan)} failed ({type(error).__name__})")
            continue
        if result is None:
            failed += 1
            print(f"  {key}: {issue['slug']} {ref(pan)} gave no usable answer")
            continue
        result["at"] = int(time.time() * 1000)
        store.save(uid, issue["slug"], pan, result)
        saved += 1
        # The outcome is not printed: per-lookup results belong to the
        # account that asked, and the totals below are enough to see the
        # job worked.
        print(f"  {key}: {issue['slug']} {ref(pan)} saved")

    print(f"allotment: saved {saved}, failed {failed}, stopped {sorted(stopped) or 'none'}")
    if failed or stopped:
        # Counts and registrar names only: never a PAN.
        error_log.report(
            "allotment nightly",
            f"Allotment check: {failed} lookups failed, stopped for {sorted(stopped) or 'none'}",
            f"saved {saved}, failed {failed}, stopped {sorted(stopped) or 'none'}",
            level="warning",
        )
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--plan", action="store_true", help="list the lookups; send nothing")
    args = parser.parse_args(argv)
    return run(plan_only=args.plan)


if __name__ == "__main__":
    sys.exit(error_log.guard("allotment_nightly.py")(main)())
