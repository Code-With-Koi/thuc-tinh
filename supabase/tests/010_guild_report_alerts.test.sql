begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(22);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values (
  '00000000-0000-0000-0000-000000006001',
  'authenticated', 'authenticated', '010-alert-member@example.test', '', now(),
  '{"provider":"email","providers":["email"]}', '{}'
);

insert into public.guilds (id, status)
values ('00000000-0000-0000-0000-000000006100', 'active');

insert into public.guild_memberships (
  id, guild_id, user_id, role, display_alias, status
)
values (
  '00000000-0000-0000-0000-000000006101',
  '00000000-0000-0000-0000-000000006100',
  '00000000-0000-0000-0000-000000006001',
  'admin', 'Hành giả Sao', 'active'
);

create temporary table guild_report_alert_test_state (
  report_id uuid,
  first_claim jsonb,
  second_claim jsonb
);
grant all on guild_report_alert_test_state to authenticated, service_role;
insert into guild_report_alert_test_state default values;

select extensions.ok(
  exists (select 1 from pg_extension where extname = 'pg_net'),
  'the local scheduled dispatcher has pg_net installed'
);
select extensions.ok(
  to_regclass('public.guild_report_alert_outbox') is not null,
  'the private report alert outbox exists'
);
select extensions.ok(
  (select relrowsecurity from pg_class where oid = 'public.guild_report_alert_outbox'::regclass),
  'the outbox has row-level security enabled'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.guild_report_alert_outbox', 'SELECT')
    and not has_table_privilege('authenticated', 'public.guild_report_alert_outbox', 'INSERT')
    and not has_table_privilege('authenticated', 'public.guild_report_alert_outbox', 'UPDATE')
    and not has_table_privilege('authenticated', 'public.guild_report_alert_outbox', 'DELETE')
    and not has_table_privilege('service_role', 'public.guild_report_alert_outbox', 'SELECT'),
  'clients and service role have no direct outbox table access'
);
select extensions.ok(
  exists (
    select 1 from pg_trigger
    where tgname = 'guild_report_alert_outbox_enqueue'
      and not tgisinternal
  ),
  'inserting a report enqueues an alert transactionally'
);
select extensions.ok(
  exists (select 1 from cron.job where jobname = 'guild-report-alert-dispatch'),
  'the dispatcher has a one-minute local cron schedule'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.claim_guild_report_alerts(integer)', 'EXECUTE')
    and not has_function_privilege('authenticated', 'public.complete_guild_report_alert(uuid,uuid)', 'EXECUTE')
    and not has_function_privilege('authenticated', 'public.retry_guild_report_alert(uuid,uuid,text)', 'EXECUTE'),
  'authenticated clients cannot claim or mutate alert deliveries'
);
select extensions.ok(
  has_function_privilege('service_role', 'public.claim_guild_report_alerts(integer)', 'EXECUTE')
    and has_function_privilege('service_role', 'public.complete_guild_report_alert(uuid,uuid)', 'EXECUTE')
    and has_function_privilege('service_role', 'public.retry_guild_report_alert(uuid,uuid,text)', 'EXECUTE'),
  'the server role can claim, complete, and retry alert deliveries'
);

update public.guilds
set report_intake_enabled_at = clock_timestamp()
where id = '00000000-0000-0000-0000-000000006100';

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000006001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000006001","role":"authenticated"}';
select public.attest_age_16_plus();
update guild_report_alert_test_state
set report_id = ((public.submit_guild_report(
  '00000000-0000-0000-0000-000000006100', 'safety_concern', null
)::jsonb)->>'report_id')::uuid;
reset role;

select extensions.is(
  (select count(*)::integer
   from public.guild_report_alert_outbox
   where report_id = (select report_id from guild_report_alert_test_state)),
  1,
  'a successful report submission creates exactly one outbox row'
);
select extensions.ok(
  (select not (to_jsonb(outbox) ?| array[
    'reason_code', 'reporter_user_id', 'subject_user_id', 'guild_id'
  ]) and outbox.correlation_id is not null
   from public.guild_report_alert_outbox as outbox
   where outbox.report_id = (select report_id from guild_report_alert_test_state)),
  'the outbox contains no report reason, member identity, or guild identity'
);

set local role service_role;
set local request.jwt.claims = '{"role":"service_role"}';
update guild_report_alert_test_state
set first_claim = public.claim_guild_report_alerts(10)->0;
select extensions.ok(
  (select first_claim is not null from guild_report_alert_test_state),
  'the dispatcher claims the pending report alert'
);
select extensions.is(
  (select jsonb_array_length(public.claim_guild_report_alerts(10))),
  0,
  'a leased alert cannot be claimed a second time'
);
select extensions.is(
  (select first_claim->>'event_code' from guild_report_alert_test_state),
  'guild_report_received',
  'the dispatcher receives a fixed non-sensitive event code'
);
select extensions.ok(
  (select (first_claim - array[
    'event_code', 'outbox_id', 'report_id', 'correlation_id',
    'created_at', 'attempt_count', 'claim_token'
  ]::text[]) = '{}'::jsonb
   from guild_report_alert_test_state),
  'the dispatcher claim exposes only the approved metadata fields'
);
select extensions.ok(
  public.retry_guild_report_alert(
    (select (first_claim->>'outbox_id')::uuid from guild_report_alert_test_state),
    (select (first_claim->>'claim_token')::uuid from guild_report_alert_test_state),
    'delivery_failed'
  ),
  'a failed delivery can release its valid claim for retry'
);
reset role;

select extensions.ok(
  (select attempt_count = 1
      and lease_token is null
      and lease_expires_at is null
      and available_at > clock_timestamp()
      and last_failure_code = 'delivery_failed'
   from public.guild_report_alert_outbox
   where report_id = (select report_id from guild_report_alert_test_state)),
  'retry applies backoff and stores only a bounded failure code'
);
update public.guild_report_alert_outbox
set available_at = clock_timestamp()
where report_id = (select report_id from guild_report_alert_test_state);

set local role service_role;
update guild_report_alert_test_state
set second_claim = public.claim_guild_report_alerts(10)->0;
select extensions.ok(
  (select (second_claim->>'attempt_count')::integer = 2
      and second_claim->>'claim_token' <> first_claim->>'claim_token'
   from guild_report_alert_test_state),
  'a retry gets a fresh lease token and increments its attempt count'
);
select extensions.ok(
  not public.complete_guild_report_alert(
    (select (first_claim->>'outbox_id')::uuid from guild_report_alert_test_state),
    (select (first_claim->>'claim_token')::uuid from guild_report_alert_test_state)
  ),
  'an expired worker cannot complete a newer lease'
);
select extensions.ok(
  public.complete_guild_report_alert(
    (select (second_claim->>'outbox_id')::uuid from guild_report_alert_test_state),
    (select (second_claim->>'claim_token')::uuid from guild_report_alert_test_state)
  ),
  'the current lease can be completed after Slack accepts the alert'
);
reset role;
select extensions.ok(
  (select sent_at is not null and lease_token is null and lease_expires_at is null
   from public.guild_report_alert_outbox
   where report_id = (select report_id from guild_report_alert_test_state)),
  'completion marks the outbox row sent and releases its lease'
);
set local role service_role;
select extensions.ok(
  not public.complete_guild_report_alert(
    (select (second_claim->>'outbox_id')::uuid from guild_report_alert_test_state),
    (select (second_claim->>'claim_token')::uuid from guild_report_alert_test_state)
  ),
  'a sent alert cannot be completed a second time'
);
reset role;

set local role authenticated;
select extensions.throws_ok(
  $$select * from public.guild_report_alert_outbox$$,
  '42501', null,
  'authenticated users cannot read outbox rows directly'
);

select * from extensions.finish();
rollback;