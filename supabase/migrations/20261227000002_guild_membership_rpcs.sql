alter table public.guild_memberships
  add constraint guild_memberships_id_guild_unique unique (id, guild_id);

create unique index guild_join_requests_one_pending_per_user
  on public.guild_join_requests (guild_id, requester_user_id)
  where status = 'pending';

create table public.guild_admin_transfer_requests (
  id uuid primary key default gen_random_uuid(),
  guild_id uuid not null references public.guilds(id) on delete cascade,
  from_membership_id uuid not null,
  target_membership_id uuid not null,
  status text not null check (status in ('pending', 'accepted', 'declined')),
  requested_at timestamptz not null default clock_timestamp(),
  decided_at timestamptz,
  constraint guild_admin_transfer_distinct_members check (
    from_membership_id <> target_membership_id
  ),
  constraint guild_admin_transfer_state check (
    (status = 'pending' and decided_at is null)
    or (status <> 'pending' and decided_at is not null)
  ),
  constraint guild_admin_transfer_from_membership_fk
    foreign key (from_membership_id, guild_id)
    references public.guild_memberships(id, guild_id) on delete cascade,
  constraint guild_admin_transfer_target_membership_fk
    foreign key (target_membership_id, guild_id)
    references public.guild_memberships(id, guild_id) on delete cascade
);

create unique index guild_admin_transfer_one_pending_per_guild
  on public.guild_admin_transfer_requests (guild_id)
  where status = 'pending';

create index guild_admin_transfer_target_idx
  on public.guild_admin_transfer_requests (target_membership_id, status);

alter table public.guild_admin_transfer_requests enable row level security;
revoke all on public.guild_admin_transfer_requests from public, anon, authenticated;

create or replace function public.require_guild_actor()
returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'Unauthorized';
  end if;
  if not public.has_current_age_attestation() then
    raise exception 'Age attestation required';
  end if;
  return v_user_id;
end;
$$;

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
  v_alias text := 'Hành giả ' || substr(encode(extensions.gen_random_bytes(8), 'hex'), 1, 12);
begin
  insert into public.guilds default values returning id into v_guild_id;
  insert into public.guild_memberships (
    guild_id, user_id, role, display_alias, status
  ) values (
    v_guild_id, v_user_id, 'admin', v_alias, 'active'
  ) returning id into v_membership_id;

  insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
  values (v_guild_id, v_user_id, 'guild_created');

  return json_build_object(
    'guild_id', v_guild_id,
    'membership_id', v_membership_id,
    'alias', v_alias,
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
    'membership_id', m.id,
    'alias', m.display_alias,
    'role', m.role,
    'status', g.status,
    'joined_at', m.joined_at,
    'pending_admin_transfer', case
      when transfer.id is null then null
      else json_build_object('request_id', transfer.id, 'from_alias', transfer.from_alias)
    end
  )
  from public.guild_memberships m
  join public.guilds g on g.id = m.guild_id
  left join lateral (
    select request.id, source.display_alias as from_alias
    from public.guild_admin_transfer_requests request
    join public.guild_memberships source
      on source.id = request.from_membership_id
     and source.guild_id = request.guild_id
    where request.guild_id = m.guild_id
      and request.target_membership_id = m.id
      and request.status = 'pending'
      and source.status = 'active'
      and source.role = 'admin'
    limit 1
  ) transfer on true
  where m.user_id = v_user_id
    and m.status = 'active'
  order by g.created_at desc, g.id;
end;
$$;

create or replace function public.create_guild_invite(p_guild_id uuid)
returns text
language plpgsql
security definer
set search_path = pg_catalog, public, auth, extensions
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_guild_status text;
  v_token text := encode(extensions.gen_random_bytes(32), 'hex');
begin
  select status into v_guild_status
  from public.guilds
  where id = p_guild_id
  for update;

  if v_guild_status is distinct from 'active' then
    raise exception 'Guild is not active';
  end if;
  if not exists (
    select 1 from public.guild_memberships
    where guild_id = p_guild_id and user_id = v_user_id
      and status = 'active' and role = 'admin'
  ) then
    raise exception 'Guild admin required';
  end if;

  insert into public.guild_invites (
    guild_id, token_hash, created_by, expires_at
  ) values (
    p_guild_id,
    extensions.digest(convert_to(v_token, 'UTF8'), 'sha256'),
    v_user_id,
    clock_timestamp() + interval '7 days'
  );

  insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
  values (p_guild_id, v_user_id, 'invite_created');
  return v_token;
end;
$$;

create or replace function public.revoke_guild_invite(
  p_guild_id uuid,
  p_invite_id uuid
)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
begin
  perform 1 from public.guilds where id = p_guild_id and status = 'active' for update;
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

  update public.guild_invites
  set revoked_at = clock_timestamp()
  where id = p_invite_id and guild_id = p_guild_id
    and consumed_at is null and revoked_at is null;
  if not found then
    raise exception 'Invite cannot be revoked';
  end if;

  insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
  values (p_guild_id, v_user_id, 'invite_revoked');
  return true;
end;
$$;

create or replace function public.request_guild_join(p_invite_code text)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth, extensions
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_guild_id uuid;
  v_invite public.guild_invites%rowtype;
  v_request_id uuid;
begin
  if p_invite_code is null or p_invite_code !~ '^[0-9a-f]{64}$' then
    raise exception 'Invalid invite';
  end if;

  select guild_id into v_guild_id
  from public.guild_invites
  where token_hash = extensions.digest(convert_to(p_invite_code, 'UTF8'), 'sha256');
  if v_guild_id is null then
    raise exception 'Invalid invite';
  end if;

  perform 1 from public.guilds where id = v_guild_id and status = 'active' for update;
  if not found then
    raise exception 'Guild is not active';
  end if;

  select * into v_invite
  from public.guild_invites
  where token_hash = extensions.digest(convert_to(p_invite_code, 'UTF8'), 'sha256')
  for update;
  if v_invite.id is null
    or v_invite.expires_at <= clock_timestamp()
    or v_invite.consumed_at is not null
    or v_invite.revoked_at is not null then
    raise exception 'Invite is expired, used, or revoked';
  end if;

  if exists (
    select 1 from public.guild_memberships
    where guild_id = v_guild_id and user_id = v_user_id and status = 'active'
  ) then
    raise exception 'Already a guild member';
  end if;
  if exists (
    select 1 from public.guild_join_requests
    where guild_id = v_guild_id and requester_user_id = v_user_id and status = 'pending'
  ) then
    raise exception 'Join request already pending';
  end if;

  update public.guild_invites
  set consumed_at = clock_timestamp()
  where id = v_invite.id;

  insert into public.guild_join_requests (
    guild_id, invite_id, requester_user_id, status
  ) values (
    v_guild_id, v_invite.id, v_user_id, 'pending'
  ) returning id into v_request_id;

  insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
  values (v_guild_id, v_user_id, 'join_requested');
  return json_build_object('request_id', v_request_id, 'status', 'pending');
end;
$$;

create or replace function public.list_my_guild_join_requests()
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
    'request_id', r.id,
    'guild_id', r.guild_id,
    'status', r.status,
    'requested_at', r.requested_at,
    'reviewed_at', r.reviewed_at
  )
  from public.guild_join_requests r
  where r.requester_user_id = v_user_id
  order by r.requested_at desc;
end;
$$;

create or replace function public.list_guild_join_requests(p_guild_id uuid)
returns setof json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
begin
  if not exists (
    select 1 from public.guild_memberships
    where guild_id = p_guild_id and user_id = v_user_id
      and status = 'active' and role = 'admin'
  ) then
    raise exception 'Guild admin required';
  end if;

  return query
  select json_build_object(
    'request_id', r.id,
    'requested_at', r.requested_at
  )
  from public.guild_join_requests r
  where r.guild_id = p_guild_id and r.status = 'pending'
  order by r.requested_at, r.id;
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
  v_alias text;
  v_active_count integer;
begin
  if p_decision is null or p_decision not in ('accept', 'decline') then
    raise exception 'Invalid decision';
  end if;

  select guild_id into v_guild_id
  from public.guild_join_requests where id = p_request_id;
  if v_guild_id is null then
    raise exception 'Join request not found';
  end if;

  perform 1 from public.guilds where id = v_guild_id and status = 'active' for update;
  if not found then
    raise exception 'Guild is not active';
  end if;
  if not exists (
    select 1 from public.guild_memberships
    where guild_id = v_guild_id and user_id = v_user_id
      and status = 'active' and role = 'admin'
  ) then
    raise exception 'Guild admin required';
  end if;

  select * into v_request
  from public.guild_join_requests where id = p_request_id
  for update;
  if v_request.status <> 'pending' then
    raise exception 'Join request is no longer pending';
  end if;

  if p_decision = 'decline' then
    update public.guild_join_requests
    set status = 'declined', reviewed_at = clock_timestamp(), reviewed_by = v_user_id
    where id = p_request_id;
    insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
    values (v_guild_id, v_user_id, 'join_declined');
    return json_build_object('request_id', p_request_id, 'status', 'declined');
  end if;

  if exists (
    select 1 from public.guild_memberships
    where guild_id = v_guild_id and user_id = v_request.requester_user_id
      and status = 'active'
  ) then
    raise exception 'Already a guild member';
  end if;
  if not exists (
    select 1 from public.user_age_attestations
    where user_id = v_request.requester_user_id
      and policy_version = 'age-16-v1'
  ) then
    raise exception 'Requester age attestation required';
  end if;
  select count(*)::integer into v_active_count
  from public.guild_memberships
  where guild_id = v_guild_id and status = 'active';
  if v_active_count >= 12 then
    raise exception 'Guild member capacity exceeded';
  end if;

  v_alias := 'Hành giả ' || substr(encode(extensions.gen_random_bytes(8), 'hex'), 1, 12);
  insert into public.guild_memberships (
    guild_id, user_id, role, display_alias, status
  ) values (
    v_guild_id, v_request.requester_user_id, 'member', v_alias, 'active'
  ) returning id into v_membership_id;

  update public.guild_join_requests
  set status = 'accepted', reviewed_at = clock_timestamp(), reviewed_by = v_user_id
  where id = p_request_id;
  insert into public.guild_audit_log (guild_id, actor_user_id, subject_user_id, action_code)
  values (v_guild_id, v_user_id, v_request.requester_user_id, 'join_accepted');
  return json_build_object(
    'request_id', p_request_id,
    'membership_id', v_membership_id,
    'alias', v_alias,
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
    select 1 from public.guild_memberships
    where guild_id = p_guild_id and user_id = v_user_id
      and status = 'active' and role = 'admin'
  ) then
    raise exception 'Guild admin required';
  end if;

  return query
  select json_build_object('membership_id', m.id, 'alias', m.display_alias)
  from public.guild_memberships m
  where m.guild_id = p_guild_id and m.status = 'active'
  order by m.joined_at, m.id;
end;
$$;

create or replace function public.request_guild_admin_transfer(
  p_guild_id uuid,
  p_target_membership_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_admin_membership_id uuid;
  v_request_id uuid;
begin
  perform 1 from public.guilds where id = p_guild_id and status = 'active' for update;
  if not found then
    raise exception 'Guild is not active';
  end if;

  select id into v_admin_membership_id
  from public.guild_memberships
  where guild_id = p_guild_id and user_id = v_user_id
    and status = 'active' and role = 'admin'
  for update;
  if v_admin_membership_id is null then
    raise exception 'Guild admin required';
  end if;
  if not exists (
    select 1 from public.guild_memberships
    where id = p_target_membership_id and guild_id = p_guild_id
      and status = 'active' and role = 'member'
  ) then
    raise exception 'Active guild member required as transfer target';
  end if;

  select id into v_request_id
  from public.guild_admin_transfer_requests
  where guild_id = p_guild_id and status = 'pending'
  for update;

  if v_request_id is null then
    insert into public.guild_admin_transfer_requests (
      guild_id, from_membership_id, target_membership_id, status
    ) values (
      p_guild_id, v_admin_membership_id, p_target_membership_id, 'pending'
    ) returning id into v_request_id;
  else
    update public.guild_admin_transfer_requests
    set from_membership_id = v_admin_membership_id,
        target_membership_id = p_target_membership_id,
        requested_at = clock_timestamp()
    where id = v_request_id;
  end if;

  insert into public.guild_audit_log (guild_id, actor_user_id, action_code)
  values (p_guild_id, v_user_id, 'admin_transfer_requested');
  return v_request_id;
end;
$$;

create or replace function public.accept_guild_admin_transfer(p_guild_id uuid)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_target_membership_id uuid;
  v_from_membership_id uuid;
  v_request_id uuid;
  v_source_user_id uuid;
begin
  perform 1 from public.guilds where id = p_guild_id and status = 'active' for update;
  if not found then
    raise exception 'Guild is not active';
  end if;

  select id into v_target_membership_id
  from public.guild_memberships
  where guild_id = p_guild_id and user_id = v_user_id and status = 'active'
  for update;
  if v_target_membership_id is null then
    raise exception 'Active guild membership required';
  end if;

  select id, from_membership_id into v_request_id, v_from_membership_id
  from public.guild_admin_transfer_requests
  where guild_id = p_guild_id
    and target_membership_id = v_target_membership_id
    and status = 'pending'
  for update;
  if v_request_id is null then
    raise exception 'No pending admin transfer for this member';
  end if;

  select user_id into v_source_user_id
  from public.guild_memberships
  where id = v_from_membership_id and guild_id = p_guild_id
    and status = 'active' and role = 'admin'
  for update;
  if v_source_user_id is null then
    raise exception 'Transfer source is no longer the active admin';
  end if;
  if exists (
    select 1 from public.guild_memberships
    where id = v_target_membership_id and role <> 'member'
  ) then
    raise exception 'Transfer target is no longer eligible';
  end if;

  update public.guild_memberships set role = 'member'
  where id = v_from_membership_id;
  update public.guild_memberships set role = 'admin'
  where id = v_target_membership_id;
  update public.guild_admin_transfer_requests
  set status = 'accepted', decided_at = clock_timestamp()
  where id = v_request_id;
  update public.guild_invites
  set revoked_at = clock_timestamp()
  where guild_id = p_guild_id and consumed_at is null and revoked_at is null;

  insert into public.guild_audit_log (
    guild_id, actor_user_id, subject_user_id, action_code
  ) values (
    p_guild_id, v_user_id, v_source_user_id, 'admin_transfer_accepted'
  );
  return true;
end;
$$;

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
begin
  perform 1 from public.guilds where id = p_guild_id and status = 'active' for update;
  if not found then
    raise exception 'Guild is not active';
  end if;

  select id, role into v_membership_id, v_role
  from public.guild_memberships
  where guild_id = p_guild_id and user_id = v_user_id and status = 'active'
  for update;
  if v_membership_id is null then
    raise exception 'Active guild membership required';
  end if;
  if v_role = 'admin' then
    raise exception 'Admin must transfer role before leaving';
  end if;

  update public.guild_admin_transfer_requests
  set status = 'declined', decided_at = clock_timestamp()
  where guild_id = p_guild_id and target_membership_id = v_membership_id
    and status = 'pending';
  update public.guild_memberships
  set status = 'left', ended_at = clock_timestamp(), end_reason = 'self_leave'
  where id = v_membership_id;
  insert into public.guild_audit_log (
    guild_id, actor_user_id, subject_user_id, action_code
  ) values (p_guild_id, v_user_id, v_user_id, 'member_left');
  return true;
end;
$$;

create or replace function public.remove_guild_member(
  p_guild_id uuid,
  p_membership_id uuid,
  p_reason_code text
)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_subject_user_id uuid;
begin
  if p_reason_code is null or p_reason_code not in (
    'safety_concern', 'coercion_or_harassment', 'privacy_concern', 'other'
  ) then
    raise exception 'Invalid reason code';
  end if;

  perform 1 from public.guilds where id = p_guild_id and status = 'active' for update;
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

  select user_id into v_subject_user_id
  from public.guild_memberships
  where id = p_membership_id and guild_id = p_guild_id
    and status = 'active' and role = 'member'
  for update;
  if v_subject_user_id is null then
    raise exception 'Active non-admin guild member required';
  end if;

  update public.guild_admin_transfer_requests
  set status = 'declined', decided_at = clock_timestamp()
  where guild_id = p_guild_id and target_membership_id = p_membership_id
    and status = 'pending';
  update public.guild_memberships
  set status = 'removed', ended_at = clock_timestamp(), end_reason = 'admin_removed'
  where id = p_membership_id;
  insert into public.guild_audit_log (
    guild_id, actor_user_id, subject_user_id, action_code, reason_code
  ) values (
    p_guild_id, v_user_id, v_subject_user_id, 'member_removed', p_reason_code
  );
  return true;
end;
$$;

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

    delete from public.guild_admin_transfer_requests
    where from_membership_id = v_membership.id
       or target_membership_id = v_membership.id;

    update public.guild_memberships
    set user_id = null,
        role = 'member',
        display_alias = null,
        status = 'account_deleted',
        ended_at = clock_timestamp(),
        end_reason = 'account_deleted'
    where id = v_membership.id;

    insert into public.guild_audit_log (guild_id, action_code)
    values (v_membership.guild_id, 'account_deleted');
  end loop;

  delete from public.profiles where user_id = v_user_id;
  delete from auth.users where id = v_user_id;
  return true;
end;
$$;

revoke all on function public.require_guild_actor() from public, anon, authenticated;
revoke all on function public.create_guild() from public, anon;
revoke all on function public.list_my_guilds() from public, anon;
revoke all on function public.create_guild_invite(uuid) from public, anon;
revoke all on function public.revoke_guild_invite(uuid, uuid) from public, anon;
revoke all on function public.request_guild_join(text) from public, anon;
revoke all on function public.list_my_guild_join_requests() from public, anon;
revoke all on function public.list_guild_join_requests(uuid) from public, anon;
revoke all on function public.review_guild_join_request(uuid, text) from public, anon;
revoke all on function public.list_guild_admin_members(uuid) from public, anon;
revoke all on function public.request_guild_admin_transfer(uuid, uuid) from public, anon;
revoke all on function public.accept_guild_admin_transfer(uuid) from public, anon;
revoke all on function public.leave_guild(uuid) from public, anon;
revoke all on function public.remove_guild_member(uuid, uuid, text) from public, anon;
revoke all on function public.delete_user_account() from public, anon, authenticated;

grant execute on function public.create_guild() to authenticated;
grant execute on function public.list_my_guilds() to authenticated;
grant execute on function public.create_guild_invite(uuid) to authenticated;
grant execute on function public.revoke_guild_invite(uuid, uuid) to authenticated;
grant execute on function public.request_guild_join(text) to authenticated;
grant execute on function public.list_my_guild_join_requests() to authenticated;
grant execute on function public.list_guild_join_requests(uuid) to authenticated;
grant execute on function public.review_guild_join_request(uuid, text) to authenticated;
grant execute on function public.list_guild_admin_members(uuid) to authenticated;
grant execute on function public.request_guild_admin_transfer(uuid, uuid) to authenticated;
grant execute on function public.accept_guild_admin_transfer(uuid) to authenticated;
grant execute on function public.leave_guild(uuid) to authenticated;
grant execute on function public.remove_guild_member(uuid, uuid, text) to authenticated;
grant execute on function public.delete_user_account() to authenticated;