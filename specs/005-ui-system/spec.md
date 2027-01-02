# 005 - Hệ thống giao diện và tài nguyên dùng chung
Trạng thái: Đã duyệt

## Mục tiêu
Tạo một ngôn ngữ giao diện Flutter nhất quán, native, dễ bảo trì cho các màn hình MVP hiện có; cung cấp theme, tokens, widgets, extensions và tiện ích dùng lại mà không thay đổi nghiệp vụ, dữ liệu hay API.

## Câu chuyện người dùng
- Là người chơi, tôi muốn giao diện dễ đọc, nhất quán và hoạt động tốt ở giao diện sáng/tối, cỡ chữ lớn và nhiều kích thước màn hình.
- Là người dùng, tôi muốn mỗi thao tác, trạng thái đang tải, rỗng, lỗi và thành công được phản hồi rõ ràng, có thể tiếp cận.
- Là đội phát triển mobile, tôi muốn có các thành phần UI dùng chung để sửa một lần và giữ nhất quán giữa các màn hình.

## Phạm vi
- Các màn hình hiện có: `AuthCheckScreen`, `LoginScreen`, `OnboardingScreen`, `StatusScreen`, `QuestsScreen`, `StoriesScreen`, `SettingsScreen`.
- Tài nguyên Flutter chỉ trong `apps/mobile/`: theme/tokens, widgets, extensions và tiện ích layout.
- Giữ nguyên hợp đồng Supabase, schema và nghiệp vụ, ngoại trừ các amendment được duyệt riêng trong `001`, `004`, `010` và `011`; chỉ thêm dependency theo phê duyệt cụ thể.
- Min Dart SDK nâng lên `3.4.0` để đáp ứng yêu cầu của `flutter_timezone` trên AGP 9, theo phê duyệt của người chủ dự án.
- `StoriesScreen` giữ nguyên hành vi và nội dung theo spec/plan `003` đã duyệt; tasks hoàn tất không thay thế yêu cầu duyệt tài liệu.

## Quy tắc
1. Dùng Material 3 và các widget Flutter native; chỉ được thêm `timezone: ^0.9.4` và `flutter_timezone: ^5.1.1` cho AC4 của `004`, mọi dependency khác cần xin phép.
2. Tôn trọng theme hệ thống, có theme sáng và tối với semantic `ColorScheme`; màn hình không tự đặt màu nền/màu chữ rải rác.
3. Dùng palette xanh dương/xanh navy theo theme sáng/tối; mọi màn hình lấy màu từ semantic `ColorScheme`, còn lỗi/thành công giữ màu ngữ nghĩa.
4. Dùng hệ khoảng cách cơ sở 4/8, bán kính nhất quán cho input, card và vùng lớn; icon chrome dùng Material Icons, không dùng emoji làm icon.
5. Tách UI khỏi truy cập dữ liệu/nghiệp vụ; shared widgets nhận dữ liệu/callback qua tham số và không gọi service.
6. Các màn hình có thể cuộn phải xử lý bàn phím, safe area và nội dung dài; dùng `LayoutBuilder`/constraints thay cho kích thước cố định. Trên màn hình rộng, giữ bề rộng nội dung dễ đọc.
7. Mọi tương tác có nhãn ngữ nghĩa; vùng chạm tối thiểu 48 logical pixels; hỗ trợ cỡ chữ hệ thống và không dùng màu làm dấu hiệu duy nhất.
8. Các luồng dữ liệu phải có trạng thái loading, empty (nếu hợp lệ), error có hướng xử lý/retry, và success; không che nội dung bằng thanh điều hướng hay bàn phím.
9. Không thêm hiệu ứng trang trí ngoài motion được duyệt rõ trong `007`; ưu tiên phản hồi Material mặc định, tôn trọng Reduce Motion và không làm dịch chuyển layout khi nhấn.

## Tiêu chí chấp nhận
- **AC1:** Toàn bộ màn hình trong phạm vi lấy màu/chữ/hình dạng từ theme/tokens dùng chung và hiển thị đúng ở theme sáng lẫn tối.
- **AC2:** Có cấu trúc tái sử dụng cho widgets, extensions và tiện ích layout trong `apps/mobile/lib/ui/core/`; widget dùng chung không phụ thuộc trực tiếp vào service hoặc repository.
- **AC3:** Luồng OTP/tuổi, khảo sát, status, nhiệm vụ, truyện và cài đặt giữ nghiệp vụ theo spec tương ứng; điểm vào xóa tài khoản theo `001` được đặt trong Settings, còn dialog/RPC/kết quả xóa không đổi.
- **AC4:** Không có overflow/unbounded constraint ở kích thước điện thoại hẹp (320 logical px), điện thoại phổ biến, màn hình rộng và cỡ chữ hệ thống lớn; nội dung cuộn vẫn tới được.
- **AC5:** Điều khiển có nhãn/semantics, vùng chạm đạt tối thiểu 48 logical pixels, text có độ tương phản tối thiểu 4.5:1 và trạng thái không chỉ phân biệt bằng màu.
- **AC6:** Widget tests kiểm tra theme sáng/tối, trạng thái dùng chung và layout đại diện; `flutter analyze` không có lỗi mới, test liên quan chạy đạt.
- **AC7:** Các màn hình và luồng được mở trên Android emulator hoặc thiết bị được hỗ trợ để kiểm tra trực quan; không tuyên bố UI hoàn tất chỉ dựa trên đọc mã.
- **AC8:** Không thay đổi schema/API hoặc thêm dependency nếu không có amendment riêng được duyệt; các response nickname chỉ theo contract `010`/`011` đã duyệt. Không ghi secrets và không sửa ngoài `apps/mobile/` (ngoại trừ tài liệu spec/tasks do phiên chính quản lý); WebView và dependency liên quan bị trì hoãn tới khi có URL app-specific.
- **AC9:** `SettingsScreen` cho chọn giờ nhắc; lựa chọn được lưu và lập lịch tối đa một thông báo mỗi ngày vào giờ địa phương. Tắt nhắc hủy lịch, khởi động lại app không làm mất giờ đã chọn.

## Ngoài phạm vi
- Thay đổi quy tắc XP/cấp/chỉ số, xác thực, nội dung nhiệm vụ/truyện, backend, schema hoặc API.
- Thêm thư viện UI/icon/state management ngoài ngoại lệ timezone đã duyệt.
- Triển khai fallback nhiệm vụ đi bộ; đây vẫn là khoảng trống cần làm rõ theo spec `004`.
- Thiết kế lại chức năng Stories khi `003` chưa được duyệt.

## Câu hỏi còn mở
- Không có.

## Hạn chế đã biết
- Appllama MCP hiện không khả dụng; không thể thực hiện bước nghiên cứu màn hình tham khảo trực tiếp. Không tuyên bố đã hoàn tất nghiên cứu Appllama.

## Amendment đã duyệt — Status/Settings và nội dung website chờ sẵn sàng
- Chủ dự án duyệt ngày 2026-12-31 làm mới phân cấp/bố cục `Status` và `Settings`, viền card liên tục, khoảng cách/padding rõ hơn và loại bỏ nét trang trí dư; dữ liệu, màu semantic, chức năng và luồng ngoài các amendment nêu dưới đây không đổi.
- Điểm vào xóa tài khoản ở `Status` chuyển sang phần tài khoản trong `Settings` theo `001`; dialog, RPC và hiệu ứng xóa không đổi.
- Thêm mục `Thông tin ứng dụng`, `Chính sách`, `Quyền và nghĩa vụ` và `FAQ` trong Settings. Vì chưa có URL app-specific, các mục tạm hiển thị unavailable/đang cập nhật; không nhúng root portfolio `https://huynhvanhuuan.id.vn`.
- WebView và package của nó được hoãn tới khi có các URL dành riêng cho Thức Tỉnh; chưa thêm dependency trong amendment này.

## Amendment đã duyệt — palette xanh dương toàn app
- Chủ dự án duyệt ngày 2026-12-30 thay nhận diện vàng/nâu bằng palette xanh dương trên toàn app. Theme sáng dùng primary `#174EA6`, on-primary trắng, background `#F4F7FC`, surface trắng và HUD phụ `#0E7490`; theme tối dùng primary `#8FC7FF`, on-primary `#08213D`, background `#071421`, surface `#102238` và HUD phụ `#59D6E8`.
- Màu ngữ nghĩa lỗi/thành công không bị đổi thành màu thương hiệu. Các swatch phải được kiểm tra contrast trước khi chốt triển khai; không thay hành vi hoặc nội dung.