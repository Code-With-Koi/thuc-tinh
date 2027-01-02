# Agent prompt — 010 Bang hội

## Trạng thái
Quyết định sản phẩm và contract schema/API/RLS đã duyệt: nhiều guild/user; tối đa 12 thành viên/guild; admin duy nhất, transfer chỉ sau người nhận đồng ý; mã hash một lần/7 ngày và admin duyệt request; tối đa ba quest catalog mỗi tháng, chỉ aggregate; không thưởng; age self-attestation; reason-code report và audit 30 ngày. T5b local fail-closed scaffold gồm Slack alert outbox/dispatcher đã triển khai; không deploy hosted, cấu hình secrets thật hoặc bật intake trước T6b và phê duyệt riêng.

## Trước khi làm
- Đọc `AGENTS.md`, `specs/README.md`, spec `001`–`006` liên quan đến profile, quest safety, RLS và xóa tài khoản, rồi toàn bộ tài liệu `010`.
- Giữ nguyên mọi thay đổi chưa commit; chỉ làm trong `supabase/` hoặc `apps/mobile/` theo task được giao.

## Ranh giới
- Mặc định nhóm riêng tư, opt-in; không thêm chat, vị trí, danh bạ, public discovery hoặc thanh toán nếu chưa được duyệt.
- Không lộ email, tên pháp lý, vị trí hoặc health data thô; nickname là dữ liệu có thể nhận diện và chỉ trả cho active members cùng guild sau disclosure trước join. RLS cho mọi bảng mới; server quyết định membership và tiến trình.
- Không sửa XP/cấp/chỉ số ở client; chỉ dùng API/schema đã duyệt trong plan `010`, gồm amendment đổi mọi response alias active sang nickname nhưng không đổi schema. Không tiết lộ nickname cho pending/non-member; mọi thay đổi ngoài contract hoặc dependency mới cần chủ dự án duyệt riêng.
- Không giả lập membership/score; mọi mutation phải khớp RPC contract trong `plan.md`, chỉ server xác định role/capacity và audit. `report_intake_enabled_at` mặc định null; `GUILD_REPORT_OPERATOR_IDS` unset/rỗng phải deny-all. Không bật report nếu chưa có operator workflow và SLA nghiệm thu. Dùng Forui/Phosphor theo amendment `009` đã duyệt, sau khi hoàn tất xác minh tương thích T9.

## Hoàn tất
- Viết pgTAP và Flutter tests có assertion thực cho quyền truy cập và ca tiêu cực; chạy tests/analyzer/build phù hợp.
- Thực hiện QA safety/privacy và báo rõ giới hạn moderation/thiết bị; không tự đánh dấu spec được duyệt.