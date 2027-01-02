# Thức Tỉnh

Monorepo cho ứng dụng Flutter, website Next.js và backend Supabase. Mỗi workspace ứng dụng giữ toolchain và dependencies riêng; không có root package manager dùng chung.

## Cấu trúc

| Đường dẫn | Vai trò |
|---|---|
| `apps/mobile/` | Ứng dụng Flutter cho Android/iOS |
| `apps/website/` | Website giới thiệu Next.js, TypeScript, tiếng Việt/Anh |
| `supabase/` | Database, migrations, Edge Functions và kiểm thử backend |
| `content/` | Nội dung sản phẩm |
| `specs/` | Quy trình spec-driven, spec/plan/tasks và hợp đồng sản phẩm |
| `.github/workflows/` | CI và các workflow deploy riêng theo workspace |
| `.claude/agents/` | Phạm vi agent theo thành phần |

## Chuẩn bị môi trường

- Cài FVM; phiên bản Flutter `3.50.4` được khóa trong `apps/mobile/.fvmrc`.
- Cài Node.js `24.13.0` và npm `11.6.2` theo `apps/website/.node-version` và `apps/website/package.json`.
- Cài Supabase CLI `3.5.0` trở lên (cần hỗ trợ `config.jsonc`) và Docker Desktop; khởi động Docker Desktop trước khi chạy backend local.
- Deno `2.9.9` dùng cho kiểm tra Edge Functions.

## Khởi động backend local

Chạy từ root repository sau khi Docker Desktop đã sẵn sàng:

```powershell
supabase start
supabase status
```

`supabase status` hiển thị URL API local và các key local. Dùng **Publishable key** cho app; không dùng `Secret key`/`service_role` và không commit key vào repository. Dừng local stack bằng `supabase stop` khi không cần nữa.

## Phát triển mobile

Flutter SDK được quản lý bằng FVM. Trong PowerShell, từ root:

```powershell
Set-Location apps\mobile
fvm install
fvm flutter pub get
fvm flutter test
fvm flutter analyze --no-fatal-infos
```

Để dùng backend local, lấy API URL và Publishable key từ `supabase status`, rồi truyền chúng khi chạy app (không cần tạo file secret):

```powershell
Set-Location apps\mobile
$env:SUPABASE_URL = 'http://127.0.0.1:54321'
$env:SUPABASE_ANON_KEY = '<Publishable key từ supabase status>'
fvm flutter run --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
```

App tự ánh xạ `127.0.0.1` sang `10.0.2.2` trên Android Emulator. Với thiết bị Android vật lý, dùng địa chỉ IP LAN của máy phát triển làm `SUPABASE_URL` và bảo đảm thiết bị truy cập được cổng API local.

## Phát triển website

Yêu cầu Node.js `24.13.0` và npm `11.6.2`. Trong PowerShell, cài dependencies và chạy kiểm tra:

```powershell
Set-Location apps\website
npm ci
npm test
npm run typecheck
npm run lint
npm run build
```

Khởi chạy development server riêng:

```powershell
Set-Location apps\website
npm run dev
```

## Backend và nguyên tắc đóng góp

Supabase CLI/Deno workflow chạy từ root theo `.github/workflows/supabase-ci.yml`. Trước khi sửa, đọc `AGENTS.md`, `specs/README.md` và spec/plan/tasks đã duyệt liên quan. Không đổi schema/API hoặc thêm dependency khi chưa được chủ dự án duyệt.