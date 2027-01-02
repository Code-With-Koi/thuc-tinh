# 013 - Website giới thiệu đa ngôn ngữ Thức Tỉnh
Trạng thái: Chủ dự án duyệt triển khai ngày 2027-01-02; nội dung legal/domain/release còn pending

## Mục tiêu
Tạo website công khai giới thiệu Thức Tỉnh bằng tiếng Việt và tiếng Anh, giải thích vòng lặp nhiệm vụ đời thực → tiến trình nhân vật → mở truyện, và cung cấp các trang thông tin có URL ổn định để Settings trong ứng dụng mở bằng WebView. Tiếng Việt là ngôn ngữ mặc định.

Website là workspace riêng tại `apps/website/`, theo amendment cấu trúc monorepo 014 được chủ dự án duyệt ngày 2027-01-02. Domain/hosting, nội dung legal đã duyệt và tích hợp mobile vẫn là cổng release; website không tự triển khai hoặc kết nối app/Supabase.

## Câu chuyện người dùng
- Là người đang tìm ứng dụng tạo động lực, tôi muốn hiểu Thức Tỉnh làm gì, cách nhiệm vụ hỗ trợ tiến trình và ứng dụng phù hợp với ai trước khi tải.
- Là người dùng, tôi muốn đọc điều khoản, chính sách quyền riêng tư, quyền và nghĩa vụ cùng FAQ từ các liên kết ổn định trong website hoặc ứng dụng.
- Là người dùng ứng dụng, tôi muốn các trang thông tin mở trực tiếp trong ứng dụng, dễ đọc trên điện thoại và có thể quay lại Settings.
- Là đội sản phẩm, tôi muốn website dùng cùng nhận diện xanh dương/HUD của mobile mà không sao chép IP của phim/truyện có sẵn.

## Phạm vi
- Một website public song ngữ Việt/Anh; tiếng Việt mặc định, workspace Next.js riêng tại `apps/website/` đã được duyệt triển khai.
- Trang giới thiệu sản phẩm và các trang công khai: thông tin ứng dụng, điều khoản sử dụng, chính sách quyền riêng tư, quyền và nghĩa vụ, câu hỏi thường gặp.
- Tích hợp các route tương ứng vào Settings của Flutter qua WebView sau khi domain HTTPS và dependency được duyệt.
- Nội dung chỉ mô tả sản phẩm/các khả năng đã được duyệt trong `specs/00-product.md` và spec liên quan; không quảng bá khả năng chưa phát hành như tính năng hiện hành.

## Quy tắc
1. **Kiến trúc đã duyệt:** Next.js App Router + TypeScript; Tailwind CSS và component shadcn/ui được kiểm soát source; Framer Motion chỉ cho một số chuyển động không thiết yếu. Stack website được chủ dự án duyệt ngày 2027-01-02. Chỉ xem Aceternity như nguồn cảm hứng cho pattern chọn lọc, không ghép thêm package nếu chưa được duyệt riêng.
2. Ngôn ngữ hình ảnh là “Hệ thống” khoa học viễn tưởng/RPG: bảng điều khiển HUD có thứ bậc rõ, nhãn trạng thái, đường phân tách/readout tinh gọn và artwork gốc. Không dựng lại tên, nhân vật, biểu trưng, hình ảnh hoặc giao diện nhận diện được từ phim/truyện có sẵn.
3. Màu website kế thừa semantic palette đã duyệt tại `specs/005-ui-system/spec.md` và đang dùng ở `apps/mobile/lib/ui/core/theme/app_theme.dart`; không dùng palette tối/neon mặc định của một UI kit nếu nó làm lệch nhận diện mobile. Mọi component dùng CSS semantic tokens, không rải mã màu trực tiếp.
4. Theme sáng/tối theo `prefers-color-scheme`, để WebView trên mobile khớp theme hệ thống mà app đang theo. Mở rộng layout/spacing theo web, không ép website dùng giới hạn kích thước màn hình Flutter; nhịp spacing tiếp tục theo bội số 4/8 và radius có vai trò nhất quán.
5. Hỗ trợ bàn phím, focus nhìn thấy được, screen reader, layout responsive, `prefers-reduced-motion` và tương phản WCAG AA. Motion không được giữ người dùng trong một màn tương tác, khóa cuộn, tự phát nội dung có âm thanh hoặc là cách duy nhất để hiểu thông tin.
6. Các tuyên bố về tuổi tối thiểu, dữ liệu, quyền xóa tài khoản, xử lý trong ứng dụng và quyền/nghĩa vụ phải được đối chiếu tài liệu đã duyệt và hành vi thật. Không tự tạo cam kết pháp lý, điều khoản tài chính, bảo đảm kết quả hoặc nội dung chính sách chưa được chủ dự án rà soát.
7. Không có đăng nhập, hồ sơ, đồng bộ dữ liệu app, API/Supabase, nội dung do người dùng gửi, analytics, quảng cáo, cookie theo dõi hay biểu mẫu thu thập dữ liệu trong phạm vi ban đầu. Nếu cần ngoại lệ, phải có amendment được duyệt và rà privacy trước.
8. Các route nội bộ trong WebView chỉ được mở trên origin HTTPS đã cấu hình; không chuyển access token, user ID hay dữ liệu cá nhân của app sang website. External link/scheme không thuộc allowlist không được điều hướng âm thầm bên trong WebView.
9. Domain, DNS/TLS, hosting, URL tải app/contact và nội dung pháp lý chưa được xác định; không đưa URL portfolio `https://huynhvanhuuan.id.vn` làm URL app-specific.

## Ngôn ngữ và route đề xuất

- Dùng URL path để biểu thị ngôn ngữ; không tự chuyển hướng theo `Accept-Language` hoặc vị trí người dùng. URL gốc luôn hiển thị tiếng Việt; `/en` là bản tiếng Anh.
- Slug của các trang dùng tiếng Anh ở cả hai locale. Bộ định tuyến Việt mặc định không có tiền tố `/vi`; bộ định tuyến tiếng Anh có tiền tố `/en`.
- Công tắc ngôn ngữ dẫn tới bản dịch tương ứng của trang hiện tại, nếu có. Không lưu lựa chọn ngôn ngữ bằng cookie/local storage trong phạm vi ban đầu; trạng thái được xác định từ URL.
- Mọi trang đặt `lang` đúng với ngôn ngữ nội dung. Không hiển thị nội dung tiếng Việt như fallback âm thầm trên route `/en`; thiếu bản dịch thì hiển thị trạng thái chưa có nội dung bằng tiếng Anh hoặc 404 phù hợp.

| Route tiếng Việt (mặc định) | Route tiếng Anh | Nội dung | Điểm vào ứng dụng đề xuất |
|---|---|---|---|
| `/` | `/en` | Giới thiệu sản phẩm | — |
| `/about` | `/en/about` | Thông tin ứng dụng | `Thông tin ứng dụng` |
| `/terms` | `/en/terms` | Điều khoản sử dụng | Liên kết riêng trong Settings và footer website |
| `/privacy-policy` | `/en/privacy-policy` | Chính sách quyền riêng tư | `Chính sách` |
| `/rights-and-responsibilities` | `/en/rights-and-responsibilities` | Quyền và nghĩa vụ | `Quyền và nghĩa vụ` |
| `/faq` | `/en/faq` | Câu hỏi thường gặp | `Câu hỏi thường gặp` |

Đây là slug đề xuất, chưa phải URL public. Các route cần truy cập trực tiếp được khi reload/deep-link; route tiếng Việt cũ (`/thong-tin`, `/dieu-khoan`, `/chinh-sach`, `/quyen-va-nghia-vu`, `/cau-hoi-thuong-gap`) chuyển hướng tương ứng sang slug tiếng Anh không tiền tố, còn route sai hiển thị trang 404 theo locale phù hợp. Terms phải có liên kết rõ ràng từ footer và Settings, không bị ẩn chỉ trong nội dung FAQ. Metadata cần khai báo canonical và alternate language cho các trang có bản dịch.

## Tiêu chí chấp nhận
- **AC1:** Monorepo có workspace website độc lập tại `apps/website/`, TypeScript/Next.js theo plan; app mobile và Supabase không bị chuyển thành dependency của website.
- **AC2:** Trang `/` trình bày bằng tiếng Việt và là mặc định không phụ thuộc ngôn ngữ trình duyệt; trang `/en` có nội dung tiếng Anh tương ứng. Cả hai giải thích sản phẩm, vòng lặp nhiệm vụ → tiến trình → truyện, nội dung MVP đã duyệt và CTA phù hợp trạng thái phát hành thật; không mô tả feature backlog là đã khả dụng.
- **AC3:** Năm route thông tin có slug tiếng Anh ở cả hai locale (Việt không tiền tố, Anh có `/en`), nội dung/metadata đúng locale, công tắc ngôn ngữ tới trang tương ứng, điều hướng nội bộ, 404 phù hợp và direct URL/refresh/browser back-forward hoạt động. Route tiếng Việt cũ chuyển hướng đúng; không có fallback âm thầm sang tiếng Việt trên route tiếng Anh.
- **AC4:** Settings có entry đến thông tin, điều khoản, chính sách, quyền và nghĩa vụ, FAQ; các trang mở trong WebView trên origin HTTPS được duyệt, có loading/error/retry, back navigation và không truyền dữ liệu xác thực/cá nhân của app.
- **AC5:** Theme web dùng semantic token cùng giá trị/ý nghĩa với `005` ở cả sáng và tối; kiểm thử contrast trước khi chốt. Không dùng màu palette khác làm nhận diện chính hoặc biến màu lỗi/thành công thành màu thương hiệu.
- **AC6:** Hình ảnh và nội dung thể hiện cảm giác “Hệ thống” sci-fi/RPG bằng thiết kế nguyên bản; không dùng IP, asset, tên gọi hoặc nhân vật của tác phẩm có sẵn.
- **AC7:** Motion dùng có chọn lọc, có trạng thái hoàn chỉnh tương đương khi `prefers-reduced-motion`, không chặn thao tác bàn phím, scroll hoặc đọc nội dung; animation nặng không chạy liên tục khi tab/page ở nền.
- **AC8:** Không có overflow ngang ở viewport 320, 375, 768, 1024 và 1440 CSS px; keyboard/focus, screen reader names, semantic headings và contrast AA được kiểm tra trên các route chính.
- **AC9:** Bản tiếng Việt và bản dịch tiếng Anh của điều khoản/chính sách/quyền và nghĩa vụ/FAQ được chủ dự án duyệt trước public; thông tin pháp lý và privacy khớp với các spec cùng implementation thực tế, không có nội dung giả định được trình bày như sự thật.
- **AC10:** Không thêm API, database, Supabase integration, analytics, cookie tracking, form, secret hoặc thu thập dữ liệu mới nếu chưa có amendment được duyệt. Không cài dependency trước khi lựa chọn stack/dependency được duyệt.
- **AC11:** Trước release, domain HTTPS, cấu hình triển khai, URL mobile dùng trong Settings và xử lý link ngoài được chốt; mobile WebView chỉ điều hướng nội bộ trên origin/path được phép và các test web/app liên quan đạt.

## Ngoài phạm vi
- Đăng nhập, nội dung cá nhân hóa, bảng tiến trình của người dùng, giao dịch/thanh toán, đăng ký nhận tin, live chat, analytics/ads hoặc quản trị nội dung trong website.
- Thay đổi schema, RLS, RPC/API, XP/cấp/chỉ số, nhiệm vụ, truyện hoặc hợp đồng Supabase.
- Xây dựng CMS, PWA/offline-first, tải file, notification push hoặc tạo nhiệm vụ bằng AI.
- Tự ý thêm domain, DNS, hosting, legal text có tính ràng buộc hoặc dependency vào repository.

## Câu hỏi còn mở
- Domain app-specific, DNS/TLS owner, hosting/deploy target, quy trình phát hành và disclosure access-log/retention của provider nào sẽ được duyệt?
- Các link tải app, contact hỗ trợ và trạng thái phát hành thực tế nào được phép công bố?
- Khi nào chủ dự án sẽ rà soát/duyệt bản nháp legal và bản tiếng Anh sau khi inventory dữ liệu thực tế hoàn tất?
- Package WebView Flutter và hợp đồng origin/path/navigation nào sẽ được duyệt trước khi tích hợp app?