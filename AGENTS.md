# Thức Tỉnh
App biến việc đời thực thành nhiệm vụ RPG do "Hệ thống" giao. Người dùng từ 16 tuổi.
Stack: Flutter (`apps/mobile/`), Next.js (`apps/website/`), Supabase (`supabase/`). Ngôn ngữ giao diện: tiếng Việt.

## Bootstrap dự án
- Vòng lặp cốt lõi: cá nhân hóa nhiệm vụ đời thực; hoàn thành nhiệm vụ giúp tăng tiến nhân vật và mở truyện.
- MVP gồm khảo sát/status, 3 chỉ số STR/INT/FIN, 60–80 nhiệm vụ, XP/cấp độ, chương truyện 1, đếm bước và nhắc việc. Ngoài MVP: bang hội, xếp hạng, thanh toán, nhiệm vụ tự tạo và AI sinh nhiệm vụ lúc chạy.
- Thứ tự tính năng: `001 → 002 → 003 → 004` (theo `specs/README.md`). Đây là mục lục nhanh, không thay thế việc đọc spec/plan/tasks liên quan trước khi làm.
- Trạng thái tài liệu hiện ghi: `001`–`006` spec/plan đã duyệt. Không suy diễn task hoàn tất là spec được duyệt; kiểm tra tài liệu gốc và xin duyệt khi cần.
- QA tasks `001` T8, `002` T6, `003` T4 và `004` T4 chưa hoàn tất: audit scripts còn `print` thay assertion/integration tests. Tasks `004` T1/T5 còn pending; `006` được triển khai theo hợp đồng đã duyệt.

## Đọc trước khi làm
1. specs/00-product.md
2. specs/README.md (quy trình)
3. spec.md, plan.md, tasks.md của tính năng đang làm

## Nguyên tắc bất biến
- Không có spec được duyệt thì không viết code.
- XP, cấp độ, chỉ số chỉ được tính ở server.
- Mọi bảng bật Row Level Security.
- Chỉ lưu dữ liệu cá nhân cần thiết. Người dùng xóa được tài khoản.
- App không giữ tiền; "bỏ heo" chỉ là ghi nhận.
- Nhiệm vụ không gây hại: cấm nhịn ăn, tập quá sức, mất ngủ, thử thách mạo hiểm, hành vi phạm pháp.
- Không dùng tên, nhân vật, hình ảnh của truyện có sẵn.
- Không ghi khóa bí mật vào repo.
- **Quy chuẩn UI/UX & Mobile:** Luôn áp dụng kiến thức từ các skills `@appllama-app-design-skill`, `@appllama-usage` và `@flutter-fix-layout-issues` trước khi viết code giao diện để bảo đảm UI chuẩn native, đẹp mắt và xử lý triệt để các lỗi layout overflow/constraints.

## Phạm vi sửa
| Agent | Thư mục |
|---|---|
| mobile | apps/mobile/ |
| backend | supabase/ |
| web | apps/website/ |
| content | content/ |
| qa-safety | test/ (chỉ báo lỗi, không sửa code sản phẩm) |

specs/ do phiên chính sửa, sau khi người chủ dự án duyệt.
Hỏi trước khi đổi schema, API hoặc thêm thư viện.

## Định nghĩa hoàn thành
Đạt mọi tiêu chí chấp nhận (AC), test chạy qua, tasks.md đã đánh dấu.
