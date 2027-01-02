# Plan 011 - Xếp hạng tự nguyện trong nhóm
Trạng thái: Contract schema/API/RLS đã duyệt; T5/T6 hoàn tất trong phạm vi local đã duyệt, gồm QA runtime/visual-flow iOS; chủ dự án báo iOS build thành công. T7 còn pending full-motion review và đo hiệu năng release.
Phụ thuộc: `010 T7`, `011 T3` và `009 T9` (iOS build được chủ dự án báo đạt); guild contract `010` và age attestation `001`.

## Contract schema, API và RLS đã duyệt
- `guild_ranking_preferences(guild_id, user_id, opted_in, active_from, updated_at)` có khóa `(guild_id,user_id)`; RLS bật, không cấp đọc/ghi trực tiếp cho client. Opt-in/out chỉ qua RPC và yêu cầu active membership.
- RPC `set_guild_ranking_opt_in(p_guild_id, p_enabled)` không nhận user ID; bật lại cập nhật `active_from=now()` để bắt đầu score mới. Tắt ngay lập tức chặn chính user đọc bảng và loại user khỏi kết quả.
- RPC `get_monthly_guild_ranking(p_guild_id)` chỉ trả kỳ UTC hiện tại, nickname per-profile, tổng XP tháng và competition rank. Từ chối nếu caller không phải active member đang opted-in của guild đó.
- Amendment được chủ dự án duyệt ngày 2026-12-30: RPC `get_my_guild_ranking_preference(p_guild_id)` chỉ cho active member đọc preference của chính mình, trả `guild_id`, `opted_in` và kỳ UTC server chọn; mặc định chưa có preference là opted-out. Không trả user ID, membership ID, epoch hoặc điểm; anon và non-member bị từ chối.
- Score là `sum(user_quests.xp_awarded)` từ completion catalog (nguồn ghi XP server-owned) có `completed_at` trong tháng UTC và không sớm hơn giá trị muộn hơn giữa `joined_at` và `active_from`; chỉ membership active/opt-in hiện tại được xếp. Không tính quest cá nhân, XP client hoặc điểm từ kỳ/opt-in cũ; không dựa vào trạng thái `approved` hiện tại để xóa XP đã ghi hợp lệ.
- `rank()` theo tổng XP giảm dần; bằng điểm thì cùng hạng kiểu 1,1,3. Không lưu snapshot/historical leaderboard; account deletion/member leave loại người khỏi query theo cascade/active membership.
- Mọi bảng bật RLS; client không đọc source preference/quest rows của người khác. RPC `SECURITY DEFINER` pin search_path, xác thực `auth.uid()`/membership/opt-in và chỉ grant execute authenticated.
- Không thêm push notification hoặc hiệu ứng gameplay gây thúc ép.

## Kiểm thử và xác minh
- pgTAP cho membership/RLS, nhiều guild với opt-in độc lập, opt-in/out/reset, giả mạo score, current UTC window, leave/delete và tie-break.
- Flutter tests cho disclosure, tham gia/ẩn, loading/empty/error, text scale và màn hình hẹp.
- Kiểm chứng ngày 2026-12-30 và cập nhật trong phiên này: pgTAP full suite 14 tệp/363 assertions (ranking 52/52), gồm ba ca thiếu age attestation; Flutter full suite 85/85 ở lần xác minh trước, guild widget/model suites 33/33 ở lần chạy hiện tại, ranking-specific 8/8 (5 widget, 3 model); schema lint `public,private` sạch; analyzer không lỗi (9 info-level); Android debug APK build đạt. Android emulator local đã được xem ở hai theme cho disclosure/opt-in, bảng opted-in, opt-out và mở lại; iPhone 17 Pro đã được xem trực tiếp trạng thái mặc định/disclosure, bảng opted-in với payload server và opt-out. DB local read-only xác nhận preference cuối `false`; không thấy clipping. Chưa quay/rà full-motion frame-by-frame hoặc đo fps release. Appllama MCP không khả dụng.
- QA safety xem tác động so sánh xã hội, áp lực và khả năng ẩn/rời.

## Điều kiện nghiệm thu
- Contract ranking/scoring/quyền xem/RLS đã duyệt và T5 đã được giao; không phát hành hosted trước khi contract `010` được triển khai/xác minh và có phê duyệt release riêng.
- Không dùng dữ liệu vị trí/health thô hoặc công khai ngoài nhóm.

## Đề xuất UI Nháp
- Chỉ thiết kế luồng opt-in/disclosure, bảng nhóm, opt-out và empty/error states; phụ thuộc navigation và quyền membership của `010`.
- Chỉ dùng nhãn kỳ/nickname/điểm/hạng phù hợp với tie-break và quest eligibility đã chốt; không tạo thứ hạng mẫu ở client. UI không tự ghép profile; chỉ dùng response đã duyệt bên dưới.
- Áp dụng UI library theo amendment `009` đã duyệt; chủ dự án báo iOS build của `009 T9` thành công. QA runtime/visual-flow iOS đã được thực hiện cho trạng thái opted-out, opted-in và opt-out; không thêm API/schema ngoài RPC preference đã duyệt riêng. Full-motion review và fps release vẫn pending.

## Amendment đã duyệt — nickname trong response ranking
- `get_monthly_guild_ranking(p_guild_id)` thay response key `alias` bằng `nickname` lấy từ `profiles.nickname`; giữ kỳ UTC hiện tại, tổng XP, competition rank và mọi scoring/window checks.
- RPC chỉ trả nickname cho opted-in active members; caller cũng phải là active member đã opt-in. Opt-out loại ngay khỏi kết quả và chặn quyền xem; không lộ user ID/email, không có global/public ranking.
- Trước opt-in, disclosure phải nêu nickname hồ sơ cùng XP/thứ hạng tháng sẽ được hiển thị cho active members đang opt-in trong cùng guild; người dùng có thể opt-out để ẩn lại ngay.
- Không đổi database schema; chỉ đổi API response semantics cùng model/UI. Cần pgTAP cho membership, opt-in/out, account deletion và privacy; giữ hosted release gate hiện tại.