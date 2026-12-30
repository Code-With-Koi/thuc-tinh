create or replace function public.get_my_guild_ranking_preference(p_guild_id uuid)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_guild_status text;
  v_opted_in boolean;
  v_month_utc date;
begin
  if p_guild_id is null then
    raise exception 'Guild is required';
  end if;

  select status into v_guild_status
  from public.guilds
  where id = p_guild_id;
  if v_guild_status is distinct from 'active' then
    raise exception 'Active guild membership required';
  end if;

  perform 1
  from public.guild_memberships
  where guild_id = p_guild_id
    and user_id = v_user_id
    and status = 'active';
  if not found then
    raise exception 'Active guild membership required';
  end if;

  select coalesce((
    select preference.opted_in
    from public.guild_ranking_preferences preference
    where preference.guild_id = p_guild_id
      and preference.user_id = v_user_id
  ), false)
  into v_opted_in;

  v_month_utc := date_trunc('month', clock_timestamp() at time zone 'UTC')::date;

  return json_build_object(
    'guild_id', p_guild_id,
    'opted_in', v_opted_in,
    'month_utc', v_month_utc
  );
end;
$$;

revoke all on function public.get_my_guild_ranking_preference(uuid) from public, anon;
grant execute on function public.get_my_guild_ranking_preference(uuid) to authenticated;