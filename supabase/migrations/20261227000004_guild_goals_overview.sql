create or replace function public.set_guild_goals(
  p_guild_id uuid,
  p_quest_ids text[]
)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_month_utc date;
  v_goal_count integer;
begin
  if p_quest_ids is null
    or array_ndims(p_quest_ids) <> 1
    or cardinality(p_quest_ids) not between 1 and 3
    or array_position(p_quest_ids, null) is not null then
    raise exception 'Choose between one and three valid quests';
  end if;
  if exists (
    select quest_id
    from unnest(p_quest_ids) as selected(quest_id)
    group by quest_id
    having count(*) > 1
  ) then
    raise exception 'Duplicate quest IDs are not allowed';
  end if;

  select count(*)::integer into v_goal_count
  from public.quests
  where id = any(p_quest_ids) and approved;
  if v_goal_count <> cardinality(p_quest_ids) then
    raise exception 'Every goal must use an approved quest';
  end if;

  select date_trunc('month', clock_timestamp() at time zone 'UTC')::date
  into v_month_utc;

  perform 1 from public.guilds
  where id = p_guild_id and status = 'active'
  for update;
  if not found then
    raise exception 'Guild is not active';
  end if;
  if not exists (
    select 1 from public.guild_memberships
    where guild_id = p_guild_id and user_id = v_user_id
      and status = 'active' and role = 'admin'
  ) then
    raise exception 'Guild admin required';
  end if;
  if exists (
    select 1 from public.guild_goals
    where guild_id = p_guild_id and month_utc = v_month_utc
  ) then
    raise exception 'Monthly goals already set';
  end if;

  insert into public.guild_goals (
    guild_id, quest_id, month_utc, created_by
  )
  select p_guild_id, selected.quest_id, v_month_utc, v_user_id
  from unnest(p_quest_ids) as selected(quest_id);

  insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
  values (p_guild_id, v_user_id, 'goals_set');

  return json_build_object(
    'month_utc', v_month_utc,
    'quest_ids', to_json(p_quest_ids)
  );
end;
$$;

create or replace function public.get_guild_overview(p_guild_id uuid)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_guild_status text;
  v_month_utc date;
  v_month_start timestamptz;
  v_next_month_start timestamptz;
  v_goals json;
begin
  select status into v_guild_status
  from public.guilds
  where id = p_guild_id;
  if v_guild_status is distinct from 'active' then
    raise exception 'Guild is not active';
  end if;
  if not exists (
    select 1 from public.guild_memberships
    where guild_id = p_guild_id and user_id = v_user_id and status = 'active'
  ) then
    raise exception 'Active guild membership required';
  end if;

  v_month_utc := date_trunc('month', clock_timestamp() at time zone 'UTC')::date;
  v_month_start := v_month_utc::timestamp at time zone 'UTC';
  v_next_month_start := (v_month_utc + interval '1 month')::timestamp at time zone 'UTC';

  select coalesce(
    json_agg(
      json_build_object(
        'quest_id', q.id,
        'title', q.title,
        'completion_count', aggregate.completion_count
      ) order by q.id
    ),
    '[]'::json
  )
  into v_goals
  from public.guild_goals goal
  join public.quests q on q.id = goal.quest_id and q.approved
  left join lateral (
    select count(*)::integer as completion_count
    from public.user_quests uq
    join public.guild_memberships membership
      on membership.guild_id = goal.guild_id
     and membership.user_id = uq.user_id
     and membership.status = 'active'
     and membership.joined_at <= uq.completed_at
     and (membership.ended_at is null or uq.completed_at < membership.ended_at)
    where uq.quest_id = goal.quest_id
      and uq.completed_at is not null
      and uq.completed_at >= goal.created_at
      and uq.completed_at >= v_month_start
      and uq.completed_at < v_next_month_start
  ) aggregate on true
  where goal.guild_id = p_guild_id
    and goal.month_utc = v_month_utc;

  return json_build_object(
    'guild_id', p_guild_id,
    'month_utc', v_month_utc,
    'goals', v_goals
  );
end;
$$;

revoke all on function public.set_guild_goals(uuid, text[]) from public, anon;
revoke all on function public.get_guild_overview(uuid) from public, anon;
grant execute on function public.set_guild_goals(uuid, text[]) to authenticated;
grant execute on function public.get_guild_overview(uuid) to authenticated;