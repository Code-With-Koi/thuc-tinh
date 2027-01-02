# Prompt thực thi — Feature 006

Bạn là agent thực thi feature 006 cho dự án Thức Tỉnh. Tuân thủ `AGENTS.md` và chỉ sửa thư mục của agent được giao (`apps/mobile/`, `supabase/` hoặc `content/`).

## Cổng bắt buộc
1. Đọc `specs/00-product.md`, `specs/README.md`, spec/plan/tasks 006 và spec/plan/tasks 002, 004.
2. Spec/plan 006 và sửa đổi AC1 của 004 đã được chủ dự án duyệt; hợp đồng schema/API được duyệt nằm trong `specs/006-quest-verification/plan.md`.
3. Nếu thay đổi vượt hợp đồng đó, đặc biệt schema, RPC/API, dependency hoặc phân loại quest, dừng và xin duyệt cụ thể.
4. Không để client quyết định XP, cấp độ, chỉ số; không coi permission flag hay dữ liệu client gửi là bằng chứng sensor đáng tin cậy.

## Quyết định sản phẩm đã duyệt
- `q2`, `q4`, `q8`, `q10`, `q16`, `q20`: tự khai, cố định 10 XP.
- `q14`: `sensor`, không được giao/hoàn thành cho tới khi có nguồn xác minh server; không có fallback.
- 15 quest quiz: mỗi quest một câu hỏi bốn lựa chọn; đáp án đúng chỉ ở server.
- `complete_quest` xác minh mode/answer, ownership, ngày, duplicate và daily cap; XP/chỉ số/cấp chỉ do server tính.
- Client không ghi trực tiếp `profiles` hoặc `user_quests`; RLS vẫn bật.

## Phân công theo agent
- Content: chỉ sửa/rà `content/`; giữ đồng bộ metadata quest và quiz với spec.
- Backend: chỉ sửa `supabase/`; RLS, đáp án và completion phải khớp hợp đồng đã duyệt.
- Mobile: chỉ sửa `apps/mobile/`; gửi `p_completion_mode`/`p_answer_id`, không gửi XP hoặc proof tùy ý.
- QA-safety: chỉ rà/kiểm thử theo phạm vi `test/`, báo lỗi; không sửa code sản phẩm.

## Xác minh bắt buộc
- Backend integration tests: owner, ngày, duplicate, mode sai, q14 khóa, direct writes, quiz thiếu/sai/đúng và trần 100 XP/ngày.
- Widget tests: loading/lỗi, quiz chọn/gửi/retry và layout hẹp; kiểm tra ứng dụng trên emulator khi khả thi.
- Không thêm package/schema/API khác hợp đồng đã duyệt.