-- Migration: Create profiles table, RLS policies, and RPC functions for Onboarding (001)

-- 1. Create profiles table
create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  nickname text not null,
  class text not null check (class in ('warrior', 'scholar', 'merchant')),
  level integer not null default 1 check (level >= 1),
  xp integer not null default 0 check (xp >= 0),
  str integer not null default 1 check (str >= 1),
  int integer not null default 1 check (int >= 1),
  fin integer not null default 1 check (fin >= 1),
  age_verified boolean not null default true,
  survey_goal text,
  survey_free_minutes integer check (survey_free_minutes is null or survey_free_minutes in (5, 15, 30)),
  survey_activity_level text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Enable Row Level Security (RLS)
alter table public.profiles enable row level security;

-- 3. RLS Policies (AC3, AC4)
create policy "Users can view their own profile"
  on public.profiles
  for select
  using (auth.uid() = user_id);

create policy "Users can insert their own profile"
  on public.profiles
  for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own profile"
  on public.profiles
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users can delete their own profile"
  on public.profiles
  for delete
  using (auth.uid() = user_id);

-- 4. RPC: create_initial_profile (AC2)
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
set search_path = public
as $$
declare
  v_user_id uuid;
  v_str int := 1;
  v_int int := 1;
  v_fin int := 1;
  v_profile public.profiles;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Unauthorized: User is not authenticated';
  end if;

  if exists (select 1 from public.profiles where user_id = v_user_id) then
    raise exception 'Profile already exists for this user';
  end if;

  if p_class not in ('warrior', 'scholar', 'merchant') then
    raise exception 'Invalid class: %', p_class;
  end if;

  -- Apply class stat bonus (+1 to primary stat)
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
    age_verified,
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
    true,
    p_goal,
    p_free_minutes,
    p_activity_level
  )
  returning * into v_profile;

  return v_profile;
end;
$$;

-- 5. RPC: delete_user_account (AC5)
create or replace function public.delete_user_account()
returns boolean
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_user_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Unauthorized: User is not authenticated';
  end if;

  -- Delete profile first
  delete from public.profiles where user_id = v_user_id;

  -- Delete user from auth.users
  delete from auth.users where id = v_user_id;

  return true;
end;
$$;
