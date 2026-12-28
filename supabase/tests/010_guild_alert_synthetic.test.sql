begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(32);

insert into public.guilds (id, status)
values ('00000000-0000-0000-0000-000000006300', 'active');

create temporary table guild_alert_synthetic_test_state (
  report_count_before bigint,
  first_claim jsonb,
  second_claim jsonb
);
grant all on guild_alert_synthetic_test_state to authenticated, service_role;
insert into guild_alert_synthetic_test_state (
  report_count_before, first_claim, second_claim
)
values ((select count(*) from public.guild_reports), null, null);

select extensions.ok(
  exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'guild_report_alert_outbox'
      and column_name = 'event_code'
      and is_nullable = 'NO'
  ),
  'outbox events have a non-null event code'
);
select extensions.is(
  (select is_nullable from information_schema.columns
   where table_schema = 'public'
     and table_name = 'guild_report_alert_outbox'
     and column_name = 'report_id'),
  'YES',
  'only synthetic events may omit the report reference'
);
select extensions.ok(
  exists (
    select 1 from pg_constraint
    where conname = 'guild_report_alert_outbox_event_code_check'
      and conrelid = 'public.guild_report_alert_outbox'::regclass
  ),
  'event codes are restricted to the approved values'
);
select extensions.ok(
  exists (
    select 1 from pg_constraint
    where conname = 'guild_report_alert_outbox_event_report_check'
      and conrelid = 'public.guild_report_alert_outbox'::regclass
  ),
  'report and synthetic events enforce distinct report-id shapes'
);
select extensions.ok(
  (select relrowsecurity from pg_class
   where oid = 'public.guild_report_alert_outbox'::regclass),
  'the shared outbox keeps row-level security enabled'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.guild_report_alert_outbox', 'SELECT')
    and not has_table_privilege('authenticated', 'public.guild_report_alert_outbox', 'INSERT')
    and not has_table_privilege('authenticated', 'public.guild_report_alert_outbox', 'UPDATE')
    and not has_table_privilege('authenticated', 'public.guild_report_alert_outbox', 'DELETE')
    and not has_table_privilege('service_role', 'public.guild_report_alert_outbox', 'SELECT')
    and not has_table_privilege('service_role', 'public.guild_report_alert_outbox', 'INSERT'),
  'neither clients nor service-role callers can access outbox rows directly'
);
select extensions.ok(
  not has_function_privilege(
    'authenticated', 'public.enqueue_guild_report_alert_test()', 'EXECUTE'
  )
    and has_function_privilege(
      'service_role', 'public.enqueue_guild_report_alert_test()', 'EXECUTE'
    ),
  'only the service role can enqueue a synthetic alert'
);
select extensions.ok(
  not has_function_privilege(
    'authenticated', 'public.claim_guild_report_alert_tests()', 'EXECUTE'
  )
    and has_function_privilege(
      'service_role', 'public.claim_guild_report_alert_tests()', 'EXECUTE'
    ),
  'only the service role can claim synthetic alerts'
);
select extensions.ok(
  exists (
    select 1 from cron.job
    where jobname = 'guild-report-alert-test-cleanup'
  ),
  'synthetic events have a scheduled retention cleanup'
);
select extensions.ok(
  (select report_intake_enabled_at is null
   from public.guilds
   where id = '00000000-0000-0000-0000-000000006300'),
  'the guild report intake gate remains disabled'
);

set local role authenticated;
select extensions.throws_ok(
  $$select public.enqueue_guild_report_alert_test()$$,
  '42501', null,
  'authenticated clients cannot enqueue synthetic alerts'
);
reset role;

set local role service_role;
set local request.jwt.claims = '{"role":"service_role"}';
select extensions.is(
  public.enqueue_guild_report_alert_test(),
  'enqueued',
  'the server can enqueue a fixed synthetic event while intake is disabled'
);
reset role;

select extensions.is(
  (select count(*) from public.guild_reports),
  (select report_count_before from guild_alert_synthetic_test_state),
  'synthetic enqueue does not create a guild report'
);
select extensions.is(
  (select count(*)::integer
   from public.guild_report_alert_outbox
   where event_code = 'guild_alert_dispatch_test'
     and report_id is null),
  1,
  'synthetic enqueue creates one report-free test event'
);
select extensions.ok(
  (select not (to_jsonb(outbox) ?| array[
    'reason_code', 'reporter_user_id', 'subject_user_id', 'guild_id'
  ]) and outbox.correlation_id is not null
   from public.guild_report_alert_outbox as outbox
   where event_code = 'guild_alert_dispatch_test'),
  'synthetic outbox rows contain no user, guild, or report details'
);

set local role service_role;
update guild_alert_synthetic_test_state
set first_claim = public.claim_guild_report_alert_tests()->0;
select extensions.ok(
  (select first_claim is not null from guild_alert_synthetic_test_state),
  'the test-only claim RPC leases the synthetic event'
);
select extensions.is(
  (select first_claim->>'event_code' from guild_alert_synthetic_test_state),
  'guild_alert_dispatch_test',
  'the test-only claim emits only the fixed synthetic event code'
);
select extensions.ok(
  (select first_claim->>'report_id' is null
   from guild_alert_synthetic_test_state),
  'the synthetic claim contains no report id'
);
select extensions.ok(
  (select (first_claim - array[
    'event_code', 'outbox_id', 'report_id', 'correlation_id',
    'created_at', 'attempt_count', 'claim_token'
  ]::text[]) = '{}'::jsonb
   from guild_alert_synthetic_test_state),
  'the synthetic claim returns only approved metadata'
);
select extensions.is(
  public.enqueue_guild_report_alert_test(),
  'pending',
  'repeated test requests reuse a pending event instead of adding another'
);
select extensions.is(
  (select jsonb_array_length(public.claim_guild_report_alert_tests())),
  0,
  'a leased test event cannot be claimed twice'
);
reset role;
select extensions.is(
  (select count(*)::integer
   from public.guild_report_alert_outbox
   where event_code = 'guild_alert_dispatch_test'),
  1,
  'repeated requests do not create duplicate synthetic events'
);
set local role service_role;
select extensions.ok(
  public.retry_guild_report_alert(
    (select (first_claim->>'outbox_id')::uuid
     from guild_alert_synthetic_test_state),
    (select (first_claim->>'claim_token')::uuid
     from guild_alert_synthetic_test_state),
    'delivery_failed'
  ),
  'a failed synthetic delivery can be scheduled for retry'
);
reset role;

select extensions.ok(
  (select attempt_count = 1
      and lease_token is null
      and lease_expires_at is null
      and available_at > clock_timestamp()
      and last_failure_code = 'delivery_failed'
   from public.guild_report_alert_outbox
   where event_code = 'guild_alert_dispatch_test'),
  'synthetic retry uses the existing bounded backoff state'
);
update public.guild_report_alert_outbox
set available_at = clock_timestamp()
where event_code = 'guild_alert_dispatch_test';

set local role service_role;
update guild_alert_synthetic_test_state
set second_claim = public.claim_guild_report_alert_tests()->0;
select extensions.ok(
  (select (second_claim->>'attempt_count')::integer = 2
      and second_claim->>'claim_token' <> first_claim->>'claim_token'
   from guild_alert_synthetic_test_state),
  'a synthetic retry receives a fresh lease and increments attempts'
);
select extensions.ok(
  not public.complete_guild_report_alert(
    (select (first_claim->>'outbox_id')::uuid
     from guild_alert_synthetic_test_state),
    (select (first_claim->>'claim_token')::uuid
     from guild_alert_synthetic_test_state)
  ),
  'an expired synthetic worker cannot complete a newer lease'
);
select extensions.ok(
  public.complete_guild_report_alert(
    (select (second_claim->>'outbox_id')::uuid
     from guild_alert_synthetic_test_state),
    (select (second_claim->>'claim_token')::uuid
     from guild_alert_synthetic_test_state)
  ),
  'the current synthetic lease can be completed'
);
reset role;
select extensions.ok(
  (select sent_at is not null
   from public.guild_report_alert_outbox
   where event_code = 'guild_alert_dispatch_test'),
  'successful synthetic delivery marks the outbox event sent'
);
set local role service_role;
select extensions.is(
  public.enqueue_guild_report_alert_test(),
  'cooldown',
  'a delivered synthetic alert enforces the ten-minute cooldown'
);
reset role;

update public.guilds
set report_intake_enabled_at = clock_timestamp()
where id = '00000000-0000-0000-0000-000000006300';
set local role service_role;
select extensions.is(
  public.enqueue_guild_report_alert_test(),
  'intake_enabled',
  'synthetic test enqueue fails closed if any guild opens report intake'
);
reset role;
select extensions.is(
  (select count(*)::integer
   from public.guild_report_alert_outbox
   where event_code = 'guild_alert_dispatch_test'),
  1,
  'blocked test requests do not add another outbox event'
);
select extensions.is(
  (select count(*) from public.guild_reports),
  (select report_count_before from guild_alert_synthetic_test_state),
  'synthetic checks never create report records'
);

select * from extensions.finish();
rollback;