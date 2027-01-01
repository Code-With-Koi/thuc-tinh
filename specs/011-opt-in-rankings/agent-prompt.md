# Agent prompt — 011 Xếp hạng tự nguyện

## Trạng thái
Quyết định sản phẩm và contract API/schema/RLS đã duyệt: ranking riêng theo guild/tháng UTC; score truy vấn động từ `user_quests.xp_awarded` khi membership active và sau `active_from`; `rank()` competition; opt-out chặn xem và opt-in lại reset epoch; preference riêng từng guild. Amendment mới đổi response alias sang profile nickname chỉ cho opted-in active members; không đổi schema. Chỉ triển khai theo task được giao, giữ hosted release gate và yêu cầu `010` được triển khai/xác minh.

## Trước khi làm
- Đọc `AGENTS.md`, spec/plan/tasks `006`, `010`, `011` và hợp đồng server XP hiện có.
- Giữ nguyên mọi thay đổi chưa commit; xác minh schema/RLS trước khi đề xuất migration.

## Ranh giới
- Chỉ xếp hạng trong nhóm riêng và opt-in nếu đó là quyết định được duyệt; nickname chỉ hiển thị trong bảng cùng guild cho active members đang opt-in; không public/global, không dùng health/location data.
- Server tính điểm; không sửa XP/cấp/chỉ số hoặc nhận thứ hạng từ client.
- Không thêm push, chuỗi phạt hoặc social pressure; chỉ dùng API/schema đã duyệt trong plan `011`, thay đổi ngoài contract hoặc dependency mới cần chủ dự án duyệt riêng.
- Không đọc trực tiếp dữ liệu score/preference/profile của user khác; chỉ dùng `get_monthly_guild_ranking` theo contract server đã duyệt. Trước opt-in, disclose nickname/XP/rank được chia sẻ. Không dựng bảng mẫu như dữ liệu thật. Dùng Forui/Phosphor theo amendment `009` đã duyệt, sau khi hoàn tất xác minh tương thích T9.

## Hoàn tất
- Bao phủ quyền truy cập/giả mạo bằng pgTAP và opt-in/privacy bằng widget tests có assertion.
- Chạy tests/analyzer/build liên quan; QA safety và ghi rõ giới hạn; không tự chuyển trạng thái spec.