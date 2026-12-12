-- Allow custom session lengths (1-240 minutes).
alter table public.study_sessions drop constraint if exists study_sessions_duration_minutes_check;
alter table public.study_sessions add constraint study_sessions_duration_minutes_check
  check (duration_minutes between 1 and 240);
