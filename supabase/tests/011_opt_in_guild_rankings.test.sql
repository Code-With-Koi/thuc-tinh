begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(53);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000003001', 'authenticated', 'authenticated', '011-rank-owner@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000003002', 'authenticated', 'authenticated', '011-rank-member@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000003003', 'authenticated', 'authenticated', '011-rank-optout@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000003004', 'authenticated', 'authenticated', '011-rank-outsider@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000003005', 'authenticated', 'authenticated', '011-rank-delete@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000003006', 'authenticated', 'authenticated', '011-rank-leaver@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000003007', 'authenticated', 'authenticated', '011-rank-unattested@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.profiles (user_id, nickname, class)
values
  ('00000000-0000-0000-0000-000000003001', 'Mây QA', 'scholar'),
  ('00000000-0000-0000-0000-000000003002', 'Sao QA', 'warrior'),
  ('00000000-0000-0000-0000-000000003003', 'Mưa QA', 'merchant'),
  ('00000000-0000-0000-0000-000000003004', 'Trăng QA', 'scholar'),
  ('00000000-0000-0000-0000-000000003005', 'Cánh QA', 'warrior'),
  ('00000000-0000-0000-0000-000000003006', 'Hạt QA', 'merchant'),
  ('00000000-0000-0000-0000-000000003007', 'Chưa duyệt', 'scholar');

insert into public.user_age_attestations (user_id, policy_version)
select id, 'age-16-v1' from auth.users
where id in (
  '00000000-0000-0000-0000-000000003001',
  '00000000-0000-0000-0000-000000003002',
  '00000000-0000-0000-0000-000000003003',
  '00000000-0000-0000-0000-000000003004',
  '00000000-0000-0000-0000-000000003005',
  '00000000-0000-0000-0000-000000003006'
);

create temporary table ranking_test_state (
  guild_one uuid not null,
  guild_two uuid not null,
  month_start timestamptz not null,
  member_joined_at timestamptz not null,
  prior_epoch timestamptz,
  reenabled_epoch timestamptz,
  response jsonb
);
grant all on ranking_test_state to authenticated;

insert into ranking_test_state (
  guild_one, guild_two, month_start, member_joined_at
)
values (
  '50000000-0000-0000-0000-000000003001',
  '50000000-0000-0000-0000-000000003002',
  date_trunc('month', now() at time zone 'UTC')::timestamp at time zone 'UTC',
  now()
);

insert into public.guilds (id) values
  ('50000000-0000-0000-0000-000000003001'),
  ('50000000-0000-0000-0000-000000003002');

insert into public.guild_memberships (
  id, guild_id, user_id, role, display_alias, status, joined_at
)
values
  ('60000000-0000-0000-0000-000000003001', '50000000-0000-0000-0000-000000003001', '00000000-0000-0000-0000-000000003001', 'admin', 'Alias A', 'active', clock_timestamp()),
  ('60000000-0000-0000-0000-000000003002', '50000000-0000-0000-0000-000000003001', '00000000-0000-0000-0000-000000003002', 'member', 'Alias B', 'active', clock_timestamp()),
  ('60000000-0000-0000-0000-000000003003', '50000000-0000-0000-0000-000000003001', '00000000-0000-0000-0000-000000003003', 'member', 'Alias C', 'active', clock_timestamp()),
  ('60000000-0000-0000-0000-000000003005', '50000000-0000-0000-0000-000000003001', '00000000-0000-0000-0000-000000003005', 'member', 'Alias E', 'active', clock_timestamp()),
  ('60000000-0000-0000-0000-000000003006', '50000000-0000-0000-0000-000000003001', '00000000-0000-0000-0000-000000003006', 'member', 'Alias F', 'active', clock_timestamp()),
  ('60000000-0000-0000-0000-000000003007', '50000000-0000-0000-0000-000000003002', '00000000-0000-0000-0000-000000003001', 'member', 'Alias A', 'active', clock_timestamp()),
  ('60000000-0000-0000-0000-000000003008', '50000000-0000-0000-0000-000000003002', '00000000-0000-0000-0000-000000003002', 'admin', 'Alias B', 'active', clock_timestamp()),
  ('60000000-0000-0000-0000-000000003009', '50000000-0000-0000-0000-000000003001', '00000000-0000-0000-0000-000000003007', 'member', 'Alias G', 'active', clock_timestamp());

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003007';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003007","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', true)$$,
  'P0001', 'Age attestation required',
  'an active member without current age attestation cannot opt in'
);
select extensions.throws_ok(
  $$select * from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001')$$,
  'P0001', 'Age attestation required',
  'a member without current age attestation cannot read the ranking'
);
select extensions.throws_ok(
  $$select public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')$$,
  'P0001', 'Age attestation required',
  'a member without current age attestation cannot read ranking preference'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003001","role":"authenticated"}';
select extensions.is(
  (public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')->>'opted_in')::boolean,
  false,
  'a new member defaults to opted out'
);
select extensions.is(
  public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')->>'month_utc',
  date_trunc('month', clock_timestamp() at time zone 'UTC')::date::text,
  'preference status reports the server-selected UTC month'
);
select extensions.ok(
  not (
    public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')::jsonb
      ?| array['user_id', 'membership_id', 'active_from']
  ),
  'preference status does not expose identity or scoring-epoch data'
);
select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', true);
select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003002', true);
select extensions.is(
  (public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')->>'opted_in')::boolean,
  true,
  'preference status reflects an active opt-in'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003002","role":"authenticated"}';
select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', true);
select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003002', false);
select extensions.ok(
  (public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')->>'opted_in')::boolean
    and not (public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003002')->>'opted_in')::boolean,
  'preference status is independent for each guild'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003003","role":"authenticated"}';
select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', true);
select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', false);
select extensions.is(
  (public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')->>'opted_in')::boolean,
  false,
  'preference status reflects opt-out immediately'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003005';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003005","role":"authenticated"}';
select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', true);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003006';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003006","role":"authenticated"}';
select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', true);
reset role;

update public.guild_ranking_preferences preference
set active_from = state.month_start
from ranking_test_state state
where preference.guild_id = state.guild_one and preference.opted_in;
update public.guild_ranking_preferences preference
set active_from = state.month_start
from ranking_test_state state
where preference.guild_id = state.guild_two and preference.opted_in;
update public.guild_memberships membership
set joined_at = state.month_start
from ranking_test_state state
where membership.guild_id in (state.guild_one, state.guild_two);
update public.guild_memberships
set joined_at = state.member_joined_at
from ranking_test_state state
where id = '60000000-0000-0000-0000-000000003002';

insert into public.user_quests (user_id, quest_id, day, completed_at, xp_awarded)
select '00000000-0000-0000-0000-000000003001'::uuid, 'q1', current_date, clock_timestamp(), 10
from ranking_test_state
union all
select '00000000-0000-0000-0000-000000003001'::uuid, 'q2', current_date, clock_timestamp(), 10
from ranking_test_state
union all
select '00000000-0000-0000-0000-000000003001'::uuid, 'q3', current_date - 1, month_start - interval '1 second', 50
from ranking_test_state
union all
select '00000000-0000-0000-0000-000000003002'::uuid, 'q4', current_date, clock_timestamp(), 20
from ranking_test_state
union all
select '00000000-0000-0000-0000-000000003002'::uuid, 'q5', current_date - 1, member_joined_at - interval '1 second', 30
from ranking_test_state
union all
select '00000000-0000-0000-0000-000000003002'::uuid, 'q6', current_date - 2, month_start + interval '1 month', 40
from ranking_test_state
union all
select '00000000-0000-0000-0000-000000003003'::uuid, 'q7', current_date, clock_timestamp(), 100
from ranking_test_state
union all
select '00000000-0000-0000-0000-000000003005'::uuid, 'q8', current_date, clock_timestamp(), 1
from ranking_test_state
union all
select '00000000-0000-0000-0000-000000003006'::uuid, 'q9', current_date, clock_timestamp(), 5
from ranking_test_state;

update public.quests set approved = false where id = 'q1';

select extensions.ok(
  (select relrowsecurity from pg_class where oid = 'public.guild_ranking_preferences'::regclass),
  'ranking preferences have row-level security enabled'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.guild_ranking_preferences', 'SELECT'),
  'clients cannot read ranking preferences directly'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.guild_ranking_preferences', 'INSERT')
    and not has_table_privilege('authenticated', 'public.guild_ranking_preferences', 'UPDATE')
    and not has_table_privilege('authenticated', 'public.guild_ranking_preferences', 'DELETE'),
  'clients cannot write ranking preferences directly'
);
select extensions.ok(
  has_function_privilege('authenticated', 'public.set_guild_ranking_opt_in(uuid,boolean)', 'EXECUTE'),
  'authenticated users can call the opt-in RPC'
);
select extensions.ok(
  not has_function_privilege('anon', 'public.set_guild_ranking_opt_in(uuid,boolean)', 'EXECUTE'),
  'anonymous users cannot call the opt-in RPC'
);
select extensions.ok(
  not has_function_privilege('anon', 'public.get_monthly_guild_ranking(uuid)', 'EXECUTE'),
  'anonymous users cannot call the ranking RPC'
);
select extensions.ok(
  has_function_privilege('authenticated', 'public.get_my_guild_ranking_preference(uuid)', 'EXECUTE'),
  'authenticated users can read their own ranking preference'
);
select extensions.ok(
  not has_function_privilege('anon', 'public.get_my_guild_ranking_preference(uuid)', 'EXECUTE'),
  'anonymous users cannot read ranking preferences'
);
select extensions.ok(
  (select g1.opted_in and not g2.opted_in
   from public.guild_ranking_preferences g1
   join public.guild_ranking_preferences g2 on g2.user_id = g1.user_id
   where g1.guild_id = '50000000-0000-0000-0000-000000003001'
     and g2.guild_id = '50000000-0000-0000-0000-000000003002'
     and g1.user_id = '00000000-0000-0000-0000-000000003002'),
  'one guild preference does not opt a user into another guild'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003001","role":"authenticated"}';
select extensions.is(
  (select count(*)::integer from public.user_quests where user_id = '00000000-0000-0000-0000-000000003002'),
  0,
  'a member cannot read another user quest rows directly'
);
select extensions.throws_ok(
  $$update public.user_quests set xp_awarded = 999 where user_id = '00000000-0000-0000-0000-000000003001'$$,
  '42501', null,
  'clients cannot alter the server-owned XP source'
);
select extensions.throws_ok(
  $$insert into public.user_quests (user_id, quest_id, day, completed_at, xp_awarded)
    values ('00000000-0000-0000-0000-000000003001', 'q58', current_date - 10, clock_timestamp(), 999)$$,
  '42501', null,
  'clients cannot create a completion or choose its XP award'
);
select extensions.is(
  (select count(*)::integer from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001')),
  4,
  'the ranking includes only active opted-in members, including a zero-or-low-score participant'
);
select extensions.is(
  (select (item->>'total_xp')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Mây QA'),
  20::bigint,
  'XP from catalog quests remains counted if the quest is later unapproved'
);
select extensions.is(
  (select (item->>'rank')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Mây QA'),
  1::bigint,
  'the highest score has competition rank one'
);
select extensions.is(
  (select (item->>'total_xp')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Sao QA'),
  20::bigint,
  'XP before membership and outside the current UTC month is excluded'
);
select extensions.is(
  (select (item->>'rank')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Sao QA'),
  1::bigint,
  'equal scores share competition rank one'
);
select extensions.is(
  (select (item->>'total_xp')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Hạt QA'),
  5::bigint,
  'XP from an active opted-in member is included'
);
select extensions.is(
  (select (item->>'rank')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Hạt QA'),
  3::bigint,
  'competition ranking skips the next place after a tie'
);
select extensions.ok(
  not exists (
    select 1 from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
    where item->>'nickname' = 'Mưa QA'
  ),
  'an opted-out member is omitted from the ranking'
);
select extensions.is(
  (select (item->>'rank')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Cánh QA'),
  4::bigint,
  'a low-scoring opted-in member is included after the rank gap'
);
select extensions.ok(
  not exists (
    select 1
    from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
    where item::jsonb ?| array['alias', 'user_id', 'membership_id', 'guild_id', 'email']
  ),
  'ranking payloads expose no user, membership, guild, or email identifiers'
);
select extensions.is(
  (select item->>'month_utc'
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   limit 1),
  date_trunc('month', clock_timestamp() at time zone 'UTC')::date::text,
  'the ranking reports the server-selected current UTC month'
);
select extensions.is(
  (select item->>'nickname'
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Mây QA'),
  'Mây QA',
  'ranking returns the profile nickname rather than an alias'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003002","role":"authenticated"}';
select extensions.is(
  (select count(*)::integer from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001')),
  4,
  'an opted-in member can read the ranking for their guild'
);
select extensions.throws_ok(
  $$select * from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003002')$$,
  'P0001', 'Active opted-in guild membership required',
  'a member opted out of one guild cannot read that guild ranking'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003003","role":"authenticated"}';
select extensions.throws_ok(
  $$select * from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001')$$,
  'P0001', 'Active opted-in guild membership required',
  'an opted-out caller cannot read the ranking'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003004';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003004","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')$$,
  'P0001', 'Active guild membership required',
  'a non-member cannot read ranking preference status'
);
select extensions.throws_ok(
  $$select * from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001')$$,
  'P0001', 'Active opted-in guild membership required',
  'a non-member cannot read the ranking'
);
select extensions.throws_ok(
  $$select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', true)$$,
  'P0001', 'Active guild membership required',
  'a non-member cannot opt in'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003005';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003005","role":"authenticated"}';
select extensions.is(
  public.delete_user_account(),
  true,
  'account deletion completes for a ranking participant'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003001","role":"authenticated"}';
select extensions.ok(
  not exists (
    select 1 from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
    where item->>'nickname' = 'Cánh QA'
  ),
  'account deletion removes its member from the ranking'
);
reset role;
select extensions.ok(
  not exists (
    select 1 from public.guild_ranking_preferences
    where user_id = '00000000-0000-0000-0000-000000003005'
  ),
  'account deletion cascades the ranking preference'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003006';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003006","role":"authenticated"}';
select extensions.is(
  public.leave_guild('50000000-0000-0000-0000-000000003001'),
  true,
  'a participant can leave the guild'
);
select extensions.throws_ok(
  $$select public.get_my_guild_ranking_preference('50000000-0000-0000-0000-000000003001')$$,
  'P0001', 'Active guild membership required',
  'a former member cannot read ranking preference status'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003001","role":"authenticated"}';
select extensions.ok(
  not exists (
    select 1 from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
    where item->>'nickname' = 'Hạt QA'
  ),
  'a former member disappears from the ranking immediately'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003002","role":"authenticated"}';
reset role;
update ranking_test_state
set prior_epoch = (
  select active_from from public.guild_ranking_preferences
  where guild_id = guild_one and user_id = '00000000-0000-0000-0000-000000003002'
);
set local role authenticated;
update ranking_test_state
set response = public.set_guild_ranking_opt_in(guild_one, false)::jsonb;
select extensions.ok(
  (select response->>'opted_in' = 'false' and response->'active_from' = 'null'::jsonb
   from ranking_test_state),
  'opt-out clears the active scoring epoch'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003001","role":"authenticated"}';
select extensions.ok(
  not exists (
    select 1 from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
    where item->>'nickname' = 'Sao QA'
  ),
  'opt-out immediately hides a participant from other viewers'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003002","role":"authenticated"}';
select extensions.throws_ok(
  $$select * from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001')$$,
  'P0001', 'Active opted-in guild membership required',
  'opt-out also blocks the participant from viewing their own former ranking'
);
update ranking_test_state
set response = public.set_guild_ranking_opt_in(guild_one, true)::jsonb;
update ranking_test_state
set reenabled_epoch = (response->>'active_from')::timestamptz;
select extensions.ok(
  (select reenabled_epoch > prior_epoch from ranking_test_state),
  're-opt-in begins a new scoring epoch'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003001","role":"authenticated"}';
select extensions.is(
  (select (item->>'total_xp')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Sao QA'),
  0::bigint,
  're-opt-in does not count XP earned before the new epoch'
);
select extensions.is(
  (select (item->>'rank')::bigint
   from public.get_monthly_guild_ranking('50000000-0000-0000-0000-000000003001') as row_data(item)
   where item->>'nickname' = 'Sao QA'),
  2::bigint,
  'a re-opted-in participant is ranked using only the new epoch score'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003002","role":"authenticated"}';
update ranking_test_state
set response = public.set_guild_ranking_opt_in(guild_one, true)::jsonb;
select extensions.ok(
  (select (response->>'active_from')::timestamptz = reenabled_epoch
   from ranking_test_state),
  'repeating opt-in does not reset an existing scoring epoch'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000003006';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000003006","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.set_guild_ranking_opt_in('50000000-0000-0000-0000-000000003001', true)$$,
  'P0001', 'Active guild membership required',
  'a former member cannot opt into the guild ranking'
);

select * from extensions.finish();
rollback;