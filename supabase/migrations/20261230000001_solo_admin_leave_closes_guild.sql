create or replace function public.leave_guild(p_guild_id uuid)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_membership_id uuid;
  v_role text;
  v_other_active_count integer;
begin
  perform 1
  from public.guilds
  where id = p_guild_id and status = 'active'
  for update;
  if not found then
    raise exception 'Guild is not active';
  end if;

  select id, role into v_membership_id, v_role
  from public.guild_memberships
  where guild_id = p_guild_id
    and user_id = v_user_id
    and status = 'active'
  for update;
  if v_membership_id is null then
    raise exception 'Active guild membership required';
  end if;

  if v_role = 'admin' then
    select count(*)::integer into v_other_active_count
    from public.guild_memberships
    where guild_id = p_guild_id
      and status = 'active'
      and id <> v_membership_id;

    if v_other_active_count > 0 then
      raise exception 'Admin must transfer role before leaving';
    end if;

    update public.guilds
    set status = 'closed', report_intake_enabled_at = null
    where id = p_guild_id;

    update public.guild_invites
    set revoked_at = clock_timestamp()
    where guild_id = p_guild_id
      and consumed_at is null
      and revoked_at is null;

    update public.guild_join_requests
    set status = 'declined',
        reviewed_at = clock_timestamp(),
        reviewed_by = v_user_id
    where guild_id = p_guild_id
      and status = 'pending';

    update public.guild_admin_transfer_requests
    set status = 'declined', decided_at = clock_timestamp()
    where guild_id = p_guild_id
      and status = 'pending';

    insert into public.guild_audit_log (
      guild_id, actor_user_id, subject_user_id, action_code
    ) values (
      p_guild_id, v_user_id, v_user_id, 'guild_closed_admin_departure'
    );
  else
    update public.guild_admin_transfer_requests
    set status = 'declined', decided_at = clock_timestamp()
    where guild_id = p_guild_id
      and target_membership_id = v_membership_id
      and status = 'pending';
  end if;

  update public.guild_memberships
  set status = 'left', ended_at = clock_timestamp(), end_reason = 'self_leave'
  where id = v_membership_id;

  insert into public.guild_audit_log (
    guild_id, actor_user_id, subject_user_id, action_code
  ) values (
    p_guild_id, v_user_id, v_user_id, 'member_left'
  );

  return true;
end;
$$;