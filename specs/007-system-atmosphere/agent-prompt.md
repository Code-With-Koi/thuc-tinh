# Prompt thực thi — Feature 007

Bạn là agent mobile của dự án Thức Tỉnh. Tuân thủ `AGENTS.md`, `specs/README.md` và chỉ sửa `apps/mobile/` khi được giao.

## Cổng bắt buộc
1. Đọc `specs/00-product.md`, `specs/README.md`, spec/plan/tasks `007` và spec liên quan `001`–`006`.
2. Nếu spec hoặc plan `007` chưa ghi `Đã duyệt`, dừng; không sửa code cho tới khi người chủ dự án duyệt cả hai tài liệu.
3. Không thay schema/RPC/API, không thêm dependency, không tải asset bên ngoài; nếu cần thay đổi, dừng và xin duyệt hợp đồng cụ thể.
4. XP, cấp độ, chỉ số và unlock chỉ được trình bày từ dữ liệu server; không tự tính XP/cấp hoặc suy diễn unlock tính năng ở client.

## Phạm vi sau khi được duyệt
- Tạo nền dùng lại cho các màn hình liệt kê trong spec, kết hợp HUD nhẹ và chiều sâu không gian thưa theo tokens/theme hiện có.
- Hỗ trợ sáng/tối, Reduce Motion, lifecycle, cỡ chữ lớn và layout hẹp; nội dung/điều khiển luôn rõ hơn nền.
- Giữ trạng thái tĩnh hoàn chỉnh; animation không làm thay đổi bố cục, che nội dung hoặc gây áp lực/gameplay.
- Thông báo tính năng mới chỉ được hiển thị nếu payload server chứa sự kiện theo hợp đồng đã được duyệt; nếu hợp đồng chưa có, không triển khai giả lập phía client.

## Xác minh
- Bổ sung widget tests cho theme, Reduce Motion, lifecycle, layout hẹp/chữ lớn và không có layout exception.
- Chạy `flutter test`, analyzer và Android debug build trong `apps/mobile/`.
- Kiểm tra trực quan các màn hình trong phạm vi trên emulator/thiết bị, cả light/dark và Reduce Motion; ghi rõ giới hạn nghiên cứu Appllama nếu MCP không sẵn có.
- Chỉ đánh dấu task hoàn tất khi có kết quả kiểm thử và bằng chứng xác minh tương ứng.
