begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(20);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000000001', 'authenticated', 'authenticated', '006-owner@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000000002', 'authenticated', 'authenticated', '006-other@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000000003', 'authenticated', 'authenticated', '006-no-profile@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.profiles (user_id, nickname, class, level, xp, str, int, fin)
values
  ('00000000-0000-0000-0000-000000000001', 'Chủ tài khoản test', 'warrior', 1, 95, 2, 1, 1),
  ('00000000-0000-0000-0000-000000000002', 'Tài khoản khác', 'warrior', 1, 0, 2, 1, 1);

insert into public.user_quests (id, user_id, quest_id, day, completed_at, xp_awarded)
values
  ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', 'q1', timezone('Asia/Ho_Chi_Minh', now())::date, now(), 90),
  ('10000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000001', 'q7', timezone('Asia/Ho_Chi_Minh', now())::date, null, 0),
  ('10000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000001', 'q14', timezone('Asia/Ho_Chi_Minh', now())::date, null, 0),
  ('10000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000001', 'q3', timezone('Asia/Ho_Chi_Minh', now())::date, null, 0),
  ('10000000-0000-0000-0000-000000000005', '00000000-0000-0000-0000-000000000002', 'q1', timezone('Asia/Ho_Chi_Minh', now())::date, null, 0),
  ('10000000-0000-0000-0000-000000000006', '00000000-0000-0000-0000-000000000001', 'q5', timezone('Asia/Ho_Chi_Minh', now())::date - 1, null, 0);

select extensions.ok(
  (select count(*) = 6 from public.quests
   where id in ('q2', 'q4', 'q8', 'q10', 'q16', 'q20')
     and verify_type = 'self' and xp_reward = 10),
  'unsupported activity quests are self-reported for 10 XP'
);
select extensions.ok(
  (select approved = false from public.quests where id = 'q14'),
  'q14 is disabled until server-side sensor verification exists'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000001';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000001","role":"authenticated"}';

select public.attest_age_16_plus();

select extensions.throws_ok(
  $$select public.complete_quest('10000000-0000-0000-0000-000000000002', 'self', null)$$,
  'P0001', null, 'a mismatched completion mode is rejected'
);
select extensions.throws_ok(
  $$select public.complete_quest('10000000-0000-0000-0000-000000000002', 'quiz', null)$$,
  'P0001', null, 'a missing quiz answer is rejected'
);
select extensions.throws_ok(
  $$select public.complete_quest('10000000-0000-0000-0000-000000000002', 'quiz', 'd')$$,
  'P0001', null, 'an incorrect quiz answer is rejected'
);
select extensions.throws_ok(
  $$select public.complete_quest('10000000-0000-0000-0000-000000000005', 'self', null)$$,
  'P0001', null, 'another user quest cannot be completed'
);
select extensions.throws_ok(
  $$select public.complete_quest('10000000-0000-0000-0000-000000000006', 'self', null)$$,
  'P0001', null, 'a quest from a past business day cannot be completed'
);
select extensions.throws_ok(
  $$select public.complete_quest('10000000-0000-0000-0000-000000000003', 'sensor', null)$$,
  'P0001', null, 'the unapproved sensor quest cannot be completed'
);
select extensions.throws_ok(
  $$insert into public.profiles (user_id, nickname, class, level, xp, str, int, fin)
    values ('00000000-0000-0000-0000-000000000003', 'Tự tạo', 'warrior', 99, 999, 99, 99, 99)$$,
  '42501', null, 'clients cannot insert profiles with chosen progression'
);
select extensions.throws_ok(
  $$update public.profiles set xp = 999, level = 99, str = 99
    where user_id = '00000000-0000-0000-0000-000000000001'$$,
  '42501', null, 'clients cannot update profile progression directly'
);
select extensions.throws_ok(
  $$insert into public.user_quests (user_id, quest_id, day)
    values ('00000000-0000-0000-0000-000000000001', 'q21', timezone('Asia/Ho_Chi_Minh', now())::date)$$,
  '42501', null, 'clients cannot create user quest assignments directly'
);
select extensions.throws_ok(
  $$update public.user_quests set xp_awarded = 999, completed_at = now()
    where id = '10000000-0000-0000-0000-000000000002'$$,
  '42501', null, 'clients cannot update completion or XP directly'
);
select extensions.throws_ok(
  $$select correct_option_id from public.quest_quiz_content where quest_id = 'q7'$$,
  '42501', null, 'clients cannot read the answer key table'
);
select extensions.is(
  (select count(*)::int from public.get_daily_quests()),
  3,
  'daily quest refresh keeps three approved quests after q14 is disabled'
);
select extensions.ok(
  not exists (select 1 from public.get_daily_quests() quest where quest->>'quest_id' = 'q14'),
  'q14 is not returned in daily quests'
);
select extensions.ok(
  exists (
    select 1 from public.get_daily_quests() quest
    where quest->>'quest_id' = 'q7'
      and quest->>'quiz_question' is not null
      and jsonb_array_length((quest->'quiz_options')::jsonb) = 4
      and not ((quest::jsonb) ? 'correct_option_id')
  ),
  'daily quiz payload contains four choices but no answer key'
);
select extensions.is(
  (
    with completion as materialized (
      select public.complete_quest(
        '10000000-0000-0000-0000-000000000002', 'quiz', 'a'
      )::jsonb as result
    )
    select jsonb_build_array(
      (result->>'xp_awarded')::int,
      (result->>'level')::int,
      (result->>'xp')::int,
      result->>'stat',
      (result->>'new_stat_value')::int
    )
    from completion
  ),
  '[10, 2, 5, "str", 3]'::jsonb,
  'AC3: completing at level 1 with 95 XP awards 10, reaches level 2 with 5 XP, and increases STR'
);
select extensions.throws_ok(
  $$select public.complete_quest('10000000-0000-0000-0000-000000000002', 'quiz', 'a')$$,
  'P0001', null, 'duplicate completion is rejected'
);
select extensions.is(
  (public.complete_quest('10000000-0000-0000-0000-000000000004', 'self', null)->>'xp_awarded')::int,
  0,
  'self completion cannot exceed the daily XP cap'
);
select extensions.is(
  (select sum(xp_awarded)::int from public.user_quests
   where user_id = '00000000-0000-0000-0000-000000000001'
     and day = timezone('Asia/Ho_Chi_Minh', now())::date),
  100,
  'total daily XP remains capped at 100'
);

select * from extensions.finish();
rollback;