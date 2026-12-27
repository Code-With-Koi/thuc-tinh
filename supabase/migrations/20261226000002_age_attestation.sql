create table public.user_age_attestations (
  user_id uuid primary key references auth.users(id) on delete cascade,
  attested_at timestamptz not null default now(),
  policy_version text not null
);

alter table public.user_age_attestations enable row level security;
revoke all on public.user_age_attestations from public, anon, authenticated;

alter table public.profiles drop column if exists age_verified;

create or replace function public.attest_age_16_plus()
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := auth.uid();
  v_policy_version constant text := 'age-16-v1';
begin
  if v_user_id is null then
    raise exception 'Unauthorized';
  end if;

  insert into public.user_age_attestations (user_id, attested_at, policy_version)
  values (v_user_id, clock_timestamp(), v_policy_version)
  on conflict (user_id) do update
  set attested_at = excluded.attested_at,
      policy_version = excluded.policy_version
  where public.user_age_attestations.policy_version
    is distinct from excluded.policy_version;

  return true;
end;
$$;

create or replace function public.has_current_age_attestation()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public, auth
as $$
  select auth.uid() is not null
    and exists (
      select 1
      from public.user_age_attestations
      where user_id = auth.uid()
        and policy_version = 'age-16-v1'
    );
$$;

revoke all on function public.attest_age_16_plus() from public, anon, authenticated;
grant execute on function public.attest_age_16_plus() to authenticated;
revoke all on function public.has_current_age_attestation() from public, anon, authenticated;
grant execute on function public.has_current_age_attestation() to authenticated;

drop policy if exists "Users can view their own profile" on public.profiles;
create policy "Users can view their own profile with current age attestation"
  on public.profiles
  for select
  using (
    auth.uid() = user_id
    and public.has_current_age_attestation()
  );

create or replace function public.create_initial_profile(
  p_nickname text,
  p_class text,
  p_goal text default null,
  p_free_minutes integer default null,
  p_activity_level text default null
)
returns public.profiles
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := auth.uid();
  v_str int := 1;
  v_int int := 1;
  v_fin int := 1;
  v_profile public.profiles;
begin
  if v_user_id is null then
    raise exception 'Unauthorized: User is not authenticated';
  end if;

  if not public.has_current_age_attestation() then
    raise exception 'Age attestation required';
  end if;

  if exists (select 1 from public.profiles where user_id = v_user_id) then
    raise exception 'Profile already exists for this user';
  end if;

  if p_class not in ('warrior', 'scholar', 'merchant') then
    raise exception 'Invalid class: %', p_class;
  end if;

  if p_class = 'warrior' then
    v_str := v_str + 1;
  elsif p_class = 'scholar' then
    v_int := v_int + 1;
  elsif p_class = 'merchant' then
    v_fin := v_fin + 1;
  end if;

  insert into public.profiles (
    user_id,
    nickname,
    class,
    level,
    xp,
    str,
    int,
    fin,
    survey_goal,
    survey_free_minutes,
    survey_activity_level
  )
  values (
    v_user_id,
    p_nickname,
    p_class,
    1,
    0,
    v_str,
    v_int,
    v_fin,
    p_goal,
    p_free_minutes,
    p_activity_level
  )
  returning * into v_profile;

  return v_profile;
end;
$$;

revoke all on function public.create_initial_profile(text, text, text, integer, text)
  from public, anon;
grant execute on function public.create_initial_profile(text, text, text, integer, text)
  to authenticated;

alter function public.get_daily_quests() rename to get_daily_quests_unchecked;
alter function public.get_daily_quests_unchecked()
  set search_path to 'pg_catalog, public, auth';
revoke all on function public.get_daily_quests_unchecked() from public, anon, authenticated;

create function public.get_daily_quests()
returns setof json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
begin
  if auth.uid() is null then
    raise exception 'Unauthorized';
  end if;

  if not public.has_current_age_attestation() then
    raise exception 'Age attestation required';
  end if;

  return query select * from public.get_daily_quests_unchecked();
end;
$$;

revoke all on function public.get_daily_quests() from public, anon;
grant execute on function public.get_daily_quests() to authenticated;

alter function public.complete_quest(uuid, text, text) rename to complete_quest_unchecked;
alter function public.complete_quest_unchecked(uuid, text, text)
  set search_path to 'pg_catalog, public, auth';
revoke all on function public.complete_quest_unchecked(uuid, text, text)
  from public, anon, authenticated;

create function public.complete_quest(
  p_user_quest_id uuid,
  p_completion_mode text,
  p_answer_id text default null
)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
begin
  if auth.uid() is null then
    raise exception 'Unauthorized';
  end if;

  if not public.has_current_age_attestation() then
    raise exception 'Age attestation required';
  end if;

  return public.complete_quest_unchecked(
    p_user_quest_id,
    p_completion_mode,
    p_answer_id
  );
end;
$$;

revoke all on function public.complete_quest(uuid, text, text) from public, anon;
grant execute on function public.complete_quest(uuid, text, text) to authenticated;

alter function public.get_unlocked_stories() rename to get_unlocked_stories_unchecked;
alter function public.get_unlocked_stories_unchecked()
  set search_path to 'pg_catalog, public, auth';
revoke all on function public.get_unlocked_stories_unchecked()
  from public, anon, authenticated;

create function public.get_unlocked_stories()
returns setof json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
begin
  if auth.uid() is null then
    raise exception 'Unauthorized';
  end if;

  if not public.has_current_age_attestation() then
    raise exception 'Age attestation required';
  end if;

  return query select * from public.get_unlocked_stories_unchecked();
end;
$$;

revoke all on function public.get_unlocked_stories() from public, anon;
grant execute on function public.get_unlocked_stories() to authenticated;