create table public.guilds (
  id uuid primary key default gen_random_uuid(),
  status text not null default 'active'
    check (status in ('active', 'closed')),
  created_at timestamptz not null default clock_timestamp()
);

create table public.guild_memberships (
  id uuid primary key default gen_random_uuid(),
  guild_id uuid not null references public.guilds(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,
  role text not null check (role in ('admin', 'member')),
  display_alias text,
  status text not null check (status in ('active', 'left', 'removed', 'account_deleted')),
  joined_at timestamptz not null default clock_timestamp(),
  ended_at timestamptz,
  end_reason text check (end_reason in ('self_leave', 'admin_removed', 'account_deleted')),
  constraint guild_memberships_active_state check (
    (status = 'active' and user_id is not null and ended_at is null and end_reason is null)
    or (status <> 'active' and ended_at is not null and end_reason is not null)
  ),
  constraint guild_memberships_deleted_identity check (
    (status = 'account_deleted' and user_id is null and display_alias is null)
    or (status <> 'account_deleted' and user_id is not null)
  ),
  constraint guild_memberships_alias_length check (
    display_alias is null or char_length(display_alias) between 1 and 48
  )
);

create unique index guild_memberships_one_active_user
  on public.guild_memberships (guild_id, user_id)
  where status = 'active';

create unique index guild_memberships_one_active_admin
  on public.guild_memberships (guild_id)
  where status = 'active' and role = 'admin';

create index guild_memberships_user_status_idx
  on public.guild_memberships (user_id, status)
  where user_id is not null;

create table public.guild_invites (
  id uuid primary key default gen_random_uuid(),
  guild_id uuid not null references public.guilds(id) on delete cascade,
  token_hash bytea not null unique,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  expires_at timestamptz not null,
  consumed_at timestamptz,
  revoked_at timestamptz,
  constraint guild_invites_token_hash_length check (octet_length(token_hash) = 32),
  constraint guild_invites_expiry_after_creation check (expires_at > created_at),
  constraint guild_invites_not_consumed_and_revoked check (
    consumed_at is null or revoked_at is null
  ),
  constraint guild_invites_id_guild_unique unique (id, guild_id)
);

create index guild_invites_guild_idx on public.guild_invites (guild_id, expires_at);

create table public.guild_join_requests (
  id uuid primary key default gen_random_uuid(),
  guild_id uuid not null references public.guilds(id) on delete cascade,
  invite_id uuid not null unique,
  requester_user_id uuid not null references auth.users(id) on delete cascade,
  status text not null check (status in ('pending', 'accepted', 'declined')),
  requested_at timestamptz not null default clock_timestamp(),
  reviewed_at timestamptz,
  reviewed_by uuid references auth.users(id) on delete set null,
  constraint guild_join_requests_invite_guild_fk
    foreign key (invite_id, guild_id)
    references public.guild_invites(id, guild_id) on delete cascade,
  constraint guild_join_requests_review_state check (
    (status = 'pending' and reviewed_at is null)
    or (status <> 'pending' and reviewed_at is not null)
  )
);

create index guild_join_requests_requester_status_idx
  on public.guild_join_requests (requester_user_id, status);
create index guild_join_requests_guild_status_idx
  on public.guild_join_requests (guild_id, status, requested_at);

create table public.guild_goals (
  id uuid primary key default gen_random_uuid(),
  guild_id uuid not null references public.guilds(id) on delete cascade,
  quest_id text not null references public.quests(id) on delete cascade,
  month_utc date not null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default clock_timestamp(),
  constraint guild_goals_month_start check (
    month_utc = date_trunc('month', month_utc::timestamp)::date
  ),
  constraint guild_goals_unique_quest_per_month unique (guild_id, month_utc, quest_id)
);

create index guild_goals_current_month_idx
  on public.guild_goals (guild_id, month_utc);

create table public.guild_audit_log (
  id uuid primary key default gen_random_uuid(),
  guild_id uuid references public.guilds(id) on delete set null,
  actor_user_id uuid references auth.users(id) on delete set null,
  subject_user_id uuid references auth.users(id) on delete set null,
  action_code text not null check (char_length(action_code) between 1 and 64),
  reason_code text check (reason_code is null or char_length(reason_code) between 1 and 64),
  created_at timestamptz not null default clock_timestamp(),
  purge_at timestamptz not null default (clock_timestamp() + interval '30 days')
);

create index guild_audit_log_purge_idx on public.guild_audit_log (purge_at);

create table public.guild_reports (
  id uuid primary key default gen_random_uuid(),
  guild_id uuid references public.guilds(id) on delete set null,
  reporter_user_id uuid references auth.users(id) on delete set null,
  subject_user_id uuid references auth.users(id) on delete set null,
  reason_code text not null check (
    reason_code in ('safety_concern', 'coercion_or_harassment', 'privacy_concern', 'other')
  ),
  status text not null default 'received'
    check (status in ('received', 'triaging', 'actioned', 'closed')),
  created_at timestamptz not null default clock_timestamp(),
  triaged_at timestamptz,
  closed_at timestamptz,
  purge_at timestamptz,
  constraint guild_reports_closed_retention check (
    (status = 'closed' and closed_at is not null and purge_at is not null)
    or (status <> 'closed' and closed_at is null and purge_at is null)
  )
);

create index guild_reports_status_created_idx
  on public.guild_reports (status, created_at);
create index guild_reports_purge_idx
  on public.guild_reports (purge_at)
  where purge_at is not null;

create or replace function public.enforce_guild_member_capacity()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_guild_status text;
  v_active_count integer;
begin
  if new.status <> 'active' then
    return new;
  end if;

  select status
  into v_guild_status
  from public.guilds
  where id = new.guild_id
  for update;

  if v_guild_status is distinct from 'active' then
    raise exception 'Guild is not active';
  end if;

  select count(*)::integer
  into v_active_count
  from public.guild_memberships
  where guild_id = new.guild_id
    and status = 'active'
    and id <> new.id;

  if v_active_count >= 12 then
    raise exception 'Guild member capacity exceeded';
  end if;

  return new;
end;
$$;

create trigger guild_memberships_capacity_guard
before insert or update of guild_id, status on public.guild_memberships
for each row execute function public.enforce_guild_member_capacity();

create or replace function public.enforce_active_guild_admin()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_guild_id uuid;
  v_guild_ids uuid[];
  v_admin_count integer;
begin
  if tg_table_name = 'guilds' then
    if tg_op = 'DELETE' then
      v_guild_ids := array[old.id];
    else
      v_guild_ids := array[new.id];
    end if;
  elsif tg_op = 'DELETE' then
    v_guild_ids := array[old.guild_id];
  elsif tg_op = 'UPDATE' then
    v_guild_ids := array[new.guild_id, old.guild_id];
  else
    v_guild_ids := array[new.guild_id];
  end if;

  foreach v_guild_id in array v_guild_ids loop
    if exists (
      select 1
      from public.guilds
      where id = v_guild_id and status = 'active'
    ) then
      select count(*)::integer
      into v_admin_count
      from public.guild_memberships
      where guild_id = v_guild_id
        and status = 'active'
        and role = 'admin';

      if v_admin_count <> 1 then
        raise exception 'Active guild must have exactly one active admin';
      end if;
    end if;
  end loop;

  return null;
end;
$$;

create constraint trigger guilds_admin_invariant
after insert or update or delete on public.guilds
deferrable initially deferred
for each row execute function public.enforce_active_guild_admin();

create constraint trigger guild_memberships_admin_invariant
after insert or update or delete on public.guild_memberships
deferrable initially deferred
for each row execute function public.enforce_active_guild_admin();

alter table public.guilds enable row level security;
alter table public.guild_memberships enable row level security;
alter table public.guild_invites enable row level security;
alter table public.guild_join_requests enable row level security;
alter table public.guild_goals enable row level security;
alter table public.guild_audit_log enable row level security;
alter table public.guild_reports enable row level security;

revoke all on public.guilds from public, anon, authenticated;
revoke all on public.guild_memberships from public, anon, authenticated;
revoke all on public.guild_invites from public, anon, authenticated;
revoke all on public.guild_join_requests from public, anon, authenticated;
revoke all on public.guild_goals from public, anon, authenticated;
revoke all on public.guild_audit_log from public, anon, authenticated;
revoke all on public.guild_reports from public, anon, authenticated;

revoke all on function public.enforce_guild_member_capacity() from public, anon, authenticated;
revoke all on function public.enforce_active_guild_admin() from public, anon, authenticated;