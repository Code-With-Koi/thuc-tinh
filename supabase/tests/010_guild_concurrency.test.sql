create extension if not exists dblink with schema extensions;

delete from public.guilds
where id in (
  '00000000-0000-0000-0000-000000009101',
  '00000000-0000-0000-0000-000000009102'
);
delete from auth.users
where email like '010-guild-concurrency-%@example.test';
drop function if exists public.test_guild_race_call(text, uuid);

begin;
insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
select
  ('00000000-0000-0000-0000-' || lpad((9000 + user_number)::text, 12, '0'))::uuid,
  'authenticated', 'authenticated',
  '010-guild-concurrency-' || user_number || '@example.test',
  '', now(), '{"provider":"email","providers":["email"]}', '{}'
from generate_series(1, 13) as user_number;

insert into public.profiles (user_id, nickname, class)
select id, 'Race member ' || right(id::text, 4), 'warrior'
from auth.users
where email like '010-guild-concurrency-%@example.test';

insert into public.user_age_attestations (user_id, policy_version)
select id, 'age-16-v1'
from auth.users
where email like '010-guild-concurrency-%@example.test';

insert into public.guilds (id)
values
  ('00000000-0000-0000-0000-000000009101'),
  ('00000000-0000-0000-0000-000000009102');

insert into public.guild_memberships (guild_id, user_id, role, display_alias, status)
select
  '00000000-0000-0000-0000-000000009101',
  ('00000000-0000-0000-0000-' || lpad((9000 + user_number)::text, 12, '0'))::uuid,
  case when user_number = 1 then 'admin' else 'member' end,
  'Race member ' || user_number,
  'active'
from generate_series(1, 11) as user_number;

insert into public.guild_memberships (guild_id, user_id, role, display_alias, status)
values (
  '00000000-0000-0000-0000-000000009102',
  '00000000-0000-0000-0000-000000009001',
  'admin', 'Race goal admin', 'active'
);

insert into public.guild_invites (
  id, guild_id, token_hash, created_by, expires_at, consumed_at
)
values
  (
    '00000000-0000-0000-0000-000000009201',
    '00000000-0000-0000-0000-000000009101',
    decode(repeat('01', 32), 'hex'),
    '00000000-0000-0000-0000-000000009001',
    now() + interval '1 day', now()
  ),
  (
    '00000000-0000-0000-0000-000000009202',
    '00000000-0000-0000-0000-000000009101',
    decode(repeat('02', 32), 'hex'),
    '00000000-0000-0000-0000-000000009001',
    now() + interval '1 day', now()
  );

insert into public.guild_join_requests (
  id, guild_id, invite_id, requester_user_id, status
)
values
  (
    '00000000-0000-0000-0000-000000009301',
    '00000000-0000-0000-0000-000000009101',
    '00000000-0000-0000-0000-000000009201',
    '00000000-0000-0000-0000-000000009012',
    'pending'
  ),
  (
    '00000000-0000-0000-0000-000000009302',
    '00000000-0000-0000-0000-000000009101',
    '00000000-0000-0000-0000-000000009202',
    '00000000-0000-0000-0000-000000009013',
    'pending'
  );

create function public.test_guild_race_call(p_operation text, p_id uuid)
returns jsonb
language plpgsql
as $$
declare
  v_payload json;
begin
  if p_operation = 'accept' then
    v_payload := public.review_guild_join_request(p_id, 'accept');
  elsif p_operation = 'goals' then
    v_payload := public.set_guild_goals(p_id, array['q1']);
  else
    raise exception 'Unsupported race operation';
  end if;

  return jsonb_build_object('ok', true, 'payload', v_payload);
exception when others then
  return jsonb_build_object('ok', false, 'sqlstate', sqlstate, 'error', sqlerrm);
end;
$$;
revoke all on function public.test_guild_race_call(text, uuid) from public, anon;
grant execute on function public.test_guild_race_call(text, uuid) to authenticated;

commit;
begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(17);

create temporary table guild_race_results (
  race text primary key,
  result jsonb not null
);

select extensions.is(
  (select count(*)::integer from public.guild_memberships
   where guild_id = '00000000-0000-0000-0000-000000009101' and status = 'active'),
  11,
  'capacity race starts with exactly one open membership slot'
);

select extensions.dblink_connect(
  'guild_capacity_a',
  -- Connect over the current local DB interface; loopback uses trust auth.
  format(
    'host=%s port=%s dbname=postgres user=postgres password=postgres',
    inet_server_addr(), current_setting('port')
  )
);
select extensions.dblink_connect(
  'guild_capacity_b',
  format(
    'host=%s port=%s dbname=postgres user=postgres password=postgres',
    inet_server_addr(), current_setting('port')
  )
);
select extensions.dblink_exec('guild_capacity_b', 'set role authenticated');
select extensions.dblink_exec(
  'guild_capacity_a',
  'set request.jwt.claim.sub = ''00000000-0000-0000-0000-000000009001'''
);
select extensions.dblink_exec(
  'guild_capacity_b',
  'set request.jwt.claim.sub = ''00000000-0000-0000-0000-000000009001'''
);
select extensions.dblink_exec(
  'guild_capacity_a',
  'set request.jwt.claims = ''{"sub":"00000000-0000-0000-0000-000000009001","role":"authenticated"}'''
);
select extensions.dblink_exec(
  'guild_capacity_b',
  'set request.jwt.claims = ''{"sub":"00000000-0000-0000-0000-000000009001","role":"authenticated"}'''
);

select extensions.dblink_exec('guild_capacity_a', 'begin');
select locked.guild_id
from extensions.dblink(
  'guild_capacity_a',
  'select id as guild_id from public.guilds where id = ''00000000-0000-0000-0000-000000009101'' for update'
) as locked(guild_id uuid);
select extensions.dblink_exec('guild_capacity_a', 'set role authenticated');
select extensions.is(
  extensions.dblink_send_query(
    'guild_capacity_a',
    'select public.test_guild_race_call(''accept'', ''00000000-0000-0000-0000-000000009301''::uuid)'
  ),
  1,
  'first capacity acceptance is sent on an independent connection'
);
select extensions.is(
  extensions.dblink_send_query(
    'guild_capacity_b',
    'select public.test_guild_race_call(''accept'', ''00000000-0000-0000-0000-000000009302''::uuid)'
  ),
  1,
  'second capacity acceptance is sent while the first transaction holds the guild lock'
);
insert into guild_race_results (race, result)
select 'capacity-a', response.result
from extensions.dblink_get_result('guild_capacity_a') as response(result jsonb);
select count(*)
from extensions.dblink_get_result('guild_capacity_a') as response(result jsonb);
select extensions.dblink_exec('guild_capacity_a', 'commit');
insert into guild_race_results (race, result)
select 'capacity-b', response.result
from extensions.dblink_get_result('guild_capacity_b') as response(result jsonb);
select count(*)
from extensions.dblink_get_result('guild_capacity_b') as response(result jsonb);

select extensions.is(
  (select result->>'ok' from guild_race_results where race = 'capacity-a'),
  'true',
  'one concurrent join acceptance succeeds'
);
select extensions.is(
  (select result->>'ok' from guild_race_results where race = 'capacity-b'),
  'false',
  'the competing join acceptance is rejected'
);
select extensions.is(
  (select result->>'sqlstate' from guild_race_results where race = 'capacity-b'),
  'P0001',
  'the rejected capacity acceptance reports a controlled RPC error'
);
select extensions.is(
  (select result->>'error' from guild_race_results where race = 'capacity-b'),
  'Guild member capacity exceeded',
  'the competing acceptance is rejected specifically by the capacity limit'
);
select extensions.is(
  (select count(*)::integer from public.guild_memberships
   where guild_id = '00000000-0000-0000-0000-000000009101' and status = 'active'),
  12,
  'concurrent join approvals never exceed the 12-member guild capacity'
);
select extensions.is(
  (select count(*)::integer from public.guild_join_requests
   where guild_id = '00000000-0000-0000-0000-000000009101' and status = 'accepted'),
  1,
  'exactly one pending join request is accepted at capacity'
);

select extensions.dblink_exec('guild_capacity_a', 'reset role');
select extensions.dblink_exec('guild_capacity_a', 'begin');
select locked.guild_id
from extensions.dblink(
  'guild_capacity_a',
  'select id as guild_id from public.guilds where id = ''00000000-0000-0000-0000-000000009102'' for update'
) as locked(guild_id uuid);
select extensions.dblink_exec('guild_capacity_a', 'set role authenticated');
select extensions.is(
  extensions.dblink_send_query(
    'guild_capacity_a',
    'select public.test_guild_race_call(''goals'', ''00000000-0000-0000-0000-000000009102''::uuid)'
  ),
  1,
  'first monthly goal write is sent on an independent connection'
);
select extensions.is(
  extensions.dblink_send_query(
    'guild_capacity_b',
    'select public.test_guild_race_call(''goals'', ''00000000-0000-0000-0000-000000009102''::uuid)'
  ),
  1,
  'competing monthly goal write is sent while the first transaction holds the guild lock'
);
insert into guild_race_results (race, result)
select 'goals-a', response.result
from extensions.dblink_get_result('guild_capacity_a') as response(result jsonb);
select count(*)
from extensions.dblink_get_result('guild_capacity_a') as response(result jsonb);
select extensions.dblink_exec('guild_capacity_a', 'commit');
insert into guild_race_results (race, result)
select 'goals-b', response.result
from extensions.dblink_get_result('guild_capacity_b') as response(result jsonb);
select count(*)
from extensions.dblink_get_result('guild_capacity_b') as response(result jsonb);

select extensions.is(
  (select result->>'ok' from guild_race_results where race = 'goals-a'),
  'true',
  'one concurrent monthly goal write succeeds'
);
select extensions.is(
  (select result->>'ok' from guild_race_results where race = 'goals-b'),
  'false',
  'the competing monthly goal write is rejected'
);
select extensions.is(
  (select result->>'sqlstate' from guild_race_results where race = 'goals-b'),
  'P0001',
  'the rejected monthly goal write reports a controlled RPC error'
);
select extensions.is(
  (select result->>'error' from guild_race_results where race = 'goals-b'),
  'Monthly goals already set',
  'the competing goal write is rejected by the once-per-month quota'
);
select extensions.is(
  (select count(*)::integer from public.guild_goals
   where guild_id = '00000000-0000-0000-0000-000000009102'
     and month_utc = date_trunc('month', clock_timestamp() at time zone 'UTC')::date),
  1,
  'concurrent goal writes produce a single monthly goal set'
);
select extensions.is(
  (select count(*)::integer from public.guild_audit_log
   where guild_id = '00000000-0000-0000-0000-000000009102'
     and action_code = 'goals_set'),
  1,
  'only the successful monthly goal write is audited'
);

select extensions.dblink_disconnect('guild_capacity_a');
select extensions.dblink_disconnect('guild_capacity_b');
select * from extensions.finish();
rollback;

delete from public.guilds
where id in (
  '00000000-0000-0000-0000-000000009101',
  '00000000-0000-0000-0000-000000009102'
);
delete from auth.users
where email like '010-guild-concurrency-%@example.test';
drop function public.test_guild_race_call(text, uuid);