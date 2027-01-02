# 011 - Xếp hạng tự nguyện trong nhóm
Trạng thái: Quyết định sản phẩm và contract schema/API/RLS đã duyệt; `011 T5` UI/service/model và `T6` QA source/tests hoàn tất trong phạm vi local đã duyệt. QA runtime/visual-flow iOS đã xác nhận trạng thái mặc định, opted-in/server board và opt-out; full-motion/performance review của `T7` còn pending.

## Mục tiêu
Đề xuất bảng xếp hạng nhẹ, tự nguyện, gắn với mục tiêu đời thực mà không biến dữ liệu cá nhân thành bảng công khai hoặc tạo áp lực duy trì chuỗi ngày.

## Câu chuyện người dùng
- Là thành viên một nhóm riêng, tôi muốn xem tiến độ đóng góp tương đối trong một khoảng thời gian rõ ràng.
- Là người dùng, tôi muốn tự chọn tham gia/ẩn mình và không bị nhắc nhở hay phạt khi tạm nghỉ.
- Là người dùng, tôi không muốn vị trí, bước chân, chỉ số cá nhân hay lịch sinh hoạt bị công khai.

## Phạm vi đề xuất
- Xếp hạng chỉ trong nhóm riêng đã tham gia, bật theo opt-in; không có leaderboard toàn cầu hoặc tìm kiếm người lạ.
- Kỳ xếp hạng theo tháng UTC; tính XP hợp lệ từ quest catalog được server ghi nhận, bao gồm cả self-report, không bao gồm nhiệm vụ cá nhân.
- Bảng hiển thị điểm kỳ và thứ hạng; điểm bằng nhau đồng hạng theo kiểu competition rank (1, 1, 3). Không dùng bước chân thô, health data hoặc giá trị do client tự gửi.
- Chỉ tính XP thực sự được server ghi nhận từ completion quest catalog trong tháng UTC khi người dùng vừa là thành viên vừa đang opt-in; không tính hồi tố.
- Mặc định không tham gia; bảng chỉ hiển thị nickname nhân vật đã được duyệt, tổng XP tháng và thứ hạng cho thành viên active đang opt-in.

## Quy tắc
1. Không tham gia là mặc định an toàn; có thể ẩn khỏi bảng và rời nhóm mà không mất tiến trình.
2. Server tính điểm, kỳ xếp hạng, tie-break và quyền xem; client không thể tự ghi/xếp hạng.
3. Không có chuỗi ngày phạt, mất XP, cảnh báo thúc ép hoặc thông báo gây FOMO.
4. Nhiệm vụ tự tạo không được tính điểm trong bản đề xuất ban đầu; mọi thay đổi cần hợp đồng được duyệt.
5. Không hiển thị email/tên pháp lý/vị trí/health data. Nickname nhân vật chỉ được trả trong bảng cùng guild cho người xem active member đã opt-in; mọi bảng mới bật RLS nếu được duyệt.
6. Không thay schema/API trước khi chủ dự án duyệt contract riêng.

## Tiêu chí chấp nhận đề xuất
- **AC1:** Chỉ người tự nguyện tham gia mới có mặt; chỉ thành viên hợp lệ của cùng nhóm được đọc bảng.
- **AC2:** Điểm và thứ hạng được tính server-side từ nguồn completion hợp lệ; client không sửa được điểm, thứ tự hoặc kỳ.
- **AC3:** UI cho phép tham gia/ẩn/rời, giải thích dữ liệu được hiển thị và không làm ảnh hưởng XP/cấp/chỉ số cá nhân.
- **AC4:** Bảng không hiển thị bước chân, dữ liệu sức khỏe, địa điểm, lịch hoạt động, email, tên pháp lý hay user ID; chỉ nickname hồ sơ, XP và hạng được phép theo opt-in.
- **AC5:** Không có thông báo/chuỗi phạt gây áp lực; trạng thái rỗng và kỳ mới được trình bày trung tính.
- **AC6:** DB tests xác nhận RLS, opt-in, kỳ hạn và từ chối giả mạo; widget tests xác nhận disclosure, opt-out và layout/accessibility.
- **AC7 (amendment):** `get_monthly_guild_ranking` chỉ trả `nickname` của opted-in active members cho caller cũng là active member đã opt-in; opt-out/non-member không lấy được bảng, và không có nickname/email/user ID trong response ngoài phạm vi này.

## Ngoài phạm vi
- Bảng toàn cầu/công khai, tiền thưởng, mua bán, health leaderboard, push streaks hoặc so sánh người không cùng nhóm.
- Thay đổi quest/XP contract hoặc ghi tiến trình trực tiếp từ app.

## Quyết định và contract đã duyệt
- Bảng riêng trong guild, opt-in, kỳ tháng UTC; điểm là XP server-awarded từ quest catalog, kể cả self-report hợp lệ, chỉ tính completion trong lúc vừa là thành viên vừa opt-in. Quest cá nhân không được tính.
- Điểm bằng nhau đồng hạng và dùng competition ranking (1, 1, 3). Opt-out ẩn người dùng khỏi bảng và chặn quyền xem bảng; nếu opt-in lại trong cùng kỳ thì bắt đầu tính mới từ thời điểm bật lại.
- Người 16–17 được opt-in theo cùng quy tắc; chỉ nickname/điểm/hạng được hiển thị cho người đọc đủ quyền, không có health/location data hay thông báo gây áp lực.
- API/RLS được chốt trong `plan.md`: score truy vấn động từ `user_quests.xp_awarded`, không lưu snapshot; chỉ kỳ UTC hiện tại và chỉ active members đã opt-in được xem. Người dùng nhiều guild có preference riêng cho từng guild.
- Amendment được duyệt ngày 2026-12-30 bổ sung RPC chỉ đọc `get_my_guild_ranking_preference(p_guild_id)` để caller active member khôi phục trạng thái opt-in của chính mình; chỉ trả guild, boolean opt-in và kỳ UTC server chọn, không trả ID người dùng/membership, epoch hoặc điểm. Không có quyền cho anon/non-member.
- Contract gốc không tự cấp quyền migration/API implementation hoặc phát hành; amendment RPC preference đã được duyệt và triển khai local riêng. Phát hành vẫn phụ thuộc contract `010` và age attestation `001`.

## Đề xuất giao diện Nháp — phụ thuộc `010` và contract điểm
- Dự kiến có disclosure/opt-in, trạng thái tham gia, bảng của nhóm hiện tại, empty state và điều khiển ẩn/rời; không có bảng toàn cục hoặc người lạ.
- Chỉ hiển thị kỳ, nickname và điểm/thứ hạng đúng dữ liệu server trả về sau khi người dùng đồng ý; không tự chọn kỳ, tính điểm, tie-break hoặc tạo mẫu thứ hạng ở client.
- Loading/error/empty/kỳ mới trình bày trung tính; không streak, nhắc gây FOMO, cảnh báo mất thứ hạng hoặc biểu đồ gây áp lực.
- Dùng Forui/Phosphor theo amendment `009` đã duyệt sau khi T9 xác minh tương thích. Không triển khai trước khi contract `010` và contract server được duyệt.

## Amendment đã duyệt — nickname trong bảng ranking
- Chủ dự án duyệt ngày 2026-12-31 thay alias random trong response `get_monthly_guild_ranking` bằng `profiles.nickname`.
- Nickname chỉ xuất hiện trong bảng guild khi cả người được xếp hạng và caller đều là active member đã opt-in; opt-out chặn quyền đọc và loại nickname ngay khỏi kết quả. Không có bảng công khai/global, email, tên pháp lý hoặc user ID.
- Không đổi schema; chỉ đổi response field/API semantics và model/UI. Cần pgTAP cho membership/opt-in/non-member denial, opt-out, account deletion và không lộ ID; không deploy hosted hoặc phát hành theo amendment này.