# 012 - Nhiệm vụ đời thực do người dùng tạo
Trạng thái: Quyết định sản phẩm và contract schema/API/RLS đã duyệt; moderation infrastructure/phát hành còn chờ

## Mục tiêu
Cho phép người dùng biến mục tiêu đời thực của chính họ thành nhiệm vụ RPG cá nhân, nhưng không mở đường để tự cấp XP, tạo thử thách nguy hiểm hoặc công khai thông tin riêng tư.

## Câu chuyện người dùng
- Là người chơi, tôi muốn ghi lại một việc đời thực phù hợp với mục tiêu cá nhân và đánh dấu tiến độ.
- Là người dùng, tôi muốn nhiệm vụ của mình riêng tư, có thể sửa/xóa và không cần chia sẻ vị trí hay dữ liệu sức khỏe.
- Là người chơi, tôi muốn phần thưởng (nếu được duyệt) công bằng và do server quyết định, không phải con số do tôi nhập.

## Phạm vi đề xuất
- Nhiệm vụ cá nhân mặc định private; gắn một trong STR/INT/FIN và có nhãn/mô tả do người dùng tạo hoặc chọn từ mẫu an toàn.
- Kết hợp catalog mẫu an toàn đã duyệt và free text; mẫu do nhóm nội dung chuẩn bị, QA-safety rà soát và chủ dự án duyệt trước phát hành.
- Free text được kiểm tra bằng dịch vụ moderation self-hosted; lỗi kỹ thuật không kích hoạt nội dung và cho phép thử lại. Kết quả không rõ chỉ được gửi duyệt thủ công sau khi thông báo, có đồng ý rõ ràng và có thể rút lại.
- Tiêu đề bắt buộc 3–60 ký tự; mô tả tùy chọn tối đa 240 ký tự; chọn đúng một chỉ số STR/INT/FIN; ngày đến hạn tùy chọn. Không lặp lại hoặc đính kèm bằng chứng.
- Không thưởng XP trong giai đoạn đầu; dùng nhắc việc chung hiện có, không có lịch riêng từng nhiệm vụ.
- Nhiệm vụ mặc định private; bản ghi hoàn thành không được sửa, không chia sẻ sang guild/ranking.
- Không yêu cầu bằng chứng hình ảnh, vị trí, thông tin liên hệ hoặc health data thô.
- Không sinh nhiệm vụ bằng AI lúc chạy; không chia sẻ nhiệm vụ ra nhóm hoặc leaderboard mặc định.

## Quy tắc
1. Cấm nhiệm vụ nhịn ăn, tập quá sức, mất ngủ, thử thách mạo hiểm, hành vi phạm pháp hoặc gây hại; sản phẩm không đưa lời khuyên y tế/tài chính cá nhân hóa.
2. Người dùng không thể chọn XP, cấp, stat delta hoặc bỏ qua daily cap; server là nguồn duy nhất cho tiến trình.
3. Nếu có XP, chỉ server quyết định mức cố định và tính vào daily cap đã duyệt; không được cấp thưởng tùy ý qua client.
4. Nội dung nhiệm vụ riêng tư; chỉ thu dữ liệu cần thiết, nhiệm vụ chưa hoàn tất có thể sửa/xóa, bản ghi hoàn thành bất biến; xóa tài khoản gỡ nội dung, chỉ giữ log bảo mật không chứa văn bản tối đa 90 ngày.
5. Free text phải qua moderation self-hosted trước khi kích hoạt; lỗi fail-closed. Kết quả không rõ chỉ chuyển người duyệt sau khi người dùng được thông báo, đồng ý và có quyền rút nội dung; cảnh báo UI đơn thuần không được xem là kiểm duyệt.
6. Contract schema/API/RLS đã được chủ dự án duyệt; implementation/migration vẫn cần task được giao và không được vượt contract này.

## Tiêu chí chấp nhận đề xuất
- **AC1:** Người dùng tạo/xem/sửa/xóa nhiệm vụ chưa hoàn tất theo quyền của mình; completion bất biến, người khác không đọc được nội dung.
- **AC2:** Nhiệm vụ có tiêu đề 3–60 ký tự, mô tả tùy chọn tối đa 240 ký tự, đúng một mục tiêu STR/INT/FIN và ngày đến hạn tùy chọn; không lặp lại hoặc đính kèm bằng chứng.
- **AC3:** Nhiệm vụ/luồng từ chối nội dung thuộc danh sách gây hại; cách xử lý free text hoặc safe templates được chủ dự án duyệt trước phát hành.
- **AC4:** Client không thể tự đặt XP/cấp/chỉ số; nếu có phần thưởng thì server áp mức cố định và daily cap.
- **AC5:** Không yêu cầu location, contact, ảnh bằng chứng hoặc dữ liệu sức khỏe; xóa tài khoản loại bỏ nhiệm vụ cá nhân theo chính sách lưu trữ đã duyệt.
- **AC6:** Widget/DB tests bao phủ CRUD, RLS, payload không hợp lệ, nội dung bị từ chối, privacy và không thể tự sửa tiến trình.

## Ngoài phạm vi
- AI sinh nhiệm vụ lúc chạy, feed công khai, chia sẻ tự động, xác minh bằng vị trí/ảnh hoặc phần thưởng tiền.
- Tự quyết định XP hoặc thay đổi RPC/schema khi chưa có contract riêng được duyệt.

## Quyết định và contract schema/API/RLS đã duyệt
- Free text dùng moderation self-hosted, không gửi nhà cung cấp ngoài; lỗi kỹ thuật không kích hoạt và cho phép thử lại. Kết quả không rõ chuyển duyệt thủ công chỉ sau thông báo/đồng ý rõ ràng; người dùng có thể rút nội dung trước khi quyết định.
- Mẫu tĩnh do nhóm nội dung chuẩn bị, QA-safety rà soát và chủ dự án duyệt. Trường: tiêu đề bắt buộc 3–60 ký tự, mô tả tùy chọn tối đa 240, một STR/INT/FIN, ngày đến hạn tùy chọn; không lặp lại, không bằng chứng.
- Không có XP, dùng nhắc chung, private, không chia sẻ guild/ranking; completion bất biến. Khi xóa nhiệm vụ chưa hoàn tất, nội dung bị ẩn ngay và chỉ metadata audit tối thiểu được giữ 30 ngày; xóa tài khoản xóa nội dung, log bảo mật không chứa văn bản có thể giữ 90 ngày.
- `personal_quest_templates` chỉ trả mẫu approved; `personal_quests` chỉ SELECT bởi owner, không INSERT/UPDATE/DELETE trực tiếp từ client. CRUD nhạy cảm qua RPC/Edge Function có xác thực JWT và ownership.
- Submit/edit free text đi qua moderation Edge Function self-hosted; chỉ `allow` mới kích hoạt. Lỗi là fail-closed/retryable; `uncertain` chỉ tạo review case sau consent rõ ràng, có timestamp/policy version và quyền rút trước quyết định. Reviewer truy cập qua operator endpoint, không qua client table grants.
- Deleted task bị ẩn ngay, xóa title/description ngay và giữ tombstone/audit không văn bản 30 ngày rồi purge. Account deletion cascade task, consent, review case; security events không chứa text/user identifier có thể giữ tối đa 90 ngày.
- Schema/API/RLS/retention contract đã được duyệt. Chưa được triển khai free text trước khi hạ tầng/model/threshold, logging/retention kỹ thuật và người duyệt thủ công được xác định/vận hành thật.

## Đề xuất giao diện Nháp — moderation infrastructure còn chờ
- Dự kiến có danh sách nhiệm vụ riêng, empty state, tạo/sửa, xem chi tiết và xác nhận xóa; trường mục tiêu STR/INT/FIN theo contract đã duyệt.
- Form không có trường nhập XP/cấp/chỉ số; dùng mẫu an toàn và free text theo chính sách moderation/consent đã chốt, chỉ sau khi hạ tầng và contract review được duyệt.
- Validation và từ chối nội dung phải giải thích rõ, giữ dữ liệu người dùng khi có lỗi và không tuyên bố rằng cảnh báo đơn thuần là kiểm duyệt.
- Không chia sẻ nhiệm vụ sang bang hội/xếp hạng. Dùng Forui/Phosphor theo amendment `009` đã duyệt sau khi T9 xác minh tương thích; không có XP hoặc nhắc riêng từng nhiệm vụ trong giai đoạn đầu.