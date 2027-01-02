# Plan 009 - Làm mới giao diện khoa học viễn tưởng
Trạng thái: Đã duyệt
Phụ thuộc: `005`, `007`, `008` và hợp đồng hành vi `001`–`006`; không thay thế QA còn pending của các spec đó.

## Hướng triển khai
- Đối chiếu component/theme với AC `005`; dùng palette xanh semantic đã duyệt, Forui/Phosphor và tokens hiện có.
- Xác định ngôn ngữ thị giác cụ thể cho HUD, card, trạng thái tiến trình và nhãn kỹ thuật; dùng các surface/color semantic sẵn có, tránh lạm dụng glass/gradient/glow.
- Tạo hoặc mở rộng shared widgets trong `apps/mobile/lib/ui/core/` chỉ khi nhiều màn hình cùng cần; widget nhận dữ liệu/callback, không gọi service.
- Áp dụng theo nhóm: AuthCheck/Login/Onboarding; Status; Quests; Stories; Settings. Giữ điều hướng/service/dữ liệu ngoại trừ vị trí xóa theo `001`, permission refresh theo `004`, và nickname từ RPC theo contract `010`/`011`.
- Kiểm tra riêng layout rộng/hẹp, chữ dài, bàn phím, trạng thái loading/error/empty, hai theme và Reduce Motion.

## Kiểm thử và xác minh
- Widget tests cho component mới, light/dark, semantics, trạng thái và Reduce Motion.
- Layout tests ở 320 logical px, text scale lớn và breakpoint màn hình rộng; sửa lỗi constraints theo workflow Flutter.
- Chạy Flutter tests, analyzer file liên quan và Android debug build trong `apps/mobile/`.
- Xem toàn bộ màn hình trên Android emulator/thiết bị ở hai theme; ghi lại phần chưa kiểm tra motion/performance trên thiết bị mục tiêu.
- Appllama MCP hiện không khả dụng; không tuyên bố đã nghiên cứu ứng dụng tham khảo. Không dùng tài liệu tham khảo ngoài mobile làm căn cứ thiết kế.

## Điều kiện nghiệm thu
- Baseline `009` và amendment Forui/Phosphor đã được duyệt; package/SDK chính xác chỉ được cập nhật sau bước xác minh T9. Ngoại lệ `flutter_localizations` SDK cho delegate Material tiếng Việt được chủ dự án duyệt ngày 2026-12-28.
- Không thay API/schema, thêm dependency ngoài phạm vi amendment hoặc mở rộng animation nếu chưa có phê duyệt cụ thể. Motion mới chỉ là các vệt sao băng được duyệt riêng trong `007`; nickname chỉ theo contract `010`/`011`.
- Không đánh dấu 009 hoàn tất nếu thiếu kiểm thử và kiểm tra trực quan theo AC.

## Amendment đã duyệt
- T9 phải xác minh phiên bản Forui/`phosphor_icons`, Flutter/Dart baseline tối thiểu `3.50`, package lock và tương thích Android/iOS, localization tiếng Việt, theme, semantics và Reduce Motion trước khi thay đổi môi trường.
- Chủ dự án duyệt ngày 2026-12-28 dùng `flutter_localizations` SDK để cung cấp Global Material/Widgets/Cupertino delegates cùng Forui cho locale tiếng Việt; không thêm package pub bên ngoài.
- Sau xác minh, thay shared widgets và icon trên bảy màn MVP theo từng lát cắt; giữ native/platform controls, hành vi, nội dung, API/schema và hiệu ứng `007`/`008` đúng phạm vi.
- Chỉ dùng cùng hệ thống cho màn hình `010`–`012` sau khi từng spec chức năng và contract được duyệt riêng.
- Bắt buộc test cửa sổ rộng/hẹp, 320 logical px, text scale lớn, bàn phím, hai theme, Reduce Motion, analyzer, Flutter tests, Android build và QA emulator. Rà tương thích iOS; chỉ chạy iOS build trên macOS/CI phù hợp.

## Amendment đã duyệt — palette xanh và artwork gốc
- Chủ dự án duyệt ngày 2026-12-30 palette xanh dương cho toàn app, cùng minh họa vector gốc bằng Flutter `CustomPainter` chỉ ở `Status`, `Quests` và `Stories`.
- Triển khai minh họa theo dữ liệu/callback hiện có; không thêm asset mạng, font, dependency, animation hoặc thay đổi gameplay/API/schema. Kiểm thử theme, contrast, semantics, 320px/text scale và trạng thái đại diện.

## Amendment đã duyệt — Status/Settings, nickname và motion ambient
- Làm giàu hierarchy của Status/Settings, viền liên tục, spacing rõ; đặt thao tác xóa tài khoản trong Settings theo `001`.
- Thêm bốn entry app info/policy/rights-and-obligations/FAQ tạm unavailable; không mở root portfolio, không dùng WebView/dependency cho tới khi URL app-specific tồn tại.
- Guild/ranking dùng nickname hồ sơ từ response server theo `010`/`011` đã duyệt; UI không tự ghép profile hoặc hiển thị opaque IDs.
- Chỉ thêm meteor motion trong shared background theo chu kỳ/cadence của `007`; không thêm chuyển động khác. Xác minh Reduce Motion, lifecycle, TickerMode và hiệu năng sau thay đổi.

## Amendment đã duyệt — nhận diện, icon và câu chữ mobile (2027-01-02)
1. Rà đủ 13 màn Flutter hiện có, icon glyph được dùng và chuỗi giao diện chứa thuật ngữ kỹ thuật; xác định trạng thái nào cần giữ nguyên và cách diễn đạt disclosure theo `010`/`011`.
2. Tạo biểu tượng Thức Tỉnh nguyên bản theo palette xanh semantic: hình cổng mở và lối đi hướng lên, nét rõ khi thu nhỏ, dùng cùng một nguồn vẽ cho launcher Android/iOS và dấu hiệu thương hiệu trong app. Không dùng artwork/IP bên ngoài hoặc thêm package tạo icon.
3. Rà `AppIcons` và các cách dùng glyph; chọn biểu tượng Phosphor sát nghĩa hơn, thống nhất kích thước/độ đậm theo vai trò, giữ native controls và ngữ nghĩa truy cập.
4. Biên tập chuỗi UI tiếng Việt hướng tới người dùng: dùng câu ngắn, chủ thể rõ, động từ dễ hiểu; chuyển thuật ngữ `active`, `opt-in`, `nickname` sang cách diễn đạt tiếng Việt và giải thích `UTC` khi thật sự cần. Giữ đủ các điều kiện chia sẻ nickname và quyền dừng chia sẻ; không sửa catalog nhiệm vụ/truyện.
5. Thêm regression tests cho launcher mark/glyph và nội dung disclosure; rà layout ở 320 logical px, text scale lớn, theme sáng/tối, semantics và nhãn icon.
6. Chạy Flutter tests, analyzer và Android build; xem app cùng icon launcher trên Android emulator ở light/dark, ghi rõ màn/trạng thái đã kiểm tra và giới hạn còn lại. Không tuyên bố nghiệm thu trực quan khi chỉ có test/code review.