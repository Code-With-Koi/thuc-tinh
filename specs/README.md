# Quy trình spec-driven
1. **Specify**: viết spec.md (cái gì, vì sao, AC). Người duyệt.
2. **Plan**: viết plan.md (dữ liệu, API, màn hình). Người duyệt.
3. **Tasks**: viết tasks.md, mỗi việc có chủ, phụ thuộc, mã AC.
4. **Implement**: làm từng việc, test theo AC.
5. **Verify**: qa-safety đối chiếu AC, người chạy thử trên máy thật.

Nếu code cần khác spec: dừng, đề xuất sửa spec, chờ duyệt.

## Câu lệnh mẫu
- "Đọc AGENTS.md. Rà spec 002, liệt kê chỗ mơ hồ. Chưa viết code."
- "Lập plan.md và tasks.md cho spec 003. Chờ tôi duyệt."
- "Thực hiện T1 của spec 002 bằng subagent backend."
- "Dùng subagent qa-safety kiểm tra spec 002 theo từng AC."

Thứ tự: 001 → 002 → 003 → 004.

Ghi chú bổ sung:
- `005-ui-system` là spec giao diện dùng chung, cross-cutting; đã duyệt, không thay đổi thứ tự tính năng.
- `006-quest-verification` đã được duyệt; triển khai theo phân loại quest, hợp đồng quiz và giới hạn sensor trong spec/plan.
- `007-system-atmosphere` đã duyệt cho nền giao diện toàn MVP; contract unlock tính năng và mọi schema/API/dependency vẫn cần duyệt riêng trước khi triển khai.
- `008-action-button-emphasis` đã duyệt: vệt hổ phách chỉ cho CTA chính ở Login, Onboarding và Status; không mở rộng sang nút khác.
- `009-sci-fi-ui-refresh` đã được duyệt: làm mới giao diện sci-fi tinh gọn cho toàn MVP, giữ nguyên nghiệp vụ và hệ màu đã duyệt.
- Backlog triển khai contract đã được tạo trong `001`, `010`, `011`, `012` `tasks.md`; toàn bộ task `001` đã hoàn tất. Thứ tự phụ thuộc: `001` age attestation → `010` guild → `011` ranking; `012` chờ moderation gate riêng.
- `010` T3–T5a schema/RLS/RPC đã triển khai và kiểm thử trên Supabase local. T6a đã thêm GitHub Actions CI/deploy scaffold và runbook; T6b vẫn pending vì chưa có hosted projects/environments, operator/backup, alert route hoặc diễn tập SLA. Không bật/phát hành report intake trước khi T6b đạt; T5b–T9 và `011` còn pending.
- `012` có contract schema/API/RLS đã duyệt; T2a moderation self-hosted (model/threshold, hosting/logging/retention, reviewer ACL và quy trình consent) là blocker trước migration/Edge Function/app hoặc bật free text.
- Amendment `001` self-attestation 16+ đã triển khai: server lưu timestamp/policy version, không DOB; RPC kiểm tra status và các profile/quest/story gates đã được áp dụng. Guild/ranking có thể dựa vào attestation server-side hiện hành.
- Amendment `009` Forui/Phosphor toàn app và nâng Flutter/Dart baseline đã được duyệt. T9 phải xác minh phiên bản/tương thích trước khi cài package hoặc nâng SDK; đến lúc đó không thay component system. Material 3 hiện hành chưa được thay trong app.
- QA còn pending: `005` T7/T8, `007` T7/T8/T9 và `009` T6/T7/T9–T12. Toàn bộ task `001` đã hoàn tất; `002` T6 và `003` T4 đã chạy integration/widget tests; `004` T1–T5 có assertion thực. Không đánh dấu task xong nếu chưa chạy kiểm thử liên quan.
