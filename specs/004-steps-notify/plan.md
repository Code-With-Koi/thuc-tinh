# Plan 004 - Đếm bước và nhắc việc
Trạng thái: Đã duyệt
Phụ thuộc: 001, 002.

## Dữ liệu
- Cài đặt nhắc việc lưu trữ cục bộ (SharedPreferences):
  - `notif_enabled`: boolean (default false)
  - `notif_time`: string (default "08:00"); đọc dự phòng các khóa cũ `notif_hour`/`notif_minute`.
- Đếm bước chân (Health Connect / HealthKit; dữ liệu chỉ hiển thị trên app, không dùng làm bằng chứng XP phía server):
  - Kiểm tra quyền đọc dữ liệu bước chân.
  - Baseline bước chân đầu ngày để tính số bước phát sinh trong ngày (AC2).

## API / Plugin & Thư viện
- `health`: Đọc số bước chân từ thiết bị di động.
- `flutter_local_notifications`: Lên lịch thông báo nhắc việc hàng ngày (AC3).
- `timezone: ^0.9.4` và `flutter_timezone: ^5.1.1`: chuyển giờ đã chọn thành lịch lặp theo timezone hiện tại của thiết bị (AC4); yêu cầu Dart SDK tối thiểu 3.4.

## Màn hình (Mobile App)
- Màn hình Cài đặt & Sức khỏe (`SettingsScreen`):
  - Hiển thị số bước chân hôm nay (nếu được cấp quyền). Nếu từ chối quyền, giải thích `q14` chưa khả dụng khi chưa có xác minh server; không tự khai hoặc trao XP (AC1).
  - Công tắc bật/tắt nhắc việc và chọn giờ nhắc (AC3, AC4).
