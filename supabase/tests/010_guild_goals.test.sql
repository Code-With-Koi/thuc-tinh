begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(18);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000002001', 'authenticated', 'authenticated', '010-goal-admin@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000002002', 'authenticated', 'authenticated', '010-goal-member@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000002003', 'authenticated', 'authenticated', '010-goal-leaver@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000002004', 'authenticated', 'authenticated', '010-goal-outsider@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.profiles (user_id, nickname, class)
values
  ('00000000-0000-0000-0000-000000002001', 'Mây goal', 'scholar'),
  ('00000000-0000-0000-0000-000000002002', 'Sao goal', 'warrior'),
  ('00000000-0000-0000-0000-000000002003', 'Mưa goal', 'merchant'),
  ('00000000-0000-0000-0000-000000002004', 'Trăng goal', 'scholar');

create temporary table guild_goal_state (
  guild_id uuid,
  admin_membership_id uuid,
  invite_code text,
  join_request_id uuid,
  member_membership_id uuid,
  leaver_membership_id uuid,
  goal_payload jsonb
);
grant all on guild_goal_state to authenticated;

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002001","role":"authenticated"}';
select public.attest_age_16_plus();
insert into guild_goal_state (guild_id, admin_membership_id)
select (created.payload->>'guild_id')::uuid,
       (created.payload->>'membership_id')::uuid
from (select public.create_guild() as payload) created;
select extensions.ok(
  (select guild_id is not null and admin_membership_id is not null from guild_goal_state),
  'a guild and admin membership are created through the server RPC'
);

update guild_goal_state
set invite_code = public.create_guild_invite(guild_id);
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002002","role":"authenticated"}';
select public.attest_age_16_plus();
update guild_goal_state
set join_request_id = (result.payload::jsonb->>'request_id')::uuid
from (
  select public.request_guild_join(invite_code) as payload
  from guild_goal_state
) result;
select extensions.is(
  (select request->>'status'
   from public.list_my_guild_join_requests() request
   limit 1),
  'pending',
  'an invited member creates a pending join request'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002001","role":"authenticated"}';
update guild_goal_state
set member_membership_id = (result.payload::jsonb->>'membership_id')::uuid
from (
  select public.review_guild_join_request(join_request_id, 'accept') as payload
  from guild_goal_state
) result;
select extensions.is(
  (select count(*)::integer
   from public.list_guild_admin_members((select guild_id from guild_goal_state))),
  2,
  'join acceptance adds the invited member to the guild'
);

select public.attest_age_16_plus();
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002003","role":"authenticated"}';
select public.attest_age_16_plus();
reset role;
insert into public.guild_memberships (
  guild_id, user_id, role, display_alias, status, joined_at
)
select guild_id,
       '00000000-0000-0000-0000-000000002003',
       'member', 'Test-member', 'active', clock_timestamp() - interval '1 minute'
from guild_goal_state;

insert into public.user_quests (user_id, quest_id, day, completed_at, xp_awarded)
values (
  '00000000-0000-0000-0000-000000002002',
  'q3',
  timezone('Asia/Ho_Chi_Minh', now())::date,
  clock_timestamp(),
  10
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002001","role":"authenticated"}';
update guild_goal_state
set goal_payload = public.set_guild_goals(guild_id, array['q1', 'q3'])::jsonb;
select extensions.ok(
  (select goal_payload->>'month_utc' =
      date_trunc('month', clock_timestamp() at time zone 'UTC')::date::text
   from guild_goal_state),
  'server assigns the current UTC month rather than accepting a client date'
);
select extensions.is(
  (select jsonb_array_length(goal_payload->'quest_ids') from guild_goal_state),
  2,
  'the goal set contains the selected approved catalog quests'
);
select extensions.throws_ok(
  $$select public.set_guild_goals(
      (select guild_id from guild_goal_state), array['q1']
    )$$,
  'P0001', 'Monthly goals already set',
  'a guild cannot replace or add goals after setting the month'
);
select extensions.throws_ok(
  $$select public.set_guild_goals(
      (select guild_id from guild_goal_state), array['q1', 'q2', 'q3', 'q4']
    )$$,
  'P0001', 'Choose between one and three valid quests',
  'a goal set cannot contain more than three quests'
);
select extensions.throws_ok(
  $$select public.set_guild_goals(
      (select guild_id from guild_goal_state), array['q1', 'q1']
    )$$,
  'P0001', 'Duplicate quest IDs are not allowed',
  'a goal set cannot contain duplicate quest IDs'
);
select extensions.throws_ok(
  $$select public.set_guild_goals(
      (select guild_id from guild_goal_state), array['q14']
    )$$,
  'P0001', 'Every goal must use an approved quest',
  'unapproved quests cannot become guild goals'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002002';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002002","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.set_guild_goals(
      (select guild_id from guild_goal_state), array['q4']
    )$$,
  'P0001', 'Guild admin required',
  'a regular member cannot set group goals'
);
select extensions.ok(
  public.get_guild_overview((select guild_id from guild_goal_state)) is not null,
  'an active regular member can read the group aggregate'
);

reset role;
insert into public.user_quests (user_id, quest_id, day, completed_at, xp_awarded)
values
  ('00000000-0000-0000-0000-000000002001', 'q1', timezone('Asia/Ho_Chi_Minh', now())::date, clock_timestamp(), 10),
  ('00000000-0000-0000-0000-000000002002', 'q1', timezone('Asia/Ho_Chi_Minh', now())::date, clock_timestamp(), 10),
  ('00000000-0000-0000-0000-000000002003', 'q1', timezone('Asia/Ho_Chi_Minh', now())::date, clock_timestamp(), 10);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002001","role":"authenticated"}';
select extensions.is(
  (select (goal->>'completion_count')::integer
   from json_array_elements(
     public.get_guild_overview((select guild_id from guild_goal_state))->'goals'
   ) goal
   where goal->>'quest_id' = 'q1'),
  3,
  'overview counts completed goals from currently active members'
);
select extensions.is(
  (select (goal->>'completion_count')::integer
   from json_array_elements(
     public.get_guild_overview((select guild_id from guild_goal_state))->'goals'
   ) goal
   where goal->>'quest_id' = 'q3'),
  0,
  'completion before goal creation does not count'
);
select extensions.ok(
  (select overview ? 'members'
      and not (overview ?| array['user_id', 'membership_id', 'email', 'alias'])
      and not exists (
        select 1
        from jsonb_array_elements(overview->'members') member
        where not (member ? 'nickname')
           or (member ?| array['user_id', 'membership_id', 'email', 'alias'])
      )
   from (select public.get_guild_overview(
           (select guild_id from guild_goal_state)
         )::jsonb as overview) result),
  'overview keeps goal progress aggregate and only returns nickname-only active roster rows'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002004';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002004","role":"authenticated"}';
select public.attest_age_16_plus();
select extensions.throws_ok(
  $$select public.get_guild_overview((select guild_id from guild_goal_state))$$,
  'P0001', 'Active guild membership required',
  'an outsider cannot read the guild overview'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002003","role":"authenticated"}';
select extensions.is(
  public.leave_guild((select guild_id from guild_goal_state)),
  true,
  'a member can leave after contributing to the current goal'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002001","role":"authenticated"}';
select extensions.is(
  (select (goal->>'completion_count')::integer
   from json_array_elements(
     public.get_guild_overview((select guild_id from guild_goal_state))->'goals'
   ) goal
   where goal->>'quest_id' = 'q1'),
  2,
  'leaving immediately removes all past contribution from the aggregate'
);
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000002003';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000002003","role":"authenticated"}';
select extensions.throws_ok(
  $$select public.get_guild_overview((select guild_id from guild_goal_state))$$,
  'P0001', 'Active guild membership required',
  'a former member cannot read the guild overview'
);

select * from extensions.finish();
rollback;