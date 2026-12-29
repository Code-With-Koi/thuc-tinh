begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(14);

select extensions.ok(
  to_regnamespace('private') is not null,
  'the monitoring functions live in the private schema'
);
select extensions.ok(
  not has_schema_privilege('anon', 'private', 'USAGE')
    and not has_schema_privilege('authenticated', 'private', 'USAGE')
    and not has_schema_privilege('service_role', 'private', 'USAGE'),
  'client and API roles cannot access the private schema'
);
select extensions.ok(
  not has_function_privilege(
    'anon', 'private.guild_report_monitoring_signal()', 'EXECUTE'
  )
    and not has_function_privilege(
      'authenticated', 'private.guild_report_monitoring_signal()', 'EXECUTE'
    )
    and not has_function_privilege(
      'service_role', 'private.guild_report_monitoring_signal()', 'EXECUTE'
    )
    and not has_function_privilege(
      'anon', 'private.send_guild_report_monitor_heartbeat()', 'EXECUTE'
    )
    and not has_function_privilege(
      'authenticated', 'private.send_guild_report_monitor_heartbeat()', 'EXECUTE'
    )
    and not has_function_privilege(
      'service_role', 'private.send_guild_report_monitor_heartbeat()', 'EXECUTE'
    ),
  'API roles cannot execute the monitoring functions'
);
select extensions.ok(
  exists (
    select 1 from cron.job
    where jobname = 'guild-report-betterstack-heartbeat'
      and schedule = '*/5 * * * *'
      and command = 'select private.send_guild_report_monitor_heartbeat();'
  ),
  'the private heartbeat job runs every five minutes'
);
select extensions.is(
  private.guild_report_monitoring_signal(),
  'healthy',
  'no overdue report or alert returns only a healthy signal'
);

create temporary table guild_report_monitor_test_state (
  report_id uuid not null
);
with inserted_report as (
  insert into public.guild_reports (reason_code, created_at)
  values ('other', clock_timestamp() - interval '119 minutes')
  returning id
)
insert into guild_report_monitor_test_state (report_id)
select id from inserted_report;

select extensions.is(
  private.guild_report_monitoring_signal(),
  'healthy',
  'a report below the two-hour threshold remains healthy'
);

update public.guild_reports
set created_at = clock_timestamp() - interval '2 hours 1 minute'
where id = (select report_id from guild_report_monitor_test_state);
select extensions.is(
  private.guild_report_monitoring_signal(),
  'report_triage_overdue',
  'an untriaged report past two hours returns a fixed failure code'
);

update public.guild_reports
set status = 'triaging', triaged_at = clock_timestamp()
where id = (select report_id from guild_report_monitor_test_state);
select extensions.is(
  private.guild_report_monitoring_signal(),
  'healthy',
  'a report already triaged is excluded from the overdue signal'
);

update public.guild_report_alert_outbox
set created_at = clock_timestamp() - interval '2 hours 1 minute'
where report_id = (select report_id from guild_report_monitor_test_state);
select extensions.is(
  private.guild_report_monitoring_signal(),
  'alert_delivery_overdue',
  'an unsent report alert past two hours returns a fixed failure code'
);

update public.guild_report_alert_outbox
set sent_at = clock_timestamp()
where report_id = (select report_id from guild_report_monitor_test_state);
select extensions.is(
  private.guild_report_monitoring_signal(),
  'healthy',
  'a delivered report alert is excluded from the overdue signal'
);

insert into public.guild_report_alert_outbox (
  report_id, event_code, created_at
)
values (null, 'guild_alert_dispatch_test', clock_timestamp() - interval '1 day');
select extensions.is(
  private.guild_report_monitoring_signal(),
  'healthy',
  'old synthetic test alerts do not affect operational health'
);

select extensions.ok(
  pg_get_function_result(
    'private.guild_report_monitoring_signal()'::regprocedure
  ) = 'text',
  'the signal API returns a scalar status rather than report details'
);
select extensions.ok(
  (select prosecdef from pg_proc
   where oid = 'private.guild_report_monitoring_signal()'::regprocedure)
    and (select prosecdef from pg_proc
         where oid = 'private.send_guild_report_monitor_heartbeat()'::regprocedure),
  'both internal monitoring functions are security definer functions'
);
select extensions.ok(
  position('/1' in pg_get_functiondef(
    'private.send_guild_report_monitor_heartbeat()'::regprocedure
  )) > 0
    and position('/2' in pg_get_functiondef(
      'private.send_guild_report_monitor_heartbeat()'::regprocedure
    )) > 0,
  'degraded status sends only one of two fixed exit codes'
);

select * from extensions.finish();
rollback;