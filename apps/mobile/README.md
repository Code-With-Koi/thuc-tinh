# Thức Tỉnh Mobile

Ứng dụng Flutter của monorepo, dùng FVM theo phiên bản khai báo trong `.fvmrc`.

## Cài dependencies và kiểm tra

Chạy từ thư mục này bằng PowerShell:

```powershell
fvm install
fvm flutter pub get
fvm flutter test
fvm flutter analyze --no-fatal-infos
```

## Chạy ứng dụng

Khi chỉ cần mở giao diện trên thiết bị/emulator đã kết nối:

```powershell
fvm flutter run
```

Để các luồng xác thực và dữ liệu dùng Supabase local, trước tiên khởi động Docker Desktop rồi chạy `supabase start` từ root repository. Lấy API URL và Publishable key bằng `supabase status`; hướng dẫn truyền các giá trị này bằng `--dart-define` (không lưu key trong repo) nằm trong [README root](../../README.md#phát-triển-mobile). Không sử dụng Secret key hoặc `service_role` trong ứng dụng.
