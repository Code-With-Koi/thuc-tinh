# Tasks 005
- [x] T1 mobile: xây dựng tokens/theme Material 3 sáng-tối dùng semantic colors (AC1)
- [x] T2 mobile: tạo shared widgets, extensions và layout utils không phụ thuộc data/service (AC2, AC5)
- [x] T3 mobile: hoàn thiện Login, Onboarding, AuthCheck và Status theo spec 001 (AC3-AC5)
- [x] T4 mobile: hoàn thiện Quests theo spec 002 và Settings theo spec 004; UI giờ nhắc chọn/lưu theo AC4, q14 hiển thị chưa khả dụng theo quyết định 006 (AC3-AC5, AC9)
- [x] T5 mobile: hoàn thiện StoriesScreen theo spec/plan 003 đã duyệt, không đổi điều kiện khóa/mở hoặc nội dung (AC3)
- [x] T6 mobile: thêm widget/layout tests cho themes, states, accessibility và constraints (AC4-AC6)
- [ ] T7 mobile: chạy analyzer/tests và xác minh trực quan trên emulator/thiết bị (AC6-AC7)
  - QA iOS tiếp nối 2026-12-31 trên iPhone 17 Pro: `Status`, `Quests`, `Stories` và `Settings` được xem ở light/dark. Không thấy clipping/overflow rõ trong viewport; không hoàn thành nhiệm vụ, mở truyện, cấp quyền sức khỏe hoặc đổi nhắc việc.
  - Xác minh lại cùng ngày: `fvm flutter test` đạt 97/97; `fvm flutter analyze --no-fatal-infos` không có lỗi/warning, còn 13 info-level style/deprecation. T7 vẫn pending vì chưa có visual QA đầy đủ mọi màn/luồng theo AC7.
- [x] T8 qa-safety: đối chiếu AC 005 và các AC liên quan; chỉ báo lỗi, không sửa code sản phẩm (AC1-AC9)
  - Audit source ngày 2026-12-31: `login_screen.dart`, `onboarding_screen.dart`, `quests_screen.dart`, `stories_screen.dart`, `status_screen.dart` và `settings_screen.dart` đưa exception hoặc `toString()` trực tiếp vào lỗi hiển thị; nội dung provider/backend/platform có thể lộ chi tiết kỹ thuật. Không thấy `print`/`debugPrint`/`log` trong `app/lib`. Đây là finding cần xử lý riêng; không sửa sản phẩm. Phạm vi visual AC7 chưa đủ và tiếp tục thuộc T7.

## Amendment palette xanh — đã duyệt
- [x] T9 main session: chủ dự án duyệt thay palette vàng/nâu bằng palette xanh dương semantic toàn app (AC1, AC5)
- [x] T10 mobile: cập nhật theme sáng/tối và kiểm tra contrast của text/CTA/viền trên các màn MVP, không đổi màu semantic (AC1, AC5)
- [x] T11 mobile: thêm regression tests cho palette sáng/tối và chạy test/analyzer liên quan; full suite `95/95` pass, analyzer không có errors (AC1, AC5-AC6)

## Amendment Status/Settings — đã duyệt 2026-12-31
- [x] T12 mobile: làm mới Status/Settings với viền liên tục, spacing rõ, khu vực tài khoản và mục nội dung unavailable; không thêm WebView cho tới khi URL app-specific có sẵn. Widget tests settings/status và full suite `107/107` pass (amendment 2026-12-31; AC1-AC5, AC8).
- [ ] T13 mobile/main session: kiểm thử layout/theme/semantics và QA trực quan các trạng thái mới; giữ `005 T7` pending tới khi đủ phạm vi AC7 (amendment 2026-12-31; AC4-AC7).