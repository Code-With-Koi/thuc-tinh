# 009 - Làm mới giao diện khoa học viễn tưởng
Trạng thái: Đã duyệt

## Mục tiêu
Làm giao diện Thức Tỉnh có cảm giác như một hệ thống RPG khoa học viễn tưởng được thiết kế có chủ đích, hấp dẫn và nhất quán trên toàn MVP; giữ khả năng đọc, cảm giác native và hành vi đã được duyệt.

## Câu chuyện người dùng
- Là người chơi, tôi muốn Status, Nhiệm vụ và Truyện có cấu trúc như một bảng điều khiển của Hệ thống để thấy rõ tiến trình và hành động tiếp theo.
- Là người dùng, tôi muốn các luồng đăng nhập, khảo sát và cài đặt cùng ngôn ngữ thị giác mà không làm mất tính dễ dùng quen thuộc của ứng dụng di động.
- Là người dùng, tôi cần giao diện vẫn rõ ràng ở theme sáng/tối, cỡ chữ lớn, màn hình hẹp và khi giảm chuyển động.

## Phạm vi
- Bảy màn hình MVP hiện có: `AuthCheckScreen`, `LoginScreen`, `OnboardingScreen`, `StatusScreen`, `QuestsScreen`, `StoriesScreen`, `SettingsScreen`.
- Làm mới phân cấp thông tin, bề mặt, viền, nhãn trạng thái, progress readouts và bố cục của các component; bổ sung shared widgets trong `app/` khi thực sự tái sử dụng được.
- Giữ nguyên theme sáng/tối semantic của `005` theo palette xanh dương đã duyệt; màu ngữ nghĩa lỗi/thành công vẫn độc lập với màu thương hiệu.
- Kế thừa nền ambient từ `007` và hiệu ứng CTA hiện được `008` cho phép; không mở rộng các animation đó sang thành phần khác.
- Chỉ trình bày dữ liệu/callback đang có; giữ nguyên nội dung, điều hướng, xác thực, nhiệm vụ, quy tắc XP/cấp/chỉ số và API.

## Quy tắc
1. Dùng Forui cho widget dùng chung toàn app và `phosphor_icons` làm họ icon; giữ điều khiển hệ điều hành/native ở nơi phù hợp, không dùng emoji làm icon.
2. Ngôn ngữ hình ảnh đề xuất: bảng điều khiển HUD có thứ bậc rõ, đường phân tách/readout tinh gọn, card có vai trò khác nhau; không phủ kính/glow/gradient lên mọi bề mặt và không dùng hiệu ứng làm nền tảng thay cho cấu trúc.
3. Giữ hệ kích thước 4/8 và radius token hiện có; chỉ dùng các dependency đã duyệt. Amendment cho phép artwork gốc đóng gói nội bộ trên `Status`, `Quests` và `Stories`; không thêm font, asset tải mạng hoặc package mới.
4. Chữ và điều khiển đặt trên bề mặt đủ tương phản; chi tiết trang trí không tham gia hit testing/semantics và không mang thông tin thiết yếu.
5. Hỗ trợ `MediaQuery` text scale, semantics, vùng chạm tối thiểu 48 logical pixels, safe area, bàn phím, cuộn và `Reduce Motion`.
6. Các trạng thái loading/error/empty/success tiếp tục dùng nội dung có ích và hành động khôi phục phù hợp; không chỉ làm đẹp happy path.
7. Không đổi schema, RPC/API, dữ liệu cá nhân hoặc ngoài `app/` trừ tài liệu spec/tasks do phiên chính quản lý. Amendment cho phép Forui/`phosphor_icons`, nâng baseline Flutter/Dart tương thích và ngoại lệ `flutter_localizations` SDK được chủ dự án duyệt; không cho phép dependency khác.

## Tiêu chí chấp nhận
- **AC1:** Cả bảy màn hình có ngôn ngữ sci-fi nhất quán, trong đó Status là bảng tiến trình nhân vật, Nhiệm vụ là danh sách hành động rõ ưu tiên, Truyện là kho nội dung theo cấp; ba luồng AuthCheck/Login/Onboarding và Settings vẫn native và dễ hiểu.
- **AC2:** Palette xanh dương semantic nhất quán ở theme sáng/tối; bề mặt, viền và chữ dễ phân biệt, không dùng màu hoặc animation làm dấu hiệu duy nhất.
- **AC3:** Luồng và dữ liệu không đổi so với `001`–`008`; không suy diễn XP, cấp, chỉ số, trạng thái quest, nội dung khóa hoặc unlock ở client.
- **AC4:** Loading, error, empty và success đại diện trên từng màn được thiết kế cùng ngôn ngữ, có thể khôi phục lỗi và không che nội dung/điều khiển.
- **AC5:** Widget/layout tests không ghi nhận overflow/unbounded constraints ở 320 logical px, màn hình rộng và text scale lớn; semantics, focus, bàn phím, safe area và hit targets giữ đạt yêu cầu `005`.
- **AC6:** Widget tests bao phủ theme sáng/tối, trạng thái, `Reduce Motion` và các component mới; analyzer/test liên quan chạy đạt.
- **AC7:** Các màn hình được xem trực tiếp trên Android emulator/thiết bị ở cả hai theme; ghi rõ giới hạn nếu chưa có thể quay full-flow hoặc đo hiệu năng thiết bị thật.
- **AC8:** Chỉ dùng dependency đã được duyệt và artwork gốc nội bộ trong ba màn gameplay; không thêm asset mạng, font, API/schema hoặc chức năng sản phẩm. Không đánh dấu task hoàn tất nếu chưa có kiểm chứng theo AC.

## Ngoài phạm vi
- Bang hội, xếp hạng, nhiệm vụ tự tạo hoặc bất kỳ chức năng ngoài MVP nào; các hướng này có spec riêng `010`–`012`.
- Đổi palette ngoài amendment xanh đã duyệt, font, nội dung nhiệm vụ/truyện, quy tắc gameplay, schema/API hoặc thêm dependencies ngoài các amendment đã duyệt.
- Thêm chuyển động ngoài các ngoại lệ đã duyệt ở `007` và `008`, cảnh 3D, âm thanh hoặc rung.

## Câu hỏi còn mở
- Không còn câu hỏi phạm vi cho bản redesign đã duyệt. Appllama MCP không khả dụng trong phiên nên không thể nghiên cứu màn hình tham khảo trực tiếp; QA pending của `005`/`007` vẫn phải nghiệm thu riêng.

## Amendment đã duyệt
- Áp dụng Forui làm thư viện widget dùng chung và `phosphor_icons` làm họ icon thống nhất trên toàn ứng dụng, gồm các màn MVP và màn tính năng tương lai sau khi từng spec được duyệt.
- Nâng Flutter baseline lên mức tương thích Forui (tối thiểu `3.50`) cùng Dart tương thích. T9 phải xác minh phiên bản package/SDK chính xác, khóa phiên bản và Android/iOS trước khi cài package hoặc sửa cấu hình; môi trường hiện tại vẫn là Flutter `3.44.5`.
- Giữ điều khiển native khi cần và duy trì theme sáng/tối, tiếng Việt, text scale, semantics, vùng chạm, responsive constraints, các trạng thái UI và Reduce Motion theo AC hiện hành.
- Amendment này thay thế các giới hạn Material 3/Material Icons và cấm dependency/SDK change ở Rules 1, 3, 7 và AC8 trong đúng phạm vi nêu trên; không cho phép thay API/schema, nghiệp vụ hoặc thêm package khác.
- Chủ dự án duyệt ngày 2026-12-28 bổ sung package `flutter_localizations` từ Flutter SDK để ghép Material/Widgets/Cupertino delegates với Forui cho locale tiếng Việt; không thêm package pub bên ngoài.
- Chủ dự án duyệt ngày 2026-12-30 chuyển palette thương hiệu toàn app sang xanh dương theo `005`; minh họa vector gốc bằng Flutter `CustomPainter` chỉ áp dụng ở `Status`, `Quests` và `Stories`. Không dùng IP có sẵn, không tải mạng, không thêm font/dependency hoặc animation; dữ liệu, nghiệp vụ và hành vi vẫn theo server/contracts hiện hành.