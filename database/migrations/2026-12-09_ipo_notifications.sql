-- ===========================================================================
-- IPO notifications — event log and per-device delivery log.
-- Run once in: Supabase Dashboard -> SQL Editor -> New query -> Run.
-- Safe to run again: every statement is idempotent.
--
-- Where the rest lives, and why it is split:
--   * Preferences and device tokens are in FIRESTORE, next to the reader's
--     account (users/{uid}) — see firebase/firestore.rules. Readers are
--     Firebase users, and Firestore rules are what let a browser write its
--     own settings without a server of ours in between.
--   * What was sent, to which device, is HERE, written only by the
--     scheduler with the service-role key. Postgres unique constraints are
--     what make sending idempotent.
--
-- DUPLICATE PREVENTION, IN ONE SENTENCE: a device receives an event only if
-- the scheduler first managed to INSERT the (event_key, device_id) row, and
-- the primary key / unique constraint makes that insert succeed exactly once.
-- ===========================================================================

-- ---------------------------------------------------------------------------
-- notification_events : one row per IPO event ever announced.
--
-- event_key is the identity of the event, and so the unit of "never twice":
--   {slug}:new_ipo                    — once per IPO, ever
--   {slug}:ipo_open:{date}            — the day bidding opens
--   {slug}:ipo_closing:{date}         — the last day of bidding
--   {slug}:allotment:{date}           — the scheduled allotment day
--   {slug}:listing:{date}             — the scheduled listing day
--   {slug}:listing_result             — once, when the real listing price lands
--
-- The date is in the key for the four calendar events on purpose: if an
-- issuer moves its dates, the new date is a new event and readers hear about
-- the real day, not the cancelled one.
-- ---------------------------------------------------------------------------
create table if not exists public.notification_events (
  event_key    text primary key,
  slug         text not null references public.ipos (slug) on delete cascade,
  type         text not null check (type in (
                 'new_ipo', 'ipo_open', 'ipo_closing',
                 'allotment', 'listing', 'listing_result')),
  event_date   date not null,               -- IST calendar date it belongs to
  title        text not null,               -- English wording, for the feed
  body         text not null,
  url          text not null,               -- app path, e.g. /ipo/abc-limited
  status       text not null default 'sending'
               check (status in ('sending', 'sent', 'failed')),
  recipients   integer not null default 0,
  delivered    integer not null default 0,
  failed       integer not null default 0,
  error        text,
  created_at   timestamptz not null default now(),
  sent_at      timestamptz
);

create index if not exists notification_events_sent_idx
  on public.notification_events (sent_at desc)
  where status = 'sent';

-- ---------------------------------------------------------------------------
-- notification_deliveries : one row per (event, device). The unique pair is
-- the duplicate guard: a second scheduler run, a crashed run being resumed,
-- or two runs at once can all attempt the insert, and only one wins.
--
-- status:
--   sending        claimed, the push request is in flight
--   sent           FCM accepted it
--   failed         temporary failure; retried (attempts < 3) while the
--                  event is still current
--   invalid_token  FCM says the token is dead; the device was removed
--   rejected       permanent failure that a retry cannot fix
--   unknown        a run died between claiming and recording; deliberately
--                  NOT retried, because it may have been delivered and a
--                  missed alert is better than a duplicate one
-- ---------------------------------------------------------------------------
create table if not exists public.notification_deliveries (
  id           bigint generated always as identity primary key,
  event_key    text not null references public.notification_events (event_key)
               on delete cascade,
  device_id    text not null,               -- Firestore push_devices doc id
  user_id      text,                        -- Firebase uid; null if signed out
  platform     text,                        -- web | android | ios
  status       text not null default 'sending'
               check (status in ('sending', 'sent', 'failed', 'invalid_token',
                                 'rejected', 'unknown')),
  attempts     integer not null default 1,
  error        text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  sent_at      timestamptz,
  constraint notification_deliveries_once unique (event_key, device_id)
);

create index if not exists notification_deliveries_retry_idx
  on public.notification_deliveries (status, updated_at);

drop trigger if exists notification_deliveries_touch on public.notification_deliveries;
create trigger notification_deliveries_touch
  before update on public.notification_deliveries
  for each row execute function public.touch_updated_at();

-- ---------------------------------------------------------------------------
-- Row Level Security.
--
-- Deliveries are private: they hold Firebase uids and device ids. No anon or
-- authenticated policy exists, so only the service role (the scheduler) can
-- touch them.
--
-- Sent events are public, read-only: they are the same alert text every
-- subscriber received, carry nothing about any reader, and feed the "Recent
-- alerts" list on the settings page.
-- ---------------------------------------------------------------------------
alter table public.notification_events      enable row level security;
alter table public.notification_deliveries  enable row level security;

drop policy if exists "public read sent notification events" on public.notification_events;
create policy "public read sent notification events" on public.notification_events
  for select to anon, authenticated using (status = 'sent');
