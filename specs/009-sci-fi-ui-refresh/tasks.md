# Tasks 009 — Đang triển khai theo spec đã duyệt
- [x] T1 main session: chủ dự án duyệt spec/plan theo hướng HUD tinh gọn, amber và vector/native hiện có (AC1-AC8)
- [x] T2 mobile: định nghĩa/tái sử dụng visual tokens và shared HUD components, giữ theme/accessibility (AC1-AC2, AC5)
- [x] T3 mobile: làm mới AuthCheck, Login, Onboarding và Status mà không đổi luồng (AC1, AC3-AC5)
- [x] T4 mobile: làm mới Quests, Stories và Settings, giữ nghiệp vụ/trạng thái (AC1, AC3-AC5)
- [x] T5 mobile: widget/layout tests cho themes, states, semantics, Reduce Motion và constraints (AC2, AC4-AC6)
- [ ] T6 qa-safety: đối chiếu tiêu chí dễ đọc, áp lực hành vi, riêng tư và invariants; chỉ báo lỗi (AC2-AC5)
  - Audit một phần source/content và các màn đã xem: chưa thấy nội dung cấm rõ ràng; ghi nhận hai điểm cần QA safety xử lý trước khi đóng T6: một số lỗi UI hiển thị trực tiếp `e.toString()` (có thể lộ chi tiết backend/provider), và RPC hiện tại không dùng `survey_activity_level`/`survey_free_minutes` khi chọn nhiệm vụ. Không sửa code sản phẩm trong T12.
- [ ] T7 main session: chạy test/analyzer/build, kiểm tra trực quan toàn bộ màn hình và cập nhật QA có giới hạn rõ (AC5-AC8)
  - QA trực quan một phần trên Android emulator: Login và Settings đã được xem ở cả hai theme; Status và Quests được kiểm tra light/dark; Stories và chi tiết phân đoạn được xem ở dark mode. Đã xác nhận cold-start signed-out tự chuyển sang Login, tài khoản test tới Status, Status mở Quests và Back đóng story sheet.
  - Đã xem trực tiếp cả ba bước của `OnboardingScreen` ở theme sáng và tối trên emulator bằng tài khoản QA tổng hợp local; chữ, lựa chọn, thẻ lớp và CTA rõ, không thấy cắt nội dung/overflow. Chưa tạo nhân vật hoặc ghi profile.
  - Chưa đạt AC7: `AuthCheckScreen` chỉ xuất hiện thoáng qua khi cold-start, nên chưa có bằng chứng trực tiếp đầy đủ cho cả bảy màn ở cả hai theme. Video motion đã ghi nhưng chưa thể xem/soi frame trong môi trường này; chưa đo được 60 fps. Giữ T7 pending.

## Amendment Forui/Phosphor — đã duyệt
- [x] T8 main session: chủ dự án duyệt đổi component/icon system và nâng Flutter/Dart baseline tương thích (AC1-AC8)
- [x] T9 mobile: xác minh Flutter/Dart baseline tương thích Forui, package lock và Android/iOS build (AC5-AC8)
  - Đã xác minh cục bộ: FVM Flutter 3.50.4/Dart 3.14.4; `forui` 0.28.1 và `phosphor_icons` 3.0.1 đã khóa; Android debug build đạt với AGP 9.3.1, Gradle 9.5.0 và KGP 2.4.20. Forui hỗ trợ locale Flutter (có `vi`), light/dark theme, semantics và tự giảm/tắt motion theo cài đặt trợ năng OS.
  - T10 đã cấu hình locale tiếng Việt, Forui và global Material delegates. Chủ dự án xác nhận iOS build thành công ngày 2026-12-30; chưa cung cấp loại build/CI artifact và không thể chạy lại trên máy Windows trong phiên này. T9 hoàn tất theo xác nhận build của chủ dự án; chưa hàm ý QA trực quan iOS hoặc đóng các task QA T6/T7/T12.
- [x] T10 mobile: thay shared widgets/icon trên bảy màn MVP theo từng lát cắt, giữ hành vi và accessibility (AC1-AC6)
  - Shared card/button/loading widgets dùng Forui; icon chrome tập trung qua `AppIcons` với Phosphor; giữ native controls và hành vi màn hình. `flutter_localizations` SDK được chủ dự án duyệt ngày 2026-12-28 để bổ sung Material delegates tiếng Việt.
  - Xác minh: 57/57 Flutter tests pass; analyzer không có errors/warnings (`--no-fatal-infos`, còn 38 info deprecation/style); Android debug build thành công; emulator cold-start Login không còn localization error. Chỉ xem trực tiếp Login trong lượt này; full-flow, đủ bảy màn ở hai theme và motion/performance vẫn pending T12/T7.
- [x] T11 mobile: widget/layout tests cho Forui/Phosphor, theme, state, semantics, text scale, Reduce Motion và constraints (AC2, AC4-AC6)
  - Đã xác minh mapping icon Phosphor, Forui/Material color parity, live-region/header semantics và layout HUD ở 320/900 logical px, light/dark, text scale 1.0/1.8; các test nút/nền hiện có bao phủ Reduce Motion và disabled/loading/action states.
  - Xác minh: `fvm flutter test` đạt 60/60; `fvm flutter analyze --no-fatal-infos` thành công, không có lỗi/cảnh báo (43 info-level deprecation/style).
- [ ] T12 main session: QA emulator đầy đủ, motion/performance và cập nhật T6/T7 theo bằng chứng (AC5-AC8)
  - Đã kiểm tra thêm bản release trên emulator: Status và Quests light/dark, Stories/chi tiết dark; kiểm tra điều hướng Status → Quests và Back để đóng story sheet. Không hoàn tất nhiệm vụ hay xóa dữ liệu tài khoản.
  - Đã xem trực tiếp cả ba bước Onboarding ở hai theme bằng tài khoản QA local thứ hai; không tạo nhân vật/profile. T12 vẫn pending vì video chưa được rà frame-by-frame và không thu được số đo hiệu năng hợp lệ (`gfxinfo` rỗng; `ffprobe`/trình xem video không có trong môi trường).

## Amendment palette xanh và artwork gốc — đã duyệt
- [x] T13 main session: chủ dự án duyệt palette xanh semantic toàn app và minh họa vector gốc bằng Flutter `CustomPainter` cho `Status`, `Quests`, `Stories` (AC1-AC3, AC8)
- [x] T14 mobile: tạo minh họa gốc và làm giàu HUD/visual hierarchy ba màn gameplay, chỉ dùng dữ liệu hiện có, không đổi luồng (AC1-AC4, AC8)
- [x] T15 mobile: widget/layout tests cho light/dark, contrast, semantics, 320px và text scale lớn; test trạng thái đại diện (AC2, AC4-AC6)
- [ ] T16 main session: QA trực quan artwork/palette gameplay trên emulator (AC5-AC8)
  - Đã xem `Status`, `Quests` và `Stories` trên Android emulator với profile QA local ở theme sáng và theme tối; sau khi sửa lỗi tiêu đề archive, `StoriesScreen` không còn giao cắt artwork và test hồi quy ở viewport 360 logical px pass. Ở theme tối, chữ, CTA, card và artwork của ba màn gameplay phân biệt rõ; `SettingsScreen` và `LoginScreen` cũng hiển thị đúng theme tối.
  - Đã xem cả ba bước `OnboardingScreen` ở cả hai theme trên emulator bằng tài khoản QA tổng hợp chỉ trong Supabase local; không thấy lỗi cắt chữ/overflow, và theme tối giữ tương phản rõ cho văn bản, lựa chọn cùng CTA. Chưa gửi tạo nhân vật, không ghi profile.
  - T16 vẫn pending: cần bằng chứng trực quan đầy đủ cho cả bảy màn ở cả hai theme; `AuthCheckScreen` chỉ là màn chuyển tiếp ngắn. T6/T7/T12 vẫn pending.