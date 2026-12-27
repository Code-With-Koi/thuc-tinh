begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(15);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000000101', 'authenticated', 'authenticated', '001-warrior@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000000102', 'authenticated', 'authenticated', '001-scholar@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000000103', 'authenticated', 'authenticated', '001-merchant@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000000104', 'authenticated', 'authenticated', '001-unattested@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000104';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000104","role":"authenticated"}';

select extensions.throws_ok(
  $$select public.create_initial_profile('Unattested', 'warrior')$$,
  'P0001', null,
  'AC1: server rejects profile creation without current age attestation'
);

reset role;

select extensions.ok(
  (select relrowsecurity from pg_class where oid = 'public.profiles'::regclass),
  'profiles has Row Level Security enabled'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000101';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000101","role":"authenticated"}';

select public.attest_age_16_plus();

select extensions.is(
  (select jsonb_build_array(p.level, p.xp, p.str, p.int, p.fin, p.class, p.nickname)
   from public.create_initial_profile('001 Warrior', 'warrior', 'STR', 5, 'Ít vận động') p),
  '[1, 0, 2, 1, 1, "warrior", "001 Warrior"]'::jsonb,
  'AC2: warrior profile starts at level 1, 0 XP, with STR bonus'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000102';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000102","role":"authenticated"}';

select public.attest_age_16_plus();

select extensions.is(
  (select jsonb_build_array(p.level, p.xp, p.str, p.int, p.fin, p.class, p.nickname)
   from public.create_initial_profile('001 Scholar', 'scholar', 'INT', 15, 'Vừa phải') p),
  '[1, 0, 1, 2, 1, "scholar", "001 Scholar"]'::jsonb,
  'AC2: scholar profile starts at level 1, 0 XP, with INT bonus'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000103';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000103","role":"authenticated"}';

select public.attest_age_16_plus();

select extensions.is(
  (select jsonb_build_array(p.level, p.xp, p.str, p.int, p.fin, p.class, p.nickname)
   from public.create_initial_profile('001 Merchant', 'merchant', 'FIN', 30, 'Thường xuyên') p),
  '[1, 0, 1, 1, 2, "merchant", "001 Merchant"]'::jsonb,
  'AC2: merchant profile starts at level 1, 0 XP, with FIN bonus'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000101';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000101","role":"authenticated"}';

select extensions.is(
  (select count(*)::int from public.profiles),
  1,
  'AC4: a user can read only their own profile'
);
select extensions.is(
  (select count(*)::int from public.profiles
   where user_id = '00000000-0000-0000-0000-000000000102'),
  0,
  'AC4: another user profile is hidden by RLS'
);
select extensions.throws_ok(
  $$update public.profiles set nickname = 'changed directly'
    where user_id = '00000000-0000-0000-0000-000000000101'$$,
  '42501', null,
  'direct profile updates are denied under server-owned progression policy'
);
select extensions.throws_ok(
  $$insert into public.profiles (user_id, nickname, class)
    values ('00000000-0000-0000-0000-000000000101', 'Forged', 'warrior')$$,
  '42501', null,
  'direct profile inserts are denied; profile creation uses the server RPC'
);

select extensions.is(
  public.delete_user_account(),
  true,
  'AC5: delete_user_account confirms deletion for the authenticated user'
);

reset role;

select extensions.ok(
  not exists (select 1 from public.profiles
              where user_id = '00000000-0000-0000-0000-000000000101'),
  'AC5: the requesting user profile is deleted'
);
select extensions.ok(
  not exists (select 1 from public.user_age_attestations
              where user_id = '00000000-0000-0000-0000-000000000101'),
  'AC6: age attestation is deleted with the account'
);
select extensions.ok(
  not exists (select 1 from auth.users
              where id = '00000000-0000-0000-0000-000000000101'),
  'AC5: the requesting auth.users record is deleted'
);
select extensions.ok(
  exists (select 1 from public.profiles
          where user_id = '00000000-0000-0000-0000-000000000102'),
  'AC5: deleting one account preserves another user profile'
);

set local role anon;
set local request.jwt.claim.sub = '';
set local request.jwt.claims = '{"role":"anon"}';

select extensions.throws_ok(
  $$select public.create_initial_profile('Unauthenticated', 'warrior')$$,
  '42501', null,
  'AC2: profile creation is rejected without an authenticated user'
);

select * from extensions.finish();
rollback;