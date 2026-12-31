# Tasks 007
- [x] T1 main session: chốt phạm vi nền HUD + không gian và duyệt spec/plan 007; contract unlock tính năng vẫn chờ duyệt riêng (AC1-AC8)
- [x] T2 mobile: tạo widget nền HUD + không gian dùng lại, hỗ trợ theme, Reduce Motion và lifecycle (AC1-AC5)
- [x] T3 mobile: tích hợp nền cho AuthCheck, Login, Onboarding, Status, Quests, Stories và Settings; giữ nguyên hành vi (AC1-AC4)
- [x] T4 mobile: kiểm thử dialog tiến trình và không suy diễn unlock tính năng từ client; dừng nếu cần API/schema mới (AC7-AC8)
- [x] T5 mobile: widget/layout tests cho light/dark, Reduce Motion, 320px, chữ lớn và các trạng thái màn hình (AC2-AC5)
- [x] T6 qa-safety: rà AC 007 theo giới hạn pin/nhiệt, tương phản, accessibility và hành vi không gây áp lực; nền không nhận thao tác/semantics, Reduce Motion/lifecycle/TickerMode được kiểm thử; chữ đạt 4,5:1, viền 3:1. Emulator báo thermal status 0, skin 30,1°C ở snapshot ngắn; không đủ để kết luận pin/nhiệt trong tải kéo dài hoặc thiết bị thật (T7) (AC2-AC8)
- [ ] T7 mobile/main session: widget tests hiện có xác nhận AuthCheck hiển thị loading rồi đưa người chưa đăng nhập tới Login, và Onboarding đi qua khảo sát/chức nghiệp ở 320 px với cỡ chữ 1,8×; lượt chạy 2026-12-31 đạt `fvm flutter test` 97/97 và analyzer không có lỗi/warning (13 info-level style/deprecation). Trên emulator đã xem Login sáng/tối và Status, Quests, Stories, Settings ở cả hai theme. Chưa quay/đo full-motion/frame pacing; pin/nhiệt emulator chỉ là snapshot, cần tiếp tục xác minh AC6 trên thiết bị mục tiêu (AC6)
  - QA iOS tiếp nối 2026-12-31 trên iPhone 17 Pro đã xem `Status`, `Quests`, `Stories` và `Settings` ở light/dark; không thấy clipping rõ. Chưa kiểm tra trực tiếp `AuthCheck`/toàn bộ `Onboarding` trên iOS, chưa rà frame pacing hoặc đo pin/nhiệt; T7 vẫn pending.
- [ ] T8 main session: duyệt hoặc hoãn contract unlock tính năng đề xuất trong `plan.md`; không đổi RPC/schema trước khi có quyết định cụ thể (AC7-AC8)
- [ ] T9 backend/mobile (chỉ khi T8 được duyệt): triển khai catalog/event payload server và dialog cho feature unlock theo contract được duyệt (AC7-AC8)

## Amendment palette xanh — đã duyệt
- [x] T10 main session: chủ dự án duyệt kế thừa palette xanh toàn app từ `005`; nền Hệ thống không đổi behavior (AC1, AC3-AC4)
- [x] T11 mobile: kiểm tra nền Hệ thống với palette semantic mới ở light/dark và Reduce Motion qua regression tests; full suite `95/95` pass (AC1-AC5)
