# 001 - Khởi đầu và status
Trạng thái: Đã duyệt; amendment self-attestation 16+ được duyệt

## Mục tiêu
Giúp người dùng mới đăng ký/đăng nhập bằng Email OTP, xác minh độ tuổi, hoàn thành khảo sát cá nhân hóa và tạo nhân vật khởi đầu với chức nghiệp trong dưới 3 phút; đồng thời cho phép hiển thị Màn hình Status (thông số nhân vật) và quản lý xóa tài khoản cá nhân.

## Câu chuyện người dùng
- Là một người dùng mới (từ 16 tuổi), tôi muốn đăng nhập bằng Email OTP và hoàn thành khảo sát ngắn để tạo nhân vật với chức nghiệp phù hợp với mục tiêu sống của tôi.
- Là một người chơi, tôi muốn xem màn hình Status để biết cấp độ, XP, chức nghiệp và 3 chỉ số (STR, INT, FIN) của mình.
- Là một người dùng đã có tài khoản, tôi muốn khi đăng nhập lại bằng Email OTP sẽ được chuyển thẳng vào ứng dụng mà không cần khảo sát lại.
- Là một người dùng quan tâm đến quyền riêng tư, tôi muốn có thể xóa toàn bộ tài khoản và dữ liệu cá nhân bất kỳ lúc nào.

## Quy tắc
1. **Xác thực & Độ tuổi:**
   - Đăng nhập bằng Email OTP qua Supabase Auth.
   - Bắt buộc tự xác nhận từ 16 tuổi (tích chọn checkbox) trước khi gửi OTP; đây là self-attestation, không phải xác minh tuổi độc lập.
   - Sau OTP, server ghi thời điểm và phiên bản chính sách attestation; không thu thập ngày sinh. Hồ sơ và tính năng giới hạn 16+ chỉ được tạo/dùng khi server có attestation còn hiệu lực.
   - Người dùng cũ phải tự xác nhận lại vì checkbox trước đây chỉ tồn tại ở client và chưa được lưu server-side.
   - Khi khôi phục phiên, `AuthCheck` kiểm tra attestation hiện hành qua RPC chỉ đọc; nếu thiếu hoặc hết hiệu lực thì yêu cầu tự xác nhận trước khi điều hướng.
   - Nếu không xác nhận đủ 16 tuổi, hệ thống ngăn không cho gửi OTP hoặc tạo hồ sơ.
2. **Tên nhân vật & Khảo sát:**
   - Người dùng nhập Tên nhân vật (Display Name / Nickname).
   - Khảo sát bao gồm:
     - Mục tiêu chính: Thể lực & Sức khỏe (`STR`), Năng suất & Trí tuệ (`INT`), Quản lý Tài chính (`FIN`).
     - Số phút rảnh mỗi ngày: `5`, `15`, hoặc `30` phút.
     - Mức vận động hiện tại: `Ít vận động`, `Vừa phải`, `Thường xuyên`.
3. **Chức nghiệp & Chỉ số khởi đầu:**
   - 3 Chức nghiệp chính:
     - **Chiến binh** (Ưu tiên chỉ số STR)
     - **Học giả** (Ưu tiên chỉ số INT)
     - **Thương nhân** (Ưu tiên chỉ số FIN)
   - Thông số khởi đầu: Cấp 1, XP 0 (cần 100 XP để lên Cấp 2). Mỗi chỉ số cơ bản ban đầu = 1. Chức nghiệp được chọn sẽ cộng +1 vào chỉ số ưu tiên tương ứng (VD: Chiến binh -> STR = 2, INT = 1, FIN = 1).
   - Chức nghiệp không thể thay đổi sau khi tạo nhân vật trong phạm vi MVP.
4. **Phân định luồng người dùng:**
   - Người dùng mới chưa có profile -> Chuyển vào luồng Khảo sát & Chọn chức nghiệp.
   - Người dùng cũ đã có profile -> Chuyển thẳng tới Màn hình Status / Dashboard.
5. **Màn hình Status (Thông số nhân vật):**
   - Hiển thị: Tên nhân vật, Chức nghiệp (Icon + Tên), Cấp độ (Level 1), Thanh XP (0/100 XP), 3 chỉ số (`STR`, `INT`, `FIN`).
6. **Xóa tài khoản:**
   - Nút "Xóa tài khoản" nằm trong Cài đặt cá nhân.
   - Khi xóa tài khoản: Thực hiện xóa sạch tài khoản khỏi Supabase Auth (`auth.users`) và xóa dữ liệu hồ sơ cá nhân liên quan trong bảng `public.profiles`.

## Tiêu chí chấp nhận
- **AC1:** Khi người dùng chưa tích chọn xác nhận đủ 16 tuổi, client không gửi OTP; server từ chối tạo hồ sơ hoặc cho phép tính năng 16+ nếu không có attestation hiện hành.
- **AC2:** Khi người dùng mới hoàn thành khảo sát và chọn chức nghiệp, hệ thống khởi tạo profile với Cấp 1, XP 0, 3 chỉ số theo quy định (chỉ số ưu tiên = 2, hai chỉ số còn lại = 1) và hiển thị đúng trên Màn hình Status.
- **AC3:** Khi người dùng đã có tài khoản đăng nhập lại bằng Email OTP, hệ thống nhận diện hồ sơ đã tồn tại và điều hướng thẳng vào Màn hình Status thay vì hiển thị khảo sát.
- **AC4:** Đảm bảo bảo mật Row Level Security (RLS) trên Supabase: Người dùng A chỉ đọc được hồ sơ của mình, không thể truy cập hồ sơ của B; client không được INSERT/UPDATE trực tiếp hồ sơ. Tạo hồ sơ và mọi cập nhật tiến trình chỉ qua RPC server được cấp phép, có kiểm tra người dùng hiện tại.
- **AC5:** Khi người dùng chọn "Xóa tài khoản" và xác nhận, hệ thống xóa sạch dữ liệu cá nhân trong bảng `profiles` và tài khoản trong `auth.users`, sau đó đăng xuất về màn hình khởi đầu.
- **AC6:** Attestation chỉ ghi nhận user đã tự khai từ 16 tuổi trở lên, thời điểm và phiên bản chính sách; không lưu ngày sinh, không cho client tự ghi DB và được xóa cùng tài khoản.

## Ngoài phạm vi
- Thay đổi chức nghiệp hoặc sửa đổi thông số nhân vật sau khi hoàn thành Onboarding trong MVP.
- Đăng nhập qua mạng xã hội (Google, Apple Sign-In).
- Tùy chỉnh avatar nhân vật nâng cao (dùng avatar/icon mặc định theo chức nghiệp).

## Câu hỏi còn mở
- Không có.

## Amendment đã duyệt — vị trí xóa tài khoản
- Chủ dự án duyệt ngày 2026-12-31 chuyển điểm vào thao tác xóa tài khoản từ `Status` sang `Settings`; dialog xác nhận, RPC `delete_user_account()` và kết quả đăng xuất/xóa dữ liệu không đổi.

