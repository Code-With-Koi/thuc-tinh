create extension if not exists pg_cron with schema pg_catalog;

alter table public.guilds
  add column invites_suspended_at timestamptz,
  add column report_intake_enabled_at timestamptz;

create or replace function public.guard_guild_invite_suspension()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_status text;
  v_suspended_at timestamptz;
begin
  select status, invites_suspended_at
  into v_status, v_suspended_at
  from public.guilds
  where id = new.guild_id
  for update;

  if v_status is distinct from 'active' then
    raise exception 'Guild is not active';
  end if;
  if v_suspended_at is not null then
    raise exception 'Guild invites are suspended';
  end if;

  return new;
end;
$$;

create trigger guild_invites_suspension_guard
before insert on public.guild_invites
for each row execute function public.guard_guild_invite_suspension();

create or replace function public.submit_guild_report(
  p_guild_id uuid,
  p_reason_code text,
  p_subject_membership_id uuid default null
)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_guild_status text;
  v_intake_enabled_at timestamptz;
  v_subject_user_id uuid;
  v_report_id uuid;
  v_created_at timestamptz;
begin
  if p_reason_code is null or p_reason_code not in (
    'safety_concern', 'coercion_or_harassment', 'privacy_concern', 'other'
  ) then
    raise exception 'Invalid report reason';
  end if;

  select status, report_intake_enabled_at
  into v_guild_status, v_intake_enabled_at
  from public.guilds
  where id = p_guild_id
  for share;

  if v_guild_status is distinct from 'active' then
    raise exception 'Guild is not active';
  end if;
  if not exists (
    select 1 from public.guild_memberships
    where guild_id = p_guild_id and user_id = v_user_id and status = 'active'
  ) then
    raise exception 'Active guild membership required';
  end if;
  if v_intake_enabled_at is null then
    raise exception 'Guild report intake is disabled';
  end if;

  if p_subject_membership_id is not null then
    select user_id into v_subject_user_id
    from public.guild_memberships
    where id = p_subject_membership_id
      and guild_id = p_guild_id
      and status = 'active'
      and user_id <> v_user_id;

    if not found then
      raise exception 'Report subject must be another active member';
    end if;
  end if;

  insert into public.guild_reports (
    guild_id, reporter_user_id, subject_user_id, reason_code
  ) values (
    p_guild_id, v_user_id, v_subject_user_id, p_reason_code
  ) returning id, created_at into v_report_id, v_created_at;

  return json_build_object(
    'report_id', v_report_id,
    'status', 'received',
    'created_at', v_created_at
  );
end;
$$;

create or replace function public.get_my_guild_report_receipt(p_report_id uuid)
returns json
language plpgsql
security definer
set search_path = pg_catalog, public, auth
as $$
declare
  v_user_id uuid := public.require_guild_actor();
  v_receipt json;
begin
  select json_build_object(
    'report_id', id,
    'status', status,
    'created_at', created_at,
    'triaged_at', triaged_at,
    'closed_at', closed_at
  ) into v_receipt
  from public.guild_reports
  where id = p_report_id and reporter_user_id = v_user_id;

  if v_receipt is null then
    raise exception 'Report receipt is unavailable';
  end if;

  return v_receipt;
end;
$$;

create or replace function public.operator_list_guild_reports(
  p_status text default null,
  p_limit integer default 50
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_reports jsonb;
begin
  if p_status is not null and p_status not in (
    'received', 'triaging', 'actioned', 'closed'
  ) then
    raise exception 'Invalid report status';
  end if;
  if p_limit is null or p_limit not between 1 and 100 then
    raise exception 'Report limit must be between 1 and 100';
  end if;

  select coalesce(
    jsonb_agg(to_jsonb(report) order by report.created_at, report.id),
    '[]'::jsonb
  ) into v_reports
  from (
    select id, guild_id, reporter_user_id, subject_user_id, reason_code,
           status, created_at, triaged_at, closed_at
    from public.guild_reports
    where (p_status is null or status = p_status)
      and (purge_at is null or purge_at > clock_timestamp())
    order by created_at, id
    limit p_limit
  ) report;

  return v_reports;
end;
$$;

create or replace function public.operator_resolve_guild_report(
  p_report_id uuid,
  p_status text,
  p_operator_user_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_report public.guild_reports%rowtype;
  v_now timestamptz := clock_timestamp();
  v_closed_at timestamptz;
  v_purge_at timestamptz;
begin
  if p_operator_user_id is null then
    raise exception 'Operator identity is required';
  end if;
  if p_status is null or p_status not in ('triaging', 'actioned', 'closed') then
    raise exception 'Invalid report status';
  end if;

  select * into v_report
  from public.guild_reports
  where id = p_report_id
  for update;
  if not found then
    raise exception 'Report is unavailable';
  end if;
  if v_report.status = 'closed' then
    if p_status = 'closed' then
      return jsonb_build_object(
        'report_id', v_report.id,
        'status', v_report.status,
        'triaged_at', v_report.triaged_at,
        'closed_at', v_report.closed_at,
        'purge_at', v_report.purge_at
      );
    end if;
    raise exception 'Closed reports cannot be reopened';
  end if;
  if v_report.status = p_status then
    return jsonb_build_object(
      'report_id', v_report.id,
      'status', v_report.status,
      'triaged_at', v_report.triaged_at,
      'closed_at', v_report.closed_at,
      'purge_at', v_report.purge_at
    );
  end if;
  if (v_report.status = 'received' and p_status not in ('triaging', 'closed'))
    or (v_report.status = 'triaging' and p_status not in ('actioned', 'closed'))
    or (v_report.status = 'actioned' and p_status <> 'closed') then
    raise exception 'Invalid report status transition';
  end if;

  v_closed_at := case when p_status = 'closed' then v_now else null end;
  v_purge_at := case when p_status = 'closed' then v_now + interval '30 days' else null end;

  update public.guild_reports
  set status = p_status,
      triaged_at = coalesce(triaged_at, v_now),
      closed_at = v_closed_at,
      purge_at = v_purge_at
  where id = v_report.id;

  insert into public.guild_audit_log (
    guild_id, actor_user_id, action_code, reason_code
  ) values (
    v_report.guild_id,
    p_operator_user_id,
    'guild_report_' || p_status || ':' || v_report.id::text,
    v_report.reason_code
  );

  return jsonb_build_object(
    'report_id', v_report.id,
    'status', p_status,
    'triaged_at', coalesce(v_report.triaged_at, v_now),
    'closed_at', v_closed_at,
    'purge_at', v_purge_at
  );
end;
$$;

create or replace function public.operator_suspend_guild_invites(
  p_guild_id uuid,
  p_suspended boolean,
  p_operator_user_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_suspended_at timestamptz;
  v_changed boolean;
begin
  if p_suspended is null or p_operator_user_id is null then
    raise exception 'Suspension state and operator identity are required';
  end if;

  select invites_suspended_at into v_suspended_at
  from public.guilds
  where id = p_guild_id and status = 'active'
  for update;
  if not found then
    raise exception 'Guild is not active';
  end if;

  v_changed := (v_suspended_at is null) = p_suspended;
  if v_changed then
    if p_suspended then
      update public.guilds
      set invites_suspended_at = clock_timestamp()
      where id = p_guild_id;
      update public.guild_invites
      set revoked_at = clock_timestamp()
      where guild_id = p_guild_id
        and consumed_at is null and revoked_at is null;
    else
      update public.guilds
      set invites_suspended_at = null
      where id = p_guild_id;
    end if;

    insert into public.guild_audit_log (
      guild_id, actor_user_id, action_code
    ) values (
      p_guild_id,
      p_operator_user_id,
      case when p_suspended then 'guild_invites_suspended' else 'guild_invites_restored' end
    );
  end if;

  return jsonb_build_object(
    'guild_id', p_guild_id,
    'suspended', p_suspended,
    'changed', v_changed
  );
end;
$$;

create or replace function public.purge_expired_guild_records()
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_reports_deleted integer;
  v_audit_deleted integer;
begin
  delete from public.guild_reports
  where status = 'closed' and purge_at <= clock_timestamp();
  get diagnostics v_reports_deleted = row_count;

  delete from public.guild_audit_log
  where purge_at <= clock_timestamp();
  get diagnostics v_audit_deleted = row_count;

  return jsonb_build_object(
    'reports_deleted', v_reports_deleted,
    'audit_deleted', v_audit_deleted
  );
end;
$$;

revoke all on function public.guard_guild_invite_suspension() from public, anon, authenticated;
revoke all on function public.submit_guild_report(uuid, text, uuid) from public, anon;
revoke all on function public.get_my_guild_report_receipt(uuid) from public, anon;
revoke all on function public.operator_list_guild_reports(text, integer) from public, anon, authenticated;
revoke all on function public.operator_resolve_guild_report(uuid, text, uuid) from public, anon, authenticated;
revoke all on function public.operator_suspend_guild_invites(uuid, boolean, uuid) from public, anon, authenticated;
revoke all on function public.purge_expired_guild_records() from public, anon, authenticated;

grant execute on function public.submit_guild_report(uuid, text, uuid) to authenticated;
grant execute on function public.get_my_guild_report_receipt(uuid) to authenticated;
grant execute on function public.operator_list_guild_reports(text, integer) to service_role;
grant execute on function public.operator_resolve_guild_report(uuid, text, uuid) to service_role;
grant execute on function public.operator_suspend_guild_invites(uuid, boolean, uuid) to service_role;
grant execute on function public.purge_expired_guild_records() to service_role;

select cron.schedule(
  'guild-report-retention-purge',
  '17 3 * * *',
  'select public.purge_expired_guild_records();'
);