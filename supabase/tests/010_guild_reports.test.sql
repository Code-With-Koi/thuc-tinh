begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(35);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000005001', 'authenticated', 'authenticated', '010-report-admin@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000005002', 'authenticated', 'authenticated', '010-report-member@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000005003', 'authenticated', 'authenticated', '010-report-outsider@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000005004', 'authenticated', 'authenticated', '010-report-operator@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.guilds (id, status)
values ('00000000-0000-0000-0000-000000005100', 'active');

insert into public.guild_memberships (
  id, guild_id, user_id, role, display_alias, status
)
values
  ('00000000-0000-0000-0000-000000005101', '00000000-0000-0000-0000-000000005100', '00000000-0000-0000-0000-000000005001', 'admin', 'Hành giả Sao', 'active'),
  ('00000000-0000-0000-0000-000000005102', '00000000-0000-0000-0000-000000005100', '00000000-0000-0000-0000-000000005002', 'member', 'Hành giả Trăng', 'active');

create temporary table guild_report_test_state (
  report_id uuid,
  invite_code text,
  second_invite_code text,
  purge_result jsonb
);
insert into guild_report_test_state default values;
grant all on guild_report_test_state to authenticated, service_role;

select extensions.ok(
  exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'guilds'
      and column_name = 'invites_suspended_at'
  ),
  'guilds stores invite suspension state'
);
select extensions.ok(
  exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'guilds'
      and column_name = 'report_intake_enabled_at'
  ),
  'guilds stores the server-side report intake gate'
);
select extensions.ok(
  (select report_intake_enabled_at is null
   from public.guilds where id = '00000000-0000-0000-0000-000000005100'),
  'report intake is disabled by default'
);
select extensions.ok(
  exists (select 1 from pg_trigger where tgname = 'guild_invites_suspension_guard'),
  'invite suspension is enforced by a database trigger'
);
select extensions.ok(
  has_function_privilege('authenticated', 'public.submit_guild_report(uuid,text,uuid)', 'EXECUTE'),
  'authenticated members can submit reports through the guarded RPC'
);
select extensions.ok(
  has_function_privilege('authenticated', 'public.get_my_guild_report_receipt(uuid)', 'EXECUTE'),
  'authenticated users can request their own report receipt'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.operator_list_guild_reports(text,integer)', 'EXECUTE')
    and not has_function_privilege('authenticated', 'public.operator_resolve_guild_report(uuid,text,uuid)', 'EXECUTE')
    and not has_function_privilege('authenticated', 'public.operator_suspend_guild_invites(uuid,boolean,uuid)', 'EXECUTE')
    and not has_function_privilege('authenticated', 'public.purge_expired_guild_records()', 'EXECUTE'),
  'operator and purge RPCs are not executable by authenticated clients'
);
select extensions.ok(
  has_function_privilege('service_role', 'public.operator_list_guild_reports(text,integer)', 'EXECUTE')
    and has_function_privilege('service_role', 'public.operator_resolve_guild_report(uuid,text,uuid)', 'EXECUTE')
    and has_function_privilege('service_role', 'public.operator_suspend_guild_invites(uuid,boolean,uuid)', 'EXECUTE')
    and has_function_privilege('service_role', 'public.purge_expired_guild_records()', 'EXECUTE'),
  'only the server service role can call operator and purge RPCs'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.guild_reports', 'SELECT')
    and not has_table_privilege('authenticated', 'public.guild_reports', 'INSERT')
    and not has_table_privilege('authenticated', 'public.guild_reports', 'UPDATE')
    and not has_table_privilege('authenticated', 'public.guild_reports', 'DELETE'),
  'clients have no direct report table access'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000005001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000005001","role":"authenticated"}';
select public.attest_age_16_plus();
select extensions.throws_ok(
  $$select public.submit_guild_report(
    '00000000-0000-0000-0000-000000005100', 'safety_concern',
    '00000000-0000-0000-0000-000000005102'
  )$$,
  'P0001', 'Guild report intake is disabled',
  'report submission is rejected until the server-side intake gate is enabled'
);

reset role;
update public.guilds
set report_intake_enabled_at = clock_timestamp()
where id = '00000000-0000-0000-0000-000000005100';

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000005001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000005001","role":"authenticated"}';
update guild_report_test_state
set invite_code = public.create_guild_invite('00000000-0000-0000-0000-000000005100');
select extensions.throws_ok(
  $$select public.submit_guild_report(
    '00000000-0000-0000-0000-000000005100', 'free_text', null
  )$$,
  'P0001', 'Invalid report reason',
  'report submission accepts only approved reason codes'
);
select extensions.throws_ok(
  $$select public.submit_guild_report(
    '00000000-0000-0000-0000-000000005100', 'other',
    '00000000-0000-0000-0000-000000005101'
  )$$,
  'P0001', 'Report subject must be another active member',
  'a reporter cannot target themselves'
);
update guild_report_test_state
set report_id = ((public.submit_guild_report(
  '00000000-0000-0000-0000-000000005100', 'safety_concern',
  '00000000-0000-0000-0000-000000005102'
)::jsonb)->>'report_id')::uuid;
select extensions.ok(
  (select report_id is not null from guild_report_test_state),
  'an active guild member can submit a reason-code report after intake is enabled'
);
select extensions.is(
  (select public.get_my_guild_report_receipt(report_id)::jsonb->>'status'
   from guild_report_test_state),
  'received',
  'the reporter can read their own receipt status'
);
select extensions.ok(
  not ((select public.get_my_guild_report_receipt(report_id)::jsonb
        from guild_report_test_state) ? 'reason_code'),
  'the receipt does not disclose the report reason or subject'
);
select extensions.throws_ok(
  $$select * from public.guild_reports$$,
  '42501', null,
  'authenticated users cannot read report rows directly'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000005003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000005003","role":"authenticated"}';
select public.attest_age_16_plus();
select extensions.throws_ok(
  $$select public.get_my_guild_report_receipt((select report_id from guild_report_test_state))$$,
  'P0001', 'Report receipt is unavailable',
  'another user cannot read the reporter receipt'
);
select extensions.throws_ok(
  $$select public.submit_guild_report(
    '00000000-0000-0000-0000-000000005100', 'other', null
  )$$,
  'P0001', 'Active guild membership required',
  'a non-member cannot submit a report about a guild'
);

reset role;
set local role service_role;
set local request.jwt.claims = '{"role":"service_role"}';
select extensions.throws_ok(
  $$select public.operator_list_guild_reports(null, 101)$$,
  'P0001', 'Report limit must be between 1 and 100',
  'operator report listing enforces a bounded page size'
);
select extensions.is(
  jsonb_array_length(public.operator_list_guild_reports('received', 50)),
  1,
  'an operator can list report cases through the server-only RPC'
);
select extensions.is(
  (public.operator_resolve_guild_report(
    (select report_id from guild_report_test_state),
    'triaging',
    '00000000-0000-0000-0000-000000005004'
  )->>'status'),
  'triaging',
  'an operator can move a received report into triage'
);
reset role;
select extensions.ok(
  (select triaged_at is not null
   from public.guild_reports where id = (select report_id from guild_report_test_state)),
  'the first operator transition records triage time'
);
select extensions.ok(
  exists (
    select 1 from public.guild_audit_log
    where action_code = 'guild_report_triaging:' || (select report_id::text from guild_report_test_state)
      and actor_user_id = '00000000-0000-0000-0000-000000005004'
  ),
  'operator report transitions are audited without free-text notes'
);

set local role service_role;
select public.operator_resolve_guild_report(
  (select report_id from guild_report_test_state),
  'actioned',
  '00000000-0000-0000-0000-000000005004'
);
select public.operator_resolve_guild_report(
  (select report_id from guild_report_test_state),
  'closed',
  '00000000-0000-0000-0000-000000005004'
);
select extensions.ok(
  (select status = 'closed' and purge_at = closed_at + interval '30 days'
   from public.guild_reports where id = (select report_id from guild_report_test_state)),
  'closing a report starts the approved thirty-day retention window'
);
select extensions.throws_ok(
  $$select public.operator_resolve_guild_report(
    (select report_id from guild_report_test_state), 'triaging',
    '00000000-0000-0000-0000-000000005004'
  )$$,
  'P0001', 'Closed reports cannot be reopened',
  'closed reports cannot be reopened'
);
select public.operator_suspend_guild_invites(
  '00000000-0000-0000-0000-000000005100', true,
  '00000000-0000-0000-0000-000000005004'
);
reset role;
select extensions.ok(
  (select invites_suspended_at is not null
   from public.guilds where id = '00000000-0000-0000-0000-000000005100'),
  'operator suspension persists on the guild'
);
select extensions.ok(
  (select revoked_at is not null
   from public.guild_invites
   where token_hash = extensions.digest(
     convert_to((select invite_code from guild_report_test_state), 'UTF8'), 'sha256'
   )),
  'suspension revokes outstanding unused invites'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000005001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000005001","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.create_guild_invite('00000000-0000-0000-0000-000000005100')$$,
  'P0001', 'Guild invites are suspended',
  'the database blocks new invites while suspension is active'
);

reset role;
set local role service_role;
select public.operator_suspend_guild_invites(
  '00000000-0000-0000-0000-000000005100', false,
  '00000000-0000-0000-0000-000000005004'
);
reset role;
select extensions.ok(
  (select invites_suspended_at is null
   from public.guilds where id = '00000000-0000-0000-0000-000000005100'),
  'operator can restore future invite creation'
);
select extensions.ok(
  (select revoked_at is not null
   from public.guild_invites
   where token_hash = extensions.digest(
     convert_to((select invite_code from guild_report_test_state), 'UTF8'), 'sha256'
   )),
  'restoring invite creation does not reactivate old tokens'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000005001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000005001","role":"authenticated"}';
update guild_report_test_state
set second_invite_code = public.create_guild_invite('00000000-0000-0000-0000-000000005100');
select extensions.is(
  (select char_length(second_invite_code) from guild_report_test_state),
  64,
  'admin can issue a new invite after operator restoration'
);

reset role;
update public.guild_reports
set purge_at = clock_timestamp() - interval '1 minute'
where id = (select report_id from guild_report_test_state);
update public.guild_audit_log
set purge_at = clock_timestamp() - interval '1 minute'
where action_code = 'guild_report_closed:' || (select report_id::text from guild_report_test_state);
set local role service_role;
update guild_report_test_state
set purge_result = public.purge_expired_guild_records();
select extensions.is(
  (select (purge_result->>'reports_deleted')::integer from guild_report_test_state),
  1,
  'purge removes closed report rows after their retention deadline'
);
select extensions.ok(
  (select (purge_result->>'audit_deleted')::integer >= 1 from guild_report_test_state),
  'purge removes expired guild audit records'
);
reset role;
select extensions.is(
  (select count(*)::integer from public.guild_reports
   where id = (select report_id from guild_report_test_state)),
  0,
  'purged report data is no longer available'
);
select extensions.ok(
  exists (
    select 1 from cron.job where jobname = 'guild-report-retention-purge'
  ),
  'a daily database job is registered for retention purge'
);

select * from extensions.finish();
rollback;