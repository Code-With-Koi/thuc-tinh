# Plan 008 - Viền chuyển động cho CTA chính
Trạng thái: Đã duyệt
Phụ thuộc: `005` và `007` đã duyệt; bản này chỉ đề xuất ngoại lệ hẹp cho quy tắc cấm trang trí ở `005`.

## Hướng triển khai
- Mở rộng `AppPrimaryButton` bằng lựa chọn opt-in; giữ mặc định không animation để nút retry và các nơi dùng khác không đổi.
- Bật lựa chọn này đúng tại CTA chính trong `LoginScreen`, `OnboardingScreen` và CTA mở danh sách nhiệm vụ trong `StatusScreen`.
- Dùng Flutter hiện có để vẽ vệt màu primary xanh theo theme trên viền ngoài theo shape của FilledButton; painter/lớp hiệu ứng không tham gia hit testing hoặc semantics.
- Tích hợp `MediaQuery` Reduce Motion, lifecycle app và `TickerMode`; dừng ticker khi Reduce Motion, app/màn hình không active hoặc nút disabled/loading. Trạng thái không chuyển động giữ viền tĩnh.
- Giữ callback, loading, điều hướng, API/schema và dependencies; CTA dùng palette xanh semantic đã duyệt trong `005`.

## Kiểm thử và xác minh
- Widget tests cho ba CTA được bật; retry và các nút ngoài phạm vi không animation.
- Kiểm tra Reduce Motion, lifecycle/TickerMode, disabled/loading, light/dark, semantics, 320 logical px và text scale lớn.
- Chạy test liên quan, `flutter analyze` cho file đổi và Android debug build trong `apps/mobile/`.
- Xác minh trực quan chuyển động trên emulator ở hai theme; kiểm tra nhịp chậm, độ tương phản, focus/press feedback và không layout shift. Ghi rõ nếu không thể quay/đo hiệu năng thiết bị thật.

## Điều kiện nghiệm thu
- Không chuyển trạng thái spec/plan sang `Đã duyệt` hoặc đánh dấu task triển khai hoàn tất nếu chưa có người chủ dự án duyệt.
- Không mở rộng phạm vi ba CTA, thêm dependency hay thay đổi API/schema khi chưa có phê duyệt cụ thể.

## Amendment đã duyệt — màu CTA xanh dương
- Vệt CTA lấy primary blue từ semantic `ColorScheme`; không còn hardcode màu amber và không mở rộng sang nút khác.