# Plan 005 - Hệ thống giao diện và tài nguyên dùng chung
Trạng thái: Đã duyệt
Phụ thuộc: `001`–`004` đã duyệt; giữ hành vi theo spec tương ứng.

## Kiến trúc tài nguyên
- `apps/mobile/lib/ui/core/theme/`: palette semantic, tokens hình dạng/khoảng cách và `ThemeData` sáng/tối.
- `apps/mobile/lib/ui/core/widgets/`: thành phần dùng chung như card, nút, tiêu đề mục, badge chỉ số/thưởng và hiển thị loading/empty/error.
- `apps/mobile/lib/ui/core/extensions/`: extension `BuildContext` chỉ cho thao tác theme/layout được dùng lặp lại thực tế.
- `apps/mobile/lib/ui/core/utils/`: breakpoint và helper layout thuần, không chứa nghiệp vụ.
- Giữ models/services hiện tại; màn hình truyền dữ liệu và callback vào widgets, không gọi service từ widgets dùng chung.
- Riêng nhắc việc theo AC4 của `004`, thêm `timezone: ^0.9.4` và `flutter_timezone: ^5.1.1` (đã được người chủ dự án cho phép), nâng min Dart SDK lên `3.4.0`, khởi tạo notification plugin song song sau `runApp` để lỗi plugin không chặn khởi động, và lập lịch theo giờ địa phương; không thêm package khác.

## Màn hình
1. `AuthCheckScreen`: trạng thái khởi tạo gọn, không nháy màn hình đăng nhập trước khi biết session.
2. `LoginScreen`: checkbox tuổi 16+, email/OTP, loading và lỗi inline; giữ nguyên điều kiện gửi OTP.
3. `OnboardingScreen`: bước/progress rõ ràng, nhóm lựa chọn co giãn theo constraints, lỗi trường nhập và CTA dễ tiếp cận.
4. `StatusScreen`: bảng cấp/XP/chỉ số và thông tin nhân vật rõ ràng; điều hướng tới nhiệm vụ/truyện/cài đặt. Xóa tài khoản được đặt trong `SettingsScreen` theo `001`.
5. `QuestsScreen`: danh sách nhiệm vụ, hoàn thành/đã xong, loading/error/retry và empty state.
6. `SettingsScreen`: bước chân/quyền và nhắc việc; hỗ trợ chọn giờ, hiển thị giờ đã lưu, lập/hủy tối đa một lịch nhắc mỗi ngày theo AC4 của `004`; khu vực tài khoản chứa điểm vào xóa, còn các mục thông tin/chính sách/FAQ tạm unavailable.
7. `StoriesScreen`: chuyển sang shared UI, không đổi điều kiện khóa/mở hoặc nội dung theo `003`.

## Kiểm thử và xác minh
- Thêm widget tests cho tokens/themes và widgets dùng chung; thêm layout tests cho nội dung dài, theme sáng/tối và cỡ chữ lớn.
- Chạy `flutter test` và `flutter analyze` trong `apps/mobile/`; xử lý các lỗi do thay đổi gây ra, không bỏ qua hoặc làm yếu test.
- Chạy app trên emulator/thiết bị, kiểm tra safe area, bàn phím, back/navigation, trạng thái rỗng/lỗi và theme; lưu bằng chứng theo quy trình dự án.
- Không đổi API/schema từ phần UI dùng chung; ngoại lệ API nickname chỉ theo amendment `010`/`011` đã duyệt. Chỉ thêm `timezone`/`flutter_timezone` cùng nâng min Dart SDK theo phê duyệt AC4; WebView và dependency liên quan hoãn tới khi URL app-specific tồn tại.

## Hạn chế đã biết
- Appllama MCP không khả dụng trong môi trường hiện tại; không thể thực hiện bước nghiên cứu 10+ màn hình tham khảo của skill. Không sao chép kết quả UI-UX Pro Max không liên quan mobile app.
- AC1 của `004` về fallback nhiệm vụ đi bộ khi không có quyền vẫn là khoảng trống nghiệp vụ; không tự đổi backend hoặc hợp đồng API trong feature giao diện.

## Amendment đã duyệt — Status/Settings và website nội dung chưa sẵn sàng
- Làm mới hierarchy của Status/Settings với viền card liên tục và spacing/padding phân cấp; giữ palette, tokens semantic, accessibility, responsive behavior và dữ liệu hiện có.
- Đặt luồng xóa tài khoản ở Settings nhưng giữ dialog, RPC `delete_user_account()` và logout behavior.
- Thêm bốn entry app info/policy/rights-and-obligations/FAQ dưới dạng unavailable cho tới khi có URL app-specific; không tải root portfolio `https://huynhvanhuuan.id.vn`.
- WebView package được hoãn; chỉ tích hợp sau khi các route app-specific tồn tại và URL được kiểm tra.

## Amendment đã duyệt — palette xanh dương toàn app
- Áp dụng swatch sáng/tối đã ghi trong `spec.md` qua semantic `ColorScheme`; màu thương hiệu amber/brown được gỡ khỏi CTA và readout, màu semantic lỗi/thành công giữ nguyên.
- Kiểm tra contrast của chữ, CTA, viền và trạng thái trên cả hai theme; không thêm dependency hoặc thay reminder/service/API.