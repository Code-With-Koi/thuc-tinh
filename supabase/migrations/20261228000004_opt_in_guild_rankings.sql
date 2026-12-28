create table public.guild_ranking_preferences (
  guild_id uuid not null references public.guilds(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  opted_in boolean not null,
  active_from timestamptz,
  updated_at timestamptz not null default clock_timestamp(),
  primary key (guild_id, user_id),
  constraint guild_ranking_preferences_opt_in_epoch check (
    (opted_in and active_from is not null)
    or (not opted_in and active_from is null)
  )
);

alter table public.guild_ranking_preferences enable row level security;
revoke all on public.guild_ranking_preferences from public, anon, authenticated;

create or replace function public.set_guild_ranking_opt_in(
  p_guild_id uuid,
  p_enabled boolean
)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_guild_status text;
  v_active_from timestamptz;
  v_now timestamptz;
begin
  if p_guild_id is null or p_enabled is null then
    raise exception 'Guild and opt-in choice are required';
  end if;

  select status into v_guild_status
  from public.guilds
  where id = p_guild_id
  for update;
  if v_guild_status is distinct from 'active' then
    raise exception 'Guild is not active';
  end if;

  perform 1
  from public.guild_memberships
  where guild_id = p_guild_id
    and user_id = v_user_id
    and status = 'active'
  for update;
  if not found then
    raise exception 'Active guild membership required';
  end if;

  v_now := clock_timestamp();

  insert into public.guild_ranking_preferences as preference (
    guild_id, user_id, opted_in, active_from, updated_at
  ) values (
    p_guild_id,
    v_user_id,
    p_enabled,
    case when p_enabled then v_now else null end,
    v_now
  )
  on conflict (guild_id, user_id) do update
  set opted_in = excluded.opted_in,
      active_from = case
        when not excluded.opted_in then null
        when not preference.opted_in then excluded.active_from
        else preference.active_from
      end,
      updated_at = excluded.updated_at
  returning active_from into v_active_from;

  return json_build_object(
    'guild_id', p_guild_id,
    'opted_in', p_enabled,
    'active_from', v_active_from
  );
end;
$$;

create or replace function public.get_monthly_guild_ranking(p_guild_id uuid)
returns setof json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_now timestamptz := clock_timestamp();
  v_month_utc date;
  v_month_start timestamptz;
  v_next_month_start timestamptz;
begin
  if p_guild_id is null then
    raise exception 'Guild is required';
  end if;

  v_month_utc := date_trunc('month', v_now at time zone 'UTC')::date;
  v_month_start := v_month_utc::timestamp at time zone 'UTC';
  v_next_month_start := (v_month_utc + interval '1 month')::timestamp at time zone 'UTC';

  perform 1
  from public.guilds
  where id = p_guild_id and status = 'active'
  for share;
  if not found then
    raise exception 'Active opted-in guild membership required';
  end if;

  perform 1
  from public.guild_memberships
  where guild_id = p_guild_id
    and user_id = v_user_id
    and status = 'active'
  for share;
  if not found then
    raise exception 'Active opted-in guild membership required';
  end if;

  perform 1
  from public.guild_ranking_preferences
  where guild_id = p_guild_id
    and user_id = v_user_id
    and opted_in
  for share;
  if not found then
    raise exception 'Active opted-in guild membership required';
  end if;

  return query
  with scores as (
    select
      membership.display_alias as alias,
      coalesce(sum(user_quest.xp_awarded), 0)::bigint as total_xp
    from public.guild_memberships membership
    join public.guild_ranking_preferences preference
      on preference.guild_id = membership.guild_id
     and preference.user_id = membership.user_id
     and preference.opted_in
    left join public.user_quests user_quest
      on user_quest.user_id = membership.user_id
     and user_quest.completed_at >= greatest(membership.joined_at, preference.active_from)
     and user_quest.completed_at >= v_month_start
     and user_quest.completed_at < v_next_month_start
    where membership.guild_id = p_guild_id
      and membership.status = 'active'
      and membership.user_id is not null
      and exists (
        select 1 from public.guilds g
        where g.id = membership.guild_id and g.status = 'active'
      )
    group by membership.id, membership.display_alias
  ), ranked as (
    select
      alias,
      total_xp,
      rank() over (order by total_xp desc) as competition_rank
    from scores
  )
  select json_build_object(
    'month_utc', v_month_utc,
    'alias', ranked.alias,
    'total_xp', ranked.total_xp,
    'rank', ranked.competition_rank
  )
  from ranked
  order by ranked.competition_rank, ranked.alias;
end;
$$;

revoke all on function public.set_guild_ranking_opt_in(uuid, boolean) from public, anon;
grant execute on function public.set_guild_ranking_opt_in(uuid, boolean) to authenticated;
revoke all on function public.get_monthly_guild_ranking(uuid) from public, anon;
grant execute on function public.get_monthly_guild_ranking(uuid) to authenticated;