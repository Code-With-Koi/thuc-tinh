# Quy trình spec-driven
1. **Specify**: viết spec.md (cái gì, vì sao, AC). Người duyệt.
2. **Plan**: viết plan.md (dữ liệu, API, màn hình). Người duyệt.
3. **Tasks**: viết tasks.md, mỗi việc có chủ, phụ thuộc, mã AC.
4. **Implement**: làm từng việc, test theo AC.
5. **Verify**: qa-safety đối chiếu AC, người chạy thử trên máy thật.

Nếu code cần khác spec: dừng, đề xuất sửa spec, chờ duyệt.

## Câu lệnh mẫu
- "Đọc AGENTS.md. Rà spec 002, liệt kê chỗ mơ hồ. Chưa viết code."
- "Lập plan.md và tasks.md cho spec 003. Chờ tôi duyệt."
- "Thực hiện T1 của spec 002 bằng subagent backend."
- "Dùng subagent qa-safety kiểm tra spec 002 theo từng AC."

Thứ tự: 001 → 002 → 003 → 004.

Ghi chú bổ sung:
- `005-ui-system` là spec giao diện dùng chung, cross-cutting; đã duyệt, không thay đổi thứ tự tính năng.
- `006-quest-verification` đã được duyệt; triển khai theo phân loại quest, hợp đồng quiz và giới hạn sensor trong spec/plan.
- QA tasks `001` T8, `002` T6, `003` T4 và `004` T4 chưa được coi là hoàn tất khi audit scripts chỉ in `PASS`.
