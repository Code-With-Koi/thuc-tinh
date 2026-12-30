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
- `010` T3–T5a và T5b local fail-closed scaffold (gồm Slack outbox/dispatcher và synthetic-only test route) đã triển khai/kiểm thử trên Supabase local; DB intake gate mặc định off, operator allowlist deny-all khi chưa cấu hình. Synthetic-only hosted Slack delivery được xác nhận ngày 2026-12-28 qua `stg` trên project ref dùng chung. Chủ dự án duyệt contract nguồn heartbeat monitoring tổng hợp ngày 2026-12-29; migration/job đã áp dụng local, pgTAP 13 tệp/336 assertions đạt và SQL lint `public,private` sạch. Recheck hosted 17:20 ICT ngày 2026-12-29 xác nhận migration `20261229000001`, Vault heartbeat secret name và job `*/5` active; 6 lượt cron gần nhất thành công. Recheck read-only cuối phiên vẫn trả 0 guild/0 intake bật và job heartbeat active. Chủ dự án báo heartbeat đến mỗi 5 phút nhưng chưa ghi timestamp/monitor history; ảnh Slack là test notification, không chứng minh check-in. Source tải từ hosted dispatcher v5/operator v8 khớp nội dung tại commit `94b2f0640d7551ae3e2ea8df99002fe4f7540e03`; chưa có deployment record/approval độc lập nối lần publish với commit. GitHub `stg` không có protection rule, `master` yêu cầu 0 approvals/status checks; chủ dự án chỉ có thể tự reviewer nên gate độc lập chưa đạt. Primary đã nhận test notification và xác nhận Slack lúc 21:08 ICT ngày 2026-12-28; backup chưa cấu hình/xác nhận. Allowlist chưa được xác minh, log review và tabletop chưa chạy; intake vẫn off (0/0 guild). Source không gửi log hoặc dữ liệu report. Ngưỡng tín hiệu 2h là wall-clock, cần đối chiếu rota/holiday schedule trước khi dựa vào nó vận hành. Better Stack region/retention/access chưa được duyệt/ghi; hosted monitoring, tabletop/SLA, operator workflow và report-intake vẫn pending. T8 safety audit hoàn tất; các lần verify trước đó đạt Flutter 72/72, analyzer không lỗi (9 info), Android debug APK build thành công và emulator flow local không gửi report. SLA/release evidence của T9 còn thiếu; không bật report intake trước các cổng đã duyệt. `T5b-hosted`, `T6b`, `T7`, `T9` và `011` còn pending.
- `012` có contract schema/API/RLS đã duyệt; T2a moderation self-hosted (model/threshold, hosting/logging/retention, reviewer ACL và quy trình consent) là blocker trước migration/Edge Function/app hoặc bật free text.
- Cập nhật 2026-12-29: `010 T6b` được chủ dự án chấp nhận hoàn tất với waiver tabletop backup; primary tabletop được báo hoàn tất trong 7 phút. Backup handoff chưa được kiểm thử và không được ghi là pass; `T5b-hosted`, `T7` và `T9` vẫn pending. Report intake tiếp tục tắt. Chi tiết và giới hạn ở `specs/010-real-life-guilds/tasks.md` cùng runbook.
- Cập nhật 2026-12-30: chủ dự án duyệt amendment tạo workflow deploy Edge Functions thủ công `stg`-only, chỉ từ `master`, gồm operator/dispatcher; workflow scaffold chưa chạy/deploy, project `stg` dùng chung với production và `T5b-hosted` vẫn pending.
- Amendment `001` self-attestation 16+ đã triển khai: server lưu timestamp/policy version, không DOB; RPC kiểm tra status và các profile/quest/story gates đã được áp dụng. Guild/ranking có thể dựa vào attestation server-side hiện hành.
- Amendment `009` Forui/Phosphor toàn app và nâng Flutter/Dart baseline đã được duyệt; T9 xác nhận local Flutter 3.50.4/Dart 3.14.4, package lock, Android build và iOS build signing-disabled trên macOS (2026-12-30). Chủ dự án duyệt thêm `flutter_localizations` từ Flutter SDK ngày 2026-12-28 cho delegate tiếng Việt. T10 đã triển khai shared widgets/icon.
- QA còn pending: `005` T7/T8, `007` T7/T8/T9 và `009` T6/T7/T12. `009` T11 đã chạy widget/layout tests cho Forui/Phosphor, theme, semantics, Reduce Motion và constraints; `fvm flutter test` đạt 60/60. T12 mới xác minh một phần trên Android release emulator: Status/Quests light-dark, Stories/chi tiết dark, Login/Settings hai theme; chưa xem Onboarding, chưa rà video motion hoặc đo fps. Audit T6 một phần ghi nhận lỗi UI hiển thị `e.toString()` và RPC giao nhiệm vụ không dùng mức vận động/thời gian rảnh; cần QA safety xử lý, không sửa app trong T12. Toàn bộ task `001` đã hoàn tất; `002` T6 và `003` T4 đã chạy integration/widget tests; `004` T1–T5 có assertion thực. Không đánh dấu task xong nếu chưa chạy kiểm thử liên quan.
- Cập nhật 2026-12-30: amendment `010` cho phép hoàn thiện local-only report submit/receipt UI qua RPC đã duyệt; intake vẫn do server fail-closed, không deploy hosted hoặc bật intake. Widget/model tests mục tiêu đạt 21/21; `010 T7` vẫn pending vì `T5b-hosted` và các cổng nghiệm thu/phát hành còn mở.
