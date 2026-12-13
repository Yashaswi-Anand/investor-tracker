-- AI photos for news articles (scraper/news_images.py).
--
-- Run once in the Supabase SQL editor. Safe to run again.
--
-- 1. news_posts.image_url: the article's AI photo, or null. Null means the
--    website and the app show the article's branded card instead.
-- 2. A public Storage bucket for the photos. Public = anyone can VIEW a
--    photo by its URL (the site and the app need that). Only the scraper,
--    with the service key, can upload; there is no upload policy for anyone
--    else, and the bucket only takes JPEG/PNG/WebP up to 2 MB.

alter table public.news_posts add column if not exists image_url text;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('news-images', 'news-images', true, 2097152,
        array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;
