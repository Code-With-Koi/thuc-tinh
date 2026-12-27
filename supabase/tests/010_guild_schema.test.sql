begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(30);

select extensions.ok(
  to_regclass('public.guilds') is not null,
  'guilds table exists'
);
select extensions.ok(
  to_regclass('public.guild_memberships') is not null,
  'guild_memberships table exists'
);
select extensions.ok(
  to_regclass('public.guild_invites') is not null,
  'guild_invites table exists'
);
select extensions.ok(
  to_regclass('public.guild_join_requests') is not null,
  'guild_join_requests table exists'
);
select extensions.ok(
  to_regclass('public.guild_goals') is not null,
  'guild_goals table exists'
);
select extensions.ok(
  to_regclass('public.guild_audit_log') is not null,
  'guild_audit_log table exists'
);
select extensions.ok(
  to_regclass('public.guild_reports') is not null,
  'guild_reports table exists'
);

select extensions.ok(
  coalesce((select relrowsecurity from pg_class where oid = to_regclass('public.guilds')), false),
  'guilds has RLS enabled'
);
select extensions.ok(
  coalesce((select relrowsecurity from pg_class where oid = to_regclass('public.guild_memberships')), false),
  'guild_memberships has RLS enabled'
);
select extensions.ok(
  coalesce((select relrowsecurity from pg_class where oid = to_regclass('public.guild_invites')), false),
  'guild_invites has RLS enabled'
);
select extensions.ok(
  coalesce((select relrowsecurity from pg_class where oid = to_regclass('public.guild_join_requests')), false),
  'guild_join_requests has RLS enabled'
);
select extensions.ok(
  coalesce((select relrowsecurity from pg_class where oid = to_regclass('public.guild_goals')), false),
  'guild_goals has RLS enabled'
);
select extensions.ok(
  coalesce((select relrowsecurity from pg_class where oid = to_regclass('public.guild_audit_log')), false),
  'guild_audit_log has RLS enabled'
);
select extensions.ok(
  coalesce((select relrowsecurity from pg_class where oid = to_regclass('public.guild_reports')), false),
  'guild_reports has RLS enabled'
);

select extensions.ok(
  not (
    has_table_privilege('anon', 'public.guilds', 'SELECT')
    or has_table_privilege('anon', 'public.guilds', 'INSERT')
    or has_table_privilege('anon', 'public.guilds', 'UPDATE')
    or has_table_privilege('anon', 'public.guilds', 'DELETE')
    or has_table_privilege('authenticated', 'public.guilds', 'SELECT')
    or has_table_privilege('authenticated', 'public.guilds', 'INSERT')
    or has_table_privilege('authenticated', 'public.guilds', 'UPDATE')
    or has_table_privilege('authenticated', 'public.guilds', 'DELETE')
  ),
  'guilds has no direct client grants'
);
select extensions.ok(
  not (
    has_table_privilege('anon', 'public.guild_memberships', 'SELECT')
    or has_table_privilege('anon', 'public.guild_memberships', 'INSERT')
    or has_table_privilege('anon', 'public.guild_memberships', 'UPDATE')
    or has_table_privilege('anon', 'public.guild_memberships', 'DELETE')
    or has_table_privilege('authenticated', 'public.guild_memberships', 'SELECT')
    or has_table_privilege('authenticated', 'public.guild_memberships', 'INSERT')
    or has_table_privilege('authenticated', 'public.guild_memberships', 'UPDATE')
    or has_table_privilege('authenticated', 'public.guild_memberships', 'DELETE')
  ),
  'guild_memberships has no direct client grants'
);
select extensions.ok(
  not (
    has_table_privilege('anon', 'public.guild_invites', 'SELECT')
    or has_table_privilege('anon', 'public.guild_invites', 'INSERT')
    or has_table_privilege('anon', 'public.guild_invites', 'UPDATE')
    or has_table_privilege('anon', 'public.guild_invites', 'DELETE')
    or has_table_privilege('authenticated', 'public.guild_invites', 'SELECT')
    or has_table_privilege('authenticated', 'public.guild_invites', 'INSERT')
    or has_table_privilege('authenticated', 'public.guild_invites', 'UPDATE')
    or has_table_privilege('authenticated', 'public.guild_invites', 'DELETE')
  ),
  'guild_invites has no direct client grants'
);
select extensions.ok(
  not (
    has_table_privilege('anon', 'public.guild_join_requests', 'SELECT')
    or has_table_privilege('anon', 'public.guild_join_requests', 'INSERT')
    or has_table_privilege('anon', 'public.guild_join_requests', 'UPDATE')
    or has_table_privilege('anon', 'public.guild_join_requests', 'DELETE')
    or has_table_privilege('authenticated', 'public.guild_join_requests', 'SELECT')
    or has_table_privilege('authenticated', 'public.guild_join_requests', 'INSERT')
    or has_table_privilege('authenticated', 'public.guild_join_requests', 'UPDATE')
    or has_table_privilege('authenticated', 'public.guild_join_requests', 'DELETE')
  ),
  'guild_join_requests has no direct client grants'
);
select extensions.ok(
  not (
    has_table_privilege('anon', 'public.guild_goals', 'SELECT')
    or has_table_privilege('anon', 'public.guild_goals', 'INSERT')
    or has_table_privilege('anon', 'public.guild_goals', 'UPDATE')
    or has_table_privilege('anon', 'public.guild_goals', 'DELETE')
    or has_table_privilege('authenticated', 'public.guild_goals', 'SELECT')
    or has_table_privilege('authenticated', 'public.guild_goals', 'INSERT')
    or has_table_privilege('authenticated', 'public.guild_goals', 'UPDATE')
    or has_table_privilege('authenticated', 'public.guild_goals', 'DELETE')
  ),
  'guild_goals has no direct client grants'
);
select extensions.ok(
  not (
    has_table_privilege('anon', 'public.guild_audit_log', 'SELECT')
    or has_table_privilege('anon', 'public.guild_audit_log', 'INSERT')
    or has_table_privilege('anon', 'public.guild_audit_log', 'UPDATE')
    or has_table_privilege('anon', 'public.guild_audit_log', 'DELETE')
    or has_table_privilege('authenticated', 'public.guild_audit_log', 'SELECT')
    or has_table_privilege('authenticated', 'public.guild_audit_log', 'INSERT')
    or has_table_privilege('authenticated', 'public.guild_audit_log', 'UPDATE')
    or has_table_privilege('authenticated', 'public.guild_audit_log', 'DELETE')
  ),
  'guild_audit_log has no direct client grants'
);
select extensions.ok(
  not (
    has_table_privilege('anon', 'public.guild_reports', 'SELECT')
    or has_table_privilege('anon', 'public.guild_reports', 'INSERT')
    or has_table_privilege('anon', 'public.guild_reports', 'UPDATE')
    or has_table_privilege('anon', 'public.guild_reports', 'DELETE')
    or has_table_privilege('authenticated', 'public.guild_reports', 'SELECT')
    or has_table_privilege('authenticated', 'public.guild_reports', 'INSERT')
    or has_table_privilege('authenticated', 'public.guild_reports', 'UPDATE')
    or has_table_privilege('authenticated', 'public.guild_reports', 'DELETE')
  ),
  'guild_reports has no direct client grants'
);

select extensions.ok(
  exists (
    select 1 from pg_indexes
    where schemaname = 'public'
      and indexname = 'guild_memberships_one_active_user'
      and indexdef ilike '%unique%'
  ),
  'only one active membership per guild and user is enforced by a unique index'
);
select extensions.ok(
  exists (
    select 1 from pg_indexes
    where schemaname = 'public'
      and indexname = 'guild_memberships_one_active_admin'
      and indexdef ilike '%unique%'
  ),
  'at most one active admin per guild is enforced by a unique index'
);
select extensions.ok(
  exists (select 1 from pg_trigger where tgname = 'guild_memberships_capacity_guard'),
  'membership activation uses a serialized capacity guard'
);
select extensions.ok(
  (select count(*) = 2
   from pg_trigger
   where tgname in ('guilds_admin_invariant', 'guild_memberships_admin_invariant')
     and tgdeferrable
     and tginitdeferred),
  'active guild admin invariant is checked at transaction end'
);
select extensions.ok(
  not exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'guild_reports'
      and column_name in ('body', 'message', 'description', 'details')
  ),
  'guild reports contain no free-text report field'
);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
select
  md5('010-guild-user-' || member_number)::uuid,
  'authenticated',
  'authenticated',
  '010-guild-user-' || member_number || '@example.test',
  '',
  now(),
  '{"provider":"email","providers":["email"]}',
  '{}'
from generate_series(1, 13) as member_number;

insert into public.guilds (id, status)
values (md5('010-guild-capacity')::uuid, 'active');

insert into public.guild_memberships (
  guild_id, user_id, role, display_alias, status, joined_at
)
select
  md5('010-guild-capacity')::uuid,
  md5('010-guild-user-' || member_number)::uuid,
  case when member_number = 1 then 'admin' else 'member' end,
  'Hành giả ' || member_number,
  'active',
  now() - member_number * interval '1 minute'
from generate_series(1, 12) as member_number;

select extensions.throws_ok(
  $$insert into public.guild_memberships (
      guild_id, user_id, role, display_alias, status
    ) values (
      md5('010-guild-capacity')::uuid,
      md5('010-guild-user-13')::uuid,
      'member', 'Hành giả 13', 'active'
    )$$,
  'P0001', 'Guild member capacity exceeded',
  'a guild cannot be expanded beyond twelve active members'
);
select extensions.is(
  (select count(*)::integer
   from public.guild_memberships
   where guild_id = md5('010-guild-capacity')::uuid and status = 'active'),
  12,
  'capacity rejection leaves the active membership count unchanged'
);
select extensions.throws_ok(
  $$update public.guild_memberships
    set role = 'admin'
    where guild_id = md5('010-guild-capacity')::uuid
      and user_id = md5('010-guild-user-2')::uuid$$,
  '23505', null,
  'a guild cannot have two active admins'
);

update public.guild_memberships
set role = 'member'
where guild_id = md5('010-guild-capacity')::uuid
  and user_id = md5('010-guild-user-1')::uuid;
select extensions.throws_ok(
  $$set constraints guild_memberships_admin_invariant immediate$$,
  'P0001', 'Active guild must have exactly one active admin',
  'an active guild cannot commit without exactly one active admin'
);
update public.guild_memberships
set role = 'admin'
where guild_id = md5('010-guild-capacity')::uuid
  and user_id = md5('010-guild-user-1')::uuid;

select * from extensions.finish();
rollback;