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
