-- =====================================================================
-- BEAT THE SCROLL : full schema. Run ONCE in Supabase > SQL Editor.
-- Safe to re-run (drops/recreates functions & policies).
-- Make yourself admin afterwards:
--   update public.profiles set is_admin = true where email = 'you@example.com';
-- =====================================================================

-- ---------- PROFILES ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  display_name text,
  points int not null default 0,
  streak int not null default 0,
  best_streak int not null default 0,
  last_study_date date,
  daily_goal_minutes int not null default 120 check (daily_goal_minutes between 10 and 960),
  is_admin boolean not null default false,
  created_at timestamptz not null default now()
);

-- Auto-create a profile for each new user.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, display_name)
  values (new.id, new.email, coalesce(nullif(new.raw_user_meta_data->>'display_name', ''), split_part(new.email, '@', 1)))
  on conflict (id) do nothing;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Profiles for users who signed up before this script ran.
insert into public.profiles (id, email, display_name)
select id, email, split_part(email, '@', 1) from auth.users
on conflict (id) do nothing;

-- is_admin() helper (security definer avoids RLS recursion).
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((select is_admin from public.profiles where id = auth.uid()), false);
$$;

-- ---------- STUDY SESSIONS ----------
create table if not exists public.study_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null default 'Focus session',
  duration_minutes int not null check (duration_minutes between 1 and 240),
  started_at timestamptz not null default now(),   -- SERVER time
  completed_at timestamptz,                         -- SERVER time
  focused_seconds int not null default 0,
  status text not null default 'running' check (status in ('running', 'completed', 'cancelled')),
  points int not null default 0
);
create index if not exists study_sessions_user_idx on public.study_sessions (user_id, started_at desc);

-- ---------- FAVOURITES ----------
create table if not exists public.favourites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  place_id text not null,
  name text not null,
  address text,
  category text,
  lat double precision not null,
  lng double precision not null,
  created_at timestamptz not null default now(),
  unique (user_id, place_id)
);

-- ---------- REVIEWS ----------
create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  user_name text,
  place_id text not null,
  place_name text,
  rating int not null check (rating between 1 and 5),
  comment text not null check (char_length(trim(comment)) between 3 and 500),
  is_hidden boolean not null default false,          -- admin moderation
  created_at timestamptz not null default now(),
  unique (user_id, place_id)                         -- one review per place per user
);
create index if not exists reviews_place_idx on public.reviews (place_id);

-- ---------- ROW LEVEL SECURITY ----------
alter table public.profiles enable row level security;
alter table public.study_sessions enable row level security;
alter table public.favourites enable row level security;
alter table public.reviews enable row level security;

drop policy if exists "profiles read own or admin" on public.profiles;
create policy "profiles read own or admin" on public.profiles
  for select using (auth.uid() = id or public.is_admin());
drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles
  for update using (auth.uid() = id);
-- Users may only change these columns. points/streak/is_admin are server-only.
revoke update on public.profiles from authenticated, anon;
grant update (display_name, daily_goal_minutes) on public.profiles to authenticated;

-- Sessions: read own only. NO insert/update policy: all writes go through
-- start_session / complete_session / cancel_session below (anti-cheat).
drop policy if exists "sessions read own" on public.study_sessions;
create policy "sessions read own" on public.study_sessions
  for select using (auth.uid() = user_id or public.is_admin());

drop policy if exists "fav read own" on public.favourites;
create policy "fav read own" on public.favourites for select using (auth.uid() = user_id or public.is_admin());
drop policy if exists "fav insert own" on public.favourites;
create policy "fav insert own" on public.favourites for insert with check (auth.uid() = user_id);
drop policy if exists "fav delete own" on public.favourites;
create policy "fav delete own" on public.favourites for delete using (auth.uid() = user_id);

drop policy if exists "reviews read" on public.reviews;
create policy "reviews read" on public.reviews
  for select using (auth.uid() is not null and (not is_hidden or auth.uid() = user_id or public.is_admin()));
drop policy if exists "reviews insert own" on public.reviews;
create policy "reviews insert own" on public.reviews
  for insert with check (auth.uid() = user_id and not is_hidden);
drop policy if exists "reviews update own or admin" on public.reviews;
create policy "reviews update own or admin" on public.reviews
  for update using (auth.uid() = user_id or public.is_admin());
drop policy if exists "reviews delete own or admin" on public.reviews;
create policy "reviews delete own or admin" on public.reviews
  for delete using (auth.uid() = user_id or public.is_admin());
-- Only admins can hide reviews (column guard).
create or replace function public.guard_review_hidden()
returns trigger language plpgsql as $$
begin
  if new.is_hidden is distinct from old.is_hidden and not public.is_admin() then
    raise exception 'Only admins can hide or show reviews';
  end if;
  return new;
end $$;
drop trigger if exists reviews_guard_hidden on public.reviews;
create trigger reviews_guard_hidden before update on public.reviews
  for each row execute function public.guard_review_hidden();

-- ---------- ANTI-CHEAT SESSION FUNCTIONS ----------
-- Start: server stamps started_at. Any other running session of this user
-- (other device / app restart) is cancelled, so only one can ever earn points.
create or replace function public.start_session(p_duration int, p_title text default 'Focus session')
returns public.study_sessions language plpgsql security definer set search_path = public as $$
declare s public.study_sessions;
begin
  if auth.uid() is null then raise exception 'Not logged in'; end if;
  update study_sessions set status = 'cancelled'
    where user_id = auth.uid() and status = 'running';
  insert into study_sessions (user_id, duration_minutes, title)
    values (auth.uid(), p_duration, coalesce(nullif(trim(p_title), ''), 'Focus session'))
    returning * into s;
  return s;
end $$;

-- Complete: points are awarded ONLY here, ONLY once (status must be running),
-- and ONLY if real server time elapsed >= the planned duration.
-- Pauses / leaving the app only make elapsed time longer, never shorter,
-- so changing the phone clock cannot speed it up.
create or replace function public.complete_session(p_id uuid, p_focused_seconds int)
returns public.study_sessions language plpgsql security definer set search_path = public as $$
declare
  s public.study_sessions;
  elapsed int;
  pts int;
  today date := (now() at time zone 'Asia/Karachi')::date;
  p public.profiles;
begin
  select * into s from study_sessions
    where id = p_id and user_id = auth.uid() for update;
  if not found then raise exception 'Session not found'; end if;
  if s.status <> 'running' then raise exception 'Session already %', s.status; end if;

  elapsed := extract(epoch from (now() - s.started_at))::int;
  if elapsed + 5 < s.duration_minutes * 60 then
    raise exception 'Session finished too early (% of % seconds). No points awarded.',
      elapsed, s.duration_minutes * 60;
  end if;

  pts := s.duration_minutes;                                   -- 1 point per minute
  if s.duration_minutes >= 45 then pts := pts + 10; end if;    -- long-session bonus

  update study_sessions
    set status = 'completed', completed_at = now(), points = pts,
        focused_seconds = least(greatest(p_focused_seconds, 0), s.duration_minutes * 60)
    where id = p_id returning * into s;

  select * into p from profiles where id = auth.uid() for update;
  update profiles set
    points = points + pts,
    streak = case
      when p.last_study_date = today then p.streak
      when p.last_study_date = today - 1 then p.streak + 1
      else 1 end,
    best_streak = greatest(best_streak, case
      when p.last_study_date = today then p.streak
      when p.last_study_date = today - 1 then p.streak + 1
      else 1 end),
    last_study_date = today
  where id = auth.uid();
  return s;
end $$;

create or replace function public.cancel_session(p_id uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  update study_sessions set status = 'cancelled'
    where id = p_id and user_id = auth.uid() and status = 'running';
end $$;

-- Leaderboard: exposes only name + points + streak (profiles RLS stays private).
create or replace function public.leaderboard(p_limit int default 20)
returns table (user_id uuid, display_name text, points int, streak int)
language sql stable security definer set search_path = public as $$
  select id, coalesce(display_name, split_part(email, '@', 1)), points, streak
  from profiles order by points desc, streak desc limit least(p_limit, 100);
$$;

grant execute on function public.start_session(int, text) to authenticated;
grant execute on function public.complete_session(uuid, int) to authenticated;
grant execute on function public.cancel_session(uuid) to authenticated;
grant execute on function public.leaderboard(int) to authenticated;
grant execute on function public.is_admin() to authenticated;

-- Next: run supabase/02_admin_places.sql (admin places + photo bucket).

-- ---------- TABLE PRIVILEGES (some projects don't grant these by default) ----------
grant usage on schema public to authenticated;
grant select on public.profiles, public.study_sessions to authenticated;
grant update (display_name, daily_goal_minutes) on public.profiles to authenticated;
grant select, insert, update, delete on public.favourites, public.reviews to authenticated;
