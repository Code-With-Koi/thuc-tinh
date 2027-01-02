# Plan 001
Trạng thái: Đã duyệt; amendment self-attestation 16+ được duyệt
Phụ thuộc: Không (Bước khởi tạo).

## Dữ liệu
- `public.profiles`
  - `id`: uuid (Primary Key, default gen_random_uuid())
  - `user_id`: uuid (Foreign Key -> auth.users.id, UNIQUE, NOT NULL)
  - `nickname`: text (NOT NULL)
  - `class`: text (NOT NULL, enum: 'warrior', 'scholar', 'merchant')
  - `level`: integer (NOT NULL, default 1)
  - `xp`: integer (NOT NULL, default 0)
  - `str`: integer (NOT NULL, default 1)
  - `int`: integer (NOT NULL, default 1)
  - `fin`: integer (NOT NULL, default 1)
  - `survey_goal`: text
  - `survey_free_minutes`: integer
  - `survey_activity_level`: text
  - `created_at`: timestamptz (default now())
  - `updated_at`: timestamptz (default now())
- `public.user_age_attestations`:
  - `user_id`: uuid (Primary Key, Foreign Key -> `auth.users.id`, ON DELETE CASCADE)
  - `attested_at`: timestamptz (NOT NULL)
  - `policy_version`: text (NOT NULL, do server quyết định)
  - RLS bật; không cấp SELECT/INSERT/UPDATE/DELETE trực tiếp cho client. `profiles.age_verified` bị loại bỏ/không còn là nguồn quyết định.
- **RLS Policies (`public.profiles`):**
  - Enable RLS cho bảng `profiles`.
  - SELECT: `auth.uid() = user_id`
  - Không cấp INSERT/UPDATE trực tiếp cho client; `create_initial_profile` là luồng tạo hồ sơ duy nhất, còn tiến trình chỉ được cập nhật qua RPC server đã kiểm tra `auth.uid()` và quy tắc nghiệp vụ.
  - DELETE-own vẫn giới hạn bằng `auth.uid() = user_id`; xóa toàn bộ tài khoản phải dùng `delete_user_account` để xóa cả `auth.users` và hồ sơ liên quan.
  - `user_age_attestations` chỉ được ghi bởi RPC server và bị cascade khi xóa tài khoản.

## API / RPC
- **Auth (Supabase Auth Client):**
  - `signInWithOtp(email)` & `verifyOtp(email, token, type: Email)`
- **RPC `attest_age_16_plus()`:**
  - Không nhận user ID, ngày sinh hoặc policy version từ client; yêu cầu `auth.uid()` và ghi/refresh attestation theo phiên bản chính sách hiện hành ở server.
  - Idempotent nếu attestation hiện tại đã cùng policy version; khi policy đổi, ghi thời điểm và policy version mới. Chỉ lưu user ID, thời điểm và policy version; không lưu ngày sinh.
  - Được gọi sau OTP trước onboarding/điều hướng; phiên hiện có thiếu attestation phải hiện lại xác nhận trước khi mở nội dung giới hạn 16+.
- **RPC `has_current_age_attestation()`:**
  - RPC chỉ đọc, không tham số; trả về boolean theo `auth.uid()` và policy version hiện hành, không lộ thời điểm hay dữ liệu attestation.
  - Chỉ `authenticated` được gọi; dùng để `AuthCheck` yêu cầu tự xác nhận lại khi phiên cũ thiếu attestation hiện hành, không thay thế RPC ghi.
- **RPC `create_initial_profile`:**
  - Param: `nickname` (text), `class` (text), `goal` (text), `free_minutes` (int), `activity_level` (text)
  - Thao tác: Kiểm tra `auth.uid()` và attestation theo policy hiện hành. Nếu chưa xác nhận hoặc đã có profile thì báo lỗi. Ngược lại chèn record mới với `level = 1`, `xp = 0`.
  - Chỉ số: STR=1, INT=1, FIN=1. Thêm +1 vào chỉ số chính tùy thuộc `class` ('warrior' -> STR=2, 'scholar' -> INT=2, 'merchant' -> FIN=2).
- **Cổng tính năng 16+:** RLS đọc `profiles` và các RPC quest/truyện kiểm tra attestation hiện hành phía server; các chữ ký API hiện có không đổi.
- **RPC / Function `delete_user_account`:**
  - Thao tác: Gọi hàm xóa bản ghi `public.profiles` và xóa người dùng khỏi `auth.users` tương ứng với `auth.uid()`.
  - Khi guild được triển khai, trước khi xóa auth user, tự chuyển admin của mỗi guild đang hoạt động sang thành viên active có `joined_at` lâu nhất (tie-break theo membership ID); ghi action code `admin_account_deleted`. Nếu không còn thành viên khác thì đóng guild. Xóa dữ liệu nhận diện theo contract `010`; không chặn yêu cầu xóa tài khoản.

## Màn hình (Mobile App)
1. **Màn hình Đăng nhập & Xác minh 16 tuổi (`/login`):**
   - Checkbox "Tôi xác nhận mình từ 16 tuổi trở lên" (bắt buộc tích chọn mới enable gửi OTP); sau OTP, gọi `attest_age_16_plus()` trước khi đi tiếp.
   - Phiên đăng nhập cũ không có attestation hiện hành phải xác nhận lại; nếu từ chối thì không vào onboarding hoặc tính năng giới hạn tuổi.
   - Ô nhập Email + Nút "Gửi mã OTP".
   - Màn hình/Dialog nhập mã OTP 6 chữ số.
2. **Màn hình Khảo sát & Tạo Nhân vật (`/onboarding`):**
   - Bước 1: Nhập Tên nhân vật (Nickname).
   - Bước 2: Khảo sát (Mục tiêu chính, số phút rảnh mỗi ngày 5/15/30, mức vận động).
   - Bước 3: Chọn Chức nghiệp (Chiến binh / Học giả / Thương nhân) kèm thẻ thông số hiển thị chỉ số cộng thêm.
   - Nút "Hoàn tất & Bắt đầu".
3. **Màn hình Status / Profile (`/status`):**
   - Hiển thị Tên nhân vật, Icon & Tên chức nghiệp, Cấp 1, Thanh XP (0/100).
   - Thẻ chỉ số: STR, INT, FIN.
   - Điều hướng tới `SettingsScreen`; thao tác "Xóa tài khoản" đặt ở cuối phần tài khoản trong Settings, kèm dialog cảnh báo xóa vĩnh viễn và giữ nguyên RPC.

## Hạn chế đã biết
- Xóa tài khoản trong Supabase yêu cầu quyền admin (`service_role`) để xóa bản ghi trong `auth.users`. Cần định nghĩa Postgres Function bảo mật với `SECURITY DEFINER` hoặc Supabase Edge Function để xử lý xóa `auth.users` an toàn từ `auth.uid()`.
- Self-attestation không xác minh danh tính/tuổi độc lập; không thu ngày sinh. Đây là giới hạn đã duyệt của chính sách sản phẩm.

## Amendment đã duyệt — vị trí xóa tài khoản
- Điểm vào UI chuyển sang `Settings`; hành vi confirmation, gọi `delete_user_account()` và điều hướng signed-out không đổi. Không thay schema hoặc RPC.
