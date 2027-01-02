# 008 - Viền chuyển động cho CTA chính
Trạng thái: Đã duyệt

## Mục tiêu
Làm rõ CTA chính bằng một vệt xanh primary chuyển động nhẹ quanh viền, nhất quán với palette xanh semantic và không làm gián đoạn thao tác.

## Câu chuyện người dùng
- Là người chơi, tôi muốn nhận ra hành động tiếp theo quan trọng trên các màn hình chính mà không phải tìm giữa nhiều nút.
- Là người dùng bật Reduce Motion, tôi vẫn muốn nhận diện CTA chính mà không bị buộc xem chuyển động.

## Phạm vi
- Chỉ áp dụng cho CTA chính đang dùng `AppPrimaryButton` tại `LoginScreen`, `OnboardingScreen` và CTA mở danh sách nhiệm vụ tại `StatusScreen`.
- Nút retry dùng chung, nút hoàn thành nhiệm vụ, gửi đáp án quiz, nút phụ và nút xác nhận/hủy không thuộc phạm vi.
- Chỉ thêm nhấn mạnh thị giác; giữ nguyên nhãn, callback, trạng thái, layout và điều hướng.

## Quy tắc
1. Đây là ngoại lệ hẹp, được duyệt riêng, cho quy tắc không hiệu ứng trang trí ở spec `005`; không mở rộng sang CTA hoặc màn hình khác.
2. Dùng một vệt xanh primary theo theme chạy chậm quanh đường viền có cùng hình dạng với nút; không thêm ánh sáng/glow, không đổi kích thước, vị trí hoặc màu nền nút.
3. Chuyển động chỉ chạy khi CTA khả dụng, màn hình/app active, `TickerMode` bật và Reduce Motion tắt. Khi nút disabled/loading hoặc Reduce Motion bật, hiển thị viền tĩnh tương đương.
4. Lấy màu từ theme/tokens hiện có; không làm giảm tương phản chữ, trạng thái focus hoặc biểu thị khả dụng chỉ bằng animation/màu.
5. Giữ semantics, vùng chạm tối thiểu 48 logical pixels và phản hồi nhấn Material; viền không nhận pointer/gesture.
6. Không thêm dependency, asset mạng, API/schema, logic nghiệp vụ hoặc hiệu ứng lên nền.

## Tiêu chí chấp nhận
- **AC1:** Vệt viền chỉ hiển thị trên CTA chính ở Login, Onboarding và Status; mọi nút khác, bao gồm retry, completion, quiz, phụ và xác nhận/hủy, giữ nguyên.
- **AC2:** Chuyển động nhẹ, không đổi layout/hit target, không cản trở tương tác, focus, semantics hay hiệu ứng nhấn Material.
- **AC3:** Khi Reduce Motion bật, app/màn hình không active, `TickerMode` tắt hoặc CTA disabled/loading, animation dừng và CTA vẫn có viền tĩnh dễ nhận diện.
- **AC4:** Theme sáng/tối, cỡ chữ lớn và màn hình rộng 320 logical px vẫn hiển thị đúng; chữ đạt tương phản tối thiểu 4.5:1, viền/trạng thái cần nhận biết đạt 3:1.
- **AC5:** Widget tests xác nhận phạm vi bật/tắt, theme, Reduce Motion, trạng thái loading/disabled, semantics, kích thước và không có layout exception.
- **AC6:** Chạy app trên Android emulator/thiết bị để xem chuyển động thật, cả hai theme; kiểm tra CTA không gây nhấp nháy, rối mắt hay cảm giác thúc ép.
- **AC7:** Không thay API/schema/nghiệp vụ, không thêm dependency và không sửa ngoài `apps/mobile/` ngoại trừ spec/tasks/mục lục do phiên chính quản lý.

## Ngoài phạm vi
- Thay đổi thiết kế hoặc thứ bậc các nút ngoài ba CTA đã nêu.
- Chuyển động liên tục trên mọi `AppPrimaryButton`, nút nhiệm vụ, nút quiz hoặc trạng thái retry.
- Glow, nhấp nháy nhanh, âm thanh/rung, hoặc thay đổi palette ngoài amendment xanh đã duyệt.

## Câu hỏi còn mở
- Không có trong bản Nháp; nội dung chỉ được triển khai sau khi spec và plan được người chủ dự án duyệt.

## Amendment đã duyệt — màu CTA xanh dương
- Vệt nhấn CTA kế thừa màu primary xanh từ theme semantic mới thay cho amber; giữ nguyên phạm vi ba CTA, timing, Reduce Motion, lifecycle và behavior.