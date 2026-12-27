# Vận hành báo cáo bang hội — T6

Trạng thái: **Chưa đủ điều kiện nghiệm thu T6 hoặc bật report intake.** Tài liệu và CI/CD scaffold không thay thế operator, hosted project, alert route hay diễn tập có người tham gia.

## Những gì đã được chuẩn bị trong repository

- `.github/workflows/supabase-ci.yml` chạy `supabase db lint` và pgTAP trên stack local cô lập khi có pull request thay đổi `supabase/`.
- `.github/workflows/supabase-deploy.yml` chỉ chạy thủ công; giới hạn target ở `dev`, `stg`, `prod`; kiểm tra cấu hình target-specific; preview migration trước khi áp dụng; không deploy Edge Function hoặc bật report intake.
- Không lưu credentials, project refs hoặc danh tính operator trong repository.

## Điều kiện bắt buộc trước khi bật deployment hosted

Tạo ba Supabase project riêng và ba GitHub Environments có tên chính xác `dev`, `stg`, `prod`. Không dùng chung project/ref hoặc database password giữa môi trường; không sao chép dữ liệu cá nhân production sang dev/stg.

Trong từng GitHub Environment, cấu hình:

| Loại | Tên | Yêu cầu |
|---|---|---|
| Variable | `SUPABASE_ENVIRONMENT` | Phải bằng tên environment (`dev`, `stg` hoặc `prod`). |
| Variable | `SUPABASE_PROJECT_REF` | Ref riêng của Supabase project tương ứng; không phải secret. |
| Variable | `ALLOW_MIGRATION_DEPLOY` | Đặt `true` chỉ sau khi environment có protection rules và đã xác minh target. |
| Secret | `SUPABASE_ACCESS_TOKEN` | Credential CI được quản lý an toàn, chỉ dùng cho deploy cần thiết; không commit hoặc in log. |
| Secret | `SUPABASE_DB_PASSWORD` | Mật khẩu DB riêng của project đó; không dùng chung giữa environments. |

Cấu hình trong GitHub Settings: giới hạn branch được phép deploy theo release policy của repository (default branch hiện là `master`); bật required reviewer và ngăn self-review cho `prod` (khuyến nghị cả `stg`); hạn chế quyền quản trị environment. Repo GitHub hiện có nhưng chưa có environments; chưa có Supabase project refs/credentials, operator hoặc alert route. Không chạy deploy trước khi provision và xác minh các điều kiện này.

Workflow yêu cầu `ALLOW_MIGRATION_DEPLOY=true`, nhưng biến này **không tự chứng minh** có required reviewers; protection phải được thiết lập trong GitHub trước. Environment approval diễn ra trước job; dry-run và apply chạy liên tiếp trong job đã duyệt, không có bước chờ duyệt riêng sau khi xem dry-run. Vì vậy phải review migration qua pull request, kiểm tra target-specific dry-run log và có backup/restore plan phù hợp trước khi promote production. Migration trên hosted database có thể không đảo ngược tự động. CI hiện chỉ triển khai migrations, không triển khai Edge Functions, Auth config hoặc secrets.

## Operator, allowlist và bảo vệ dữ liệu

Chưa có operator chính/dự phòng hoặc kênh alert được chỉ định. Trước khi nhận report, phải có ít nhất hai operator cá nhân (primary + backup), tài khoản Auth riêng và Supabase Auth user UUID được allowlist ở server. Không dùng tài khoản chia sẻ; không đặt UUID/token trong app hoặc log. Khi T5b tạo Edge Function, allowlist phải là secret/env server-side riêng cho từng môi trường; xác thực JWT và kiểm tra allowlist ở server trước mọi thao tác operator. Service-role key chỉ dùng trong runtime server do Supabase quản lý; không copy vào app, workflow secrets hoặc tài liệu.

Logging chỉ giữ event code, kết quả/HTTP status, timestamp, thời lượng và correlation ID ngẫu nhiên. Không log report body, reason code nếu không cần, auth UUID/email, alias, guild/user IDs, JWT/Authorization headers, invite token, service key hoặc request payload. Không ghi exception có thể chứa request/body; sanitize lỗi trước log. Đề xuất retention log vận hành tối đa 30 ngày, đồng bộ với nguyên tắc tối thiểu dữ liệu; cần xác minh ở cấu hình hosted trước khi mở intake.

## Rota và SLA đề xuất — cần operator xác nhận

- Khung trực đề xuất: thứ Hai–thứ Sáu, 09:00–17:00 `Asia/Ho_Chi_Minh`, trừ ngày nghỉ lễ theo lịch Việt Nam.
- Có một primary và một backup được chỉ định bằng UUID; primary nhận alert, backup nhận escalation khi primary không xác nhận.
- Mục tiêu triage: trong tối đa 8 giờ làm việc kể từ khi alert đến trong khung trực; nếu đến ngoài giờ, đồng hồ bắt đầu lúc 09:00 ngày làm việc kế tiếp. Ưu tiên case `safety_concern` và `coercion_or_harassment`; SLA này chỉ được coi là có hiệu lực sau khi operator và kênh nhận alert xác nhận.
- Alert route phải được monitor; cảnh báo khi report chưa triage tiến gần 4 giờ làm việc, khi operator endpoint lỗi liên tục, hoặc khi không có người nhận alert. Không gửi nội dung report vào thông báo.

Không có người được chỉ định nên rota trên chỉ là đề xuất, không phải lịch trực đang vận hành. Không được đánh dấu T6 đạt hoặc bật tính năng dựa trên đề xuất này.

## Runbook triage

1. Nhận alert chỉ chứa report ID opaque, reason code, timestamp và correlation ID; không chuyển nội dung/PII qua email hoặc chat.
2. Đăng nhập bằng tài khoản operator cá nhân; xác nhận allowlist. Nếu bị từ chối, không thử service-role key hay đường truy cập DB trực tiếp; mở incident vận hành.
3. Đọc case qua operator endpoint sau khi T5b được triển khai. Chuyển `received` sang `triaging`; không tải/copy dữ liệu ra thiết bị cá nhân.
4. Chọn hành động tối thiểu theo policy đã duyệt (đóng case, khóa invite hoặc xử lý membership), ghi reason code/audit event; không thêm ghi chú tự do.
5. Đóng case, xác nhận reporter chỉ thấy receipt/status của họ; report được purge 30 ngày sau khi đóng theo contract.
6. Nếu không thể triage đúng SLA, backup tiếp nhận và báo owner; chưa có kênh/owner thì dừng, giữ report intake tắt.

## Checklist thông tin cần cung cấp để hoàn tất T6

Checklist dưới đây đã được điền theo trạng thái hiện có trong repository và thông tin đã cung cấp đến ngày 2026-12-27. Các mục chưa có bằng chứng được ghi rõ là chưa cấu hình/chưa xác nhận, không suy đoán hoặc đánh dấu hoàn tất. Chỉ cung cấp thông tin không bí mật; **không gửi access token, DB password, service-role key, JWT, OTP hoặc thông tin đăng nhập** qua chat, issue hay tài liệu trong repository. Secrets chỉ được nhập trực tiếp vào GitHub Environment Secrets tương ứng.

### Hosted environments và GitHub Actions

- [ ] Đã tạo ba Supabase project riêng, không dùng chung database: `dev` project ref: **chưa được cung cấp**; `stg` project ref: **chưa được cung cấp**; `prod` project ref: **chưa được cung cấp**. Hiện chỉ xác nhận được Supabase local; chưa có bằng chứng các hosted project đã được tạo.
- [ ] Đã tạo GitHub Environments tên chính xác `dev`, `stg`, `prod`; **chưa được tạo/xác minh**. Workflow deploy có tham chiếu các environment này nhưng không tự tạo chúng.
- [ ] Đã đặt các variables `SUPABASE_ENVIRONMENT`, `SUPABASE_PROJECT_REF` và `ALLOW_MIGRATION_DEPLOY` riêng cho từng environment; **chưa cấu hình/xác minh**.
- [ ] Đã lưu `SUPABASE_ACCESS_TOKEN` và `SUPABASE_DB_PASSWORD` trong Environment Secrets tương ứng; **chưa xác nhận đã cấu hình**. Không cung cấp giá trị secret ở đây.
- [ ] Đã giới hạn nhánh deploy theo release policy; `stg`/`prod` có required reviewers (bắt buộc với `prod`), ngăn self-review cho `prod`, và quyền quản trị environment được giới hạn; **chưa cấu hình/xác minh**.
- [ ] Đã xác nhận dev/stg không dùng dữ liệu cá nhân production; **chưa thể xác minh vì hosted environments chưa được xác nhận**.

### Operator, rota và cảnh báo

- [ ] Operator chính được chỉ định; **chưa có operator được chỉ định**, UUID chưa có.
- [ ] Operator dự phòng được chỉ định; **chưa có operator dự phòng được chỉ định**, UUID chưa có.
- [ ] Cả hai dùng tài khoản cá nhân riêng và đã xác nhận trách nhiệm trực; **chưa áp dụng vì chưa có operator**.
- [ ] Kênh/hệ thống nhận alert: **chưa có**; người/nhóm theo dõi: **chưa được chỉ định**.
- [ ] Alert chỉ chứa report ID opaque, timestamp/correlation ID và metadata tối thiểu; **chưa triển khai/xác minh alert route**.
- [ ] Rota được operator xác nhận: **chưa xác nhận**. Lịch đề xuất trong runbook là thứ Hai–thứ Sáu, 09:00–17:00 `Asia/Ho_Chi_Minh`, trừ ngày nghỉ lễ theo lịch Việt Nam; chưa có primary/backup hoặc escalation thực tế.
- [ ] Đã xác nhận mục tiêu triage không quá 8 giờ làm việc và cách xử lý alert ngoài giờ; **mới là mục tiêu đề xuất, chưa được operator xác nhận**.
- [ ] Server-side operator allowlist, monitoring, log sanitization và retention đã cấu hình/kiểm tra; **chưa triển khai/xác minh**. Chính sách log/retention hiện chỉ được ghi trong runbook; chưa có operator endpoint hoặc hosted monitoring.

### Diễn tập staging

- [ ] Đã diễn tập bằng synthetic case trên staging, không dùng tài khoản hoặc dữ liệu thật; **chưa thể thực hiện do chưa có staging hosted/operator**; ngày/giờ: chưa có.
- [ ] Operator chính triage trong SLA; **chưa diễn tập**, thời điểm/kết quả: chưa có.
- [ ] Đã thử escalation tới operator dự phòng; **chưa diễn tập**, kết quả: chưa có.
- [ ] Đã xác minh alert/log không chứa report text, PII hoặc credentials; **chưa có alert route/hosted logs để kiểm tra**.
- [ ] Artifact diễn tập chỉ chứa environment, timestamps, kết quả và lỗi đã khử định danh; **chưa có artifact vì chưa diễn tập**.

### Mẫu phản hồi tổng hợp

```text
dev/stg/prod project refs: chưa được tạo/cung cấp; hiện chỉ có Supabase local
GitHub Environments + protection đã xác minh: chưa; workflow scaffold có nhưng environments/protection chưa được xác nhận
Variables/secrets theo từng environment đã cấu hình: chưa xác nhận; không cung cấp giá trị secret
Operator chính UUID / backup UUID: chưa có operator được chỉ định
Alert channel + người theo dõi: chưa có
Rota và escalation đã được operator xác nhận: chưa; lịch đề xuất là thứ Hai–thứ Sáu, 09:00–17:00 Asia/Ho_Chi_Minh, trừ ngày nghỉ lễ Việt Nam
Allowlist/logging/monitoring đã xác minh: chưa; chính sách chỉ được ghi trong runbook, chưa có cấu hình hosted
Staging tabletop: chưa thực hiện; chưa có staging/operator/alert route
```

## Diễn tập và tiêu chí pass

Thực hiện tabletop staging-only sau khi operator, rota và alert channel được cấu hình, trước khi mở report intake; dùng synthetic case do người điều phối tạo trong staging, không dùng tài khoản/dữ liệu thật. Endpoint authorization, RLS và purge integration được kiểm thử riêng trong T5b/T9.

- Operator chính nhận synthetic alert, thực hiện các bước triage trên runbook trong SLA; backup được kiểm tra escalation.
- Xác nhận nội dung alert không chứa PII/report text và operator không chuyển nội dung sang kênh ngoài đã duyệt.
- Xác nhận đường nhận alert còn hoạt động và biết cách báo sự cố khi alert route không sẵn sàng.
- Lưu artifact diễn tập chỉ gồm environment, thời điểm bắt đầu/triage, kết quả pass/fail và lỗi đã khử định danh; không lưu nội dung report hoặc UUID người dùng.

T6 chỉ được đóng khi operator/backup và rota đã được xác nhận, alert route/monitoring hoạt động, GitHub/Supabase environments đã cấu hình đúng, diễn tập có timestamp chứng minh SLA đạt và không còn lỗi privacy/access control. Tới khi đó giữ T5b và report intake ở trạng thái tắt.