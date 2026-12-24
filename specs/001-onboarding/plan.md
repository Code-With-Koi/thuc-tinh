# Plan 001
Trạng thái: Đã duyệt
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
  - `age_verified`: boolean (NOT NULL, default true)
  - `survey_goal`: text
  - `survey_free_minutes`: integer
  - `survey_activity_level`: text
  - `created_at`: timestamptz (default now())
  - `updated_at`: timestamptz (default now())
- **RLS Policies (`public.profiles`):**
  - Enable RLS cho bảng `profiles`.
  - SELECT: `auth.uid() = user_id`
  - INSERT: `auth.uid() = user_id`
  - UPDATE: `auth.uid() = user_id`
  - DELETE: `auth.uid() = user_id`

## API / RPC
- **Auth (Supabase Auth Client):**
  - `signInWithOtp(email)` & `verifyOtp(email, token, type: Email)`
- **RPC `create_initial_profile`:**
  - Param: `nickname` (text), `class` (text), `goal` (text), `free_minutes` (int), `activity_level` (text)
  - Thao tác: Kiểm tra `auth.uid()`. Nếu đã có profile thì báo lỗi. Ngược lại chèn record mới với `level = 1`, `xp = 0`.
  - Chỉ số: STR=1, INT=1, FIN=1. Thêm +1 vào chỉ số chính tùy thuộc `class` ('warrior' -> STR=2, 'scholar' -> INT=2, 'merchant' -> FIN=2).
- **RPC / Function `delete_user_account`:**
  - Thao tác: Gọi hàm xóa bản ghi `public.profiles` và xóa người dùng khỏi `auth.users` tương ứng với `auth.uid()`.

## Màn hình (Mobile App)
1. **Màn hình Đăng nhập & Xác minh 16 tuổi (`/login`):**
   - Checkbox "Tôi đã đủ 16 tuổi" (Bắt buộc tích chọn mới enable nút Nhập Email/Gửi OTP).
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
   - Nút "Xóa tài khoản" ở cuối màn hình (kèm dialog xác nhận cảnh báo xóa vĩnh viễn).

## Hạn chế đã biết
- Xóa tài khoản trong Supabase yêu cầu quyền admin (`service_role`) để xóa bản ghi trong `auth.users`. Cần định nghĩa Postgres Function bảo mật với `SECURITY DEFINER` hoặc Supabase Edge Function để xử lý xóa `auth.users` an toàn từ `auth.uid()`.
