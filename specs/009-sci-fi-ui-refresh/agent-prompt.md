# Agent prompt — 009 Sci-fi UI refresh

## Trạng thái
Spec/plan đã được chủ dự án duyệt. Chỉ thực hiện phạm vi 009 và giữ nguyên mọi thay đổi chưa commit.

## Trước khi làm
- Đọc `AGENTS.md`, `specs/README.md`, spec/plan/tasks `005`, `007`, `008`, rồi spec/plan/tasks `009`.
- Dùng các skills `appllama-app-design-skill`, `appllama-usage` và `flutter-fix-layout-issues` trước mọi thay đổi UI. Nếu Appllama MCP không khả dụng, ghi rõ giới hạn, không bịa nghiên cứu.
- Giữ nguyên thay đổi chưa commit; kiểm tra `git status` và chỉ sửa phạm vi được giao.

## Ranh giới
- Chỉ sửa `apps/mobile/` theo spec/amendment đã duyệt; palette xanh semantic, Forui/Phosphor sau T9 và semantics/hành vi `001`–`008` là hợp đồng.
- Chỉ được thêm Forui/`phosphor_icons` và nâng Flutter/Dart theo amendment; không đổi API/schema, XP/cấp/chỉ số, điều hướng hoặc nội dung nhiệm vụ/truyện.
- Chỉ giữ hiệu ứng `007`/`008` trong đúng phạm vi được duyệt; minh họa vector `CustomPainter` gốc chỉ được thêm cho `Status`, `Quests`, `Stories`, không tải asset mạng.
- Amendment Forui/Phosphor đã được duyệt; trước khi cài package hoặc nâng SDK, hoàn tất xác minh phiên bản/tương thích T9. Không thêm package khác.

## Hoàn tất
- Hoàn tất AC/tasks theo thứ tự, thêm kiểm thử có assertion thực, chạy analyzer/tests/build liên quan, kiểm tra 320px/text scale/2 themes.
- Mở app trên emulator/thiết bị và quan sát từng màn; không tuyên bố hoàn tất chỉ từ đọc code hoặc widget tests.
- Báo rõ mọi AC chưa đạt, giới hạn Appllama, thiết bị và QA còn thiếu; không tự chuyển trạng thái spec nếu chưa được chủ dự án duyệt.