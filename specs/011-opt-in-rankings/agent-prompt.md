# Agent prompt — 011 Xếp hạng tự nguyện

## Trạng thái
Quyết định sản phẩm và contract API/schema/RLS đã duyệt: ranking riêng theo guild/tháng UTC; score truy vấn động từ `user_quests.xp_awarded` khi membership active và sau `active_from`; `rank()` competition; opt-out chặn xem và opt-in lại reset epoch; preference riêng từng guild. Chưa triển khai nếu chưa có task giao và `010` được triển khai/xác minh.

## Trước khi làm
- Đọc `AGENTS.md`, spec/plan/tasks `006`, `010`, `011` và hợp đồng server XP hiện có.
- Giữ nguyên mọi thay đổi chưa commit; xác minh schema/RLS trước khi đề xuất migration.

## Ranh giới
- Chỉ xếp hạng trong nhóm riêng và opt-in nếu đó là quyết định được duyệt; không public/global, không dùng health/location data.
- Server tính điểm; không sửa XP/cấp/chỉ số hoặc nhận thứ hạng từ client.
- Không thêm push, chuỗi phạt hoặc social pressure; chỉ dùng API/schema đã duyệt trong plan `011`, thay đổi ngoài contract hoặc dependency mới cần chủ dự án duyệt riêng.
- Không đọc trực tiếp dữ liệu score/preference của user khác; chỉ dùng `get_monthly_guild_ranking` theo contract. Không dựng bảng mẫu như dữ liệu thật. Dùng Forui/Phosphor theo amendment `009` đã duyệt, sau khi hoàn tất xác minh tương thích T9.

## Hoàn tất
- Bao phủ quyền truy cập/giả mạo bằng pgTAP và opt-in/privacy bằng widget tests có assertion.
- Chạy tests/analyzer/build liên quan; QA safety và ghi rõ giới hạn; không tự chuyển trạng thái spec.