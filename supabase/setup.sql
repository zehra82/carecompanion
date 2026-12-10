-- CareCompanion AI: database setup for Supabase.
-- Paste all of this into Supabase: SQL Editor, New query, then Run. Run it once.
-- All residents are made up (ids r1 to r14 in app/index.html). Never store real people here.
--
-- Who may do what: the app uses the PUBLIC "publishable" key, which works as the "anon" role.
-- Row level security (RLS) and the grants below allow anon to:
--   read every table, add rows, and change ONLY the status of a repair request.
-- anon can never delete, empty a table, or change any other column.
-- Only the project owner, signed in to the Supabase dashboard, can reset (see reset.sql).

-- 1. Tables ---------------------------------------------------------------

create table public.requests (
  id          uuid primary key default gen_random_uuid(),
  resident_id text not null check (resident_id ~ '^r[0-9]{1,2}$'),
  category    text not null check (category in ('Plumbing','Lights','Heating / AC','TV / Phone','Door / Lock','Other')),
  details     text not null check (char_length(details) between 1 and 500),
  urgent      boolean not null default false,
  status      text not null default 'new' check (status in ('new','asg','done')),
  created_at  timestamptz not null default now()
);

create table public.checkins (
  id          uuid primary key default gen_random_uuid(),
  resident_id text not null check (resident_id ~ '^r[0-9]{1,2}$'),
  place       text not null check (place in ('My room','Dining room','Activity room','Garden','Café corner','Library','Outing with family','Doctor appointment')),
  created_at  timestamptz not null default now()
);

-- Sign-ups are kept as a list of events ("going" or "not going"); the newest one counts.
-- That way nothing ever needs to be deleted.
create table public.signups (
  id          uuid primary key default gen_random_uuid(),
  resident_id text not null check (resident_id ~ '^r[0-9]{1,2}$'),
  activity_id text not null check (activity_id ~ '^a[0-9]{1,2}$'),
  going       boolean not null,
  created_at  timestamptz not null default now()
);

create table public.wishes (
  id          uuid primary key default gen_random_uuid(),
  resident_id text not null check (resident_id ~ '^r[0-9]{1,2}$'),
  wish        text not null check (char_length(wish) between 1 and 300),
  created_at  timestamptz not null default now()
);

create table public.feedback (
  id          uuid primary key default gen_random_uuid(),
  score       int  not null check (score between 1 and 5),
  view_name   text not null check (view_name in ('Resident view','Staff view','Family view')),
  task        text not null default '' check (char_length(task) <= 200),
  comment     text not null default '' check (char_length(comment) <= 1000),
  created_at  timestamptz not null default now()
);

-- 2. Row level security: on for every table -------------------------------

alter table public.requests enable row level security;
alter table public.checkins enable row level security;
alter table public.signups  enable row level security;
alter table public.wishes   enable row level security;
alter table public.feedback enable row level security;

-- 3. Grants: first take everything away, then give back only what the app needs.
--    Listing columns on insert means the app can't set status or created_at itself.

revoke all on public.requests, public.checkins, public.signups, public.wishes, public.feedback
  from anon, authenticated;

grant select on public.requests, public.checkins, public.signups, public.wishes, public.feedback to anon;

grant insert (id, resident_id, category, details, urgent) on public.requests to anon;
grant update (status)                                     on public.requests to anon;
grant insert (id, resident_id, place)                     on public.checkins to anon;
grant insert (id, resident_id, activity_id, going)        on public.signups  to anon;
grant insert (id, resident_id, wish)                      on public.wishes   to anon;
grant insert (id, score, view_name, task, comment)        on public.feedback to anon;

-- 4. Policies: which rows anon may read, add or change ----------------------

create policy "demo: anyone can read"   on public.requests for select to anon using (true);
create policy "demo: anyone can add"    on public.requests for insert to anon with check (status = 'new');
create policy "demo: anyone can update status" on public.requests for update to anon using (true) with check (true);

create policy "demo: anyone can read"   on public.checkins for select to anon using (true);
create policy "demo: anyone can add"    on public.checkins for insert to anon with check (true);

create policy "demo: anyone can read"   on public.signups  for select to anon using (true);
create policy "demo: anyone can add"    on public.signups  for insert to anon with check (true);

create policy "demo: anyone can read"   on public.wishes   for select to anon using (true);
create policy "demo: anyone can add"    on public.wishes   for insert to anon with check (true);

create policy "demo: anyone can read"   on public.feedback for select to anon using (true);
create policy "demo: anyone can add"    on public.feedback for insert to anon with check (true);

-- 5. Starting demo data: three made-up repair requests -----------------------

insert into public.requests (resident_id, category, details, urgent, status, created_at) values
  ('r3', 'Plumbing',     'Bathroom sink drips all night.',        false, 'asg',  now() - interval '5 hours'),
  ('r6', 'Lights',       'Hallway light outside my door is out.', false, 'new',  now() - interval '90 minutes'),
  ('r1', 'Heating / AC', 'Room feels cold in the morning.',       false, 'done', now() - interval '26 hours');
