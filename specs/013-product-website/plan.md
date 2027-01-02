# Plan 013 - Website giới thiệu Thức Tỉnh
Trạng thái: Được chủ dự án duyệt triển khai ngày 2027-01-02; các cổng release vẫn pending
Phụ thuộc: Spec và stack website đã được duyệt để triển khai workspace. Domain/hosting, nội dung legal đã duyệt và hợp đồng mở WebView vẫn phải chốt trước khi public hoặc tích hợp app.

## Kiến trúc
- Tạo workspace độc lập `apps/website/` trong monorepo; Next.js App Router + TypeScript. Giữ source, scripts, lockfile và build tách khỏi `apps/mobile/` Flutter và `supabase/`.
- Dùng Tailwind CSS + shadcn/ui làm nền component có thể kiểm soát source. Dùng Framer Motion có chọn lọc cho transition/reveal. Aceternity không là dependency mặc định; nếu muốn dùng package riêng cần approval và rà bundle/accessibility.
- Baseline đã chọn sau khi kiểm tra tương thích: Node `24.13.0`, npm `11.6.2`, Next.js `16.5.3`, React `19.3.1`, Tailwind CSS `4.3.5`, Framer Motion `15.1.0`, TypeScript `6.0.3` và ESLint `9.39.5`. ESLint 9 được giữ vì các plugin trong `eslint-config-next@16.5.3` hiện khai báo peer tối đa ESLint 9; các gói `@emnapi/*` và `tslib` được pin dưới devDependencies để clean install khóa đầy đủ các dependency WASM optional.
- Website render nội dung public tĩnh/server-rendered; không cần database/API/auth. Route và canonical origin phải là cấu hình rõ ràng, không tham chiếu Supabase hoặc secret client-side.
- Workflow `.github/workflows/website-ci.yml` chạy install/test/typecheck/lint/build riêng; không làm thay đổi pipeline mobile/backend.

## Hệ màu và giao diện

Nguồn chuẩn là `specs/005-ui-system/spec.md` cùng `apps/mobile/lib/ui/core/theme/app_theme.dart`; website tạo CSS variables semantic tương ứng, không sửa mobile. Các mã dưới đây là giá trị cần mirror, không phải palette skill khác:

| Semantic | Sáng | Tối |
|---|---|---|
| `primary` | `#174EA6` | `#8FC7FF` |
| `on-primary` | `#FFFFFF` | `#08213D` |
| `secondary` | `#31597E` | `#A9C6E2` |
| `tertiary` | `#0E7490` | `#59D6E8` |
| `background` / `surface` | `#F4F7FC` | `#071421` |
| `surface-container` | `#FFFFFF` | `#102238` |
| `on-surface` | `#172334` | `#E6F0FF` |
| `on-surface-variant` | `#4F6075` | `#B2C4DA` |
| `outline` | `#61758C` | `#8DA6BF` |
| `outline-variant` | `#768AA1` | `#5F7894` |
| `error` | `#BA1A1A` | `#FFB4AB` |

- Có thể khai báo thêm container/on-color/inverse tokens khi component cần; phải lấy đúng cặp semantic từ Flutter `ColorScheme`, đo contrast trên bề mặt sử dụng thực tế và không hardcode màu trực tiếp trong component.
- Theo `prefers-color-scheme` mặc định, không ép dark mode cho mọi visitor; website WebView theo cùng OS theme với app. Không thêm user theme profile hoặc tracking để lưu lựa chọn.
- Dùng nhịp spacing bội số 4/8 và radius theo vai trò (input/card/feature). Không bê nguyên content width `640px` của Flutter sang desktop; chọn measure/layout riêng cho web và giới hạn độ dài dòng ở trang pháp lý.
- Typography ưu tiên system font stack; không tải font ngoài hoặc tạo thêm font identity trước khi được duyệt. Dùng artwork vector gốc/được cấp phép, không tải asset truyện/phim.

## Ngôn ngữ và cấu trúc route
- Nội dung có hai locale `vi` và `en`; `vi` là mặc định tại URL không tiền tố, không tự chuyển locale theo browser/device. Locale được quyết định bởi URL để deep link và WebView ổn định.
- Slug tiếng Anh dùng chung giữa hai ngôn ngữ: `/`, `/about`, `/terms`, `/privacy-policy`, `/rights-and-responsibilities`, `/faq`; bản tiếng Anh tương ứng nằm dưới `/en` (ví dụ `/en/about`, `/en/terms`). Không dùng `/vi`.
- Triển khai dictionary/nội dung tĩnh theo locale, không thêm thư viện localization riêng nếu chưa được duyệt. Mỗi trang đặt HTML `lang`, metadata, canonical và alternate `hreflang` phù hợp. Công tắc ngôn ngữ chuyển tới cùng trang ở locale khác; nếu chưa có bản dịch thì không lặng lẽ trả nội dung tiếng Việt dưới URL tiếng Anh.
- Route tiếng Việt cũ `/thong-tin`, `/dieu-khoan`, `/chinh-sach`, `/quyen-va-nghia-vu`, `/cau-hoi-thuong-gap` cần redirect tương ứng tới slug tiếng Anh không tiền tố.

## Cấu trúc trang
1. `/` và `/en`: hero nêu giá trị sản phẩm và CTA; tiếp theo là cách hoạt động theo ba nhịp nhiệm vụ, tiến trình, truyện; nhóm tính năng MVP, đối tượng 16+, FAQ tóm tắt và footer điều hướng tới mọi trang chính sách. CTA tải ứng dụng chỉ bật khi store URL/trạng thái phát hành được xác nhận; nếu chưa, CTA dẫn tới phần giới thiệu/FAQ.
2. `/about` và `/en/about`: tên sản phẩm, mô tả ngắn, phiên bản/thông tin phát hành chỉ khi có dữ liệu được duyệt.
3. `/terms` và `/en/terms`: điều khoản; nội dung ở cả hai ngôn ngữ cần owner/legal review.
4. `/privacy-policy` và `/en/privacy-policy`: privacy policy; không khẳng định data-flow, analytics, retention hoặc quyền xóa nào trước khi đối chiếu implementation/specs.
5. `/rights-and-responsibilities` và `/en/rights-and-responsibilities`: giải thích quyền, trách nhiệm và hướng liên hệ theo hợp đồng đã duyệt; không thay thế trang điều khoản.
6. `/faq` và `/en/faq`: FAQ nội dung MVP, tài khoản, privacy, nhiệm vụ an toàn, hỗ trợ; mỗi câu trả lời có nguồn/owner xác nhận khi đề cập chính sách.

## Hợp đồng tích hợp Flutter/WebView
- Map đề xuất từ app (giao diện tiếng Việt): `appInfo → /about`, `terms → /terms`, `policy → /privacy-policy`, `rights → /rights-and-responsibilities`, `faq → /faq`. Terms cần entry riêng; không gộp vào “Chính sách”.
- App mở route trên origin HTTPS do owner cấu hình và duyệt; dùng URL path ổn định, không dùng root portfolio hiện có. Không triển khai trước khi website domain có TLS hoạt động.
- `webview_flutter` là ứng viên dependency, chưa được chọn/cấp quyền. Không cài trước khi owner duyệt package. Quy tắc navigation tối thiểu: giữ route nội bộ đúng origin/path trong WebView; external origin/custom scheme không tự mở trong WebView; không có JavaScript bridge, token, credentials hay app data trong URL.
- WebView có loading, lỗi mạng/HTTP, retry và back; tránh blank screen không giải thích được. Rà keyboard/accessibility, safe area, landscape, Android back và iOS back/gesture trên thiết bị thật khi triển khai.
- App Settings update và website deploy có cùng release gate: mọi URL phải hoạt động trên HTTPS trước khi bỏ trạng thái unavailable. Nếu site chưa sẵn sàng, app tiếp tục trạng thái unavailable theo `005`.

## Nội dung, quyền riêng tư và vận hành
- Marketing copy chỉ dùng tuyên bố sản phẩm có căn cứ trong `specs/00-product.md`, các spec đã duyệt và implementation; content owner xác nhận mọi mô tả feature availability.
- Legal/privacy copy là nội dung draft tới khi đối chiếu luồng dữ liệu thực tế (bao gồm logging của hosting) và được owner/legal reviewer duyệt. Không xuất bản trang trống hoặc placeholder như thể policy hoàn chỉnh.
- Ban đầu không thêm analytics/ads/third-party tracking/form. Nếu deployment provider xử lý access logs, retention và disclosure phải được xác định trong review privacy trước release.
- Domain, DNS, TLS, hosting, headers, canonical URL, sitemap/robots và quy trình deploy là release config; không commit secrets. Chọn chính sách CSP/security headers sau khi xác nhận yêu cầu Next.js hosting và asset nguồn.
- Metadata cho từng locale (title/description, canonical, Open Graph và sitemap) chỉ công bố thông tin đã duyệt; trang policy/terms không được đóng sau một lớp overlay/banner marketing.

## Kiểm thử và xác minh đề xuất
- Website: unit/component tests cho route/navigation và nội dung locale, scripts lint/typecheck/test/build; E2E smoke cho direct route, reload, redirect route cũ, not-found, chuyển ngôn ngữ giữ trang tương ứng, `lang`/metadata/`hreflang`, footer links, theme, reduced motion và responsive viewport.
- Accessibility/visual: keyboard-only/focus, headings/landmarks/name, contrast, zoom/text scaling, prefers-reduced-motion; viewport 320/375/768/1024/1440 CSS px và browser light/dark.
- Mobile: Flutter tests cho route map/settings loading-error, Android/iOS WebView smoke trên thiết bị/emulator, HTTPS/origin enforcement, back navigation, offline/retry, text scale, light/dark; không coi test unit thay visual review thiết bị.
- QA safety rà nội dung marketing/nhiệm vụ an toàn, audience 16+, privacy/legal claims và các external navigation. Chỉ triển khai/release khi mọi AC đạt và tasks tương ứng được đánh dấu sau bằng chứng thật.

## Rủi ro và quyết định cần duyệt
- URL/domain/hosting chưa có; đây là blocker cho WebView và release, không dùng website portfolio làm fallback.
- Legal/privacy pages cần fact-check và review; không được tự khẳng định compliance hoặc thu thập/retention của provider.
- Scope `web → apps/website/` được cập nhật theo amendment cấu trúc monorepo 014.
- Dependency website đã được duyệt; package WebView Flutter và hợp đồng điều hướng app vẫn cần duyệt riêng trước khi triển khai mobile.
- Các gợi ý UI skill cho HUD có palette riêng không được sử dụng vì xung đột màu; chỉ giữ hướng HUD có chọn lọc, reduced motion và accessibility.