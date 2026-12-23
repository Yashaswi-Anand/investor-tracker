-- ===========================================================================
-- DATA CORRECTIONS found in the 23 Dec 2026 audit.  ** OWNER RUNS THIS. **
--
-- Unlike the two schema migrations beside it, this file CHANGES LIVE DATA.
-- Run it AFTER:
--   1. 2026-12-23_subscription_provenance.sql
--   2. 2026-12-23_news_trust.sql   (needed for status 'withdrawn' / 'review')
--
-- Run in: Supabase Dashboard -> SQL Editor (it runs as a role that bypasses
-- RLS; the anon key cannot run any of this). It is one transaction: if any
-- statement fails, nothing changes. Every row it touches is copied first
-- into a backup table, and the ROLLBACK block at the bottom puts each one
-- back. It is safe to run twice (the second run finds nothing left to fix).
--
-- WHAT IT DOES
--   A. Removes stored grey market premiums and the listing estimates made
--      from them. From 17 Dec 2026 the "premium" stored for 28 issues was
--      the issue price itself (Carlsberg 425 on a 404-425 band), so every
--      estimate read as a 100% listing gain. The site no longer publishes a
--      premium at all; the earlier, genuine readings go to the backup too.
--   B. Withdraws published articles that state a grey market premium or a
--      predicted listing price/gain. They are not deleted: status becomes
--      'withdrawn' with a note saying why. The one article ABOUT the SEBI
--      advisory is moved to 'review' so its headline can be corrected
--      ("bans" -> "advises") and re-published by hand.
--   C. Makes each closed issue's subscription columns agree with the
--      category book stored beside them (Carlsberg: total 43.54x over a QIB
--      figure of 0.81x; the book says QIB 115.77x).
--   D. Removes back-to-back duplicate subscription snapshots (Sagar
--      Defence: one 5pm book stored four times, once dated the next day).
--
-- BEFORE YOU RUN: the SELECTs in the "PREVIEW" block can be run on their own
-- to see exactly which rows each step will touch.
-- ===========================================================================

-- ------------------------------------------------------------- PREVIEW ----
-- select slug, gmp, price_band_high, estimated_listing from public.ipos where gmp is not null order by gmp_updated_at desc;
-- select slug, title, published_at from public.news_posts where status = 'published'
--   and (title || ' ' || summary || ' ' || array_to_string(body, ' '))
--       ~* '\mgmp\M|gr[ae]y[\s-]*market|kostak|estimated listing|listing (gains?|value|pop)|(expected|likely|potential) to list'
--   order by published_at desc;

begin;

-- Backup tables. RLS is switched on with no policy, so they are NOT readable
-- through the public API (a table in `public` without RLS would be).
create table if not exists public._backup_20261223_ipos (
  slug text primary key, gmp numeric, gmp_updated_at timestamptz, estimated_listing numeric,
  subscription_qib numeric, subscription_nii numeric, subscription_retail numeric,
  subscription_emp numeric, subscription_total numeric, saved_at timestamptz default now()
);
create table if not exists public._backup_20261223_gmp_history (
  id bigint primary key, slug text, gmp numeric, recorded_at timestamptz
);
create table if not exists public._backup_20261223_news (
  id bigint primary key, status text, tags text[], correction text, review_note text
);
create table if not exists public._backup_20261223_sub_history (
  like public.subscription_history
);
alter table public._backup_20261223_ipos         enable row level security;
alter table public._backup_20261223_gmp_history  enable row level security;
alter table public._backup_20261223_news         enable row level security;
alter table public._backup_20261223_sub_history  enable row level security;

insert into public._backup_20261223_ipos
  (slug, gmp, gmp_updated_at, estimated_listing, subscription_qib, subscription_nii,
   subscription_retail, subscription_emp, subscription_total)
select slug, gmp, gmp_updated_at, estimated_listing, subscription_qib, subscription_nii,
       subscription_retail, subscription_emp, subscription_total
from public.ipos
on conflict (slug) do nothing;

-- ---------------------------------------------------------------- A. GMP --
-- A column an editor locked by hand is left alone, as the scraper leaves it.
update public.ipos
   set gmp = null, gmp_updated_at = null, estimated_listing = null
 where (gmp is not null or estimated_listing is not null or gmp_updated_at is not null)
   and not ('gmp' = any (locked));

-- History rows that recorded the issue price as the premium.
insert into public._backup_20261223_gmp_history (id, slug, gmp, recorded_at)
select h.id, h.slug, h.gmp, h.recorded_at
  from public.gmp_history h
  join public.ipos i on i.slug = h.slug
 where h.recorded_at >= timestamptz '2026-12-17 00:00:00+00'
   and h.gmp in (i.price_band_high, i.price_band_low)
on conflict (id) do nothing;

delete from public.gmp_history h
 using public._backup_20261223_gmp_history b
 where h.id = b.id;

-- --------------------------------------------------------------- B. NEWS --
insert into public._backup_20261223_news (id, status, tags, correction, review_note)
select id, status, tags, correction, review_note
  from public.news_posts
 where status = 'published'
on conflict (id) do nothing;

-- The article about SEBI's advisory is reporting, not a premium: hold it for
-- a corrected headline rather than withdrawing it.
update public.news_posts
   set status = 'review',
       review_note = 'Held 23 Dec 2026. SEBI''s documents (PR 75/2026 of 23 Nov 2026; advisory of 16 Dec 2026) ADVISE regulated entities; the headline says "Bans". Correct the wording, add the SEBI links as sources, then set status back to published with a correction note.'
 where status = 'published'
   and (title || ' ' || summary) ~* '\msebi\M'
   and (title || ' ' || summary) ~* '\mgmp\M|gr[ae]y[\s-]*market';

update public.news_posts
   set status = 'withdrawn',
       updated_at = now(),
       correction = 'Withdrawn on 23 December 2026. This article stated a grey market premium or an expected listing price. From 17 December those figures were wrong (the issue price had been recorded as the premium), and IPO Investor no longer publishes grey market premiums or listing estimates.'
 where status = 'published'
   and (title || ' ' || summary || ' ' || array_to_string(body, ' '))
       ~* '\mgmp\M|gr[ae]y[\s-]*market|kostak|estimated listing|listing (gains?|value|pop)|(expected|likely|potential) to list';

-- Articles whose text is sound and only carried the tag keep their text.
update public.news_posts
   set tags = array_remove(tags, 'gmp')
 where status = 'published' and 'gmp' = any (tags);

-- --------------------------------------------------- C. SUBSCRIPTION ------
-- Only issues whose bidding is over: an open issue is corrected by the next
-- scrape, from a fresher book than the one stored here.
with book as (
  select i.slug,
         max((r->>'times')::numeric) filter (where r->>'key' = 'qib')      as qib,
         max((r->>'times')::numeric) filter (where r->>'key' = 'nii')      as nii,
         max((r->>'times')::numeric) filter (where r->>'key' = 'retail')   as retail,
         max((r->>'times')::numeric) filter (where r->>'key' = 'employee') as emp,
         -- Shares bid over shares offered across the top-level categories.
         -- nii_big and nii_small are parts of nii and are left out, and
         -- multiples are never added together.
         sum((r->>'bid')::numeric)     filter (where r->>'key' in ('qib','nii','retail','employee','shareholder')) as bid,
         sum((r->>'offered')::numeric) filter (where r->>'key' in ('qib','nii','retail','employee','shareholder')) as offered,
         bool_and(r ? 'bid' and r ? 'offered')
                                       filter (where r->>'key' in ('qib','nii','retail','employee','shareholder')) as complete
    from public.ipos i
   cross join lateral jsonb_array_elements(i.details->'category_bids'->'rows') r
   where i.status in ('closed', 'allotment', 'listed')
     and jsonb_typeof(i.details->'category_bids'->'rows') = 'array'
   group by i.slug
)
update public.ipos i
   set subscription_qib    = b.qib,
       subscription_nii    = b.nii,
       subscription_retail = b.retail,
       subscription_emp    = b.emp,
       subscription_total  = case
                               when b.complete and b.offered > 0 then round(b.bid / b.offered, 2)
                               else i.subscription_total
                             end
  from book b
 where b.slug = i.slug
   and not (i.locked && array['subscription_qib','subscription_nii','subscription_retail',
                              'subscription_emp','subscription_total']);

-- ------------------------------------------- D. DUPLICATE SNAPSHOTS -------
insert into public._backup_20261223_sub_history
select h.*
  from public.subscription_history h
 where h.id in (
   select id from (
     select id,
            row(qib, nii, retail, total) as figures,
            lag(row(qib, nii, retail, total)) over (partition by slug order by recorded_at) as previous
       from public.subscription_history
   ) ranked
   where figures is not distinct from previous
 )
   and not exists (select 1 from public._backup_20261223_sub_history b where b.id = h.id);

delete from public.subscription_history h
 using public._backup_20261223_sub_history b
 where h.id = b.id;

-- ---------------------------------------------------------------- RESULT --
select
  (select count(*) from public._backup_20261223_ipos where gmp is not null)                      as premiums_removed,
  (select count(*) from public._backup_20261223_gmp_history)                                     as wrong_history_rows_removed,
  (select count(*) from public.news_posts where status = 'withdrawn')                            as articles_withdrawn,
  (select count(*) from public.news_posts where status = 'review')                               as articles_held_for_review,
  (select count(*) from public._backup_20261223_sub_history)                                     as duplicate_snapshots_removed,
  (select count(*) from public.ipos where gmp is not null)                                       as premiums_left_locked_by_hand;

commit;

-- ===========================================================================
-- ROLLBACK — run as its own query to undo everything above.
--
-- begin;
-- update public.ipos i set
--     gmp = b.gmp, gmp_updated_at = b.gmp_updated_at, estimated_listing = b.estimated_listing,
--     subscription_qib = b.subscription_qib, subscription_nii = b.subscription_nii,
--     subscription_retail = b.subscription_retail, subscription_emp = b.subscription_emp,
--     subscription_total = b.subscription_total
--   from public._backup_20261223_ipos b where b.slug = i.slug;
-- insert into public.gmp_history (slug, gmp, recorded_at)
--   select slug, gmp, recorded_at from public._backup_20261223_gmp_history;
-- update public.news_posts n set
--     status = b.status, tags = b.tags, correction = b.correction, review_note = b.review_note
--   from public._backup_20261223_news b where b.id = n.id;
-- insert into public.subscription_history overriding system value
--   select * from public._backup_20261223_sub_history on conflict do nothing;
-- commit;
--
-- Once you are satisfied (a few weeks), the backups can go:
--   drop table public._backup_20261223_ipos, public._backup_20261223_gmp_history,
--              public._backup_20261223_news, public._backup_20261223_sub_history;
-- ===========================================================================
