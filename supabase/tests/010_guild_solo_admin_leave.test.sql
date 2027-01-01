begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(14);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000001011', 'authenticated', 'authenticated', '010-solo-admin@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000001012', 'authenticated', 'authenticated', '010-solo-requester@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.profiles (user_id, nickname, class)
values
  ('00000000-0000-0000-0000-000000001011', 'Mây solo', 'scholar'),
  ('00000000-0000-0000-0000-000000001012', 'Sao solo', 'warrior');

create temporary table solo_admin_leave_state (
  guild_id uuid,
  membership_id uuid,
  consumed_invite text,
  unused_invite text,
  join_request_id uuid
);
grant all on solo_admin_leave_state to authenticated;

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001011';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001011","role":"authenticated"}';
select public.attest_age_16_plus();
insert into solo_admin_leave_state (guild_id, membership_id)
select (created.payload->>'guild_id')::uuid,
       (created.payload->>'membership_id')::uuid
from (select public.create_guild() as payload) created;
update solo_admin_leave_state
set consumed_invite = public.create_guild_invite(guild_id),
    unused_invite = public.create_guild_invite(guild_id);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001012';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001012","role":"authenticated"}';
select public.attest_age_16_plus();
update solo_admin_leave_state
set join_request_id = (
  public.request_guild_join(consumed_invite)::json->>'request_id'
)::uuid;

reset role;
update public.guilds
set report_intake_enabled_at = clock_timestamp()
where id = (select guild_id from solo_admin_leave_state);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001011';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001011","role":"authenticated"}';
select extensions.is(
  public.leave_guild((select guild_id from solo_admin_leave_state)),
  true,
  'sole admin can close the guild and leave voluntarily'
);
reset role;

select extensions.is(
  (select status from public.guilds
   where id = (select guild_id from solo_admin_leave_state)),
  'closed',
  'sole-admin departure closes the guild'
);
select extensions.is(
  (select report_intake_enabled_at
   from public.guilds
   where id = (select guild_id from solo_admin_leave_state)),
  null::timestamptz,
  'closing the guild disables report intake'
);
select extensions.is(
  (select status from public.guild_memberships
   where id = (select membership_id from solo_admin_leave_state)),
  'left',
  'sole admin membership is ended as left'
);
select extensions.is(
  (select end_reason from public.guild_memberships
   where id = (select membership_id from solo_admin_leave_state)),
  'self_leave',
  'sole-admin departure records self leave'
);
select extensions.is(
  (select count(*)::integer from public.guild_memberships
   where guild_id = (select guild_id from solo_admin_leave_state)
     and status = 'active'),
  0,
  'closed guild has no active membership'
);
select extensions.ok(
  (select revoked_at is not null
   from public.guild_invites
   where token_hash = extensions.digest(
     convert_to((select unused_invite from solo_admin_leave_state), 'UTF8'),
     'sha256'
   )),
  'closing the guild revokes every unused invite'
);
select extensions.ok(
  (select consumed_at is not null and revoked_at is null
   from public.guild_invites
   where token_hash = extensions.digest(
     convert_to((select consumed_invite from solo_admin_leave_state), 'UTF8'),
     'sha256'
   )),
  'closing the guild preserves the consumed invite state'
);
select extensions.is(
  (select status from public.guild_join_requests
   where id = (select join_request_id from solo_admin_leave_state)),
  'declined',
  'pending join request is declined when guild closes'
);
select extensions.ok(
  (select reviewed_at is not null
       and reviewed_by = '00000000-0000-0000-0000-000000001011'
   from public.guild_join_requests
   where id = (select join_request_id from solo_admin_leave_state)),
  'declined request records the closing admin and decision time'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001012';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001012","role":"authenticated"}';
select extensions.is(
  (select request->>'status'
   from public.list_my_guild_join_requests() request
   limit 1),
  'declined',
  'requester can see their pending request was declined'
);
reset role;

select extensions.ok(
  exists (
    select 1 from public.guild_audit_log
    where guild_id = (select guild_id from solo_admin_leave_state)
      and action_code = 'guild_closed_admin_departure'
  ),
  'guild closure is audited'
);
select extensions.ok(
  exists (
    select 1 from public.guild_audit_log
    where guild_id = (select guild_id from solo_admin_leave_state)
      and actor_user_id = '00000000-0000-0000-0000-000000001011'
      and subject_user_id = '00000000-0000-0000-0000-000000001011'
      and action_code = 'member_left'
  ),
  'sole admin departure is audited without free text'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000001011';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000001011","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.create_guild_invite((select guild_id from solo_admin_leave_state))$$,
  'P0001', 'Guild is not active',
  'closed guild cannot issue new invites'
);

select * from extensions.finish();
rollback;