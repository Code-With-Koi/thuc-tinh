# Tasks 009 — Đang triển khai theo spec đã duyệt
- [x] T1 main session: chủ dự án duyệt spec/plan theo hướng HUD tinh gọn, amber và vector/native hiện có (AC1-AC8)
- [x] T2 mobile: định nghĩa/tái sử dụng visual tokens và shared HUD components, giữ theme/accessibility (AC1-AC2, AC5)
- [x] T3 mobile: làm mới AuthCheck, Login, Onboarding và Status mà không đổi luồng (AC1, AC3-AC5)
- [x] T4 mobile: làm mới Quests, Stories và Settings, giữ nghiệp vụ/trạng thái (AC1, AC3-AC5)
- [x] T5 mobile: widget/layout tests cho themes, states, semantics, Reduce Motion và constraints (AC2, AC4-AC6)
- [x] T6 qa-safety: đối chiếu tiêu chí dễ đọc, áp lực hành vi, riêng tư và invariants; chỉ báo lỗi (AC2-AC5)
  - Audit `content/quests.json` (60 nhiệm vụ) và `content/stories.json` (5 phân đoạn): không thấy yêu cầu nhịn ăn, mất ngủ, tập quá sức một cách minh nhiên, thử thách mạo hiểm hoặc hành vi phạm pháp. `q44`/`q54` nhắc xem số dư/tài sản cá nhân; hiện là nhiệm vụ tự làm, không có trường nhập dữ liệu tài chính trong luồng quest.
  - Finding cá nhân hóa/an toàn: onboarding nói lựa chọn khảo sát giúp gợi ý nhiệm vụ, nhưng RPC hiệu lực `get_daily_quests` chỉ đọc `class` để ưu tiên chỉ số rồi chọn ngẫu nhiên; `survey_goal`, `survey_free_minutes` và `survey_activity_level` được lưu nhưng không dùng để lọc. Vì vậy thời lượng/độ phù hợp hoạt động không được ràng buộc theo câu trả lời khảo sát.
  - Finding riêng tư: `login_screen.dart`, `onboarding_screen.dart`, `quests_screen.dart` (tải và hoàn thành), `stories_screen.dart`, `status_screen.dart` và `settings_screen.dart` đưa exception hoặc `toString()` trực tiếp vào lỗi UI; có thể lộ chi tiết provider/backend/platform. Không sửa code sản phẩm; các finding vẫn cần xử lý riêng.
- [ ] T7 main session: chạy test/analyzer/build, kiểm tra trực quan toàn bộ màn hình và cập nhật QA có giới hạn rõ (AC5-AC8)
  - Xác minh lại ngày 2026-12-31: `fvm flutter test` đạt 97/97; `fvm flutter analyze --no-fatal-infos` không có lỗi/warning, còn 13 info-level style/deprecation. Bằng chứng runtime iOS bổ sung được ghi ở T16; T7 vẫn pending do chưa bao phủ trực quan đủ màn/luồng và chưa đo motion/performance.
  - QA trực quan một phần trên Android emulator: Login và Settings đã được xem ở cả hai theme; Status và Quests được kiểm tra light/dark; Stories và chi tiết phân đoạn được xem ở dark mode. Đã xác nhận cold-start signed-out tự chuyển sang Login, tài khoản test tới Status, Status mở Quests và Back đóng story sheet.
  - Đã xem trực tiếp cả ba bước của `OnboardingScreen` ở theme sáng và tối trên emulator bằng tài khoản QA tổng hợp local; chữ, lựa chọn, thẻ lớp và CTA rõ, không thấy cắt nội dung/overflow. Chưa tạo nhân vật hoặc ghi profile.
  - Chưa đạt AC7: `AuthCheckScreen` chỉ xuất hiện thoáng qua khi cold-start, nên chưa có bằng chứng trực tiếp đầy đủ cho cả bảy màn ở cả hai theme. Video motion đã ghi nhưng chưa thể xem/soi frame trong môi trường này; chưa đo được 60 fps. Giữ T7 pending.

## Amendment Forui/Phosphor — đã duyệt
- [x] T8 main session: chủ dự án duyệt đổi component/icon system và nâng Flutter/Dart baseline tương thích (AC1-AC8)
- [x] T9 mobile: xác minh Flutter/Dart baseline tương thích Forui, package lock và Android/iOS build (AC5-AC8)
  - Đã xác minh cục bộ: FVM Flutter 3.50.4/Dart 3.14.4; `forui` 0.28.1 và `phosphor_icons` 3.0.1 đã khóa; Android debug build đạt với AGP 9.3.1, Gradle 9.5.0 và KGP 2.4.20. Forui hỗ trợ locale Flutter (có `vi`), light/dark theme, semantics và tự giảm/tắt motion theo cài đặt trợ năng OS.
  - T10 đã cấu hình locale tiếng Việt, Forui và global Material delegates. Chủ dự án xác nhận iOS build thành công ngày 2026-12-30; chưa cung cấp loại build/CI artifact và không thể chạy lại trên máy Windows trong phiên này. T9 hoàn tất theo xác nhận build của chủ dự án; chưa hàm ý QA trực quan iOS hoặc đóng các task T7/T12.
- [x] T10 mobile: thay shared widgets/icon trên bảy màn MVP theo từng lát cắt, giữ hành vi và accessibility (AC1-AC6)
  - Shared card/button/loading widgets dùng Forui; icon chrome tập trung qua `AppIcons` với Phosphor; giữ native controls và hành vi màn hình. `flutter_localizations` SDK được chủ dự án duyệt ngày 2026-12-28 để bổ sung Material delegates tiếng Việt.
  - Xác minh: 57/57 Flutter tests pass; analyzer không có errors/warnings (`--no-fatal-infos`, còn 38 info deprecation/style); Android debug build thành công; emulator cold-start Login không còn localization error. Chỉ xem trực tiếp Login trong lượt này; full-flow, đủ bảy màn ở hai theme và motion/performance vẫn pending T12/T7.
- [x] T11 mobile: widget/layout tests cho Forui/Phosphor, theme, state, semantics, text scale, Reduce Motion và constraints (AC2, AC4-AC6)
  - Đã xác minh mapping icon Phosphor, Forui/Material color parity, live-region/header semantics và layout HUD ở 320/900 logical px, light/dark, text scale 1.0/1.8; các test nút/nền hiện có bao phủ Reduce Motion và disabled/loading/action states.
  - Xác minh: `fvm flutter test` đạt 60/60; `fvm flutter analyze --no-fatal-infos` thành công, không có lỗi/cảnh báo (43 info-level deprecation/style).
- [ ] T12 main session: QA emulator đầy đủ, motion/performance và cập nhật T7 theo bằng chứng (AC5-AC8)
  - Đã kiểm tra thêm bản release trên emulator: Status và Quests light/dark, Stories/chi tiết dark; kiểm tra điều hướng Status → Quests và Back để đóng story sheet. Không hoàn tất nhiệm vụ hay xóa dữ liệu tài khoản.
  - Đã xem trực tiếp cả ba bước Onboarding ở hai theme bằng tài khoản QA local thứ hai; không tạo nhân vật/profile. Xác minh lại ngày 2026-12-31: full Flutter suite đạt 97/97 và analyzer không có lỗi/warning (13 info-level style/deprecation). T12 vẫn pending vì video chưa được rà frame-by-frame và không thu được số đo hiệu năng hợp lệ (`gfxinfo` rỗng; `ffprobe`/trình xem video không có trong môi trường).

## Amendment palette xanh và artwork gốc — đã duyệt
- [x] T13 main session: chủ dự án duyệt palette xanh semantic toàn app và minh họa vector gốc bằng Flutter `CustomPainter` cho `Status`, `Quests`, `Stories` (AC1-AC3, AC8)
- [x] T14 mobile: tạo minh họa gốc và làm giàu HUD/visual hierarchy ba màn gameplay, chỉ dùng dữ liệu hiện có, không đổi luồng (AC1-AC4, AC8)
- [x] T15 mobile: widget/layout tests cho light/dark, contrast, semantics, 320px và text scale lớn; test trạng thái đại diện (AC2, AC4-AC6)
- [ ] T16 main session: QA trực quan artwork/palette gameplay trên emulator (AC5-AC8)
  - Đã xem `Status`, `Quests` và `Stories` trên Android emulator với profile QA local ở theme sáng và theme tối; sau khi sửa lỗi tiêu đề archive, `StoriesScreen` không còn giao cắt artwork và test hồi quy ở viewport 360 logical px pass. Ở theme tối, chữ, CTA, card và artwork của ba màn gameplay phân biệt rõ; `SettingsScreen` và `LoginScreen` cũng hiển thị đúng theme tối.
  - Đã xem cả ba bước `OnboardingScreen` ở cả hai theme trên emulator bằng tài khoản QA tổng hợp chỉ trong Supabase local; không thấy lỗi cắt chữ/overflow, và theme tối giữ tương phản rõ cho văn bản, lựa chọn cùng CTA. Chưa gửi tạo nhân vật, không ghi profile.
  - QA iOS tiếp nối 2026-12-31 trên iPhone 17 Pro: `Status`, `Quests`, `Stories` và `Settings` được xem ở light/dark. Không thấy clipping rõ; `Quests`/`Stories` tiếp tục cuộn bên dưới viewport, Settings giữ nguyên trạng thái thiếu quyền sức khỏe và nhắc việc tắt. Không ghi dữ liệu. T16 vẫn pending vì lượt này chưa bao phủ đủ bảy màn/luồng và chưa rà motion frame-by-frame hoặc đo hiệu năng.
  - T16 vẫn pending: cần bằng chứng trực quan đầy đủ cho cả bảy màn ở cả hai theme; `AuthCheckScreen` chỉ là màn chuyển tiếp ngắn. T6 audit safety đã hoàn tất với findings còn mở; T7/T12 vẫn pending.
  - QA bổ sung 2027-01-01 sau khi cài profile APK trên `vivo V23e`: xem light-theme `Status`, `Quests`, `Stories`, `Settings`, guild overview và Ranking mặc định; không thấy clipping/chồng lấn rõ và không ghi gameplay. `T19` được kiểm tra một phần qua Status/Settings, nhưng chưa rà sao băng frame-by-frame. Ba profile pacing runs đều vượt `1%`; chưa có release A/B 30 phút hoặc thermal sampling liên tục, nên T19 tiếp tục pending.

## Amendment Status/Settings và motion ambient — đã duyệt 2026-12-31
- [x] T17 mobile: làm mới Status/Settings theo hierarchy xanh công nghệ, viền liên tục, spacing rõ; đặt xóa tài khoản trong Settings, thêm entry unavailable cho nội dung website, loại nét trang trí dư (AC1-AC5, AC8).
- [x] T18 mobile: widget/layout tests cho light/dark, 320px, text scale, semantics, điều hướng xóa và trạng thái unavailable; `fvm flutter test` đạt 107/107. Giữ `T7`, `T12`, `T16` pending đến khi QA tương ứng đủ (AC4-AC7).
- [ ] T19 main session: QA trực quan Status/Settings và motion sau khi triển khai; không đóng task QA rộng hơn nếu chưa đủ bằng chứng theo AC (AC5-AC8).
  - Tối ưu motion tiếp nối 2027-01-01: CTA dùng painter nghe controller trực tiếp và cache hình học; nền chỉ chạy painter meteor trong khoảng bay một giây, cách nhau `9,6 giây`, giữ marker tĩnh cùng Reduce Motion/lifecycle/TickerMode. Focused painter tests đạt `14/14`, full Flutter suite `110/110`, analyzer không có error/warning (12 info-level), profile APK local build thành công; T19 vẫn pending vì chưa có visual/profile evidence hợp lệ sau thay đổi, V23e đang sạc từ `9%`.

## Amendment nhận diện, icon và câu chữ — đã duyệt 2027-01-02
- [x] T20 main session: cập nhật spec/plan/tasks cho 13 màn Flutter hiện có; giữ màu, luồng, dữ liệu và giới hạn dependency/motion (AC9-AC12).
- [x] T21 mobile: thay artwork launcher Flutter bằng nhận diện gốc Thức Tỉnh trên Android/iOS và thống nhất glyph Phosphor đậm theo ngữ nghĩa trên các màn hiện có (AC9-AC10).
- [x] T22 mobile: biên tập câu chữ UI bang hội/xếp hạng sang tiếng Việt đơn giản, rõ; giữ chính xác disclosure biệt danh và quyền riêng tư theo `010`/`011` (AC11).
- [x] T23 mobile: thêm regression tests cho 20 kích thước artwork/glyph, câu chữ disclosure, theme, semantics và layout hẹp/cỡ chữ lớn (AC10-AC12).
- [x] T24 main session: chạy test/analyzer/Android build, xác minh trực quan trên emulator ở hai theme và ghi rõ giới hạn QA còn lại (AC12).
  - QA 2027-01-02: `fvm flutter test` đạt 130/130; analyzer không có error/warning, còn 12 info-level; debug APK build/install đạt. Xem launcher Android và `Status` ở light/dark trên emulator API 37; không thấy clipping ở trạng thái đã chụp. Chưa xem trực quan toàn bộ 13 màn, chưa quay/chà frame-by-frame hoặc đo release performance; iOS runtime chưa kiểm tra trên Windows. Không thay trạng thái pending của `009 T19`/QA motion.