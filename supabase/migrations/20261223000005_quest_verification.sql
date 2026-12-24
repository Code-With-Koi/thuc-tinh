-- Feature 006: server-owned quest verification and quiz answers.

create table if not exists public.quest_quiz_content (
  quest_id text primary key references public.quests(id) on delete cascade,
  question text not null,
  options jsonb not null,
  correct_option_id text not null,
  constraint quest_quiz_options_are_four
    check (jsonb_typeof(options) = 'array' and jsonb_array_length(options) = 4),
  constraint quest_quiz_answer_is_an_option
    check (options @> jsonb_build_array(jsonb_build_object('id', correct_option_id)))
);

alter table public.quest_quiz_content enable row level security;
revoke all on public.quest_quiz_content from public, anon, authenticated;

insert into public.quest_quiz_content (quest_id, question, options, correct_option_id)
values
  ('q7', 'Vì sao nhu cầu uống nước có thể khác nhau giữa mỗi người?', '[{"id":"a","text":"Tuổi, vận động, thời tiết và sức khỏe có thể làm nhu cầu khác nhau."},{"id":"b","text":"Mọi người đều cần uống chính xác 2 lít mỗi ngày."},{"id":"c","text":"Chỉ cần uống nước vào ngày có tập thể dục."},{"id":"d","text":"Đồ uống có đường luôn thay thế hoàn toàn nước lọc."}]'::jsonb, 'a'),
  ('q13', 'Protein có vai trò nào với cơ thể?', '[{"id":"a","text":"Cung cấp vitamin C thay cho rau quả."},{"id":"b","text":"Góp phần tạo và sửa chữa mô, bao gồm cơ bắp."},{"id":"c","text":"Ngăn cơ thể cần nước."},{"id":"d","text":"Chỉ tạo năng lượng và không tham gia cấu tạo mô."}]'::jsonb, 'b'),
  ('q19', 'Giấc ngủ đủ và đều đặn thường hỗ trợ điều gì?', '[{"id":"a","text":"Loại bỏ hoàn toàn nhu cầu nghỉ ngơi khác."},{"id":"b","text":"Đảm bảo không bao giờ mắc bệnh."},{"id":"c","text":"Quá trình phục hồi và khả năng chú ý, ghi nhớ."},{"id":"d","text":"Thay thế việc ăn uống cân bằng."}]'::jsonb, 'c'),
  ('q22', 'Nếu mọi quyển sách trên bàn đều có bìa xanh và quyển A ở trên bàn, ta kết luận được gì?', '[{"id":"a","text":"Quyển A có bìa xanh."},{"id":"b","text":"Mọi quyển sách đều ở trên bàn."},{"id":"c","text":"Quyển A là quyển sách duy nhất trên bàn."},{"id":"d","text":"Không thể kết luận gì về quyển A."}]'::jsonb, 'a'),
  ('q25', 'Hành tinh nào lớn nhất trong Hệ Mặt Trời?', '[{"id":"a","text":"Sao Hỏa."},{"id":"b","text":"Sao Kim."},{"id":"c","text":"Sao Mộc."},{"id":"d","text":"Sao Thủy."}]'::jsonb, 'c'),
  ('q28', 'Mốc nào thường được dùng để đánh dấu sự sụp đổ của Đế quốc Tây La Mã?', '[{"id":"a","text":"Năm 476, khi hoàng đế cuối cùng ở phương Tây bị phế truất."},{"id":"b","text":"Năm 1492, khi Columbus đến châu Mỹ."},{"id":"c","text":"Năm 1789, khi Cách mạng Pháp bắt đầu."},{"id":"d","text":"Năm 1914, khi Chiến tranh thế giới thứ nhất bắt đầu."}]'::jsonb, 'a'),
  ('q31', 'Mô hình vòng lặp thói quen thường được mô tả bằng chuỗi nào?', '[{"id":"a","text":"Mục tiêu → may mắn → kết quả."},{"id":"b","text":"Tín hiệu → hành động → phần thưởng."},{"id":"c","text":"Nghỉ ngơi → trì hoãn → quên."},{"id":"d","text":"Kế hoạch → ngẫu nhiên → lặp lại."}]'::jsonb, 'b'),
  ('q35', 'Tokyo là thủ đô của quốc gia nào?', '[{"id":"a","text":"Hàn Quốc."},{"id":"b","text":"Thái Lan."},{"id":"c","text":"Trung Quốc."},{"id":"d","text":"Nhật Bản."}]'::jsonb, 'd'),
  ('q38', 'Nếu cung tăng còn các yếu tố khác không đổi, giá cân bằng thường có xu hướng nào?', '[{"id":"a","text":"Giảm."},{"id":"b","text":"Tăng trong mọi trường hợp."},{"id":"c","text":"Không thể thay đổi."},{"id":"d","text":"Bằng không ngay lập tức."}]'::jsonb, 'a'),
  ('q42', 'Lãi kép được hiểu là gì?', '[{"id":"a","text":"Chỉ tính lãi trên số vốn ban đầu mãi mãi."},{"id":"b","text":"Tính lãi trên vốn ban đầu và phần lãi đã tích lũy."},{"id":"c","text":"Một khoản phí cố định khi gửi tiền."},{"id":"d","text":"Lợi nhuận chắc chắn không có rủi ro."}]'::jsonb, 'b'),
  ('q45', 'Ví dụ nào sau đây thường được xem là tài sản tài chính thuộc sở hữu cá nhân?', '[{"id":"a","text":"Khoản tiền tiết kiệm trong tài khoản ngân hàng."},{"id":"b","text":"Hóa đơn điện chưa thanh toán."},{"id":"c","text":"Khoản vay tiêu dùng còn nợ."},{"id":"d","text":"Phí phạt quá hạn phải trả."}]'::jsonb, 'a'),
  ('q48', 'Trong quy tắc 50/30/20 phổ biến, phần 20% thường dành cho mục nào?', '[{"id":"a","text":"Toàn bộ chi phí nhà ở."},{"id":"b","text":"Chi tiêu cho nhu cầu giải trí."},{"id":"c","text":"Tiết kiệm và/hoặc trả nợ."},{"id":"d","text":"Thuế bắt buộc ở mọi quốc gia."}]'::jsonb, 'c'),
  ('q51', 'Nếu giá cả nói chung tăng trong khi thu nhập không đổi, sức mua của cùng một số tiền thường thế nào?', '[{"id":"a","text":"Tăng lên."},{"id":"b","text":"Giảm xuống."},{"id":"c","text":"Luôn giữ nguyên."},{"id":"d","text":"Không liên quan đến giá cả."}]'::jsonb, 'b'),
  ('q55', 'Bảo hiểm sức khỏe thường hỗ trợ phần nào theo điều khoản hợp đồng?', '[{"id":"a","text":"Mọi khoản chi tiêu cá nhân không giới hạn."},{"id":"b","text":"Toàn bộ thu nhập bị mất trong mọi tình huống."},{"id":"c","text":"Lợi nhuận đầu tư chắc chắn."},{"id":"d","text":"Một phần chi phí y tế đủ điều kiện."}]'::jsonb, 'd'),
  ('q58', 'Căn cứ chung để xác định thuế thu nhập cá nhân là gì?', '[{"id":"a","text":"Thu nhập chịu thuế và quy định pháp luật hiện hành."},{"id":"b","text":"Mức chi tiêu giải trí trong tháng."},{"id":"c","text":"Số tài khoản ngân hàng một người có."},{"id":"d","text":"Một mức thuế giống hệt nhau cho mọi người ở mọi nơi."}]'::jsonb, 'a')
on conflict (quest_id) do update set
  question = excluded.question,
  options = excluded.options,
  correct_option_id = excluded.correct_option_id;

update public.quests
set verify_type = 'self', xp_reward = 10
where id in ('q2', 'q4', 'q8', 'q10', 'q16', 'q20');

update public.quests
set approved = false
where id = 'q14';

drop policy if exists "Users can insert their own user_quests" on public.user_quests;
drop policy if exists "Users can update their own user_quests" on public.user_quests;
drop policy if exists "Users can insert their own profile" on public.profiles;
drop policy if exists "Users can update their own profile" on public.profiles;

revoke insert, update on public.user_quests from public, anon, authenticated;
revoke insert, update on public.profiles from public, anon, authenticated;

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
  v_user_minutes int;
  v_priority_stat text;
  v_count int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Unauthorized';
  end if;

  v_today := timezone('Asia/Ho_Chi_Minh', now())::date;

  select class, coalesce(survey_free_minutes, 15)
  into v_user_class, v_user_minutes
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

drop function if exists public.complete_quest(uuid, text);

create function public.complete_quest(
  p_user_quest_id uuid,
  p_completion_mode text,
  p_answer_id text default null
)
returns json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_today date;
  v_uq record;
  v_q record;
  v_quiz record;
  v_total_xp_today int;
  v_allowed_xp int;
  v_actual_xp int;
  v_profile record;
  v_new_level int;
  v_new_xp int;
  v_level_threshold int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Unauthorized';
  end if;

  v_today := timezone('Asia/Ho_Chi_Minh', now())::date;

  select * into v_uq
  from public.user_quests
  where id = p_user_quest_id and user_id = v_user_id
  for update;

  if not found then
    raise exception 'Quest not found or does not belong to user';
  end if;

  if v_uq.day <> v_today then
    raise exception 'Cannot complete quests from past or future days';
  end if;

  if v_uq.completed_at is not null then
    raise exception 'Quest already completed';
  end if;

  select * into v_q
  from public.quests
  where id = v_uq.quest_id;

  if not found or not v_q.approved then
    raise exception 'Quest is not approved';
  end if;

  if p_completion_mode is distinct from v_q.verify_type then
    raise exception 'Completion mode does not match quest verification type';
  end if;

  if v_q.verify_type = 'sensor' then
    raise exception 'Sensor verification is not available';
  elsif v_q.verify_type = 'quiz' then
    select * into v_quiz
    from public.quest_quiz_content
    where quest_id = v_q.id;

    if not found then
      raise exception 'Quiz content is not available';
    end if;

    if p_answer_id is null or p_answer_id <> v_quiz.correct_option_id then
      raise exception 'Incorrect or missing quiz answer';
    end if;
  elsif p_answer_id is not null then
    raise exception 'Answer is only accepted for quiz quests';
  end if;

  select * into v_profile
  from public.profiles
  where user_id = v_user_id
  for update;

  if not found then
    raise exception 'Profile not found';
  end if;

  select coalesce(sum(xp_awarded), 0) into v_total_xp_today
  from public.user_quests
  where user_id = v_user_id and day = v_today;

  v_allowed_xp := greatest(0, 100 - v_total_xp_today);
  v_actual_xp := least(v_q.xp_reward, v_allowed_xp);

  update public.user_quests
  set completed_at = now(),
      xp_awarded = v_actual_xp
  where id = p_user_quest_id;

  v_new_xp := v_profile.xp + v_actual_xp;
  v_new_level := v_profile.level;

  loop
    v_level_threshold := v_new_level * 100;
    if v_new_xp >= v_level_threshold then
      v_new_xp := v_new_xp - v_level_threshold;
      v_new_level := v_new_level + 1;
    else
      exit;
    end if;
  end loop;

  update public.profiles
  set level = v_new_level,
      xp = v_new_xp,
      str = case when v_q.stat = 'str' then str + 1 else str end,
      int = case when v_q.stat = 'int' then int + 1 else int end,
      fin = case when v_q.stat = 'fin' then fin + 1 else fin end,
      updated_at = now()
  where user_id = v_user_id
  returning * into v_profile;

  return json_build_object(
    'xp_awarded', v_actual_xp,
    'level', v_profile.level,
    'xp', v_profile.xp,
    'stat', v_q.stat,
    'new_stat_value', case
      when v_q.stat = 'str' then v_profile.str
      when v_q.stat = 'int' then v_profile.int
      else v_profile.fin
    end
  );
end;
$$;

revoke all on function public.get_daily_quests() from public, anon;
grant execute on function public.get_daily_quests() to authenticated;
revoke all on function public.complete_quest(uuid, text, text) from public, anon;
grant execute on function public.complete_quest(uuid, text, text) to authenticated;