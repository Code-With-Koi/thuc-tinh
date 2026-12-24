# Plan 002
Trạng thái: Đã duyệt
Phụ thuộc: 001.
## Dữ liệu
- profiles(user_id, class, level, xp, str, int, fin)
- quests(id, stat, minutes, verify_type, title, approved)
- user_quests(id, user_id, quest_id, day, completed_at, xp_awarded), duy nhất (user_id, quest_id, day)
## API
- rpc get_daily_quests() -> danh sách 3 nhiệm vụ, tạo nếu chưa có
- rpc complete_quest(user_quest_id, proof) -> {xp_awarded, level, xp, stat}
  Chạy trong một transaction, khóa hàng.
## Màn hình
Danh sách hôm nay, nút hoàn thành, hiệu ứng lên cấp đơn giản.
## Hạn chế đã biết
Bằng chứng cảm biến do máy gửi lên, có thể giả mạo; chấp nhận ở MVP.
