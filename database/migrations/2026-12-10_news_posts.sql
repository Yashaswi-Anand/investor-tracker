-- ===========================================================================
-- news_posts — IPO news written by IPO Investor.
-- Run once in: Supabase Dashboard -> SQL Editor -> New query -> Run.
-- Safe to run again: every statement is idempotent.
--
-- Where the rows come from: scraper/news_writer.py reads the day's IPO
-- headlines, asks an AI model to write an ORIGINAL short article from the
-- reported facts plus our own IPO data (price band, dates, GMP,
-- subscription), checks that no sentence was copied, and inserts it here.
-- Nothing from the publisher is stored or shown: no text, no images, no link.
--
-- source_key is the sha256 of the source story's URL. It is the duplicate
-- guard (one article per story, ever) and nothing else; the URL itself is
-- never stored. Rejected attempts are kept with status 'rejected' so the
-- same story is not sent to the model again on every run.
-- ===========================================================================

create table if not exists public.news_posts (
  id            bigint generated always as identity primary key,
  slug          text not null unique,          -- /news/{slug}
  source_key    text not null unique,          -- sha256(source url), dedupe only
  status        text not null default 'published'
                check (status in ('published', 'rejected')),
  title         text not null,
  summary       text not null,                 -- one or two sentences
  body          text[] not null default '{}',  -- paragraphs, plain text
  company       text,                          -- company the story is about
  ipo_slug      text references public.ipos (slug) on delete set null,
  tags          text[] not null default '{}',
  reject_reason text,
  published_at  timestamptz not null default now(),
  created_at    timestamptz not null default now()
);

create index if not exists news_posts_published_idx
  on public.news_posts (published_at desc)
  where status = 'published';

create index if not exists news_posts_ipo_idx
  on public.news_posts (ipo_slug, published_at desc)
  where status = 'published';

-- Readers see published articles only. Writes need the service-role key,
-- which only the scraper has.
alter table public.news_posts enable row level security;

drop policy if exists "public read published news" on public.news_posts;
create policy "public read published news" on public.news_posts
  for select using (status = 'published');
