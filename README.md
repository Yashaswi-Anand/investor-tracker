# IPO Investor (investor.socialriser.com)

> **Developers and AI agents:** start with [AGENTS.md](AGENTS.md) and
> [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md). This file is the short overview.

Live IPO tracking for India: price band, lot size, exchange subscription
status, allotment and listing dates for Mainboard and SME IPOs. A website and
an Android app, reading the same database.

```
   scraper/  Python on GitHub Actions     NSE and others, alerts, news
                    │ writes
                    ▼
   Supabase (Postgres)
          │ read-only key           │ read-only key
          ▼                         ▼
   web/  Next.js on Hostinger    mobile/  Flutter app on Google Play
```

## Folder map

| Folder | What it is | Language |
|---|---|---|
| [`scraper/`](scraper) | Collects IPO data, sends alerts, writes news | Python 3.12 |
| [`web/`](web) | Website, and the app's server config | Next.js 15, JavaScript |
| [`mobile/`](mobile) | Android app | Flutter |
| [`database/`](database) | Postgres schema and migrations | SQL |
| [`firebase/`](firebase) | Firestore rules | |
| [`tools/`](tools) | `make_icons.py`, every icon size for site and app | Python |
| [`app/`](app) | The old TWA wrapper, replaced by `mobile/`. Reference only | |

---

## 1. Database setup

1. Create a project at [supabase.com](https://supabase.com) (free tier).
2. **SQL Editor → New query**: run [`database/schema.sql`](database/schema.sql),
   then the files in [`database/migrations/`](database/migrations) in date order.
3. Copy your keys from **Settings → API**:

| Key | Goes in | Why |
|---|---|---|
| Project URL | both `scraper/.env` and `web/.env.local` | where the database lives |
| `anon` public key | `web/.env.local` | read-only, safe in the browser |
| `service_role` key | `scraper/.env` only | write access — **never** put it in `web/` |

## 2. Scraper

```bash
cd scraper
pip install -r requirements.txt
python run_once.py --dry-run   # needs no keys, writes nothing
python -m pytest tests -q
```

For a run that writes, copy `.env.example` to `.env`, fill in the two Supabase
values and double-click `run-scraper-once.bat` (Python itself does not read
`.env`; the `.bat` files load it).

In production it runs on GitHub Actions
([`scrape.yml`](.github/workflows/scrape.yml)), about every two hours.

GMP (grey market premium) is **switched off** in the scraper, the site and the
app. See `PROJECT_CONTEXT.md` §1.

### Nothing you type by hand is ever overwritten

Two mechanisms, both enforced in [`scraper/db.py`](scraper/db.py):

1. **`manual` jsonb column** — your editorial content (about, financials,
   strengths, risks). The scraper never includes it in any payload.
2. **`locked` array** — list any column names there and the scraper strips
   them from the update. To hand-manage a lot size:

   ```sql
   update ipos
   set lot_size = 1200, locked = '{lot_size}'
   where slug = 'some-ipo-slug';
   ```

   Add editorial content the same way:

   ```sql
   update ipos set manual = '{
     "about": "Company description...",
     "strengths": ["Market leader", "Strong margins"],
     "risks": ["Customer concentration"],
     "financials": {"Revenue FY26": "₹1,200 Cr", "PAT FY26": "₹180 Cr"}
   }'::jsonb
   where slug = 'some-ipo-slug';
   ```

Empty values are also dropped from every payload, so a source that goes
quiet can never blank out data you already have.

### One caveat: the slug is derived from the company name

`slug` is the primary key and is generated from the company name, so if NSE
changes how a company is spelled ("Acme Industries Ltd" -> "Acme Industries
Limited") the next run inserts a **second row** and the original — along with
its `manual` content and `locked` columns — is orphaned.

It is rare, but check for it after any run that reports more IPOs than you
expected:

```sql
-- Near-duplicate slugs sharing a symbol
select symbol, array_agg(slug), count(*)
from ipos where symbol is not null
group by symbol having count(*) > 1;
```

To merge, copy the curated columns across and delete the stale row:

```sql
update ipos new
set manual = old.manual, locked = old.locked
from ipos old
where new.slug = 'new-slug' and old.slug = 'old-slug';

delete from ipos where slug = 'old-slug';
```

### Health check

Every run logs to the `scrape_runs` table:

```sql
select started_at, ok, records, message, duration_ms
from scrape_runs order by started_at desc limit 20;
```

## 3. Website

```bash
cd web
npm install
cp .env.example .env.local  # fill in Project URL + anon key
npm run dev                 # http://localhost:3333
npm test
```

Or double-click `run-website.bat`. Never run `npm run build` while the dev
server is running.

It is hosted on Hostinger and deploys itself on every push to `main`. Setup
steps: [`DEPLOYMENT.md`](DEPLOYMENT.md).

## 4. Android app

See [`mobile/README.md`](mobile/README.md).

---

## Disclaimer

This is not investment advice. Data comes from NSE and third-party sources —
always verify on NSE/BSE before applying to any IPO.
