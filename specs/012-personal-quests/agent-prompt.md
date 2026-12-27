# Agent prompt — 012 Nhiệm vụ tự tạo

## Trạng thái
Quyết định sản phẩm và contract schema/API/RLS đã duyệt: owner-only tasks, không XP, completion bất biến; submit/edit free text qua Edge Function self-hosted moderation fail-closed, manual review chỉ sau consent/revoke; title 3–60, description ≤240, stat enum, due date tùy chọn; tombstone 30 ngày, non-text logs tối đa 90 ngày. Không triển khai trước khi có task giao và T2a chọn/kiểm chứng model/threshold, hosting/logging, reviewer ACL và quy trình vận hành.

## Trước khi làm
- Đọc `AGENTS.md`, spec/plan/tasks `002`, `006`, `012`, quest catalog và hợp đồng RPC hiện tại.
- Giữ nguyên mọi thay đổi chưa commit; chỉ sửa content/backend/mobile theo task được giao và ranh giới trong AGENTS.

## Ranh giới
- Nhiệm vụ private mặc định, không location/health/ảnh/contact data; không có nhiệm vụ gây hại.
- Giai đoạn đầu không có XP/reward; không cho client ghi XP/cấp/stat delta.
- Không dùng AI sinh nhiệm vụ lúc chạy; contract schema/API/RLS đã duyệt nhưng không tự thêm migration/Edge Function/app change nếu chưa được giao task.
- Không giả lập moderation hoặc thưởng; model/threshold/logging/reviewer gate T2a phải được xác minh trước khi bật free text. Dùng Forui/Phosphor theo amendment `009` đã duyệt, sau khi hoàn tất xác minh tương thích T9.

## Hoàn tất
- Có test assertion thật cho validation, nội dung bị từ chối, RLS, anti-tampering và xóa tài khoản; chạy tests/analyzer/build liên quan.
- QA safety/privacy trước khi phát hành; báo rõ giới hạn xử lý free text và không tự đánh dấu spec được duyệt.