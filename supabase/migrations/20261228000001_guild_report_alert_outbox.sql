create extension if not exists pg_net with schema extensions;

create table public.guild_report_alert_outbox (
  id uuid primary key default gen_random_uuid(),
  report_id uuid not null unique
    references public.guild_reports(id) on delete cascade,
  correlation_id uuid not null default gen_random_uuid(),
  created_at timestamptz not null default clock_timestamp(),
  attempt_count integer not null default 0 check (attempt_count >= 0),
  available_at timestamptz not null default clock_timestamp(),
  lease_token uuid,
  lease_expires_at timestamptz,
  sent_at timestamptz,
  last_failure_code text check (
    last_failure_code is null or last_failure_code = 'delivery_failed'
  ),
  check ((lease_token is null) = (lease_expires_at is null)),
  check (sent_at is null or lease_token is null)
);

create index guild_report_alert_outbox_pending_idx
  on public.guild_report_alert_outbox (available_at, created_at, id)
  where sent_at is null;

alter table public.guild_report_alert_outbox enable row level security;
revoke all on table public.guild_report_alert_outbox
  from public, anon, authenticated, service_role;

create or replace function public.enqueue_guild_report_alert()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  insert into public.guild_report_alert_outbox (report_id)
  values (new.id);
  return new;
end;
$$;

revoke all on function public.enqueue_guild_report_alert()
  from public, anon, authenticated, service_role;

create trigger guild_report_alert_outbox_enqueue
after insert on public.guild_reports
for each row execute function public.enqueue_guild_report_alert();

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
    returning outbox.id, outbox.report_id, outbox.correlation_id,
              outbox.created_at, outbox.attempt_count, outbox.lease_token
  )
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'event_code', 'guild_report_received',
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

create or replace function public.complete_guild_report_alert(
  p_outbox_id uuid,
  p_claim_token uuid
)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_updated integer;
begin
  update public.guild_report_alert_outbox
  set sent_at = clock_timestamp(),
      lease_token = null,
      lease_expires_at = null,
      last_failure_code = null
  where id = p_outbox_id
    and lease_token = p_claim_token
    and sent_at is null;

  get diagnostics v_updated = row_count;
  return v_updated = 1;
end;
$$;

create or replace function public.retry_guild_report_alert(
  p_outbox_id uuid,
  p_claim_token uuid,
  p_failure_code text
)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_updated integer;
begin
  if p_failure_code is distinct from 'delivery_failed' then
    raise exception 'Invalid alert failure code';
  end if;

  update public.guild_report_alert_outbox
  set available_at = clock_timestamp() + make_interval(
        secs => least(3600, (30 * power(2, least(attempt_count, 7)))::integer)
      ),
      lease_token = null,
      lease_expires_at = null,
      last_failure_code = p_failure_code
  where id = p_outbox_id
    and lease_token = p_claim_token
    and sent_at is null;

  get diagnostics v_updated = row_count;
  return v_updated = 1;
end;
$$;

revoke all on function public.claim_guild_report_alerts(integer)
  from public, anon, authenticated;
revoke all on function public.complete_guild_report_alert(uuid, uuid)
  from public, anon, authenticated;
revoke all on function public.retry_guild_report_alert(uuid, uuid, text)
  from public, anon, authenticated;
grant execute on function public.claim_guild_report_alerts(integer) to service_role;
grant execute on function public.complete_guild_report_alert(uuid, uuid) to service_role;
grant execute on function public.retry_guild_report_alert(uuid, uuid, text) to service_role;

select cron.schedule(
  'guild-report-alert-dispatch',
  '* * * * *',
  $job$
    select case
      when secrets.project_url is not null
        and secrets.dispatch_token is not null
      then net.http_post(
        url := rtrim(secrets.project_url, '/') ||
          '/functions/v1/guild-report-alert-dispatcher',
        body := '{}'::jsonb,
        headers := jsonb_build_object(
          'Content-Type', 'application/json',
          'Authorization', 'Bearer ' || secrets.dispatch_token
        ),
        timeout_milliseconds := 5000
      )
      else null
    end as request_id
    from (
      select
        (select decrypted_secret
         from vault.decrypted_secrets
         where name = 'guild_report_alert_project_url') as project_url,
        (select decrypted_secret
         from vault.decrypted_secrets
         where name = 'guild_report_alert_dispatch_token') as dispatch_token
    ) as secrets;
  $job$
);