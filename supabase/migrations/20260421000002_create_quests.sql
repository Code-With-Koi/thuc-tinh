-- Migration: Quests and XP System (002)

-- 1. Create quests table
create table if not exists public.quests (
  id text primary key,
  stat text not null check (stat in ('str', 'int', 'fin')),
  minutes integer not null check (minutes in (5, 15, 30)),
  verify_type text not null check (verify_type in ('self', 'quiz', 'sensor')),
  title text not null,
  xp_reward integer not null default 10,
  approved boolean not null default true
);

-- 2. Create user_quests table
create table if not exists public.user_quests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  quest_id text not null references quests(id) on delete cascade,
  day date not null default (timezone('Asia/Ho_Chi_Minh', now())::date),
  completed_at timestamptz,
  xp_awarded integer not null default 0,
  constraint unique_user_quest_per_day unique (user_id, quest_id, day)
);

-- 3. Enable RLS
alter table public.quests enable row level security;
alter table public.user_quests enable row level security;

-- 4. RLS Policies
create policy "Anyone can read approved quests"
  on public.quests
  for select
  using (approved = true);

create policy "Users can view their own user_quests"
  on public.user_quests
  for select
  using (auth.uid() = user_id);

create policy "Users can insert their own user_quests"
  on public.user_quests
  for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own user_quests"
  on public.user_quests
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 5. RPC: get_daily_quests()
create or replace function public.get_daily_quests()
returns setof json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_today date;
  v_user_class text;
  v_user_minutes int;
  v_count int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Unauthorized';
  end if;

  v_today := timezone('Asia/Ho_Chi_Minh', now())::date;

  -- Get user profile info
  select class, coalesce(survey_free_minutes, 15)
  into v_user_class, v_user_minutes
  from public.profiles
  where user_id = v_user_id;

  if v_user_class is null then
    v_user_class := 'warrior';
  end if;

  -- Check if daily quests already assigned for today
  select count(*) into v_count
  from public.user_quests
  where user_id = v_user_id and day = v_today;

  -- If not assigned, assign 3 quests for today
  if v_count = 0 then
    -- Map class to primary stat priority
    declare
      v_priority_stat text;
    begin
      if v_user_class = 'warrior' then v_priority_stat := 'str';
      elsif v_user_class = 'scholar' then v_priority_stat := 'int';
      else v_priority_stat := 'fin';
      end if;

      -- Insert 2 quests matching priority stat and 1 random quest
      insert into public.user_quests (user_id, quest_id, day)
      select v_user_id, q.id, v_today
      from (
        select id from public.quests
        where stat = v_priority_stat and approved = true
        order by random()
        limit 2
      ) q
      on conflict (user_id, quest_id, day) do nothing;

      -- Fill remaining up to 3 quests
      insert into public.user_quests (user_id, quest_id, day)
      select v_user_id, q.id, v_today
      from (
        select id from public.quests
        where approved = true
          and id not in (select quest_id from public.user_quests where user_id = v_user_id and day = v_today)
        order by random()
        limit (3 - (select count(*) from public.user_quests where user_id = v_user_id and day = v_today))
      ) q
      on conflict (user_id, quest_id, day) do nothing;
    end;
  end if;

  -- Return assigned quests for today with details
  return query
  select json_build_object(
    'user_quest_id', uq.id,
    'quest_id', q.id,
    'title', q.title,
    'stat', q.stat,
    'minutes', q.minutes,
    'verify_type', q.verify_type,
    'xp_reward', q.xp_reward,
    'completed_at', uq.completed_at,
    'xp_awarded', uq.xp_awarded,
    'day', uq.day
  )
  from public.user_quests uq
  join public.quests q on uq.quest_id = q.id
  where uq.user_id = v_user_id and uq.day = v_today;
end;
$$;

-- 6. RPC: complete_quest(p_user_quest_id uuid, p_proof text)
create or replace function public.complete_quest(
  p_user_quest_id uuid,
  p_proof text default null
)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_today date;
  v_uq record;
  v_q record;
  v_total_xp_today int;
  v_allowed_xp int;
  v_actual_xp int;
  v_profile record;
  v_new_level int;
  v_new_xp int;
  v_level_threshold int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Unauthorized';
  end if;

  v_today := timezone('Asia/Ho_Chi_Minh', now())::date;

  -- Lock user_quest row and fetch
  select * into v_uq
  from public.user_quests
  where id = p_user_quest_id and user_id = v_user_id
  for update;

  if not found then
    raise exception 'Quest not found or does not belong to user';
  end if;

  -- AC5: Cannot complete quest from past days or other users
  if v_uq.day <> v_today then
    raise exception 'Cannot complete quests from past or future days';
  end if;

  -- AC1: Check if already completed
  if v_uq.completed_at is not null then
    raise exception 'Quest already completed';
  end if;

  -- Fetch quest details
  select * into v_q from public.quests where id = v_uq.quest_id;

  -- AC4: Check today total XP (cap at 100 XP/day)
  select coalesce(sum(xp_awarded), 0) into v_total_xp_today
  from public.user_quests
  where user_id = v_user_id and day = v_today;

  if v_total_xp_today >= 100 then
    v_actual_xp := 0;
  else
    v_allowed_xp := 100 - v_total_xp_today;
    v_actual_xp := least(v_q.xp_reward, v_allowed_xp);
  end if;

  -- Mark user_quest as completed
  update public.user_quests
  set completed_at = now(),
      xp_awarded = v_actual_xp
  where id = p_user_quest_id;

  -- Fetch profile for level/xp update (AC2, AC3)
  select * into v_profile
  from public.profiles
  where user_id = v_user_id
  for update;

  v_new_xp := v_profile.xp + v_actual_xp;
  v_new_level := v_profile.level;

  -- Level up loop (100 * level required per level, excess carries over)
  loop
    v_level_threshold := v_new_level * 100;
    if v_new_xp >= v_level_threshold then
      v_new_xp := v_new_xp - v_level_threshold;
      v_new_level := v_new_level + 1;
    else
      exit;
    end if;
  end loop;

  -- Update profile stats (+1 to respective stat: str, int, fin)
  update public.profiles
  set level = v_new_level,
      xp = v_new_xp,
      str = case when v_q.stat = 'str' then str + 1 else str end,
      int = case when v_q.stat = 'int' then int + 1 else int end,
      fin = case when v_q.stat = 'fin' then fin + 1 else fin end,
      updated_at = now()
  where user_id = v_user_id
  returning * into v_profile;

  return json_build_object(
    'xp_awarded', v_actual_xp,
    'level', v_profile.level,
    'xp', v_profile.xp,
    'stat', v_q.stat,
    'new_stat_value', case
      when v_q.stat = 'str' then v_profile.str
      when v_q.stat = 'int' then v_profile.int
      else v_profile.fin
    end
  );
end;
$$;
