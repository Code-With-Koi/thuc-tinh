create or replace function public.get_daily_quests()
returns setof json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_today date;
  v_user_class text;
  v_priority_stat text;
  v_count int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Unauthorized';
  end if;

  v_today := timezone('Asia/Ho_Chi_Minh', now())::date;

  select class
  into v_user_class
  from public.profiles
  where user_id = v_user_id
  for update;

  if v_user_class is null then
    v_user_class := 'warrior';
  end if;

  v_priority_stat := case
    when v_user_class = 'warrior' then 'str'
    when v_user_class = 'scholar' then 'int'
    else 'fin'
  end;

  select count(*) into v_count
  from public.user_quests uq
  join public.quests q on q.id = uq.quest_id
  where uq.user_id = v_user_id
    and uq.day = v_today
    and q.approved = true;

  if v_count < 3 then
    insert into public.user_quests (user_id, quest_id, day)
    select v_user_id, q.id, v_today
    from (
      select q.id
      from public.quests q
      where q.stat = v_priority_stat
        and q.approved = true
        and not exists (
          select 1
          from public.user_quests existing
          where existing.user_id = v_user_id
            and existing.day = v_today
            and existing.quest_id = q.id
        )
      order by random()
      limit least(2, 3 - v_count)
    ) q
    on conflict (user_id, quest_id, day) do nothing;

    insert into public.user_quests (user_id, quest_id, day)
    select v_user_id, q.id, v_today
    from (
      select q.id
      from public.quests q
      where q.approved = true
        and not exists (
          select 1
          from public.user_quests existing
          where existing.user_id = v_user_id
            and existing.day = v_today
            and existing.quest_id = q.id
        )
      order by random()
      limit greatest(
        0,
        3 - (
          select count(*)
          from public.user_quests existing
          join public.quests assigned on assigned.id = existing.quest_id
          where existing.user_id = v_user_id
            and existing.day = v_today
            and assigned.approved = true
        )
      )
    ) q
    on conflict (user_id, quest_id, day) do nothing;
  end if;

  return query
  select json_build_object(
    'user_quest_id', uq.id,
    'quest_id', q.id,
    'title', q.title,
    'stat', q.stat,
    'minutes', q.minutes,
    'verify_type', q.verify_type,
    'xp_reward', q.xp_reward,
    'completed_at', uq.completed_at,
    'xp_awarded', uq.xp_awarded,
    'day', uq.day,
    'quiz_question', quiz.question,
    'quiz_options', quiz.options
  )
  from public.user_quests uq
  join public.quests q on q.id = uq.quest_id
  left join public.quest_quiz_content quiz on quiz.quest_id = q.id
  where uq.user_id = v_user_id
    and uq.day = v_today
    and q.approved = true;
end;
$$;