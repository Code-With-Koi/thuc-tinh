create or replace function public.delete_user_account()
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := auth.uid();
  v_guild_id uuid;
  v_membership public.guild_memberships%rowtype;
  v_successor public.guild_memberships%rowtype;
begin
  if v_user_id is null then
    raise exception 'Unauthorized: User is not authenticated';
  end if;

  for v_guild_id in
    select distinct guild_id
    from public.guild_memberships
    where user_id = v_user_id and status = 'active'
    order by guild_id
  loop
    perform 1 from public.guilds where id = v_guild_id for update;
  end loop;

  for v_membership in
    select * from public.guild_memberships
    where user_id = v_user_id and status = 'active'
    order by guild_id, id
    for update
  loop
    if v_membership.role = 'admin' then
      select * into v_successor
      from public.guild_memberships
      where guild_id = v_membership.guild_id
        and status = 'active'
        and id <> v_membership.id
      order by joined_at, id
      limit 1
      for update;

      if found then
        update public.guild_memberships set role = 'member'
        where id = v_membership.id;
        update public.guild_memberships set role = 'admin'
        where id = v_successor.id;
        update public.guild_invites
        set revoked_at = clock_timestamp()
        where guild_id = v_membership.guild_id
          and consumed_at is null and revoked_at is null;
        insert into public.guild_audit_log (guild_id, action_code)
        values (v_membership.guild_id, 'admin_account_deleted');
      else
        update public.guilds set status = 'closed'
        where id = v_membership.guild_id;
        update public.guild_invites
        set revoked_at = clock_timestamp()
        where guild_id = v_membership.guild_id
          and consumed_at is null and revoked_at is null;
      end if;
    end if;
  end loop;

  insert into public.guild_audit_log (guild_id, action_code)
  select guild_id, 'account_deleted'
  from public.guild_memberships
  where user_id = v_user_id and guild_id is not null;

  delete from public.guild_admin_transfer_requests
  where from_membership_id in (
      select id from public.guild_memberships where user_id = v_user_id
    )
     or target_membership_id in (
      select id from public.guild_memberships where user_id = v_user_id
    );

  update public.guild_memberships
  set user_id = null,
      role = 'member',
      display_alias = null,
      status = 'account_deleted',
      ended_at = coalesce(ended_at, clock_timestamp()),
      end_reason = 'account_deleted'
  where user_id = v_user_id;

  delete from public.profiles where user_id = v_user_id;
  delete from auth.users where id = v_user_id;
  return true;
end;
$$;