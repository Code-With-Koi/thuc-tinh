# Plan 007 - Không gian Hệ thống
Trạng thái: Đã duyệt
Phụ thuộc: `005` đã duyệt; giữ hành vi theo `001`–`006`.

## Hướng triển khai
- Xây dựng một widget nền dùng lại trong `apps/mobile/lib/ui/core/` với các lớp vẽ HUD và không gian bằng Flutter hiện có; không thêm package, asset mạng hoặc engine 3D.
- Màu, độ sáng và bề mặt lấy từ `ThemeData`/tokens hiện hữu; nội dung màn hình đặt phía trước, không đặt chữ quan trọng lên vùng nền nhiều chi tiết.
- Áp dụng nền cho bảy màn hình được liệt kê trong spec; giữ loading/error/empty và safe area của từng màn hình.
- Chuyển động phải có chế độ tĩnh theo Reduce Motion và lifecycle; không chạy animation nền liên tục khi app/màn hình không hiển thị.

## Trạng thái tiến trình và unlock
- Giữ việc tính XP/cấp/chỉ số ở RPC `complete_quest`; dialog tiêu thụ kết quả server hiện có.
- Mở khóa đoạn truyện tiếp tục theo hành vi `003`; kiểm tra UI không báo unlock tính năng không có trong payload server.

## Đề xuất contract unlock tính năng — CHƯA ĐƯỢC DUYỆT
- Hình dạng hiện tại của `complete_quest` trả về `xp_awarded`, `level`, `xp`, `stat`, `new_stat_value`; không có feature unlock.
- Đề xuất thêm `newly_unlocked_features: [{"id": "<stable_feature_id>"}]` vào JSON response. Server chỉ trả ID vừa được mở trong transaction completion hiện tại; trả mảng rỗng nếu không có unlock.
- Đề xuất catalog server-side `feature_unlock_catalog(feature_id, required_level, enabled)` để server quyết định feature đủ điều kiện khi level đổi. Nếu dùng bảng, phải bật RLS và không cấp quyền đọc/ghi trực tiếp cho client; RPC là đường duy nhất đọc catalog.
- Client ánh xạ ID ổn định sang nhãn/mô tả tiếng Việt đã đóng gói trong app; không nhận title tùy ý từ client và không suy ra unlock từ level.
- Chưa có feature unlock nào được định nghĩa cho MVP. Catalog mới không có hàng mặc định; việc seed feature, thay RPC và tạo bảng chỉ tiến hành sau khi chủ dự án duyệt contract/schema riêng.
- Câu hỏi trước khi triển khai API: feature unlock có chỉ dựa trên level không; có cần lưu sự kiện để khôi phục popup nếu response RPC bị mất hay chỉ hiển thị từ response thành công; danh sách feature cụ thể nào được phép mở khóa?

## Kiểm thử và xác minh
- Widget tests cho widget nền: theme sáng/tối, Reduce Motion, inactive lifecycle, kích thước hẹp/cỡ chữ lớn và không gây layout exception.
- Widget tests cho các màn hình đại diện và dialog: nền không che trạng thái loading/error/empty; unlock không được suy diễn khi payload không có.
- Chạy `flutter test` và analyzer trong `apps/mobile/`; build Android debug.
- Kiểm tra trực quan trên emulator/thiết bị cho cả 7 màn hình, theme sáng/tối, Reduce Motion, back/navigation và trạng thái dữ liệu.
- Ghi lại model chính xác, phiên bản Android, RAM và refresh rate của máy Android vật lý trước khi chạy phép đo; baseline đã được chủ dự án duyệt là vivo V23e (V2116), Android 13, RAM 8 GB, 1080×2400/60 Hz. Nếu cấu hình đo khác baseline, ghi rõ và không gộp kết quả.
- Frame pacing: dùng profile build và nguồn có frame timestamp/metrics đáng tin cậy; chạy ba lượt với cùng kịch bản trên màn hình trong phạm vi. Ở 60 Hz, mỗi lượt phải có tối đa `1%` frame dài hơn `16,7 ms` và không được có ba frame chậm liên tiếp. Lưu artifact/log từng lượt; widget tests, emulator hoặc block `gfxinfo` bất nhất không phải bằng chứng pass.
- Pin/nhiệt: dùng release build trên cùng thiết bị; so sánh motion bật với Reduce Motion, mỗi chế độ 30 phút, trong điều kiện màn hình, độ sáng, mạng và kịch bản tương đương. Mức hao pin của motion bật không vượt Reduce Motion quá 2 điểm phần trăm; thermal status không vượt `LIGHT` trong phép đo. Ghi số đo và nguồn thu thập cho cả hai lượt; snapshot nhiệt đơn lẻ không đủ kết luận.
- Kiểm tra riêng rằng hiệu ứng nền dừng khi app/màn hình không hiển thị. Emulator có thể hỗ trợ thử frame pacing nhưng không thay phép đo pin/nhiệt trên thiết bị vật lý; kết quả Android không đại diện cho iOS.

## Điều kiện nghiệm thu
- Không chuyển trạng thái spec/plan sang `Đã duyệt` hoặc đánh dấu task hoàn tất nếu chưa có người chủ dự án duyệt.
- Không thêm dependency/schema/API trong phạm vi này nếu chưa có phê duyệt cụ thể.
- Appllama MCP không khả dụng thì phải ghi rõ giới hạn, không tuyên bố đã nghiên cứu ứng dụng tham khảo.

## Amendment đã duyệt — palette xanh dương
- Nền HUD tiếp tục đọc `ColorScheme` hiện hành và tự thích ứng light/dark theo palette xanh mới; giữ nguyên painter, animation và Reduce Motion behavior.
- Không thêm asset/dependency hoặc thay contract unlock.

## Amendment đã duyệt — vệt sao băng ambient
- Vẽ tối đa 5 vệt mảnh bằng Flutter hiện có; dùng controller 48 giây hiện hành, bay lần lượt khoảng 1 giây/vệt với khoảng nghỉ 9–10 giây và không chồng lấp.
- Dừng/không vẽ chuyển động khi Reduce Motion, app inactive/background hoặc `TickerMode` off; không thêm dependency, không tạo semantics/hit target và không che nội dung.
- Giản lược nét thẳng HUD/background dư và nét góc trùng với viền card liên tục; giữ đúng màu theme, nội dung, behavior và contract unlock.
- Sau implementation chạy widget tests và ba profile runs với evidence presentation timestamps hợp lệ; mỗi run phải đạt `≤1%` frame interval vượt `16,7 ms` và không có streak `≥3`. Baseline gần nhất là `2,77%`, `3,52%`, `3,73%`, nên không được tuyên bố pass nếu không đạt ngưỡng.
- Sau đó thực hiện lại release A/B 30 phút motion-on/Reduce Motion với độ sáng/mạng/workload tương đương và thermal sampling liên tục; giữ `007 T7` pending nếu thiếu hoặc bất kỳ ngưỡng nào chưa đạt.
