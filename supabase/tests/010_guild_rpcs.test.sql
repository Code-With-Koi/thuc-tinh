begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(45);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000001001', 'authenticated', 'authenticated', '010-rpc-admin@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000001002', 'authenticated', 'authenticated', '010-rpc-member@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000001003', 'authenticated', 'authenticated', '010-rpc-third@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000001004', 'authenticated', 'authenticated', '010-rpc-solo@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000001005', 'authenticated', 'authenticated', '010-rpc-unattested@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.profiles (user_id, nickname, class)
values
  ('00000000-0000-0000-0000-000000001001', 'Mây RPC', 'scholar'),
  ('00000000-0000-0000-0000-000000001002', 'Sao RPC', 'warrior'),
  ('00000000-0000-0000-0000-000000001003', 'Mưa RPC', 'merchant'),
  ('00000000-0000-0000-0000-000000001004', 'Trăng RPC', 'scholar'),
  ('00000000-0000-0000-0000-000000001005', 'Sương RPC', 'warrior');

create temporary table guild_rpc_state (
  guild_id uuid,
  admin_membership_id uuid,
  invite_code text,
  join_request_id uuid,
  member_membership_id uuid,
  transfer_request_id uuid,
  second_invite_code text,
  second_request_id uuid,
  second_member_membership_id uuid,
  third_invite_code text,
  third_request_id uuid,
  removed_membership_id uuid,
  solo_guild_id uuid,
  solo_membership_id uuid
);
grant all on guild_rpc_state to authenticated;

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001005';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001005","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.create_guild()$$,
  'P0001', 'Age attestation required',
  'guild creation requires a current age attestation'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001001","role":"authenticated"}';
select public.attest_age_16_plus();
insert into guild_rpc_state (guild_id, admin_membership_id)
select (created.payload->>'guild_id')::uuid,
       (created.payload->>'membership_id')::uuid
from (select public.create_guild() as payload) created;
select extensions.ok(
  (select guild_id is not null and admin_membership_id is not null from guild_rpc_state),
  'create_guild creates a server-owned guild and admin membership'
);
select extensions.is(
  (select count(*)::integer from public.list_my_guilds()),
  1,
  'a member lists only their own active guilds'
);
select extensions.is(
  (select guild->>'role' from public.list_my_guilds() guild limit 1),
  'admin',
  'the guild creator is the admin'
);

update guild_rpc_state
set invite_code = public.create_guild_invite(guild_id);
select extensions.is(
  (select char_length(invite_code) from guild_rpc_state),
  64,
  'invite token is returned as a one-time high-entropy code'
);

reset role;
select extensions.ok(
  (select i.token_hash = extensions.digest(convert_to(s.invite_code, 'UTF8'), 'sha256')
      and i.token_hash <> convert_to(s.invite_code, 'UTF8')
   from public.guild_invites i
   cross join guild_rpc_state s
   where i.guild_id = s.guild_id),
  'only a SHA-256 token hash is stored for the invite'
);
select extensions.ok(
  (select relrowsecurity from pg_class where oid = 'public.guild_admin_transfer_requests'::regclass),
  'admin transfer requests have RLS enabled'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.guild_admin_transfer_requests', 'SELECT')
    and not has_table_privilege('authenticated', 'public.guild_admin_transfer_requests', 'INSERT')
    and not has_table_privilege('authenticated', 'public.guild_admin_transfer_requests', 'UPDATE')
    and not has_table_privilege('authenticated', 'public.guild_admin_transfer_requests', 'DELETE'),
  'admin transfer requests have no direct client grants'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001002","role":"authenticated"}';
select public.attest_age_16_plus();
update guild_rpc_state
set join_request_id = (result.payload::jsonb->>'request_id')::uuid
from (select public.request_guild_join(invite_code) as payload from guild_rpc_state) result;
select extensions.is(
  (select payload::jsonb->>'status'
   from (select public.list_my_guild_join_requests() as payload) request
   limit 1),
  'pending',
  'an invite creates a pending join request'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001003","role":"authenticated"}';
select public.attest_age_16_plus();
select extensions.throws_ok(
  $$select * from public.list_guild_join_requests(
      (select guild_id from guild_rpc_state)
    )$$,
  'P0001', 'Guild admin required',
  'a non-admin cannot inspect pending join requests'
);
select extensions.throws_ok(
  $$select public.request_guild_join((select invite_code from guild_rpc_state))$$,
  'P0001', 'Invite is expired, used, or revoked',
  'an invite cannot be reused after a join request consumes it'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001001","role":"authenticated"}';
select extensions.is(
  (select count(*)::integer
   from public.list_guild_join_requests((select guild_id from guild_rpc_state))),
  1,
  'only the admin can list pending requests for their guild'
);
update guild_rpc_state
set member_membership_id = (result.payload::jsonb->>'membership_id')::uuid
from (
  select public.review_guild_join_request(join_request_id, 'accept') as payload
  from guild_rpc_state
) result;
select extensions.is(
  (select count(*)::integer
   from public.list_guild_admin_members((select guild_id from guild_rpc_state))),
  2,
  'admin membership listing exposes opaque memberships for the guild only'
);
select extensions.ok(
  not coalesce((
    select bool_or((member.payload::jsonb) ? 'user_id')
    from public.list_guild_admin_members((select guild_id from guild_rpc_state)) member(payload)
  ), false),
  'admin membership listing never exposes auth user IDs'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001002","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.create_guild_invite((select guild_id from guild_rpc_state))$$,
  'P0001', 'Guild admin required',
  'a regular member cannot create invites'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001001","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.leave_guild((select guild_id from guild_rpc_state))$$,
  'P0001', 'Admin must transfer role before leaving',
  'the admin cannot leave before an eligible member accepts a transfer'
);
update guild_rpc_state
set transfer_request_id = public.request_guild_admin_transfer(guild_id, member_membership_id);
select extensions.ok(
  (select transfer_request_id is not null from guild_rpc_state),
  'admin transfer request is stored by opaque membership IDs'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001002","role":"authenticated"}';
select extensions.ok(
  exists (
    select 1 from public.list_my_guilds() guild
    where guild->'pending_admin_transfer'->>'request_id' =
      (select transfer_request_id::text from guild_rpc_state)
  ),
  'the intended member alone can see the pending transfer in their guild list'
);
select extensions.is(
  public.accept_guild_admin_transfer((select guild_id from guild_rpc_state)),
  true,
  'the target member accepts the pending admin transfer'
);
select extensions.is(
  (select guild->>'role' from public.list_my_guilds() guild limit 1),
  'admin',
  'accepted transfer promotes the target member'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001001","role":"authenticated"}';
select extensions.is(
  (select guild->>'role' from public.list_my_guilds() guild limit 1),
  'member',
  'accepted transfer demotes the previous admin'
);
select extensions.is(
  public.leave_guild((select guild_id from guild_rpc_state)),
  true,
  'a former admin can leave after the transfer is accepted'
);
select extensions.is(
  (select count(*)::integer from public.list_my_guilds()),
  0,
  'a departed member no longer sees the guild as active'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001002","role":"authenticated"}';
update guild_rpc_state
set second_invite_code = public.create_guild_invite(guild_id);
select extensions.is(
  (select char_length(second_invite_code) from guild_rpc_state),
  64,
  'new admin can create a fresh invite'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001003","role":"authenticated"}';
update guild_rpc_state
set second_request_id = (result.payload::jsonb->>'request_id')::uuid
from (
  select public.request_guild_join(second_invite_code) as payload
  from guild_rpc_state
) result;
select extensions.is(
  (select request->>'status'
   from public.list_my_guild_join_requests() request
   limit 1),
  'pending',
  'a second invited member receives a pending request'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001002","role":"authenticated"}';
update guild_rpc_state
set second_member_membership_id = (result.payload::jsonb->>'membership_id')::uuid
from (
  select public.review_guild_join_request(second_request_id, 'accept') as payload
  from guild_rpc_state
) result;
select extensions.is(
  (select count(*)::integer
   from public.list_guild_admin_members((select guild_id from guild_rpc_state))),
  2,
  'the accepted request adds the invited member'
);
select extensions.is(
  public.delete_user_account(),
  true,
  'account deletion completes when the admin has active group members'
);

reset role;
select extensions.ok(
  (select user_id is null and display_alias is null and status = 'account_deleted'
   from public.guild_memberships
   where id = (select member_membership_id from guild_rpc_state)),
  'account deletion scrubs membership identity'
);
select extensions.ok(
  not exists (select 1 from auth.users where id = '00000000-0000-0000-0000-000000001002'),
  'account deletion removes the auth user'
);
select extensions.is(
  (select count(*)::integer
   from public.guild_memberships
   where guild_id = (select guild_id from guild_rpc_state) and status = 'active'),
  1,
  'account deletion preserves the remaining active guild membership'
);
select extensions.is(
  (select count(*)::integer from public.guild_audit_log
   where guild_id = (select guild_id from guild_rpc_state)
     and action_code = 'account_deleted'),
  1,
  'account deletion writes a non-identifying guild audit event'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001003","role":"authenticated"}';
select extensions.is(
  (select guild->>'role' from public.list_my_guilds() guild limit 1),
  'admin',
  'account deletion transfers admin to the oldest active member'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001003","role":"authenticated"}';
update guild_rpc_state
set third_invite_code = public.create_guild_invite(guild_id);
select extensions.is(
  (select char_length(third_invite_code) from guild_rpc_state),
  64,
  'transferred admin can create an invite for another member'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001005';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001005","role":"authenticated"}';
select public.attest_age_16_plus();
update guild_rpc_state
set third_request_id = (result.payload::jsonb->>'request_id')::uuid
from (
  select public.request_guild_join(third_invite_code) as payload
  from guild_rpc_state
) result;
select extensions.is(
  (select request->>'status'
   from public.list_my_guild_join_requests() request
   limit 1),
  'pending',
  'a third invited member receives a pending request'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001003","role":"authenticated"}';
update guild_rpc_state
set removed_membership_id = (result.payload::jsonb->>'membership_id')::uuid
from (
  select public.review_guild_join_request(third_request_id, 'accept') as payload
  from guild_rpc_state
) result;
select extensions.is(
  (select count(*)::integer
   from public.list_guild_admin_members((select guild_id from guild_rpc_state))),
  2,
  'acceptance adds the invited member to the remaining active admin'
);
select extensions.is(
  public.remove_guild_member(
    (select guild_id from guild_rpc_state),
    (select removed_membership_id from guild_rpc_state),
    'other'
  ),
  true,
  'admin can remove a member by opaque membership ID and reason code'
);
reset role;
select extensions.is(
  (select status from public.guild_memberships
   where id = (select removed_membership_id from guild_rpc_state)),
  'removed',
  'removed member stops being an active guild member'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001005';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001005","role":"authenticated"}';
select extensions.is(
  public.delete_user_account(),
  true,
  'a removed member can delete their account'
);
reset role;
select extensions.ok(
  (select user_id is null and display_alias is null and status = 'account_deleted'
   from public.guild_memberships
   where id = (select removed_membership_id from guild_rpc_state)),
  'account deletion scrubs a previously removed membership'
);
select extensions.ok(
  not exists (select 1 from auth.users where id = '00000000-0000-0000-0000-000000001005'),
  'account deletion removes a previously removed member account'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001004';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001004","role":"authenticated"}';
select public.attest_age_16_plus();
insert into guild_rpc_state (solo_guild_id, solo_membership_id)
select (created.payload->>'guild_id')::uuid,
       (created.payload->>'membership_id')::uuid
from (select public.create_guild() as payload) created;
select extensions.ok(
  (select solo_guild_id is not null and solo_membership_id is not null
   from guild_rpc_state where solo_guild_id is not null),
  'a single-member guild can be created before account deletion'
);
select extensions.is(
  public.delete_user_account(),
  true,
  'deleting a sole admin account is not blocked'
);

reset role;
select extensions.is(
  (select status from public.guilds
   where id = (select solo_guild_id from guild_rpc_state where solo_guild_id is not null)),
  'closed',
  'deleting a sole admin closes the guild'
);
select extensions.ok(
  (select user_id is null and display_alias is null and status = 'account_deleted'
   from public.guild_memberships
   where id = (select solo_membership_id from guild_rpc_state where solo_guild_id is not null)),
  'sole-admin account deletion scrubs the membership identity'
);
select extensions.ok(
  not exists (select 1 from auth.users where id = '00000000-0000-0000-0000-000000001004'),
  'sole-admin account deletion removes the auth user'
);

select * from extensions.finish();
rollback;