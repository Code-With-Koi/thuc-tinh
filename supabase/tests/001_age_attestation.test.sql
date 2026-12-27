begin;

create extension if not exists pgtap with schema extensions;
select extensions.plan(32);

insert into auth.users (
  id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data
)
values
  ('00000000-0000-0000-0000-000000000201', 'authenticated', 'authenticated', '001-legacy@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}'),
  ('00000000-0000-0000-0000-000000000202', 'authenticated', 'authenticated', '001-current@example.test', '', now(), '{"provider":"email","providers":["email"]}', '{}');

insert into public.profiles (user_id, nickname, class, level, xp, str, int, fin)
values ('00000000-0000-0000-0000-000000000201', 'Legacy profile', 'warrior', 1, 0, 2, 1, 1);

insert into public.user_quests (id, user_id, quest_id, day)
select
  '00000000-0000-0000-0000-000000000202'::uuid,
  '00000000-0000-0000-0000-000000000202'::uuid,
  id,
  timezone('Asia/Ho_Chi_Minh', now())::date
from public.quests
where approved
order by id
limit 1;

create temporary table age_attestation_snapshot (attested_at timestamptz not null);

select extensions.ok(
  (select relrowsecurity from pg_class where oid = 'public.user_age_attestations'::regclass),
  'age attestation storage has RLS enabled'
);
select extensions.ok(
  not exists (
    select 1 from information_schema.columns
    where table_schema = 'public'
      and table_name = 'profiles'
      and column_name = 'age_verified'
  ),
  'legacy age_verified profile flag is removed'
);
select extensions.is(
  (select pronargs::int from pg_proc where oid = 'public.attest_age_16_plus()'::regprocedure),
  0,
  'attestation RPC accepts no user, birth date, or policy input'
);
select extensions.is(
  (select pronargs::int from pg_proc where oid = 'public.has_current_age_attestation()'::regprocedure),
  0,
  'status RPC accepts no client-supplied identity or policy'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.user_age_attestations', 'SELECT'),
  'authenticated clients cannot read attestation records directly'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.user_age_attestations', 'INSERT'),
  'authenticated clients cannot insert attestation records directly'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.user_age_attestations', 'UPDATE'),
  'authenticated clients cannot update attestation records directly'
);
select extensions.ok(
  not has_table_privilege('authenticated', 'public.user_age_attestations', 'DELETE'),
  'authenticated clients cannot delete attestation records directly'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.get_daily_quests_unchecked()', 'EXECUTE'),
  'the unchecked daily quest helper is not callable by clients'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.complete_quest_unchecked(uuid,text,text)', 'EXECUTE'),
  'the unchecked completion helper is not callable by clients'
);
select extensions.ok(
  not has_function_privilege('authenticated', 'public.get_unlocked_stories_unchecked()', 'EXECUTE'),
  'the unchecked story helper is not callable by clients'
);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000201","role":"authenticated"}';

select extensions.is(
  public.has_current_age_attestation(),
  false,
  'existing account is not silently attested by migration'
);
select extensions.is(
  (select count(*)::int from public.profiles),
  0,
  'legacy profile is hidden until the account attests under the current policy'
);

set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000202';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000202","role":"authenticated"}';

select extensions.is(
  public.has_current_age_attestation(),
  false,
  'new account has no age attestation before consent'
);
select extensions.throws_ok(
  $$select public.create_initial_profile('Unattested', 'warrior')$$,
  'P0001', 'Age attestation required',
  'profile creation is gated by a current server attestation'
);
select extensions.throws_ok(
  $$select * from public.get_daily_quests()$$,
  'P0001', 'Age attestation required',
  'daily quest assignment is gated by a current server attestation'
);
select extensions.throws_ok(
  $$select public.complete_quest(
    '00000000-0000-0000-0000-000000000202'::uuid,
    'self', null
  )$$,
  'P0001', 'Age attestation required',
  'quest completion is gated before touching progress'
);
select extensions.throws_ok(
  $$select * from public.get_unlocked_stories()$$,
  'P0001', 'Age attestation required',
  'story reads are gated by a current server attestation'
);
select extensions.throws_ok(
  $$select * from public.user_age_attestations$$,
  '42501', null,
  'clients cannot read the private attestation table'
);
select extensions.throws_ok(
  $$insert into public.user_age_attestations (user_id, policy_version)
    values ('00000000-0000-0000-0000-000000000202', 'age-16-v1')$$,
  '42501', null,
  'clients cannot forge a direct attestation row'
);

select extensions.is(
  public.attest_age_16_plus(),
  true,
  'authenticated user can record an explicit age attestation'
);
select extensions.is(
  public.has_current_age_attestation(),
  true,
  'status RPC reports the current policy attestation'
);

reset role;

select extensions.is(
  (select policy_version from public.user_age_attestations
   where user_id = '00000000-0000-0000-0000-000000000202'),
  'age-16-v1',
  'policy version is selected and stored by the server'
);
insert into age_attestation_snapshot
select attested_at
from public.user_age_attestations
where user_id = '00000000-0000-0000-0000-000000000202';

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000202';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000202","role":"authenticated"}';

select extensions.is(
  public.attest_age_16_plus(),
  true,
  'repeat confirmation remains successful'
);

reset role;

select extensions.is(
  (select attested_at = (select attested_at from age_attestation_snapshot)
   from public.user_age_attestations
   where user_id = '00000000-0000-0000-0000-000000000202'),
  true,
  'same-policy attestation is idempotent and preserves its timestamp'
);

update public.user_age_attestations
set policy_version = 'age-15-v0'
where user_id = '00000000-0000-0000-0000-000000000202';

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000202';
set local request.jwt.claims = '{"sub":"00000000-0000-0000-0000-000000000202","role":"authenticated"}';

select extensions.is(
  public.has_current_age_attestation(),
  false,
  'stale policy attestation is not accepted'
);
select extensions.is(
  public.attest_age_16_plus(),
  true,
  'user can explicitly attest again after policy changes'
);
select extensions.is(
  public.has_current_age_attestation(),
  true,
  'new policy attestation immediately restores eligibility'
);

reset role;

select extensions.is(
  (select policy_version from public.user_age_attestations
   where user_id = '00000000-0000-0000-0000-000000000202'),
  'age-16-v1',
  'server refreshes the attestation to its current policy version'
);
select extensions.ok(
  (select attested_at > (select attested_at from age_attestation_snapshot)
   from public.user_age_attestations
   where user_id = '00000000-0000-0000-0000-000000000202'),
  'policy refresh records a new attestation timestamp'
);

set local role anon;
set local request.jwt.claim.sub = '';
set local request.jwt.claims = '{"role":"anon"}';

select extensions.throws_ok(
  $$select public.attest_age_16_plus()$$,
  '42501', null,
  'anonymous callers cannot execute the attestation RPC'
);
select extensions.throws_ok(
  $$select public.has_current_age_attestation()$$,
  '42501', null,
  'anonymous callers cannot execute the age status RPC'
);

select * from extensions.finish();
rollback;