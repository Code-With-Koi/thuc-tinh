create schema if not exists private;
revoke all on schema private from public, anon, authenticated, service_role;

create or replace function private.guild_report_monitoring_signal()
returns text
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  if exists (
    select 1
    from public.guild_reports
    where status = 'received'
      and triaged_at is null
      and created_at <= clock_timestamp() - interval '2 hours'
  ) then
    return 'report_triage_overdue';
  end if;

  if exists (
    select 1
    from public.guild_report_alert_outbox
    where event_code = 'guild_report_received'
      and report_id is not null
      and sent_at is null
      and created_at <= clock_timestamp() - interval '2 hours'
  ) then
    return 'alert_delivery_overdue';
  end if;

  return 'healthy';
end;
$$;

create or replace function private.send_guild_report_monitor_heartbeat()
returns void
language plpgsql
security definer
set search_path = pg_catalog, private, vault, net
as $$
declare
  v_heartbeat_url text;
  v_signal text;
  v_failure_suffix text;
begin
  select decrypted_secret
  into v_heartbeat_url
  from vault.decrypted_secrets
  where name = 'guild_report_betterstack_heartbeat_url';

  if v_heartbeat_url is null then
    return;
  end if;

  if v_heartbeat_url !~
    '^https://(uptime|incidents)\.betterstack\.com/api/v1/heartbeat/[A-Za-z0-9._~-]+/?$'
  then
    raise exception 'Better Stack heartbeat URL configuration is invalid';
  end if;

  v_signal := private.guild_report_monitoring_signal();
  if v_signal = 'healthy' then
    v_failure_suffix := '';
  elsif v_signal = 'report_triage_overdue' then
    v_failure_suffix := '/1';
  elsif v_signal = 'alert_delivery_overdue' then
    v_failure_suffix := '/2';
  else
    raise exception 'Monitoring signal is invalid';
  end if;

  perform net.http_get(
    url := rtrim(v_heartbeat_url, '/') || v_failure_suffix,
    timeout_milliseconds := 5000
  );
end;
$$;

revoke all on function private.guild_report_monitoring_signal()
  from public, anon, authenticated, service_role;
revoke all on function private.send_guild_report_monitor_heartbeat()
  from public, anon, authenticated, service_role;

select cron.schedule(
  'guild-report-betterstack-heartbeat',
  '*/5 * * * *',
  'select private.send_guild_report_monitor_heartbeat();'
);