alter table public.guild_report_alert_outbox
  alter column report_id drop not null,
  add column event_code text not null default 'guild_report_received',
  add constraint guild_report_alert_outbox_event_code_check
    check (event_code in (
      'guild_report_received',
      'guild_alert_dispatch_test'
    )),
  add constraint guild_report_alert_outbox_event_report_check
    check (
      (event_code = 'guild_report_received' and report_id is not null)
      or (event_code = 'guild_alert_dispatch_test' and report_id is null)
    );

create index guild_report_alert_outbox_test_created_idx
  on public.guild_report_alert_outbox (created_at desc)
  where event_code = 'guild_alert_dispatch_test';

create or replace function public.claim_guild_report_alerts(p_limit integer)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_alerts jsonb;
begin
  if p_limit is null or p_limit not between 1 and 20 then
    raise exception 'Alert batch size must be between 1 and 20';
  end if;

  with candidates as (
    select id
    from public.guild_report_alert_outbox
    where sent_at is null
      and available_at <= clock_timestamp()
      and (lease_expires_at is null or lease_expires_at <= clock_timestamp())
    order by available_at, created_at, id
    for update skip locked
    limit p_limit
  ), claimed as (
    update public.guild_report_alert_outbox as outbox
    set attempt_count = outbox.attempt_count + 1,
        lease_token = gen_random_uuid(),
        lease_expires_at = clock_timestamp() + interval '2 minutes'
    from candidates
    where outbox.id = candidates.id
    returning outbox.id, outbox.event_code, outbox.report_id,
              outbox.correlation_id, outbox.created_at,
              outbox.attempt_count, outbox.lease_token
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'event_code', event_code,
        'outbox_id', id,
        'report_id', report_id,
        'correlation_id', correlation_id,
        'created_at', created_at,
        'attempt_count', attempt_count,
        'claim_token', lease_token
      ) order by created_at, id
    ),
    '[]'::jsonb
  )
  into v_alerts
  from claimed;

  return v_alerts;
end;
$$;

revoke all on function public.claim_guild_report_alerts(integer)
  from public, anon, authenticated;
grant execute on function public.claim_guild_report_alerts(integer)
  to service_role;

create or replace function public.enqueue_guild_report_alert_test()
returns text
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_pending_id uuid;
begin
  perform pg_advisory_xact_lock(213604278, 101);

  if exists (
    select 1
    from public.guilds
    where report_intake_enabled_at is not null
  ) then
    return 'intake_enabled';
  end if;

  delete from public.guild_report_alert_outbox
  where event_code = 'guild_alert_dispatch_test'
    and created_at < clock_timestamp() - interval '30 days';

  select id
  into v_pending_id
  from public.guild_report_alert_outbox
  where event_code = 'guild_alert_dispatch_test'
    and sent_at is null
  order by created_at desc
  limit 1
  for update;

  if v_pending_id is not null then
    return 'pending';
  end if;

  if exists (
    select 1
    from public.guild_report_alert_outbox
    where event_code = 'guild_alert_dispatch_test'
      and created_at >= clock_timestamp() - interval '10 minutes'
  ) then
    return 'cooldown';
  end if;

  insert into public.guild_report_alert_outbox (report_id, event_code)
  values (null, 'guild_alert_dispatch_test');

  return 'enqueued';
end;
$$;

revoke all on function public.enqueue_guild_report_alert_test()
  from public, anon, authenticated, service_role;
grant execute on function public.enqueue_guild_report_alert_test()
  to service_role;

create or replace function public.claim_guild_report_alert_tests()
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_alerts jsonb;
begin
  with candidate as (
    select id
    from public.guild_report_alert_outbox
    where event_code = 'guild_alert_dispatch_test'
      and sent_at is null
      and available_at <= clock_timestamp()
      and (lease_expires_at is null or lease_expires_at <= clock_timestamp())
    order by available_at, created_at, id
    for update skip locked
    limit 1
  ), claimed as (
    update public.guild_report_alert_outbox as outbox
    set attempt_count = outbox.attempt_count + 1,
        lease_token = gen_random_uuid(),
        lease_expires_at = clock_timestamp() + interval '2 minutes'
    from candidate
    where outbox.id = candidate.id
    returning outbox.id, outbox.event_code, outbox.report_id,
              outbox.correlation_id, outbox.created_at,
              outbox.attempt_count, outbox.lease_token
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'event_code', event_code,
        'outbox_id', id,
        'report_id', report_id,
        'correlation_id', correlation_id,
        'created_at', created_at,
        'attempt_count', attempt_count,
        'claim_token', lease_token
      ) order by created_at, id
    ),
    '[]'::jsonb
  )
  into v_alerts
  from claimed;

  return v_alerts;
end;
$$;

revoke all on function public.claim_guild_report_alert_tests()
  from public, anon, authenticated;
grant execute on function public.claim_guild_report_alert_tests()
  to service_role;

select cron.schedule(
  'guild-report-alert-test-cleanup',
  '17 3 * * *',
  $job$
    delete from public.guild_report_alert_outbox
    where event_code = 'guild_alert_dispatch_test'
      and created_at < clock_timestamp() - interval '30 days';
  $job$
);