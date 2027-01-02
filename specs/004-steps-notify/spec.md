# 004 - Đếm bước và nhắc việc
Trạng thái: Đã duyệt
## Quy tắc
- Đọc số bước qua Health Connect / HealthKit, chỉ khi được cấp quyền.
- Tối đa 1 nhắc việc mỗi ngày, người dùng chọn giờ và tắt được.
## Tiêu chí chấp nhận
- AC1: Từ chối/không có quyền sức khỏe thì app vẫn dùng được; quest đi bộ `q14` không được giao/hoàn thành cho đến khi có nguồn xác minh được server duyệt. Không có fallback tự khai cho `q14`.
- AC2: Chỉ tính số bước phát sinh trong ngày.
- AC3: Tắt nhắc việc thì không nhận thông báo.
- AC4: Người dùng chọn giờ nhắc; giờ được lưu trên thiết bị và có tối đa một thông báo lặp mỗi ngày tại giờ địa phương đã chọn. Tắt nhắc việc phải hủy lịch đang chờ; lựa chọn được giữ sau khi khởi động lại ứng dụng.
- AC5: Trên Android, kiểm tra Health Connect availability trước khi xin `ACTIVITY_RECOGNITION`; nếu provider thiếu/cần cập nhật, giải thích rõ và chỉ mở cài đặt khi người dùng chạm CTA, không hiện prompt runtime quyền vô ích. Sau khi luồng cấp quyền/cài đặt kết thúc hoặc app quay lại foreground từ system settings, Settings đọc lại trạng thái provider, quyền và số bước; phân biệt provider unavailable, permission denied, read error và granted. Không có quyền/provider hoặc lỗi đọc không chặn app và không mở khóa/giao `q14` phía client.

## Amendment đã duyệt — làm mới trạng thái quyền hoạt động thể chất
- Chủ dự án duyệt ngày 2026-12-31 refresh trạng thái provider/quyền và số bước sau kết quả xin quyền/cài đặt provider và `AppLifecycleState.resumed`; trên Android, preflight Health Connect trước khi hỏi runtime permission. Nếu provider thiếu/cần cập nhật, đưa CTA cài đặt user-initiated.
- Không đổi Health Connect/HealthKit làm nguồn dữ liệu, quyền sensor, server eligibility hoặc hợp đồng quest; `q14` vẫn không được client mở khóa/giao.
