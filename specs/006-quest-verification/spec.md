# 006 - Xác minh nhiệm vụ cảm biến và quiz
Trạng thái: Đã duyệt

## Nguồn gốc
RPC `complete_quest` hiện không kiểm tra `verify_type` hoặc `p_proof`; nhiệm vụ `sensor` và `quiz` có thể đi qua nút hoàn thành chung. Dữ liệu bước chỉ được đọc trên thiết bị, không có nguồn sensor được server xác minh.

## Mục tiêu
Chỉ server được quyết định trạng thái hoàn thành, XP, chỉ số và cấp độ; loại xác minh phải khớp với nhiệm vụ, và các quest chưa thể xác minh không được trao XP sai loại.

## Quyết định được duyệt
- Đổi `q2`, `q4`, `q8`, `q10`, `q16`, `q20` từ `sensor` sang `self`, với phần thưởng cố định 10 XP.
- Giữ `q14` là `sensor` nhưng đặt `approved = false`; không giao hoặc hoàn thành cho đến khi có nguồn xác minh sensor phía server. Không có fallback tự khai cho `q14`.
- Bổ sung nội dung trắc nghiệm bốn lựa chọn cho 15 quest `quiz`; đáp án đúng chỉ được lưu và kiểm tra ở server.
- Mở rộng `get_daily_quests` và `complete_quest` theo hợp đồng trong plan; XP vẫn chỉ do server tính.
- Gỡ quyền client ghi trực tiếp `profiles` và `user_quests`; RPC có quyền server tiếp tục khởi tạo/cập nhật dữ liệu.

## Quy tắc
1. Quyền thiết bị, `p_completion_mode` và đáp án do client gửi không được xem là bằng chứng sensor; client không gửi XP/chỉ số/cấp độ.
2. `p_completion_mode` phải khớp `verify_type` từ dữ liệu server. `self` chỉ hoàn thành quest `self`; `quiz` cần đáp án đúng; `sensor` hiện bị từ chối.
3. Server xác minh quyền sở hữu quest, ngày nghiệp vụ `Asia/Ho_Chi_Minh`, chống hoàn thành lặp và trần 100 XP/ngày trong transaction nguyên tử.
4. `q14` bị loại khỏi danh sách giao hằng ngày và RPC từ chối mọi bản ghi còn sót có loại `sensor`.
5. Đáp án quiz không được trả về client. `quest_quiz_content` bật RLS nhưng không có quyền/policy đọc cho client.
6. Không lưu dữ liệu sức khỏe thô. RLS phải bật cho mọi bảng liên quan; client không được insert/update trực tiếp trường tiến trình.

## Tiêu chí chấp nhận
- **AC1:** Từ chối/không có quyền Health không làm app mất khả năng dùng; `q14` không được giao và không có fallback cho đến khi có xác minh server.
- **AC2:** Server hoàn thành nguyên tử; XP lấy từ cấu hình quest ở server, không vượt 100 XP/ngày; khóa profile để tuần tự hóa các lần nhận XP đồng thời.
- **AC3:** Client không thể tự tạo/sửa XP, cấp, chỉ số, trạng thái hoàn thành hoặc XP đã trao; không thể hoàn thành quest của người khác/ngày khác hoặc hoàn thành lặp.
- **AC4:** Sáu quest đã duyệt được phân loại `self`/10 XP; `q14` không thể đi qua `self`, và mọi completion mode phải khớp loại xác minh lưu ở server.
- **AC5:** Quiz có bốn lựa chọn; `get_daily_quests` không trả đáp án đúng; thiếu/sai đáp án bị từ chối, đúng đáp án hoàn thành với XP do server cấp.
- **AC6:** Backend integration tests bao phủ ownership, ngày, duplicate, daily cap, mode sai, q14 bị khóa, direct writes bị từ chối và câu trả lời quiz thiếu/sai/đúng; widget tests bao phủ quyền, loading/lỗi và luồng quiz.
- **AC7:** Mọi schema/API thay đổi chỉ nằm trong hợp đồng đã duyệt; tài liệu, migration, client và tests cùng phản ánh hợp đồng này.