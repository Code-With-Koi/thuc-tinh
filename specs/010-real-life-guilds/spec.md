# 010 - Bang hội gắn với mục tiêu đời thực
Trạng thái: Quyết định sản phẩm và contract schema/API/RLS đã duyệt; T3–T5a triển khai trên Supabase local; T6a CI/runbook scaffold có; T6b hosted readiness và T5b–T9 còn pending

## Mục tiêu
Đề xuất cách người chơi tự nguyện tham gia nhóm nhỏ để cùng duy trì các mục tiêu đời thực, trong khi bảo vệ dữ liệu cá nhân và không biến app thành mạng xã hội mở.

## Câu chuyện người dùng
- Là người chơi từ 16 tuổi, tôi muốn tham gia nhóm riêng với người mình tin cậy để cùng giữ nhịp các mục tiêu lành mạnh.
- Là thành viên, tôi muốn xem tiến trình nhóm ở mức vừa đủ mà không phải công khai lịch sinh hoạt, vị trí hoặc dữ liệu sức khỏe.
- Là người dùng, tôi muốn rời nhóm hoặc kiểm soát việc tham gia mà không bị phạt trong tiến trình cá nhân.

## Phạm vi đề xuất
- Nhóm tự nguyện, mặc định riêng tư và tham gia bằng lời mời; tập trung vào mục tiêu/tác vụ đời thực có sẵn trong phạm vi đã duyệt.
- Quy mô tối đa 12 thành viên; chỉ chia sẻ tiến độ tổng hợp của nhóm ở mọi quy mô, không hiển thị trạng thái hoàn thành của từng cá nhân.
- Người dùng từ 16 tuổi; người lập là quản trị viên duy nhất. Mã mời dùng một lần, hết hạn sau 7 ngày và tạo yêu cầu chờ quản trị viên duyệt.
- Quản trị viên có thể duyệt/từ chối yêu cầu, thu hồi mã chưa dùng và loại thành viên đã tham gia kèm lý do audit; nhóm vận hành triage báo cáo trong 1 ngày làm việc.
- Chỉ dùng mục tiêu từ quest catalog an toàn hiện có; không có XP hoặc phần thưởng riêng cho bang hội.
- Trạng thái thành viên và tiến trình nhóm tối thiểu; không công khai profile hoặc dữ liệu cá nhân ngoài lựa chọn đã đồng ý.
- Đề xuất giai đoạn đầu không có chat riêng, voice, chia sẻ vị trí, đồng bộ danh bạ, thanh toán hoặc bảng xếp hạng công khai.

## Quy tắc
1. Người dùng từ 16 tuổi; tham gia là tùy chọn, rời nhóm không làm mất XP/cấp/chỉ số cá nhân.
2. Không hiển thị tên thật, email, vị trí, lịch sử sức khỏe hoặc bước chân chính xác cho thành viên khác.
3. Chỉ server quyết định membership, quyền truy cập, nhiệm vụ nhóm và mọi phần thưởng; mọi bảng mới bật RLS, client không ghi trực tiếp dữ liệu guild.
4. Không để thành viên giao nhiệm vụ nguy hiểm, ép buộc, bất hợp pháp hoặc gây hại; cấm nhịn ăn, tập quá sức, mất ngủ và thử thách mạo hiểm.
5. Thành viên có thể tự rời; báo cáo được nhóm vận hành triage trong 1 ngày làm việc, có thể khóa lời mời và xử lý membership; không mở tính năng trước khi có quy trình vận hành.
6. Contract schema/API/RLS đã duyệt; việc duyệt contract không cấp quyền tạo migration, Edge Function, app API hay phát hành.

## Tiêu chí chấp nhận đề xuất
- **AC1:** Người dùng chỉ thấy/tham gia nhóm theo quyền server xác nhận; người ngoài không đọc được danh sách thành viên hoặc mục tiêu riêng.
- **AC2:** Người dùng có thể rời nhóm; thao tác không thay đổi tiến trình cá nhân và được phản hồi rõ.
- **AC3:** Dữ liệu chia sẻ tối thiểu, có giải thích và lựa chọn tham gia; không chia sẻ vị trí, danh bạ hay dữ liệu sức khỏe thô.
- **AC4:** Mọi mục tiêu/nhiệm vụ nhóm tuân thủ danh sách an toàn; hành vi gây hại có luồng báo cáo/xử lý đã xác định trước khi phát hành.
- **AC5:** Backend kiểm tra quyền sở hữu/thành viên và mọi bảng mới bật RLS; không có đường client sửa XP/cấp/chỉ số.
- **AC6:** Widget/DB tests có assertion cho mời/tham gia/rời nhóm, từ chối truy cập trái phép, quyền riêng tư và trạng thái lỗi.

## Ngoài phạm vi
- Chat, feed nội dung công khai, voice, theo dõi vị trí, thanh toán, nhóm mở tìm kiếm công khai hoặc quyền tự ghi tiến trình.
- Xếp hạng thành viên (spec `011`) và nhiệm vụ tự tạo (spec `012`) là feature riêng, không thuộc contract guild này.

## Quyết định và contract đã duyệt
- Mọi người dùng đủ điều kiện có thể lập nhóm; người lập là quản trị viên duy nhất. Mã một lần hết hạn sau 7 ngày tạo một yêu cầu; mã bị tiêu thụ khi gửi yêu cầu, quản trị viên duyệt/từ chối, và có thể thu hồi mã chưa dùng.
- Một người có thể ở nhiều guild. Mỗi guild tối đa 12 thành viên active; mỗi guild có đúng một admin active. Admin phải xin/chờ người nhận đồng ý chuyển admin trước khi tự rời; admin được loại thành viên với reason code audit. Riêng khi admin xóa tài khoản, server chuyển admin tự động cho thành viên active lâu nhất; nếu không còn thành viên khác thì đóng guild. Xóa tài khoản không bị chặn.
- Amendment đã duyệt: lưu lời mời chuyển admin trong `guild_admin_transfer_requests`, tham chiếu hai membership opaque, lưu trạng thái và thời điểm; mỗi guild chỉ có một yêu cầu pending. Không lưu thêm user ID.
- Mục tiêu chỉ lấy từ quest catalog an toàn đã duyệt, tối đa ba quest cho mỗi tháng UTC; không có XP/phần thưởng riêng. Overview chỉ trả alias theo membership và tổng completion theo quest/kỳ, không trả tiến độ cá nhân. Không chat/liên hệ riêng.
- Mã mời token một lần, chỉ lưu hash, hết hạn sau 7 ngày; gửi yêu cầu tiêu thụ mã. Chỉ admin duyệt/từ chối; RPC kiểm tra capacity trong transaction khi duyệt.
- Người dùng 16–17 tuổi được tham gia theo cùng quy tắc; server yêu cầu self-attestation 16+ hiện hành từ `001`, không thu ngày sinh và không gọi đây là xác minh tuổi độc lập.
- Báo cáo tới nhóm vận hành, triage trong 1 ngày làm việc; quy trình có quyền khóa lời mời và xử lý thành viên. Khi rời nhóm, membership ngừng chia sẻ ngay, giữ audit tối thiểu 30 ngày; xóa tài khoản gỡ dữ liệu guild có thể nhận diện, chỉ giữ tổng hợp không thể nhận diện.
- Báo cáo dùng reason code, không nhận free text; chỉ operator được xác thực server-side đọc nội dung case và xử lý. SLA vận hành là cổng phát hành, không được xem là đã có đội trực chỉ vì contract được duyệt.
- Yêu cầu triển khai môi trường đã chốt: tách `dev`, `stg`, `prod`, dùng GitHub Actions cho migration CI/CD; không tự deploy theo push và không bật report intake trước khi operator/SLA đạt. Scaffold workflow không thay thế việc provision project, secrets, approvals, rota và diễn tập trên hosted services.
- Quy tắc bảng, RPC, RLS, audit/deletion được cụ thể hóa trong `plan.md`; phê duyệt contract không cho phép migration hoặc phát hành.

## Đề xuất giao diện Nháp — chưa triển khai
- Các màn dự kiến: điểm vào Bang hội; trạng thái chưa tham gia; tiếp nhận/tham gia lời mời theo phương thức được duyệt; tổng quan nhóm chỉ với dữ liệu chia sẻ đã đồng thuận; xác nhận rời nhóm; báo cáo chỉ khi đã duyệt quy trình xử lý.
- Mọi trạng thái thành viên, lời mời và tiến độ phải đến từ server; không dựng danh sách/thành viên/hoạt động giả. Không hiển thị tên thật, vị trí, lịch sử sức khỏe hay bước chân thô.
- Loading/error/empty, quyền bị từ chối, lời mời hết hạn và kết quả rời nhóm cần có trạng thái riêng, không gây áp lực tham gia.
- Dùng Forui/Phosphor theo amendment `009` đã duyệt sau khi T9 xác minh tương thích; amendment UI không thay đổi contract guild hoặc cấp quyền migration.