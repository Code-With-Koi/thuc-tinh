# Tasks 014 - Cấu trúc monorepo
Trạng thái: Hoàn tất các AC cấu trúc; các cổng legal/release của website 013 vẫn độc lập và pending theo spec đó.

- [x] T1 main session: chốt target layout `apps/mobile/` và `apps/website/`; giữ backend/content/specs ở root (AC1–AC3).
- [x] T2 main session: di chuyển nguyên hai workspace, bảo toàn nội dung và artefact local (AC1, AC7).
- [x] T3 main session: cập nhật agent scopes, ignore rules, CI path và references tài liệu/spec 013 theo layout mới (AC3).
- [x] T4 main session: thêm README root với layout, boundaries và lệnh PowerShell theo stack độc lập (AC4–AC5).
- [x] T5 mobile: `fvm flutter test` đạt 107/107; `fvm flutter analyze --no-fatal-infos` không có error/warning, còn 13 info-level (AC5).
- [x] T6 web: `npm test` đạt 6/6; `npm run typecheck`, `npm run lint` và `npm run build` đạt từ `apps/website/`; đã rà workflow path và cache (AC3, AC5).
- [x] T7 main session: xác nhận không còn file workspace được Git theo dõi ở path cũ, không có dependency/API/schema diff ngoài phạm vi; `git diff --check` đạt (AC2, AC6–AC7).
  - Thư mục local `app/` và `website/` rỗng, không còn file Git theo dõi; Windows từ chối xóa directory entry do process giữ handle nên để nguyên, không ép dừng process.