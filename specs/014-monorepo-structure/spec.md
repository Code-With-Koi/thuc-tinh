# 014 - Cấu trúc monorepo
Trạng thái: Đã duyệt hướng di chuyển ứng dụng vào `apps/` theo lựa chọn của chủ dự án ngày 2027-01-02; tiêu chí và kiểm chứng được chốt trong tài liệu này.

## Mục tiêu
Tổ chức các workspace chạy được của Thức Tỉnh dưới một thư mục `apps/` dễ nhận biết, đồng thời giữ backend, nội dung, spec và từng stack độc lập.

## Câu chuyện người dùng
- Là người đóng góp, tôi muốn nhìn vào root là nhận ra ngay app mobile và website là các ứng dụng cùng repository.
- Là người đóng góp, tôi muốn tiếp tục cài/chạy/test từng ứng dụng theo toolchain riêng, không phải thêm công cụ orchestration không cần thiết.

## Quy tắc
- `apps/mobile/` là Flutter workspace hiện ở `app/`.
- `apps/website/` là Next.js workspace hiện ở `website/`.
- `supabase/`, `content/`, `specs/`, `.github/`, `.claude/` và `AGENTS.md` giữ nguyên vị trí ở root.
- Không gộp lockfile, dependencies, build output hoặc runtime giữa Flutter và website.
- Không thêm package manager/workspace manager dùng chung; không thay schema, API, CI backend hoặc hành vi sản phẩm.
- Các đường dẫn trong hướng dẫn, CI, ignore rules và spec phải dùng layout mới; kết quả QA lịch sử không được thay đổi nội dung.

## Tiêu chí chấp nhận
- **AC1:** Flutter project đầy đủ nằm tại `apps/mobile/`; website project đầy đủ nằm tại `apps/website/`, mỗi bên giữ manifest, lockfile, scripts và config riêng.
- **AC2:** `supabase/`, `content/`, `specs/`, `.github/` và `.claude/` không bị chuyển hoặc gộp vào workspace ứng dụng.
- **AC3:** `AGENTS.md`, agent instructions, `.gitignore`, workflow website và tài liệu đang dùng để hướng dẫn làm việc đều trỏ tới đường dẫn chuẩn mới; workflow website vẫn chỉ chạy cho thay đổi website/workflow tương ứng.
- **AC4:** README root mô tả layout, ranh giới workspace, toolchain và lệnh chạy/test của từng stack trên Windows PowerShell.
- **AC5:** Flutter vẫn kiểm tra được từ `apps/mobile/`; website vẫn test, lint, typecheck và build được từ `apps/website/`; không tạo root `package.json`, lockfile hay dependency mới.
- **AC6:** Không đổi nội dung ứng dụng, giao diện, API/schema, secrets, quy tắc RLS, nội dung website, domain/hosting hoặc tích hợp WebView.
- **AC7:** Không còn file workspace được Git theo dõi dưới `app/` hoặc `website/`; thư mục rỗng local (nếu OS không cho xóa) không thuộc cấu trúc repository. Dữ liệu/artefact bị ignore không được xóa tùy tiện trong quá trình di chuyển.

## Ngoài phạm vi
- Tạo monorepo orchestration/tooling, unified dependency installation hoặc shared packages.
- Di chuyển `supabase/`, `content/`, `specs/`, `.github/` hay các file session/user-specific.
- Bổ sung mobile/backend CI hoặc thay đổi release/deploy.

## Câu hỏi còn mở
- Không còn câu hỏi về đích di chuyển. Tool orchestration chung nếu cần sẽ là đề xuất riêng và phải được duyệt trước khi thêm dependency.