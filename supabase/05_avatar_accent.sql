-- Profile picture + per-user accent colour + leaderboard without admins.
alter table public.profiles add column if not exists avatar_url text;
alter table public.profiles add column if not exists accent int not null default 0;
grant update (display_name, daily_goal_minutes, is_active, avatar_url, accent)
  on public.profiles to authenticated;

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do update set public = true;

drop policy if exists "avatars read" on storage.objects;
create policy "avatars read" on storage.objects
  for select using (bucket_id = 'avatars');
drop policy if exists "avatars insert own" on storage.objects;
create policy "avatars insert own" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "avatars update own" on storage.objects;
create policy "avatars update own" on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "avatars delete own" on storage.objects;
create policy "avatars delete own" on storage.objects
  for delete to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

create or replace function public.leaderboard(p_limit int default 20)
returns table (user_id uuid, display_name text, points int, streak int)
language sql stable security definer set search_path = public as $$
  select id, coalesce(display_name, split_part(email, '@', 1)), points, streak
  from profiles
  where not is_admin and is_active
  order by points desc, streak desc limit least(p_limit, 100);
$$;
