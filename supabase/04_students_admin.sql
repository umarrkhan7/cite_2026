-- Student deactivation + admin edits. Safe to re-run.
alter table public.profiles add column if not exists is_active boolean not null default true;

drop policy if exists "profiles admin update" on public.profiles;
create policy "profiles admin update" on public.profiles
  for update using (public.is_admin());
grant update (display_name, daily_goal_minutes, is_active) on public.profiles to authenticated;

-- Only admins may change is_active / is_admin / points.
create or replace function public.guard_profile_admin_cols()
returns trigger language plpgsql as $$
begin
  if (new.is_active is distinct from old.is_active) and not public.is_admin() then
    raise exception 'Only admins can activate or deactivate accounts';
  end if;
  return new;
end $$;
drop trigger if exists profiles_guard_admin_cols on public.profiles;
create trigger profiles_guard_admin_cols before update on public.profiles
  for each row execute function public.guard_profile_admin_cols();

-- Deactivated students cannot start sessions.
create or replace function public.start_session(p_duration int, p_title text default 'Focus session')
returns public.study_sessions language plpgsql security definer set search_path = public as $$
declare s public.study_sessions;
begin
  if auth.uid() is null then raise exception 'Not logged in'; end if;
  if not coalesce((select is_active from profiles where id = auth.uid()), true) then
    raise exception 'Your account is deactivated. Contact the admin at admin@gmail.com';
  end if;
  update study_sessions set status = 'cancelled'
    where user_id = auth.uid() and status = 'running';
  insert into study_sessions (user_id, duration_minutes, title)
    values (auth.uid(), p_duration, coalesce(nullif(trim(p_title), ''), 'Focus session'))
    returning * into s;
  return s;
end $$;
