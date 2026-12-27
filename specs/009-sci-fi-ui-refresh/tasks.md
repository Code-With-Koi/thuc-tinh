# Tasks 009 — Đang triển khai theo spec đã duyệt
- [x] T1 main session: chủ dự án duyệt spec/plan theo hướng HUD tinh gọn, amber và vector/native hiện có (AC1-AC8)
- [x] T2 mobile: định nghĩa/tái sử dụng visual tokens và shared HUD components, giữ theme/accessibility (AC1-AC2, AC5)
- [x] T3 mobile: làm mới AuthCheck, Login, Onboarding và Status mà không đổi luồng (AC1, AC3-AC5)
- [x] T4 mobile: làm mới Quests, Stories và Settings, giữ nghiệp vụ/trạng thái (AC1, AC3-AC5)
- [x] T5 mobile: widget/layout tests cho themes, states, semantics, Reduce Motion và constraints (AC2, AC4-AC6)
- [ ] T6 qa-safety: đối chiếu tiêu chí dễ đọc, áp lực hành vi, riêng tư và invariants; chỉ báo lỗi (AC2-AC5)
- [ ] T7 main session: chạy test/analyzer/build, kiểm tra trực quan toàn bộ màn hình và cập nhật QA có giới hạn rõ (AC5-AC8)
  - QA trực quan một phần: Login được xem trực tiếp ở cả hai theme; Status, Quests, Stories/chi tiết Truyện và Settings đã được xem trên emulator, trong đó Settings cũng được xác nhận ở cả hai theme. Cold-start khi signed-out tự chuyển về Login; đăng nhập tài khoản test đưa app tới Status.
  - Chưa đạt AC7: chưa xem trực tiếp Onboarding; chưa có bằng chứng cả bảy màn hình ở cả hai theme; AuthCheck không hiện thành màn ổn định trong cold-start. Chưa quay full-flow hoặc đo hiệu năng 60 fps; giữ T7 pending.

## Amendment Forui/Phosphor — đã duyệt
- [x] T8 main session: chủ dự án duyệt đổi component/icon system và nâng Flutter/Dart baseline tương thích (AC1-AC8)
- [ ] T9 mobile: xác minh Flutter/Dart baseline tương thích Forui, package lock và Android build; kiểm tra iOS build trên macOS/CI phù hợp sau khi được duyệt (AC5-AC8)
- [ ] T10 mobile: thay shared widgets/icon trên bảy màn MVP theo từng lát cắt, giữ hành vi và accessibility (AC1-AC6)
- [ ] T11 mobile: widget/layout tests cho Forui/Phosphor, theme, state, semantics, text scale, Reduce Motion và constraints (AC2, AC4-AC6)
- [ ] T12 main session: QA emulator đầy đủ, motion/performance và cập nhật T6/T7 theo bằng chứng (AC5-AC8)