-- =====================================================================
-- BEAT THE SCROLL : admin places + photos. Run AFTER schema.sql.
-- Safe to re-run.
-- =====================================================================

-- Places added by admins (shown to students next to Geoapify results).
create table if not exists public.places (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) >= 2),
  address text not null default '',
  category text not null default 'Study centre'
    check (category in ('Library', 'Café', 'Study centre')),
  description text,
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  photo_url text,
  created_by uuid references auth.users (id) default auth.uid(),
  created_at timestamptz not null default now()
);
alter table public.places enable row level security;

drop policy if exists "places read" on public.places;
create policy "places read" on public.places
  for select using (auth.uid() is not null);
drop policy if exists "places admin insert" on public.places;
create policy "places admin insert" on public.places
  for insert with check (public.is_admin());
drop policy if exists "places admin update" on public.places;
create policy "places admin update" on public.places
  for update using (public.is_admin());
drop policy if exists "places admin delete" on public.places;
create policy "places admin delete" on public.places
  for delete using (public.is_admin());

-- Admin analytics: admins may read everyone's favourites.
drop policy if exists "fav read own" on public.favourites;
create policy "fav read own" on public.favourites
  for select using (auth.uid() = user_id or public.is_admin());

-- Admins may read all sessions (charts). (Also in schema.sql.)
drop policy if exists "sessions read own" on public.study_sessions;
create policy "sessions read own" on public.study_sessions
  for select using (auth.uid() = user_id or public.is_admin());

-- ---------- Storage bucket for place photos (public read) ----------
insert into storage.buckets (id, name, public)
values ('place-photos', 'place-photos', true)
on conflict (id) do update set public = true;

drop policy if exists "place photos read" on storage.objects;
create policy "place photos read" on storage.objects
  for select using (bucket_id = 'place-photos');
drop policy if exists "place photos admin insert" on storage.objects;
create policy "place photos admin insert" on storage.objects
  for insert to authenticated with check (bucket_id = 'place-photos' and public.is_admin());
drop policy if exists "place photos admin update" on storage.objects;
create policy "place photos admin update" on storage.objects
  for update to authenticated using (bucket_id = 'place-photos' and public.is_admin());
drop policy if exists "place photos admin delete" on storage.objects;
create policy "place photos admin delete" on storage.objects
  for delete to authenticated using (bucket_id = 'place-photos' and public.is_admin());

-- Table privileges (RLS above still decides which rows).
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.places to authenticated;
grant select on public.profiles, public.study_sessions to authenticated;
grant select, insert, update, delete on public.favourites, public.reviews to authenticated;
