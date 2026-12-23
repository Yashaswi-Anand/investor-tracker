-- ===========================================================================
-- News: sources, review state, corrections.
--
-- Run once in: Supabase Dashboard -> SQL Editor -> New query -> Run.
-- Safe to run again. Backward compatible: adds nullable columns and widens
-- one check constraint. The news writer works before and after (it stores
-- without the new columns, and holds 'review' articles as 'rejected', until
-- this has been applied). Readers still see status = 'published' only.
--
--   sources      [{label, url|path, kind, note}] — the report the facts came
--                from, the offer document, our own data page.
--   updated_at   set when an article's text is changed after publication.
--   correction   what was changed and why, shown to readers under the text.
--   review_note  why an article is being held (status = 'review').
--
--   status 'review'     written, not published; a person must read it.
--   status 'withdrawn'  was published, taken down; kept for the record.
--
-- ROLLBACK:
--   update public.news_posts set status = 'rejected'
--     where status in ('review', 'withdrawn');   -- these stay unpublished
--   alter table public.news_posts drop constraint if exists news_posts_status_check;
--   alter table public.news_posts add constraint news_posts_status_check
--     check (status in ('published', 'rejected'));
--   alter table public.news_posts
--     drop column if exists sources, drop column if exists updated_at,
--     drop column if exists correction, drop column if exists review_note;
-- ===========================================================================

alter table public.news_posts
  add column if not exists sources     jsonb not null default '[]'::jsonb,
  add column if not exists updated_at  timestamptz,
  add column if not exists correction  text,
  add column if not exists review_note text;

alter table public.news_posts drop constraint if exists news_posts_status_check;
alter table public.news_posts add constraint news_posts_status_check
  check (status in ('published', 'rejected', 'review', 'withdrawn'));

-- The read policy is unchanged on purpose: anon sees published rows only,
-- so 'review' and 'withdrawn' text is never served.
