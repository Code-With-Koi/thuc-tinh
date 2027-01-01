begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(14);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000009101', 'authenticated', 'authenticated', '010-name-admin@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000009102', 'authenticated', 'authenticated', '010-name-member@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000009103', 'authenticated', 'authenticated', '010-name-outsider@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.profiles (user_id, nickname, class)
values
  ('00000000-0000-0000-0000-000000009101', 'Mây QA', 'scholar'),
  ('00000000-0000-0000-0000-000000009102', 'Sao QA', 'warrior'),
  ('00000000-0000-0000-0000-000000009103', 'Trăng QA', 'merchant');

insert into public.user_age_attestations (user_id, policy_version)
select id, 'age-16-v1'
from auth.users
where id in (
  '00000000-0000-0000-0000-000000009101',
  '00000000-0000-0000-0000-000000009102',
  '00000000-0000-0000-0000-000000009103'
);

create temporary table nickname_guild_state (
  guild_id uuid,
  create_response jsonb,
  invite_code text,
  request_id uuid,
  request_response jsonb,
  member_membership_id uuid,
  accept_response jsonb,
  transfer_request_id uuid
);
grant all on nickname_guild_state to authenticated;

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000009101';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000009101","role":"authenticated"}';
with created as (
  select public.create_guild()::jsonb as response
)
insert into nickname_guild_state (guild_id, create_response)
select (response->>'guild_id')::uuid, response
from created;
select extensions.is(
  (select create_response->>'nickname' from nickname_guild_state),
  'Mây QA',
  'create guild returns the current profile nickname'
);
select extensions.ok(
  not (
    (select create_response from nickname_guild_state)
      ?| array['alias', 'user_id', 'email']
  ),
  'create response omits alias, user ID, and email'
);
update nickname_guild_state
set invite_code = public.create_guild_invite(guild_id);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000009102';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000009102","role":"authenticated"}';
with requested as (
  select public.request_guild_join(invite_code)::jsonb as response
  from nickname_guild_state
)
update nickname_guild_state
set request_id = (response->>'request_id')::uuid,
    request_response = response
from requested;
select extensions.ok(
  not ((select request_response from nickname_guild_state) ? 'nickname'),
  'pending join request does not return a nickname'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000009101';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000009101","role":"authenticated"}';
select extensions.ok(
  not exists (
    select 1
    from public.list_guild_join_requests(
      (select guild_id from nickname_guild_state)
    ) as requests(payload)
    where payload::text like '%Sao QA%'
       or (payload::jsonb ? 'nickname')
  ),
  'admin pending request list does not disclose requester nickname'
);
select extensions.ok(
  not (
    public.get_guild_overview(
      (select guild_id from nickname_guild_state)
    )::jsonb->'members' @> '[{"nickname":"Sao QA"}]'::jsonb
  ),
  'pending requester is absent from the active nickname roster'
);

with accepted as (
  select public.review_guild_join_request(
    request_id, 'accept'
  )::jsonb as response
  from nickname_guild_state
)
update nickname_guild_state
set accept_response = response,
    member_membership_id = (response->>'membership_id')::uuid
from accepted;
select extensions.is(
  (select accept_response->>'nickname' from nickname_guild_state),
  'Sao QA',
  'accepted member response returns the player nickname'
);
select extensions.ok(
  public.get_guild_overview(
    (select guild_id from nickname_guild_state)
  )::jsonb->'members' @> '[{"nickname":"Mây QA"},{"nickname":"Sao QA"}]'::jsonb
  and jsonb_array_length(
    public.get_guild_overview(
      (select guild_id from nickname_guild_state)
    )::jsonb->'members'
  ) = 2,
  'active overview roster returns only the two active profile nicknames'
);
select extensions.ok(
  not exists (
    select 1
    from jsonb_array_elements(
      public.get_guild_overview(
        (select guild_id from nickname_guild_state)
      )::jsonb->'members'
    ) member
    where member ?| array['user_id', 'membership_id', 'email', 'alias']
  ),
  'nickname roster omits user IDs, membership IDs, email, and aliases'
);
select extensions.ok(
  (select count(*) = 2
      and bool_and(payload::jsonb ? 'nickname')
      and bool_and(not (payload::jsonb ?| array['user_id', 'email', 'alias']))
      and bool_or(payload::jsonb->>'nickname' = 'Sao QA')
   from public.list_guild_admin_members(
     (select guild_id from nickname_guild_state)
   ) as members(payload)),
  'admin list includes nicknames and opaque membership IDs without user IDs'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000009103';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000009103","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.get_guild_overview((select guild_id from nickname_guild_state))$$,
  'P0001', 'Active guild membership required',
  'non-member cannot read guild nickname roster'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000009101';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000009101","role":"authenticated"}';
update nickname_guild_state
set transfer_request_id = public.request_guild_admin_transfer(
  guild_id, member_membership_id
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000009102';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000009102","role":"authenticated"}';
select extensions.is(
  (select payload::jsonb->'pending_admin_transfer'->>'from_nickname'
   from public.list_my_guilds() as guilds(payload)
   limit 1),
  'Mây QA',
  'pending admin transfer names its active sender by nickname'
);
select extensions.is(
  public.delete_user_account(),
  true,
  'account deletion remains available to a guild member'
);

reset role;
select extensions.ok(
  not exists (
    select 1 from public.profiles
    where user_id = '00000000-0000-0000-0000-000000009102'
  ),
  'account deletion removes the member profile nickname'
);
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000009101';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000009101","role":"authenticated"}';
select extensions.ok(
  not (
    public.get_guild_overview(
      (select guild_id from nickname_guild_state)
    )::jsonb->'members' @> '[{"nickname":"Sao QA"}]'::jsonb
  ),
  'deleted member nickname no longer appears in guild RPC'
);

rollback;