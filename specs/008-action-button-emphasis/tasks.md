# Tasks 008
- [x] T1 main session: người chủ dự án duyệt spec/plan 008 và ngoại lệ hẹp cho quy tắc không hiệu ứng trang trí của 005 (AC1-AC7)
- [x] T2 mobile: thêm viền vệt hổ phách opt-in vào `AppPrimaryButton`, bật đúng ở Login, Onboarding và CTA Status; các nút khác giữ mặc định (AC1-AC3)
- [x] T3 mobile: 5 widget tests cho Reduce Motion, lifecycle/TickerMode, loading/disabled, semantics, hai theme và layout hẹp/cỡ chữ lớn; không có layout exception (AC2-AC5)
- [x] T4 qa-safety/main session: cài APK mới bằng `adb install -r`, giữ phiên đăng nhập; xác minh trực quan CTA Status ở dark/light, thấy vệt amber đổi vị trí giữa các khung hình và CTA vẫn điều hướng được. Chưa xem trực tiếp Login/Onboarding, chưa quay full-motion hoặc đo frame pacing/pin/nhiệt thiết bị thật (AC4, AC6)
- [x] T5 mobile: 45 Flutter tests pass, analyzer file liên quan sạch, Android debug APK build thành công; không đổi nghiệp vụ/API/schema/dependency (AC1-AC7)

## Amendment palette xanh — đã duyệt
- [x] T6 main session: chủ dự án duyệt đổi màu vệt CTA sang semantic primary xanh, giữ nguyên ba vị trí và behavior (AC1-AC4)
- [x] T7 mobile: CTA kế thừa primary xanh semantic; widget tests light/dark, Reduce Motion, contrast/semantics và full suite `95/95` pass (AC2-AC5)
- QA/performance follow-up 2027-01-01: giữ nguyên nhịp viền `4 giây`, phạm vi CTA và hành vi Reduce Motion/lifecycle; painter nghe controller trực tiếp và cache `PathMetric` theo kích thước. Focused CTA/nền suite đạt `14/14`, full Flutter suite `110/110`, analyzer không có error/warning (12 info-level); chưa dùng kết quả SurfaceFlinger ở `9%` pin làm performance verdict, chờ phép đo `007` sau khi sạc.