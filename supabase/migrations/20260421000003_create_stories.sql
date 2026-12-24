-- Migration: Chapter 1 Stories System (003)

-- 1. Create stories table
create table if not exists public.stories (
  segment integer primary key check (segment between 1 and 5),
  required_level integer not null check (required_level between 1 and 5),
  title text not null,
  intro_warrior text not null,
  intro_scholar text not null,
  intro_merchant text not null,
  body text not null
);

-- 2. Seed Chapter 1 Stories
insert into public.stories (segment, required_level, title, intro_warrior, intro_scholar, intro_merchant, body)
values
(
  1, 1, 'Phân đoạn 1: Sự Thức Tỉnh',
  'Hệ thống ghi nhận nhịp đập cơ bắp và ý chí sắt đá của một Chiến binh. Cánh cửa thế giới thật đã mở ra.',
  'Hệ thống phân tích tần suất sóng não và sự khao khát tri thức của một Học giả. Ánh sáng chân lý bắt đầu chiếu rọi.',
  'Hệ thống thẩm định tư duy chiến lược và năng lực quản trị dòng tiền của một Thương nhân. Thử thách thương trường bắt đầu.',
  'Bầu trời thế giới thay đổi đột ngột. Những dòng ký tự màu xanh huyền ảo xuất hiện trước mắt bạn như một giao diện trò chơi tối tân. Thế giới thực nay đã hòa làm một với Quy luật Hệ thống. Bạn không còn là người quan sát thụ động, mà là nhân vật chính trong hành trình tiến hóa.'
),
(
  2, 2, 'Phân đoạn 2: Tiếng Gọi Đầu Tiên',
  'Cơ bắp bắt đầu thích nghi với trọng lực mới. Sức mạnh của Chiến binh được tôi luyện qua từng giọt mồ hôi.',
  'Khối lượng kiến thức nạp vào vượt mốc giới hạn cũ. Trí tuệ của Học giả sắc bén như gươm tuốt khỏi vỏ.',
  'Dòng tiền cá nhân bắt đầu được kiểm soát chặt chẽ. Bản lĩnh của Thương nhân vững vàng trước cám dỗ.',
  'Những người xung quanh vẫn chìm đắm trong nhịp sống vô định thường ngày, hoàn toàn mù quáng trước những nhiệm vụ ẩn giấu xung quanh. Bạn nhận ra Hệ thống trao quyền năng cho bất kỳ ai dám hành động và vượt qua giới hạn bản thân mỗi ngày.'
),
(
  3, 3, 'Phân đoạn 3: Vực Sâu Thói quen',
  'Sự kiên trì biến hành động thành bản năng chiến đấu của một Chiến binh thực thụ.',
  'Tư duy phản biện giúp lọc bỏ nhiễu động thông tin, tập trung vào bản chất vấn đề.',
  'Kỷ luật tài chính tạo ra thặng dư vững chắc, đặt nền móng cho sự thịnh vượng.',
  'Kẻ thù lớn nhất không phải là quái vật trong truyền thuyết, mà chính là sự trì hoãn và thói quen xấu lâu năm. Mỗi nhiệm vụ hoàn thành là một lần bạn chém đứt sợi xích vô hình đang kìm hãm tiềm năng của chính mình.'
),
(
  4, 4, 'Phân đoạn 4: Giao Thoa Thực Tại',
  'Sức bền và ý chí của Chiến binh đã lan tỏa, thu hút sự chú ý của những thực thể khác trong Hệ thống.',
  'Sự uyên bác mở ra những góc nhìn vượt qua chiều không gian vật lý thông thường.',
  'Tầm nhìn kinh tế vĩ mô sắc bén giúp nắm bắt thời cơ trước khi đám đông nhận ra.',
  'Các thông báo từ Hệ thống bắt đầu hé lộ những bí ẩn lớn hơn về nguồn gốc của sự biến đổi toàn cầu này. Bạn không đơn độc; ở đâu đó, những người thức tỉnh khác cũng đang âm thầm chiến đấu.'
),
(
  5, 5, 'Phân đoạn 5: Chương Mới Của Vận Mệnh',
  'Cấp độ 5 đạt được! Chiến binh chính thức bước ra ngoài ánh sáng, sẵn sàng cho những chiến dịch quy mô lớn.',
  'Cấp độ 5 đạt được! Học giả đã nắm giữ chìa khóa giải mã trật tự mới của thế giới.',
  'Cấp độ 5 đạt được! Thương nhân đã xây dựng thành công đế chế tài chính tự chủ vững chắc.',
  'Chương 1 khép lại nhưng hành trình của bạn chỉ mới thực sự bắt đầu. Hệ thống ghi nhận sự tiến hóa vượt bậc của bạn. Những bí mật sâu thẳm hơn của thế giới Thức Tỉnh đang chờ bạn khám phá ở các chương tiếp theo.'
)
on conflict (segment) do update set
  title = excluded.title,
  intro_warrior = excluded.intro_warrior,
  intro_scholar = excluded.intro_scholar,
  intro_merchant = excluded.intro_merchant,
  body = excluded.body;

-- 3. Enable RLS
alter table public.stories enable row level security;

-- 4. RLS Policy: Anyone authenticated can read stories
create policy "Authenticated users can read stories"
  on public.stories
  for select
  using (auth.role() = 'authenticated');

-- 5. RPC: get_unlocked_stories() (AC1, AC2, AC3)
create or replace function public.get_unlocked_stories()
returns setof json
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_user_level int;
  v_user_class text;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'Unauthorized';
  end if;

  -- Get user level and class from profile
  select level, class into v_user_level, v_user_class
  from public.profiles
  where user_id = v_user_id;

  if v_user_level is null then
    v_user_level := 1;
  end if;
  if v_user_class is null then
    v_user_class := 'warrior';
  end if;

  return query
  select json_build_object(
    'segment', s.segment,
    'required_level', s.required_level,
    'title', s.title,
    'unlocked', (v_user_level >= s.required_level),
    'intro', case
      when v_user_class = 'warrior' then s.intro_warrior
      when v_user_class = 'scholar' then s.intro_scholar
      else s.intro_merchant
    end,
    -- AC3: If not unlocked, body is hidden (null)
    'body', case
      when v_user_level >= s.required_level then s.body
      else null
    end
  )
  from public.stories s
  order by s.segment asc;
end;
$$;
