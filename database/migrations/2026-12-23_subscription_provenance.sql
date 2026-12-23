-- ===========================================================================
-- Subscription provenance: which exchanges a figure covers, and when the
-- exchange says it was true.
--
-- Run once in: Supabase Dashboard -> SQL Editor -> New query -> Run.
-- Safe to run again: every statement is idempotent.
-- Backward compatible: only adds nullable columns and an index. The scraper
-- works before and after this is applied (it drops the new columns and
-- warns until they exist), and older website/app builds ignore them.
--
-- WHY. subscription_history had one timestamp, recorded_at, which is when
-- OUR job wrote the row. NSE's book for Sagar Defence stood at its 5pm
-- reading from 17:00 IST on 22 Dec until bidding resumed the next morning;
-- four runs in that window each wrote the same figures under a new
-- recorded_at, the last of them on the 23rd, and the day-wise table showed
-- a second day of bidding that had not happened.
--
--   source_at   the exchange's own "as on" time for the book (IST instant).
--   scope       'all' = NSE and BSE combined, 'nse' = NSE's book alone.
--               NULL on rows written before this migration: unknown.
--   emp         the employee category, which the table never carried.
--
-- ROLLBACK (also idempotent; loses only the three new columns' contents):
--   drop index if exists public.sub_history_source_idx;
--   alter table public.subscription_history
--     drop column if exists source_at,
--     drop column if exists scope,
--     drop column if exists emp;
-- ===========================================================================

alter table public.subscription_history
  add column if not exists source_at timestamptz,
  add column if not exists scope     text,
  add column if not exists emp       numeric;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'subscription_history_scope_check'
  ) then
    alter table public.subscription_history
      add constraint subscription_history_scope_check
      check (scope is null or scope in ('all', 'nse'));
  end if;
end $$;

comment on column public.subscription_history.source_at is
  'When the exchange says these figures were true (its own "as on" stamp). recorded_at is only when we wrote the row.';
comment on column public.subscription_history.scope is
  'all = NSE and BSE combined; nse = NSE book alone; null = written before 2026-12-23, unknown.';

-- One row per (issue, exchange observation). NULLs are distinct in a unique
-- index, so rows without a source time are unaffected.
create unique index if not exists sub_history_source_idx
  on public.subscription_history (slug, source_at);
