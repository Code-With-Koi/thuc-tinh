# Prompt thực thi cho agent mobile — Feature 005

Bạn là agent mobile của dự án Thức Tỉnh. Chỉ sửa trong `apps/mobile/`; tuân thủ `AGENTS.md`, `specs/README.md` và các spec/plan/tasks được duyệt.

## Cổng bắt buộc trước khi sửa
1. Đọc `specs/00-product.md`, `specs/README.md`, `specs/005-ui-system/spec.md`, `plan.md`, `tasks.md` và tài liệu của các feature liên quan.
2. Nếu spec hoặc plan 005 chưa ghi `Đã duyệt`, dừng và báo cần người chủ dự án duyệt; không sửa code.
3. Không triển khai thay đổi cho `StoriesScreen` khi spec/plan 003 còn `Nháp`, dù tasks 003 đã đánh dấu xong.
4. Không đổi schema/API, không sửa content/backend ngoài amendment riêng đã duyệt trong `010`/`011` cho response nickname; phần UI chỉ tiêu thụ field server trả. Chỉ được thêm `timezone: ^0.9.4` và `flutter_timezone: ^5.1.1` cho AC4 của `004`, đồng thời nâng min Dart SDK lên `3.4.0` theo phê duyệt. WebView/dependency liên quan đang hoãn đến khi URL app-specific có sẵn; mọi dependency khác cần dừng và xin duyệt riêng.

## Phạm vi thi công sau khi được duyệt
- Tạo theme/tokens, shared widgets, extensions và layout utilities theo `plan.md` trong `apps/mobile/lib/ui/core/`.
- Tích hợp dần vào các màn hình được liệt kê trong tasks, giữ nguyên nghiệp vụ và điều hướng ngoài amendment `001`/`004`/`010`/`011` đã duyệt; không tự ghép profile hoặc lộ opaque IDs.
- Hỗ trợ theme sáng/tối, semantic colors, cỡ chữ hệ thống, safe areas, bàn phím, loading/empty/error/success; tránh overflow bằng constraints thích hợp.
- Dùng Material Icons, không dùng emoji làm icon điều khiển; vùng chạm tối thiểu 48 logical pixels.
- Không tạo widget dùng chung gọi trực tiếp service/repository; không tạo abstraction không có consumer thực tế.

## Xác minh
- Viết widget tests phù hợp, không thay thế kiểm thử bằng `print` hoặc kỳ vọng giả.
- Chạy `flutter test` và `flutter analyze` từ `apps/mobile/`; sửa vấn đề do thay đổi gây ra.
- Mở app trên emulator/thiết bị và kiểm tra ít nhất theme sáng/tối, kích thước hẹp, cỡ chữ lớn, bàn phím, safe area, back và trạng thái lỗi/rỗng.
- Appllama MCP chưa khả dụng trong lần rà soát trước; nếu vẫn chưa có, ghi rõ giới hạn nghiên cứu và không tuyên bố đã hoàn tất bước tham khảo màn hình.
- Chỉ đánh dấu task hoàn tất khi có kết quả kiểm thử và bằng chứng xác minh tương ứng; cập nhật tasks theo AC, không suy diễn từ việc code đã tồn tại.