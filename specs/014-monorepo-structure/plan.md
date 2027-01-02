# Plan 014 - Cấu trúc monorepo
Trạng thái: Được chủ dự án duyệt theo lựa chọn cấu trúc ngày 2027-01-02.

## Layout mục tiêu
```text
apps/
  mobile/       # Flutter; manifest và toolchain riêng
  website/      # Next.js; package.json và package-lock.json riêng
content/        # Nội dung sản phẩm
specs/          # Quy trình/spec/plan/tasks
supabase/       # Migrations, functions, database tests và vận hành
.github/        # CI/deploy workflows
.claude/        # Agent scopes
AGENTS.md       # Quy ước chung và boundaries
README.md       # Bản đồ monorepo và quick start
```

## Cách triển khai
- Di chuyển nguyên workspace Flutter `app/` thành `apps/mobile/` và workspace website `website/` thành `apps/website/`; không đổi nội dung, tên package, phiên bản dependency hoặc cấu hình runtime.
- Bảo toàn file tracked và giữ nguyên artefact/local files trong workspace khi có thể; không dọn cache, `node_modules`, file ignored hoặc session artifacts như một phần của migration.
- Cập nhật các đường dẫn phụ thuộc: `.gitignore`, `AGENTS.md`, `.claude/agents/mobile.md`, `.github/workflows/website-ci.yml`, spec 013 và mọi hướng dẫn/references path hiện hành trong `specs/`.
- Root README nêu hai toolchain độc lập và lệnh PowerShell để vào từng workspace; không thêm wrapper script hoặc package manager phụ thuộc mới.
- Không sửa `.github/workflows/supabase-*.yml`, source/runtime, cấu hình Supabase hoặc data/content vì các đường dẫn đó giữ nguyên.

## Kiểm thử và xác minh
- Kiểm tra cấu trúc sau di chuyển: hai workspace có manifest, lockfile và config; không còn workspace cũ ở root; các khu vực giữ nguyên vẫn tồn tại.
- Trong `apps/mobile/`: `fvm flutter test`, `fvm flutter analyze --no-fatal-infos`; nếu Flutter SDK không có FVM, ghi nhận blocker thay vì bỏ qua.
- Trong `apps/website/`: `npm test`, `npm run typecheck`, `npm run lint`, `npm run build`.
- Xác minh workflow website path filters, `working-directory`, `node-version-file`, cache path đều trỏ tới `apps/website/`; kiểm tra Supabase workflow không thay đổi.
- Tìm kiếm stale workspace paths trong operational docs/config, rồi chạy `git diff --check`.

## Rủi ro và kiểm soát
- Flutter generated config/cache có thể chứa đường dẫn cũ; chạy test/analyzer và để Flutter tái tạo metadata cần thiết, không xóa cache hàng loạt.
- Workflow website có nhiều path tĩnh nên kiểm tra từng path sau khi cập nhật.
- Spec 013 đã duyệt `website/`; AC1/plan/tasks của nó được sửa theo amendment này, nhưng nội dung website và release gates giữ nguyên.