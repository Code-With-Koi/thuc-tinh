begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(17);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000000301', 'authenticated', 'authenticated', '003-level-one@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000000302', 'authenticated', 'authenticated', '003-level-three@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000000303', 'authenticated', 'authenticated', '003-level-five@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.profiles (user_id, nickname, class, level, xp, str, int, fin)
values
  ('00000000-0000-0000-0000-000000000301', 'Cấp một', 'warrior', 1, 0, 2, 1, 1),
  ('00000000-0000-0000-0000-000000000302', 'Cấp ba', 'scholar', 3, 0, 1, 2, 1),
  ('00000000-0000-0000-0000-000000000303', 'Cấp năm', 'merchant', 5, 0, 1, 1, 2);

select extensions.ok(
  (select relrowsecurity from pg_class where oid = 'public.stories'::regclass),
  'stories has Row Level Security enabled'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000301';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000301","role":"authenticated"}';

select public.attest_age_16_plus();

select extensions.is(
  (select count(*)::int from public.get_unlocked_stories()),
  5,
  'AC1: level-one user receives all five story segment records'
);
select extensions.is(
  (select count(*)::int from public.get_unlocked_stories() as result(story)
   where (story->>'unlocked')::boolean),
  1,
  'AC1: level one unlocks only segment one'
);
select extensions.ok(
  (select (story->>'body') is not null from public.get_unlocked_stories() as result(story)
   where story->>'segment' = '1'),
  'AC1: the reached segment body is returned'
);
select extensions.ok(
  (select not (story->>'unlocked')::boolean from public.get_unlocked_stories() as result(story)
   where story->>'segment' = '2'),
  'AC1: the next segment remains locked below its required level'
);
select extensions.is(
  (select story->>'body' from public.get_unlocked_stories() as result(story)
   where story->>'segment' = '2'),
  null,
  'AC3: a locked segment has no body in the RPC payload'
);
select extensions.ok(
  (with first_read as (
     select story->>'body' as body from public.get_unlocked_stories() as result(story)
     where story->>'segment' = '1'
   ), second_read as (
     select story->>'body' as body from public.get_unlocked_stories() as result(story)
     where story->>'segment' = '1'
   )
   select first_read.body = second_read.body from first_read, second_read),
  'AC2: an unlocked segment can be read again with the same body'
);
select extensions.is(
  (select story->>'intro' from public.get_unlocked_stories() as result(story)
   where story->>'segment' = '1'),
  'Hệ thống ghi nhận nhịp đập cơ bắp và ý chí sắt đá của một Chiến binh. Cánh cửa thế giới thật đã mở ra.',
  'story intro is selected for the users warrior class'
);
select extensions.throws_ok(
  $$select count(*) from public.stories$$,
  '42501', null,
  'AC3: clients cannot read story rows directly outside the filtered RPC'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000302';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000302","role":"authenticated"}';

select public.attest_age_16_plus();

select extensions.is(
  (select count(*)::int from public.get_unlocked_stories() as result(story)
   where (story->>'unlocked')::boolean),
  3,
  'AC1: level three unlocks exactly the first three segments'
);
select extensions.ok(
  (select bool_and((story->>'unlocked')::boolean)
   from public.get_unlocked_stories() as result(story)
   where (story->>'segment')::int <= 3),
  'AC1: each segment through the users level is unlocked'
);
select extensions.is(
  (select story->>'body' from public.get_unlocked_stories() as result(story)
   where story->>'segment' = '4'),
  null,
  'AC3: a segment above level three has no body in the RPC payload'
);
select extensions.is(
  (select story->>'intro' from public.get_unlocked_stories() as result(story)
   where story->>'segment' = '1'),
  'Hệ thống phân tích tần suất sóng não và sự khao khát tri thức của một Học giả. Ánh sáng chân lý bắt đầu chiếu rọi.',
  'story intro is selected for the users scholar class'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000303';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000303","role":"authenticated"}';

select public.attest_age_16_plus();

select extensions.is(
  (select count(*)::int from public.get_unlocked_stories() as result(story)
   where (story->>'unlocked')::boolean),
  5,
  'AC1: level five unlocks all five segments'
);
select extensions.ok(
  (select (story->>'body') is not null from public.get_unlocked_stories() as result(story)
   where story->>'segment' = '5'),
  'AC1: the fifth segment body is available at level five'
);
select extensions.is(
  (select story->>'intro' from public.get_unlocked_stories() as result(story)
   where story->>'segment' = '1'),
  'Hệ thống thẩm định tư duy chiến lược và năng lực quản trị dòng tiền của một Thương nhân. Thử thách thương trường bắt đầu.',
  'story intro is selected for the users merchant class'
);

set local role anon;
set local request.jwt.claim.sub = '';
set local request.jwt.claims = '{"role":"anon"}';

select extensions.throws_ok(
  $$select * from public.get_unlocked_stories()$$,
  '42501', null,
  'unauthenticated users cannot fetch story payloads'
);

select * from extensions.finish();
rollback;