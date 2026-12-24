# Tasks 004
- [x] T1 mobile: tích hợp thư viện `health`, cấu hình quyền Health Connect/HealthKit và trạng thái quyền; bảo đảm từ chối quyền không chặn app và `q14` không được giao khi chưa có xác minh server (AC1, AC2; không có fallback theo quyết định `006`)
- [x] T2 mobile: logic tính toán số bước phát sinh từ 00:00 trong ngày (AC2)
- [x] T3 mobile: tích hợp `flutter_local_notifications` cho tính năng nhắc việc hằng ngày (AC3)
- [x] T4 qa-safety: bổ sung assertion thật cho AC1-AC3 trong `app/test/steps_notify_ac_test.dart` (quyền Health bị từ chối, sensor không thể hoàn thành từ app, đếm bước từ nửa đêm và hủy thông báo khi tắt nhắc)
- [x] T5 mobile: chọn giờ, lưu lựa chọn và lập/hủy lịch nhắc theo giờ địa phương; gọi khởi tạo plugin khi app chạy (AC4; đã kiểm thử khôi phục, cập nhật giờ và lịch lặp theo timezone)
