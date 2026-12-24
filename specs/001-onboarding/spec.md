# 001 - Khởi đầu và status
Trạng thái: Đã duyệt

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
   - Bắt buộc xác nhận từ 16 tuổi (tích chọn checkbox xác nhận đủ 16 tuổi) trước khi thu thập bất kỳ dữ liệu cá nhân nào.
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
   - Nút "Xóa tài khoản" nằm trong Màn hình Status / Cài đặt cá nhân.
   - Khi xóa tài khoản: Thực hiện xóa sạch tài khoản khỏi Supabase Auth (`auth.users`) và xóa dữ liệu hồ sơ cá nhân liên quan trong bảng `public.profiles`.

## Tiêu chí chấp nhận
- **AC1:** Khi người dùng chưa tích chọn xác nhận đủ 16 tuổi, hệ thống ngăn không cho gửi Email OTP hoặc tạo hồ sơ.
- **AC2:** Khi người dùng mới hoàn thành khảo sát và chọn chức nghiệp, hệ thống khởi tạo profile với Cấp 1, XP 0, 3 chỉ số theo quy định (chỉ số ưu tiên = 2, hai chỉ số còn lại = 1) và hiển thị đúng trên Màn hình Status.
- **AC3:** Khi người dùng đã có tài khoản đăng nhập lại bằng Email OTP, hệ thống nhận diện hồ sơ đã tồn tại và điều hướng thẳng vào Màn hình Status thay vì hiển thị khảo sát.
- **AC4:** Đảm bảo bảo mật Row Level Security (RLS) trên Supabase: Người dùng A chỉ có thể đọc và sửa dữ liệu hồ sơ của chính mình, không thể truy cập dữ liệu của B.
- **AC5:** Khi người dùng chọn "Xóa tài khoản" và xác nhận, hệ thống xóa sạch dữ liệu cá nhân trong bảng `profiles` và tài khoản trong `auth.users`, sau đó đăng xuất về màn hình khởi đầu.

## Ngoài phạm vi
- Thay đổi chức nghiệp hoặc sửa đổi thông số nhân vật sau khi hoàn thành Onboarding trong MVP.
- Đăng nhập qua mạng xã hội (Google, Apple Sign-In).
- Tùy chỉnh avatar nhân vật nâng cao (dùng avatar/icon mặc định theo chức nghiệp).

## Câu hỏi còn mở
- Không có.

