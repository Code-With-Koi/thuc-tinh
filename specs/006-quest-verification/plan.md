# Plan 006 - Xác minh nhiệm vụ cảm biến và quiz
Trạng thái: Đã duyệt
Phụ thuộc: `002`, `004`.

## Dữ liệu và phân loại
- `q2`, `q4`, `q8`, `q10`, `q16`, `q20`: `verify_type = self`, `xp_reward = 10`.
- `q14`: giữ `verify_type = sensor`, đặt `approved = false` đến khi có nguồn xác minh server.
- Thêm bảng `public.quest_quiz_content`: `quest_id` (PK/FK), `question`, `options` (JSON array bốn `{id, text}`), `correct_option_id`.
- Bật RLS cho bảng quiz; không tạo policy/client grant đọc đáp án. Chỉ RPC `SECURITY DEFINER` truy cập đáp án.

## API đã duyệt
- `get_daily_quests()` trả `quiz_question` và `quiz_options` (chỉ ID/nhãn lựa chọn), không trả `correct_option_id`; không giao quest `approved = false`.
- Thay hợp đồng completion bằng `complete_quest(p_user_quest_id uuid, p_completion_mode text, p_answer_id text default null)`; không còn nhận `p_proof`.
- `p_completion_mode` phải khớp loại quest từ DB: `self` cho quest tự khai, `quiz` cho quiz và đáp án đúng; `sensor` hiện bị từ chối.
- XP/phần thưởng, chỉ số, cấp độ, chủ sở hữu và ngày đều lấy/kiểm tra từ DB; khóa profile trước khi tính daily cap để tuần tự hóa completion đồng thời.

## Bảo mật dữ liệu
- Gỡ policy/quyền `INSERT` và `UPDATE` trực tiếp của client trên `user_quests`.
- Gỡ policy/quyền `INSERT` và `UPDATE` trực tiếp của client trên `profiles`; `create_initial_profile` là luồng tạo hồ sơ duy nhất.
- Giữ RLS và policy `SELECT` theo chủ sở hữu; các RPC `SECURITY DEFINER` thực hiện ghi.

## Triển khai và xác minh
- `content/`: đổi metadata sáu quest sensor và bổ sung 15 câu hỏi bốn lựa chọn cùng đáp án đúng.
- `supabase/`: migration mới cho nội dung quiz, phân loại quest, API RPC và quyền bảng.
- `apps/mobile/`: parse quiz data; hiển thị lựa chọn và gửi mode/answer; loading, lỗi và ngăn submit lặp.
- Backend integration tests: owner, day, duplicate, cap, mode mismatch, q14 disabled, direct writes và quiz missing/wrong/correct.
- Widget tests: state loading/error, quyền được cấp/từ chối, lựa chọn quiz, submit và lỗi; chạy analyzer/test và kiểm tra emulator.

## Điều kiện nghiệm thu
- Không mở lại `q14` hoặc giao XP sensor trước khi có nguồn xác minh server và spec mới được duyệt.
- Không tuyên bố AC `004` hoặc `006` hoàn tất nếu integration/widget tests chưa có assertion chạy thật.