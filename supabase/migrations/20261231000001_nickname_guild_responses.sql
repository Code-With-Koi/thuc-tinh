create or replace function public.create_guild()
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth, extensions
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_guild_id uuid;
  v_membership_id uuid;
  v_nickname text;
  v_internal_alias text := 'Hành giả ' || substr(encode(extensions.gen_random_bytes(8), 'hex'), 1, 12);
begin
  select profile.nickname into v_nickname
  from public.profiles profile
  where profile.user_id = v_user_id;
  if v_nickname is null then
    raise exception 'Player profile required';
  end if;

  insert into public.guilds default values returning id into v_guild_id;
  insert into public.guild_memberships (
    guild_id, user_id, role, display_alias, status
  ) values (
    v_guild_id, v_user_id, 'admin', v_internal_alias, 'active'
  ) returning id into v_membership_id;

  insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
  values (v_guild_id, v_user_id, 'guild_created');

  return json_build_object(
    'guild_id', v_guild_id,
    'membership_id', v_membership_id,
    'nickname', v_nickname,
    'role', 'admin'
  );
end;
$$;

create or replace function public.list_my_guilds()
returns setof json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
begin
  return query
  select json_build_object(
    'guild_id', g.id,
    'membership_id', membership.id,
    'nickname', own_profile.nickname,
    'role', membership.role,
    'status', g.status,
    'joined_at', membership.joined_at,
    'pending_admin_transfer', case
      when transfer.id is null then null
      else json_build_object(
        'request_id', transfer.id,
        'from_nickname', transfer.from_nickname
      )
    end
  )
  from public.guild_memberships membership
  join public.guilds g on g.id = membership.guild_id
  join public.profiles own_profile on own_profile.user_id = membership.user_id
  left join lateral (
    select request.id, source_profile.nickname as from_nickname
    from public.guild_admin_transfer_requests request
    join public.guild_memberships source
      on source.id = request.from_membership_id
     and source.guild_id = request.guild_id
     and source.status = 'active'
     and source.role = 'admin'
    join public.profiles source_profile on source_profile.user_id = source.user_id
    where request.guild_id = membership.guild_id
      and request.target_membership_id = membership.id
      and request.status = 'pending'
    limit 1
  ) transfer on true
  where membership.user_id = v_user_id
    and membership.status = 'active'
  order by g.created_at desc, g.id;
end;
$$;

create or replace function public.review_guild_join_request(
  p_request_id uuid,
  p_decision text
)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth, extensions
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_guild_id uuid;
  v_request public.guild_join_requests%rowtype;
  v_membership_id uuid;
  v_internal_alias text;
  v_nickname text;
  v_active_count integer;
begin
  if p_decision is null or p_decision not in ('accept', 'decline') then
    raise exception 'Invalid decision';
  end if;

  select guild_id into v_guild_id
  from public.guild_join_requests
  where id = p_request_id;
  if v_guild_id is null then
    raise exception 'Join request not found';
  end if;

  perform 1
  from public.guilds
  where id = v_guild_id and status = 'active'
  for update;
  if not found then
    raise exception 'Guild is not active';
  end if;
  if not exists (
    select 1
    from public.guild_memberships
    where guild_id = v_guild_id
      and user_id = v_user_id
      and status = 'active'
      and role = 'admin'
  ) then
    raise exception 'Guild admin required';
  end if;

  select * into v_request
  from public.guild_join_requests
  where id = p_request_id
  for update;
  if v_request.status <> 'pending' then
    raise exception 'Join request is no longer pending';
  end if;

  if p_decision = 'decline' then
    update public.guild_join_requests
    set status = 'declined',
        reviewed_at = clock_timestamp(),
        reviewed_by = v_user_id
    where id = p_request_id;
    insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
    values (v_guild_id, v_user_id, 'join_declined');
    return json_build_object('request_id', p_request_id, 'status', 'declined');
  end if;

  if exists (
    select 1
    from public.guild_memberships
    where guild_id = v_guild_id
      and user_id = v_request.requester_user_id
      and status = 'active'
  ) then
    raise exception 'Already a guild member';
  end if;
  if not exists (
    select 1
    from public.user_age_attestations
    where user_id = v_request.requester_user_id
      and policy_version = 'age-16-v1'
  ) then
    raise exception 'Requester age attestation required';
  end if;

  select profile.nickname into v_nickname
  from public.profiles profile
  where profile.user_id = v_request.requester_user_id;
  if v_nickname is null then
    raise exception 'Requester profile required';
  end if;

  select count(*)::integer into v_active_count
  from public.guild_memberships
  where guild_id = v_guild_id and status = 'active';
  if v_active_count >= 12 then
    raise exception 'Guild member capacity exceeded';
  end if;

  v_internal_alias := 'Hành giả ' || substr(encode(extensions.gen_random_bytes(8), 'hex'), 1, 12);
  insert into public.guild_memberships (
    guild_id, user_id, role, display_alias, status
  ) values (
    v_guild_id,
    v_request.requester_user_id,
    'member',
    v_internal_alias,
    'active'
  ) returning id into v_membership_id;

  update public.guild_join_requests
  set status = 'accepted',
      reviewed_at = clock_timestamp(),
      reviewed_by = v_user_id
  where id = p_request_id;
  insert into public.guild_audit_log (
    guild_id, actor_user_id, subject_user_id, action_code
  ) values (
    v_guild_id, v_user_id, v_request.requester_user_id, 'join_accepted'
  );

  return json_build_object(
    'request_id', p_request_id,
    'membership_id', v_membership_id,
    'nickname', v_nickname,
    'status', 'accepted'
  );
end;
$$;

create or replace function public.list_guild_admin_members(p_guild_id uuid)
returns setof json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
begin
  if not exists (
    select 1
    from public.guild_memberships
    where guild_id = p_guild_id
      and user_id = v_user_id
      and status = 'active'
      and role = 'admin'
  ) then
    raise exception 'Guild admin required';
  end if;

  return query
  select json_build_object(
    'membership_id', membership.id,
    'nickname', profile.nickname
  )
  from public.guild_memberships membership
  join public.profiles profile on profile.user_id = membership.user_id
  where membership.guild_id = p_guild_id
    and membership.status = 'active'
  order by membership.joined_at, membership.id;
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
  v_members json;
begin
  select status into v_guild_status
  from public.guilds
  where id = p_guild_id;
  if v_guild_status is distinct from 'active' then
    raise exception 'Guild is not active';
  end if;
  if not exists (
    select 1
    from public.guild_memberships
    where guild_id = p_guild_id
      and user_id = v_user_id
      and status = 'active'
  ) then
    raise exception 'Active guild membership required';
  end if;

  v_month_utc := date_trunc('month', clock_timestamp() at time zone 'UTC')::date;
  v_month_start := v_month_utc::timestamp at time zone 'UTC';
  v_next_month_start := (v_month_utc + interval '1 month')::timestamp at time zone 'UTC';

  select coalesce(
    json_agg(
      json_build_object(
        'quest_id', quest.id,
        'title', quest.title,
        'completion_count', aggregate.completion_count
      ) order by quest.id
    ),
    '[]'::json
  )
  into v_goals
  from public.guild_goals goal
  join public.quests quest on quest.id = goal.quest_id and quest.approved
  left join lateral (
    select count(*)::integer as completion_count
    from public.user_quests user_quest
    join public.guild_memberships membership
      on membership.guild_id = goal.guild_id
     and membership.user_id = user_quest.user_id
     and membership.status = 'active'
     and membership.joined_at <= user_quest.completed_at
     and (membership.ended_at is null or user_quest.completed_at < membership.ended_at)
    where user_quest.quest_id = goal.quest_id
      and user_quest.completed_at is not null
      and user_quest.completed_at >= goal.created_at
      and user_quest.completed_at >= v_month_start
      and user_quest.completed_at < v_next_month_start
  ) aggregate on true
  where goal.guild_id = p_guild_id
    and goal.month_utc = v_month_utc;

  select coalesce(
    json_agg(
      json_build_object('nickname', profile.nickname)
      order by membership.joined_at, membership.id
    ),
    '[]'::json
  )
  into v_members
  from public.guild_memberships membership
  join public.profiles profile on profile.user_id = membership.user_id
  where membership.guild_id = p_guild_id
    and membership.status = 'active';

  return json_build_object(
    'guild_id', p_guild_id,
    'month_utc', v_month_utc,
    'goals', v_goals,
    'members', v_members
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
      profile.nickname,
      coalesce(sum(user_quest.xp_awarded), 0)::bigint as total_xp
    from public.guild_memberships membership
    join public.guild_ranking_preferences preference
      on preference.guild_id = membership.guild_id
     and preference.user_id = membership.user_id
     and preference.opted_in
    join public.profiles profile on profile.user_id = membership.user_id
    left join public.user_quests user_quest
      on user_quest.user_id = membership.user_id
     and user_quest.completed_at >= greatest(membership.joined_at, preference.active_from)
     and user_quest.completed_at >= v_month_start
     and user_quest.completed_at < v_next_month_start
    where membership.guild_id = p_guild_id
      and membership.status = 'active'
      and membership.user_id is not null
      and exists (
        select 1
        from public.guilds guild
        where guild.id = membership.guild_id and guild.status = 'active'
      )
    group by membership.id, profile.nickname
  ), ranked as (
    select
      nickname,
      total_xp,
      rank() over (order by total_xp desc) as competition_rank
    from scores
  )
  select json_build_object(
    'month_utc', v_month_utc,
    'nickname', ranked.nickname,
    'total_xp', ranked.total_xp,
    'rank', ranked.competition_rank
  )
  from ranked
  order by ranked.competition_rank, ranked.nickname;
end;
$$;

revoke all on function public.create_guild() from public, anon;
revoke all on function public.list_my_guilds() from public, anon;
revoke all on function public.review_guild_join_request(uuid, text) from public, anon;
revoke all on function public.list_guild_admin_members(uuid) from public, anon;
revoke all on function public.get_guild_overview(uuid) from public, anon;
revoke all on function public.get_monthly_guild_ranking(uuid) from public, anon;
grant execute on function public.create_guild() to authenticated;
grant execute on function public.list_my_guilds() to authenticated;
grant execute on function public.review_guild_join_request(uuid, text) to authenticated;
grant execute on function public.list_guild_admin_members(uuid) to authenticated;
grant execute on function public.get_guild_overview(uuid) to authenticated;
grant execute on function public.get_monthly_guild_ranking(uuid) to authenticated;