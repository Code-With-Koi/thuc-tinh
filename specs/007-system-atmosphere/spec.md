# 007 - Không gian Hệ thống
Trạng thái: Đã duyệt

## Mục tiêu
Tạo bầu không khí khoa học viễn tưởng nhất quán cho toàn bộ MVP bằng nền nhiều lớp HUD và không gian chuyển động nhẹ, đồng thời giữ nội dung dễ đọc, giao diện native và hiệu năng phù hợp thiết bị di động.

## Câu chuyện người dùng
- Là người chơi, tôi muốn cảm nhận “Hệ thống” hiện diện xuyên suốt ứng dụng mà không bị hiệu ứng làm phân tâm khi đọc hoặc thao tác.
- Là người dùng, tôi muốn hiệu ứng tự giảm hoặc tắt khi thiết bị bật Reduce Motion hay ứng dụng ở nền.
- Là người chơi, tôi muốn được báo rõ khi cấp độ mở thêm truyện hoặc khi server xác nhận mở khóa tính năng.

## Phạm vi
- Nền dùng chung cho các màn hình MVP: `AuthCheckScreen`, `LoginScreen`, `OnboardingScreen`, `StatusScreen`, `QuestsScreen`, `StoriesScreen`, `SettingsScreen`.
- Phối hợp các lớp HUD/vector chuyển động chậm với chiều sâu không gian thưa (ví dụ điểm sao/parallax nhẹ); không yêu cầu cảnh 3D.
- Giữ semantic theme/tokens của `005` với palette xanh dương theo amendment đã duyệt; nội dung và điều khiển vẫn ở foreground có bề mặt/độ tương phản phù hợp.
- Hỗ trợ hiển thị thông báo unlock do server xác nhận; không tự suy diễn unlock tính năng từ XP/cấp ở client.
- Giữ nguyên nghiệp vụ, nội dung nhiệm vụ/truyện và hợp đồng hiện có nếu không có phê duyệt riêng.

## Quy tắc
1. Đây là ngoại lệ có chủ đích cho quy tắc không hiệu ứng trang trí trong `005`; chỉ triển khai khi spec và plan `007` được duyệt.
2. Không thêm dependency hoặc tải asset qua mạng. Ưu tiên vẽ bằng Flutter/Material hiện có; mọi dependency/schema/API mới phải được trình duyệt riêng trước khi triển khai.
3. Chuyển động chỉ mang tính bầu không khí, không mang thông tin, không đổi kích thước/bố cục và không tranh chấp thao tác.
4. Tôn trọng Reduce Motion, lifecycle nền/foreground và theme sáng/tối; trạng thái tĩnh vẫn phải hoàn chỉnh, dễ đọc và có nhận diện tương đương.
5. Không phủ hiệu ứng lên chữ/nút theo cách làm giảm tương phản; nội dung quan trọng không được truyền tải chỉ bằng màu hoặc animation.
6. XP, cấp độ, chỉ số và quyết định mở khóa vẫn lấy từ server; client chỉ trình bày dữ liệu server trả về.
7. Không hiện thông báo mở khóa tính năng nếu server không trả sự kiện unlock theo hợp đồng được duyệt. Không tạo hoặc suy đoán hợp đồng RPC trong lúc thực thi `007`.

## Tiêu chí chấp nhận
- **AC1:** Tất cả màn hình trong phạm vi có nền cùng ngôn ngữ thị giác HUD + không gian, phù hợp theme sáng/tối và không làm thay đổi nghiệp vụ hay điều hướng.
- **AC2:** Nền không che nội dung, không gây overflow/layout shift; vùng tương tác giữ đủ hit target và nội dung cuộn/keyboard vẫn hoạt động.
- **AC3:** Khi chuyển động được bật, hiệu ứng chậm, giới hạn và không làm giảm khả năng đọc; khi Reduce Motion bật, có trạng thái tĩnh hoặc chuyển tiếp tối thiểu theo tùy chọn hệ thống.
- **AC4:** Animation dừng/giảm khi ứng dụng không active hoặc màn hình không hiển thị; khởi động/chuyển màn hình không nháy màu hoặc tạo khung nền sai theme.
- **AC5:** Widget tests bao phủ theme sáng/tối, Reduce Motion, kích thước 320 logical px, cỡ chữ lớn và trạng thái loading/error/empty đại diện; không phát sinh exception/layout overflow.
- **AC6:** Kiểm tra trực quan trên Android emulator/thiết bị cho toàn bộ phạm vi; đánh giá độ đọc, safe area, pin/nhiệt và độ mượt trên thiết bị mục tiêu. Baseline performance là máy Android vật lý 60 Hz thuộc nhóm cấu hình thấp nhất còn hỗ trợ MVP; ghi model, phiên bản Android, RAM và refresh rate thực tế trước khi đo. Chạy ba lượt frame-pacing trên profile build: frame chậm hơn `16,7 ms` không quá `1%`, không có chuỗi từ ba frame chậm liên tiếp. Trên release build, so sánh motion bật với Reduce Motion trong hai lượt 30 phút ở điều kiện màn hình, độ sáng và mạng tương đương: mức hao pin thêm không quá 2 điểm phần trăm và thermal status không vượt `LIGHT`. Chỉ chấp nhận frame metrics/timestamps hợp lệ; widget tests, emulator và snapshot nhiệt ngắn không đủ để kết luận đạt pin/nhiệt. Xác minh iOS là riêng biệt; không suy rộng kết quả Android sang iOS.
- **AC7:** Dialog sau completion tiếp tục trình bày kết quả XP/cấp do server trả về; chỉ liệt kê unlock tính năng khi có sự kiện từ hợp đồng server được duyệt, không suy luận sự kiện từ cấp ở client.
- **AC8:** Không thay schema/API, không thêm dependency, không thay nội dung truyện/nhiệm vụ và không thay tính toán XP/cấp/chỉ số nếu chưa có phê duyệt riêng.

## Ngoài phạm vi
- Cảnh 3D tương tác, shader nặng, âm thanh, rung liên tục, nội dung sinh động theo thời gian thực hoặc hiệu ứng gameplay.
- Thay đổi màu thương hiệu, thiết kế lại chức năng từng màn hình, nội dung truyện/nhiệm vụ hoặc quy tắc mở khóa hiện có.
- Tự quyết định hay tính XP, cấp độ, chỉ số hoặc mở khóa trên client.
- Thay đổi RPC/schema để gửi sự kiện unlock; đây là câu hỏi cần hợp đồng và phê duyệt riêng.

## Câu hỏi còn mở
- Đề xuất payload unlock tính năng nằm trong `plan.md` nhưng chưa được duyệt; AC7 cho feature unlock chỉ được triển khai sau phê duyệt API/schema riêng. Điều này không chặn phần nền và popup level/story thuộc phạm vi 007.
- iOS cần xác minh riêng trên thiết bị/macOS-capable CI; baseline Android đã được chốt trong amendment dưới đây.

## Hạn chế đã biết
- Appllama MCP hiện không khả dụng trong phiên; không thể thực hiện nghiên cứu màn hình tham khảo trực tiếp.

## Amendment đã duyệt — palette xanh dương
- Nền Hệ thống tiếp tục lấy màu từ theme semantic, nay kế thừa palette xanh dương toàn app của `005`; không đổi motion, lifecycle hoặc hành vi nền.

## Amendment đã duyệt — baseline performance
- Baseline đo là máy Android vật lý 60 Hz thuộc nhóm cấu hình thấp nhất còn hỗ trợ MVP; thiết bị được chủ dự án duyệt là vivo V23e (V2116), Android 13, RAM 8 GB, 1080×2400/60 Hz. Mỗi lần đo vẫn phải ghi build, model, phiên bản Android, RAM và refresh rate thực tế.
- Frame pacing được đo ba lượt trên profile build: frame dài hơn `16,7 ms` tối đa `1%`, không có chuỗi từ ba frame chậm liên tiếp. Pin/nhiệt được so sánh trên release build bằng A/B 30 phút motion bật và Reduce Motion, với điều kiện màn hình/độ sáng/mạng tương đương; pin hao thêm tối đa 2 điểm phần trăm, thermal status tối đa `LIGHT`.
- Chỉ dùng frame evidence có timestamp/metrics hợp lệ. Emulator hiện tại và snapshot nhiệt ngắn không thể chứng minh tiêu chí pin/nhiệt trên thiết bị mục tiêu; iOS cần xác minh riêng.

## Amendment đã duyệt — vệt sao băng ambient
- Chủ dự án duyệt ngày 2026-12-31 tối đa 5 vệt sao băng mảnh trong chu kỳ nền hiện có 48 giây; mỗi vệt bay khoảng 1 giây, cách nhau xấp xỉ 9–10 giây và không chồng lấp nhau.
- Vệt chỉ trang trí, không có semantics/hit target, không đi qua vùng chữ/điều khiển với độ tương phản gây nhiễu; khi Reduce Motion bật, trạng thái nền tĩnh không vẽ vệt chuyển động. Tôn trọng lifecycle foreground/background và `TickerMode` như animation hiện có.
- Có thể giản lược nét thẳng HUD/background dư và nét góc lặp với viền card liên tục; không đổi nội dung, tương tác, nghiệp vụ hoặc contract unlock.
- Giữ nguyên toàn bộ ngưỡng AC6. Sau triển khai phải đo lại frame pacing và A/B release trên thiết bị mục tiêu; baseline hiện có vượt ngưỡng presentation `1%`, nên không được suy ra motion mới đạt hiệu năng hoặc đóng T7.
