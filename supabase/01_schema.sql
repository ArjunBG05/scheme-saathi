-- STEP 1 of 4: tables and security. Paste this whole file into Supabase -> SQL Editor -> Run.

create table if not exists schemes (
  id            text primary key,
  name          text not null,
  level         text not null,            -- 'Central' or 'Maharashtra'
  category      text not null,
  benefit       text not null,
  apply_url     text,
  source_url    text,
  verified_note text,
  last_verified date
);

-- One row per eligibility condition ("criteria" in the slides).
--   grp = 0 : the condition must pass (AND)
--   grp > 0 : conditions sharing the same (scheme_id, grp) are alternatives (OR)
--   op      : '>=', '<=', '=', 'IN' (comma separated list in value)
create table if not exists rules (
  id        bigint generated always as identity primary key,
  scheme_id text not null references schemes(id) on delete cascade,
  grp       int  not null default 0,
  field     text not null,
  op        text not null check (op in ('>=', '<=', '=', 'IN')),
  value     text not null
);

create table if not exists documents (
  id        bigint generated always as identity primary key,
  scheme_id text not null references schemes(id) on delete cascade,
  doc       text not null
);

-- Conditions we cannot check from the questions asked: shown as "Also check".
create table if not exists notes (
  id        bigint generated always as identity primary key,
  scheme_id text not null references schemes(id) on delete cascade,
  note      text not null
);

-- The feedback loop: requests that found no match, or that users report as missing.
-- No name, phone or Aadhaar is ever stored; only the free text and the answers given.
create table if not exists gap_log (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  kind       text not null check (kind in ('auto', 'user')),
  message    text,
  lang       text,
  profile    jsonb
);

-- Row Level Security: the app (anon key) can READ scheme data and only ADD gap-log rows.
alter table schemes   enable row level security;
alter table rules     enable row level security;
alter table documents enable row level security;
alter table notes     enable row level security;
alter table gap_log   enable row level security;

drop policy if exists "public read schemes"   on schemes;
drop policy if exists "public read rules"     on rules;
drop policy if exists "public read documents" on documents;
drop policy if exists "public read notes"     on notes;
drop policy if exists "public add gap log"    on gap_log;

create policy "public read schemes"   on schemes   for select to anon, authenticated using (true);
create policy "public read rules"     on rules     for select to anon, authenticated using (true);
create policy "public read documents" on documents for select to anon, authenticated using (true);
create policy "public read notes"     on notes     for select to anon, authenticated using (true);
create policy "public add gap log"    on gap_log   for insert to anon, authenticated with check (true);

grant select on schemes, rules, documents, notes to anon, authenticated;
grant insert on gap_log to anon, authenticated;
