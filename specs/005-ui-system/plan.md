# Plan 005 - Hệ thống giao diện và tài nguyên dùng chung
Trạng thái: Đã duyệt
Phụ thuộc: `001`–`004` đã duyệt; giữ hành vi theo spec tương ứng.

## Kiến trúc tài nguyên
- `app/lib/ui/core/theme/`: palette semantic, tokens hình dạng/khoảng cách và `ThemeData` sáng/tối.
- `app/lib/ui/core/widgets/`: thành phần dùng chung như card, nút, tiêu đề mục, badge chỉ số/thưởng và hiển thị loading/empty/error.
- `app/lib/ui/core/extensions/`: extension `BuildContext` chỉ cho thao tác theme/layout được dùng lặp lại thực tế.
- `app/lib/ui/core/utils/`: breakpoint và helper layout thuần, không chứa nghiệp vụ.
- Giữ models/services hiện tại; màn hình truyền dữ liệu và callback vào widgets, không gọi service từ widgets dùng chung.
- Riêng nhắc việc theo AC4 của `004`, thêm `timezone: ^0.9.4` và `flutter_timezone: ^5.1.1` (đã được người chủ dự án cho phép), nâng min Dart SDK lên `3.4.0`, khởi tạo notification plugin song song sau `runApp` để lỗi plugin không chặn khởi động, và lập lịch theo giờ địa phương; không thêm package khác.

## Màn hình
1. `AuthCheckScreen`: trạng thái khởi tạo gọn, không nháy màn hình đăng nhập trước khi biết session.
2. `LoginScreen`: checkbox tuổi 16+, email/OTP, loading và lỗi inline; giữ nguyên điều kiện gửi OTP.
3. `OnboardingScreen`: bước/progress rõ ràng, nhóm lựa chọn co giãn theo constraints, lỗi trường nhập và CTA dễ tiếp cận.
4. `StatusScreen`: cấp/XP/chỉ số, điều hướng tới nhiệm vụ/truyện/cài đặt, xác nhận thao tác xóa tài khoản.
5. `QuestsScreen`: danh sách nhiệm vụ, hoàn thành/đã xong, loading/error/retry và empty state.
6. `SettingsScreen`: bước chân/quyền và nhắc việc; hỗ trợ chọn giờ, hiển thị giờ đã lưu, lập/hủy tối đa một lịch nhắc mỗi ngày theo AC4 của `004`.
7. `StoriesScreen`: chuyển sang shared UI, không đổi điều kiện khóa/mở hoặc nội dung theo `003`.

## Kiểm thử và xác minh
- Thêm widget tests cho tokens/themes và widgets dùng chung; thêm layout tests cho nội dung dài, theme sáng/tối và cỡ chữ lớn.
- Chạy `flutter test` và `flutter analyze` trong `app/`; xử lý các lỗi do thay đổi gây ra, không bỏ qua hoặc làm yếu test.
- Chạy app trên emulator/thiết bị, kiểm tra safe area, bàn phím, back/navigation, trạng thái rỗng/lỗi và theme; lưu bằng chứng theo quy trình dự án.
- Không đổi API/schema; chỉ thêm `timezone` và `flutter_timezone` cùng nâng min Dart SDK theo phê duyệt AC4, dependency khác phải dừng và xin duyệt.

## Hạn chế đã biết
- Appllama MCP không khả dụng trong môi trường hiện tại; không thể thực hiện bước nghiên cứu 10+ màn hình tham khảo của skill. Không sao chép kết quả UI-UX Pro Max không liên quan mobile app.
- AC1 của `004` về fallback nhiệm vụ đi bộ khi không có quyền vẫn là khoảng trống nghiệp vụ; không tự đổi backend hoặc hợp đồng API trong feature giao diện.

## Amendment đã duyệt — palette xanh dương toàn app
- Áp dụng swatch sáng/tối đã ghi trong `spec.md` qua semantic `ColorScheme`; màu thương hiệu amber/brown được gỡ khỏi CTA và readout, màu semantic lỗi/thành công giữ nguyên.
- Kiểm tra contrast của chữ, CTA, viền và trạng thái trên cả hai theme; không thêm dependency hoặc thay reminder/service/API.