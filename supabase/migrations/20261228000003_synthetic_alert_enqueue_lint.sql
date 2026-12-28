create or replace function public.enqueue_guild_report_alert_test()
returns text
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_pending_id uuid;
begin
  perform pg_advisory_xact_lock(213604278, 101);

  if exists (
    select 1
    from public.guilds
    where report_intake_enabled_at is not null
  ) then
    return 'intake_enabled';
  end if;

  delete from public.guild_report_alert_outbox
  where event_code = 'guild_alert_dispatch_test'
    and created_at < clock_timestamp() - interval '30 days';

  select id
  into v_pending_id
  from public.guild_report_alert_outbox
  where event_code = 'guild_alert_dispatch_test'
    and sent_at is null
  order by created_at desc
  limit 1
  for update;

  if v_pending_id is not null then
    return 'pending';
  end if;

  if exists (
    select 1
    from public.guild_report_alert_outbox
    where event_code = 'guild_alert_dispatch_test'
      and created_at >= clock_timestamp() - interval '10 minutes'
  ) then
    return 'cooldown';
  end if;

  insert into public.guild_report_alert_outbox (report_id, event_code)
  values (null, 'guild_alert_dispatch_test');

  return 'enqueued';
end;
$$;

revoke all on function public.enqueue_guild_report_alert_test()
  from public, anon, authenticated, service_role;
grant execute on function public.enqueue_guild_report_alert_test()
  to service_role;