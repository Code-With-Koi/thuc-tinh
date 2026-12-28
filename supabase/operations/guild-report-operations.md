# Vận hành báo cáo bang hội — T6

Trạng thái: **Chưa đủ điều kiện nghiệm thu T6 hoặc bật report intake.** Tài liệu và CI/CD scaffold không thay thế operator, hosted project, alert route hay diễn tập có người tham gia.

## Những gì đã được chuẩn bị trong repository

- `.github/workflows/supabase-ci.yml` chạy Deno check/test cho operator và alert-dispatcher functions, `supabase db lint` và pgTAP trên stack local cô lập khi có pull request thay đổi `supabase/`.
- `.github/workflows/supabase-deploy.yml` chỉ chạy thủ công; giới hạn target ở `dev`, `stg`, `prod`; kiểm tra cấu hình target-specific; preview migration trước khi áp dụng; không deploy Edge Function hoặc bật report intake.
- Local có report/operator RPC, Slack alert outbox/dispatcher và synthetic-only test route. Read-only hosted preflight ngày 2026-12-28 xác nhận `guild-report-operator` và `guild-report-alert-dispatcher` đang `ACTIVE`; migrations `20261228000001`–`20261228000003` đã áp dụng; `report_intake_enabled_at` vẫn off. Cron `guild-report-alert-dispatch` chạy mỗi phút và job cleanup đang active. Name-only check xác nhận các secret names webhook, dispatch token và test token; không đọc giá trị. Slack delivery chưa được kiểm thử. Hai tệp source triển khai của dispatcher được đối chiếu sau preflight và khớp source local; hosted deployment commit/provenance vẫn chưa xác minh, và các thay đổi local chưa qua nhánh được bảo vệ. Local verification: Deno dispatcher tests 16/16, `deno check`/`deno fmt --check` pass, pgTAP 10 tệp/266 assertions pass, `supabase db lint --schema public` sạch; Edge Runtime local 1.80.0 smoke test trả GET 405, bearer sai 401, body khác `{}` 400 và bearer test hợp lệ khi thiếu webhook 503.
- Chủ dự án đã duyệt dùng ref `nxvpfznwywgakzfufsti` qua Environment `stg` để kiểm tra migration outbox/alert dispatcher; ref này dùng chung bởi `dev`, `stg`, `prod`, vì vậy thay đổi có thể ảnh hưởng production. Chỉ dùng Environment `stg` cho phạm vi alert-route đã duyệt; không chạy Environment `prod`, không deploy operator endpoint, không gửi report thật và không bật intake.
- Preflight ngày 2026-12-28 xác nhận cả ba Environment cùng trỏ ref trên. Lần kiểm tra hiện tại xác nhận riêng `stg` có `ALLOW_MIGRATION_DEPLOY=true`; không dùng `dev`/`prod`. Database report gate được xác minh read-only là off. Theo trạng thái GitHub đã ghi nhận, `stg` chỉ cho protected branches và yêu cầu reviewer `ankoi0310`, nhưng `prevent_self_review=false`. Name-only check xác nhận secret names webhook, dispatch và test token; không đọc giá trị. Remote có đủ ba migration alert/test, dispatcher đang `ACTIVE` và cron alert đang chạy; delivery Slack chưa được xác minh. Source dispatcher đã được đối chiếu với source local sau preflight; deployment commit/provenance vẫn chưa xác minh và working tree chưa qua nhánh được bảo vệ.
- Local database dùng `pg_cron` chạy purge report đã đóng quá hạn và audit hết retention mỗi ngày lúc 03:17 UTC; metadata thực thi cron hosted được ghi trong lần recheck bổ sung bên dưới, còn monitoring chưa được xác minh.
- GitHub read-only recheck lúc 17:04 ICT ngày 2026-12-28: `dev`, `stg`, `prod` đều có protected-branch policy với hai protection rules và cùng project ref; variables khớp tên environment, `ALLOW_MIGRATION_DEPLOY=true`. Cả ba có tên secret `SUPABASE_ACCESS_TOKEN` và `SUPABASE_DB_PASSWORD`. Riêng `stg` có required reviewer `ankoi0310` nhưng `prevent_self_review=false`; branch `master` yêu cầu PR cùng một approval, dismiss stale reviews, cấm force-push/xóa branch, còn admin enforcement và required signatures tắt. Chỉ kiểm tra metadata/tên; không đọc secret values hoặc xác minh hiệu lực.
- Supabase read-only recheck lúc 17:04 ICT ngày 2026-12-28 trên ref `nxvpfznwywgakzfufsti` (CLI xác định project là `production`): `guild-report-operator` ACTIVE v4, `guild-report-alert-dispatcher` ACTIVE v2; secret names cho operator, webhook, dispatch token và test token hiện diện. Lệnh liệt kê secrets trả thêm digest metadata nhưng không trả plaintext; digest không được lưu vào tài liệu. Hosted migration history có `20261228000001`–`20261228000003`; migration local `20261228000004` (ranking `011`) chưa có trên hosted và không được áp dụng trong task này. Truy vấn SQL `--read-only` xác nhận `all_report_intake_disabled=true`. Những kiểm tra này không xác minh allowlist values, Slack delivery, log/monitoring hoặc SLA tabletop.
- Đối chiếu read-only bổ sung ngày 2026-12-28: source hai tệp triển khai của `guild-report-alert-dispatcher` khớp với source local; hosted deployment commit/provenance chưa được xác minh. Truy vấn metadata cron read-only trên ref production, với database clock `2026-12-28 10:59:41 UTC`, cho thấy trong 24 giờ database gần nhất `guild-report-alert-dispatch` có 947/947 lượt `succeeded`, `guild-report-retention-purge` và `guild-report-alert-test-cleanup` mỗi job có 1 lượt `succeeded`, không có lượt `failed`. Kết quả chỉ xác nhận cron command hoàn tất; không chứng minh dispatcher xử lý HTTP thành công, Slack nhận alert, log/monitoring hoặc SLA. Không truy vấn payload/log hay secret values.
- Không lưu credentials hoặc danh tính operator trong repository. Project ref không phải secret; chỉ ghi trong runbook khi đã được chủ dự án duyệt.

## Điều kiện bắt buộc trước khi bật deployment hosted

Đối với alert-route change đã được duyệt, dùng GitHub Environment `stg` và project ref hiện tại `nxvpfznwywgakzfufsti`; đây là project dùng chung với `dev`/`prod`, không phải môi trường cô lập và có thể chịu tác động production. Không chạy Environment `prod`; giữ report intake tắt. Các mục dưới đây mô tả cấu hình đã kiểm tra và cổng deploy của chính thay đổi này.

Trong từng GitHub Environment, cấu hình:

| Loại | Tên | Yêu cầu |
|---|---|---|
| Variable | `SUPABASE_ENVIRONMENT` | Phải bằng tên environment (`dev`, `stg` hoặc `prod`). |
| Variable | `SUPABASE_PROJECT_REF` | Ref hiện tại `nxvpfznwywgakzfufsti` trong Environment `stg`; không phải secret. |
| Variable | `ALLOW_MIGRATION_DEPLOY` | Đặt `true` chỉ sau khi environment có protection rules và đã xác minh target. |
| Secret | `SUPABASE_ACCESS_TOKEN` | Credential CI được quản lý an toàn, chỉ dùng cho deploy cần thiết; không commit hoặc in log. |
| Secret | `SUPABASE_DB_PASSWORD` | Mật khẩu DB của project được target; không đọc/in giá trị. |

Cấu hình trong GitHub Settings: giới hạn branch được phép deploy theo release policy của repository (default branch `master`); Environment `stg` chỉ cho protected branches và có required reviewer `ankoi0310`, nhưng `prevent_self_review=false`, nên lượt deploy do cùng reviewer khởi tạo có thể được chính người đó duyệt. Lần kiểm tra ngày 2026-12-28 xác nhận `SUPABASE_ENVIRONMENT=stg`, `SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti`, `ALLOW_MIGRATION_DEPLOY=true`; secrets deploy có tên nhưng chưa xác minh giá trị/hiệu lực. Project ref cũng là target của `dev` và `prod`; đây là thay đổi trên project dùng chung, không phải staging isolation. Branch `master` có protection riêng: yêu cầu PR và một approval, dismiss approval cũ, cấm force-push/xóa branch; required signatures và admin enforcement tắt, không có ruleset. Branch protection không thay thế Environment reviewer protection.

Workflow yêu cầu `ALLOW_MIGRATION_DEPLOY=true`; biến này không tự chứng minh có reviewer approval. Environment approval diễn ra trước job; dry-run và apply chạy liên tiếp trong job đã duyệt, không có lượt duyệt riêng sau dry-run. Vì target là project dùng chung có thể ảnh hưởng production, phải review migration qua pull request và target-specific dry-run trước khi chạy. Migration có thể không đảo ngược tự động. Workflow chỉ áp migrations, không deploy Edge Functions, Auth config hoặc secrets. Với alert-route change, chỉ dùng target `stg`. Read-only preflight hiện xác nhận ba migration đã áp dụng và dispatcher active; source của dispatcher đã được đối chiếu với local, nhưng deployment commit/provenance chưa xác minh. Không lặp lại deploy hoặc bypass quy trình. Chưa có Slack delivery test.

## Operator, allowlist và bảo vệ dữ liệu

Người dùng xác nhận ngày 2026-12-28 rằng operator primary và backup đã được chỉ định, có thể tham gia tabletop và chấp nhận rota đề xuất. Đây là xác nhận của chủ dự án, chưa được kiểm chứng độc lập; không lưu danh tính hoặc UUID trong repository. Kiểm tra cùng ngày xác nhận secret name `GUILD_REPORT_OPERATOR_IDS` tồn tại nhưng không đọc giá trị nên chưa thể xác minh UUID, định dạng hoặc liên hệ với hai operator. `guild-report-operator` đang được liệt kê `ACTIVE` trên project dùng chung; trạng thái này không chứng minh allowlist đúng hoặc endpoint đã được nghiệm thu. Trước khi nhận report, cần tài khoản Auth riêng cho từng operator và UUID được allowlist ở server. Không dùng tài khoản chia sẻ; không đặt UUID/token trong app hoặc log. Allowlist unset/rỗng hoặc có bất kỳ phần tử sai định dạng nào sẽ từ chối tất cả operator. Service-role key chỉ dùng trong runtime server do Supabase quản lý; không copy vào app, workflow secrets hoặc tài liệu.

Ngày 2026-12-28, chủ dự án chọn Slack Free và báo đã tạo private channel `#guild-safety-alerts`, giới hạn cho primary/backup và người quản trị được ủy quyền. Membership/quyền channel chưa được kiểm tra độc lập. Chủ dự án báo đã tạo webhook và nhập secret; name-only checks xác nhận tên secrets tồn tại, nhưng URL/value không được đọc và Slack chưa nhận alert kiểm thử. Slack Free cho phép truy cập lịch sử 90 ngày; nội dung cũ hơn một năm sẽ bị xóa. Alert report chỉ chứa report ID opaque, timestamp, correlation ID và event code; synthetic test chỉ chứa event code cố định, synthetic alert ID, timestamp và correlation ID — không gửi report text, PII, alias, UUID hoặc credentials. Xem [Slack Free](https://slack.com/pricing/free) và [chính sách retention](https://slack.com/help/articles/203457187-Customize-data-retention-in-Slack).

Để cấu hình hosted webhook, workspace admin cần tạo Slack app, bật **Incoming Webhooks**, rồi cài app vào đúng private channel (người cài phải là thành viên channel). URL webhook là secret: chỉ cấu hình trực tiếp trong Supabase Edge Function Secrets của project `nxvpfznwywgakzfufsti`, không đưa URL vào repo, log hoặc chat. Xem [Slack Incoming Webhooks](https://api.slack.com/messaging/webhooks). Local scaffold đã triển khai: trigger tạo outbox cùng transaction, dispatcher dùng dispatch bearer token riêng, và job `pg_cron` gọi mỗi phút qua `pg_net`; local Vault chưa được cấu hình nên job local vẫn no-op. Name-only checks hosted ngày 2026-12-28 xác nhận `GUILD_REPORT_SLACK_WEBHOOK_URL`, `GUILD_REPORT_ALERT_DISPATCH_TOKEN` và `GUILD_REPORT_ALERT_TEST_TOKEN` tồn tại; không đọc bất kỳ secret value nào. Dispatcher đang active và Slack delivery chưa kiểm chứng; project dùng chung nên secrets và function deployment có hiệu lực trên project đó, không riêng một môi trường. Report intake vẫn tắt.

### Synthetic-only alert test route

Đường test đã được triển khai và kiểm thử tự động trên local. Edge Runtime local smoke test ngày 2026-12-28 xác nhận GET trả 405, bearer sai trả 401, body khác `{}` trả 400, và bearer test hợp lệ nhưng thiếu webhook trả 503; hosted dispatcher đang active nhưng chưa có Slack delivery. Name-only check xác nhận secret `GUILD_REPORT_ALERT_TEST_TOKEN` tồn tại; giá trị không được đọc. Chỉ người vận hành được ủy quyền mới gọi `guild-report-alert-dispatcher` bằng bearer test token dài ít nhất 64 ký tự và khác `GUILD_REPORT_ALERT_DISPATCH_TOKEN`; token chỉ lưu trong Supabase Edge Function Secrets, không gửi qua chat, repo, GitHub logs hoặc artifacts. Request cố định là `POST` với body `{}`; không nhận event, recipient, URL hay metadata từ caller. Chỉ thực hiện gửi kiểm thử trong khung rota 09:00–17:00 `Asia/Ho_Chi_Minh`.

RPC server-side chỉ enqueue event `guild_alert_dispatch_test`, không tạo `guild_reports` và không gọi `submit_guild_report`. Enqueue bị từ chối nếu bất kỳ guild nào có `report_intake_enabled_at` khác `NULL`; giới hạn một event mỗi 10 phút, tái sử dụng event đang pending và dọn test rows sau 30 ngày. Test-token branch chỉ claim event tổng hợp; cron/outbox retry hiện hữu xử lý backoff. Slack chỉ nhận event code, synthetic alert ID do server tạo, timestamp và correlation ID. Giữ intake tắt; không tạo report giả để thử.

Phản hồi `200` với `delivered=1` chỉ cho biết dispatcher nhận xác nhận giao Slack; `202` nghĩa là event còn queued/đang được xử lý; `409` nghĩa là test route bị khóa do intake đang bật; `429` là cooldown. Không coi test local/mock là bằng chứng Slack hoặc hosted delivery.

### Cấu hình `GUILD_REPORT_OPERATOR_IDS`

1. Chỉ định operator primary và backup; mỗi người dùng tài khoản Supabase Auth cá nhân. Lấy UUID trong Dashboard của **đúng project** tại **Authentication → Users**. Không gửi mật khẩu, token hoặc service-role key; UUID chỉ chia sẻ riêng với người cấu hình được ủy quyền, không commit vào repository.
2. Với từng hosted project được phê duyệt, mở **Project Dashboard → Edge Functions → Secrets** và thêm secret `GUILD_REPORT_OPERATOR_IDS` với giá trị là UUID phân cách bằng dấu phẩy, không kèm tên/vai trò. Primary và backup hiện có cùng quyền operator.
3. Có thể cấu hình qua Supabase CLI nếu đã xác minh đúng project ref và đã đăng nhập bằng tài khoản được phép:

   ```powershell
   supabase secrets set --project-ref 'PROJECT_REF' 'GUILD_REPORT_OPERATOR_IDS=UUID_PRIMARY,UUID_BACKUP'
   ```

4. Kiểm tra cấu hình bằng tên secret trong Dashboard hoặc `supabase secrets list --project-ref 'PROJECT_REF'`; không đọc, in hoặc lưu giá trị secret vào log/artifact. Secrets Edge Function được cấu hình riêng cho từng project, không phải GitHub Environment variable/secret và không thay thế `SUPABASE_ACCESS_TOKEN` hay `SUPABASE_DB_PASSWORD` dùng trong quy trình migration.
5. Handler chuẩn hóa chữ hoa/thường và khoảng trắng quanh UUID. Nếu danh sách rỗng/unset hoặc chỉ một phần tử sai định dạng UUID chuẩn, toàn bộ allowlist trở thành rỗng và request operator bị từ chối. Không dùng dấu chấm phẩy, xuống dòng, tên hiển thị hoặc role trong danh sách.

Secret name đã được xác nhận tồn tại nhưng giá trị không được đọc/kiểm chứng; chưa có bằng chứng allowlist chứa đúng UUID operator. `guild-report-operator` đang active nhưng chưa được kiểm tra qua endpoint; không đưa UUID giả vào để thử. Secret không tự mở `guilds.report_intake_enabled_at` và không hoàn tất T6b. Việc operator endpoint/allowlist vẫn thuộc T5b-hosted sau T6b và phê duyệt riêng; không redeploy endpoint trong alert-route change. Service-role key chỉ dùng trong runtime server do Supabase quản lý; không copy vào app, workflow secrets hoặc tài liệu.

Logging chỉ giữ event code, kết quả/HTTP status, timestamp, thời lượng và correlation ID ngẫu nhiên. Không log report body, reason code nếu không cần, auth UUID/email, alias, guild/user IDs, JWT/Authorization headers, invite token, service key hoặc request payload. Không ghi exception có thể chứa request/body; sanitize lỗi trước log. Đề xuất retention log vận hành tối đa 30 ngày, đồng bộ với nguyên tắc tối thiểu dữ liệu; cần xác minh ở cấu hình hosted trước khi mở intake.

## Rota và SLA — chủ dự án xác nhận, kiểm chứng vận hành còn pending

- Khung trực đề xuất: thứ Hai–thứ Sáu, 09:00–17:00 `Asia/Ho_Chi_Minh`, trừ ngày nghỉ lễ theo lịch Việt Nam.
- Có một primary và một backup được chỉ định bằng UUID; primary nhận alert, backup nhận escalation khi primary không xác nhận.
- Mục tiêu triage: trong tối đa 8 giờ làm việc kể từ khi alert đến trong khung trực; nếu đến ngoài giờ, đồng hồ bắt đầu lúc 09:00 ngày làm việc kế tiếp. Ưu tiên case `safety_concern` và `coercion_or_harassment`; SLA này chỉ được coi là có hiệu lực sau khi operator và kênh nhận alert xác nhận.
- Alert route phải được monitor; cảnh báo khi report chưa triage tiến gần 4 giờ làm việc, khi operator endpoint lỗi liên tục, hoặc khi không có người nhận alert. Không gửi nội dung report vào thông báo.

Người dùng xác nhận ngày 2026-12-28 rằng primary và backup chấp nhận rota đề xuất ở trên; yêu cầu giữ mốc 09:00 như cũ, không thực hiện triage/tabletop ngoài giờ. Với alert ngoài giờ, thời gian vẫn bắt đầu lúc 09:00 ngày làm việc kế tiếp. Chưa có bằng chứng độc lập về lịch trực hoặc escalation; cần xác minh trong tabletop. Không được đánh dấu T6 đạt hoặc bật tính năng chỉ dựa trên xác nhận rota.

## Runbook triage

1. Nhận alert chỉ chứa event code, report ID opaque, timestamp và correlation ID; không chuyển nội dung/PII qua email hoặc chat.
2. Đăng nhập bằng tài khoản operator cá nhân; xác nhận allowlist. Nếu bị từ chối, không thử service-role key hay đường truy cập DB trực tiếp; mở incident vận hành.
3. Đọc case qua operator endpoint sau khi T5b được deploy hosted sau cổng T6b và phê duyệt riêng. Chuyển `received` sang `triaging`; không tải/copy dữ liệu ra thiết bị cá nhân.
4. Chọn hành động tối thiểu theo policy đã duyệt (đóng case, khóa invite hoặc xử lý membership), ghi reason code/audit event; không thêm ghi chú tự do.
5. Đóng case, xác nhận reporter chỉ thấy receipt/status của họ; report được purge 30 ngày sau khi đóng theo contract. Job `pg_cron` chạy lúc 03:17 UTC; kiểm tra `cron.job_run_details` trong môi trường được phép, không ghi nội dung report vào artifact.
6. Nếu không thể triage đúng SLA, backup tiếp nhận và báo owner; chưa có kênh/owner thì dừng, giữ report intake tắt.

## Checklist thông tin cần cung cấp để hoàn tất T6

Checklist dưới đây phản ánh trạng thái repository và GitHub/Supabase kiểm tra ngày 2026-12-28. Các mục chưa có bằng chứng được ghi rõ là chưa cấu hình/chưa xác nhận, không suy đoán hoặc đánh dấu hoàn tất. Chỉ cung cấp thông tin không bí mật; **không gửi access token, DB password, service-role key, JWT, OTP hoặc thông tin đăng nhập** qua chat, issue hay tài liệu trong repository. Secrets CI dùng cho migration chỉ được nhập trực tiếp vào GitHub Environment Secrets tương ứng; secrets của Edge Function được cấu hình riêng trong Supabase Dashboard theo mục operator ở trên.

### Hosted environments và GitHub Actions

- [x] Chủ dự án duyệt dùng project ref hiện tại `nxvpfznwywgakzfufsti` qua Environment `stg` cho alert-route change; `dev`, `stg`, `prod` cùng trỏ project này. Đây không phải môi trường cô lập và thay đổi có thể ảnh hưởng production; không dùng Environment `prod` trong phạm vi này.
- [x] GitHub Environments `dev`, `stg`, `prod` đã tồn tại; đã kiểm tra qua GitHub API.
- [x] Các variables của GitHub Environment `stg` đã được kiểm tra: `SUPABASE_ENVIRONMENT=stg`, `SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti`, `ALLOW_MIGRATION_DEPLOY=true`. Project ref được dùng chung bởi `dev`/`prod`; không chạy workflow trên hai environment đó.
- [ ] Tên secrets `SUPABASE_ACCESS_TOKEN` và `SUPABASE_DB_PASSWORD` có trong cả ba Environment Secrets; **chưa xác minh giá trị, hiệu lực hoặc project scope**. Không đọc hoặc cung cấp secret values.
- [x] GitHub API xác nhận `dev`, `stg`, `prod` đều giới hạn deployment vào protected branches và có required reviewer; `prevent_self_review=false` ở cả ba, nên self-review vẫn có thể xảy ra. Repository hiện public. Riêng branch `master` có protection: PR bắt buộc, 1 approval, dismiss stale approvals, cấm force-push và xóa branch; required signatures và admin enforcement đang tắt. Không có ruleset; branch protection này không thay thế reviewer protection của Environments.
- [x] Project target/ref hiện tại được xác nhận; scope đã duyệt chấp nhận project dùng chung cho alert-route change, giữ intake off và không sử dụng report thật. Read-only preflight ngày 2026-12-28 xác nhận không guild nào bật `report_intake_enabled_at`; migrations `20261228000001`–`20261228000003` đã áp dụng trên hosted.

### Operator, rota và cảnh báo

- [x] Operator chính được chỉ định và đã xác nhận trách nhiệm; chủ dự án xác nhận ngày 2026-12-28, danh tính/UUID không lưu trong repository và chưa được kiểm tra độc lập.
- [x] Operator dự phòng được chỉ định và đã xác nhận trách nhiệm; chủ dự án xác nhận ngày 2026-12-28, danh tính/UUID không lưu trong repository và chưa được kiểm tra độc lập.
- [x] Chủ dự án xác nhận cả hai operator dùng tài khoản cá nhân riêng và sẵn sàng tham gia tabletop; chưa kiểm tra độc lập danh tính tài khoản.
- [x] Chủ dự án báo đã tạo private channel Slack Free `#guild-safety-alerts` ngày 2026-12-28; quyền thành viên chưa được xác minh độc lập.
- [x] Automated Deno tests xác nhận report/test payload chỉ dùng metadata allowlist; test event không có report ID, reason code/PII, và không nhận metadata từ caller. Đây là test với fetch mock, không phải Slack delivery thật.
- [ ] Hosted dispatcher đang `ACTIVE`; tên secret webhook/dispatch/test token hiện diện và cron alert đang active. Chưa gửi synthetic Slack alert nên delivery, monitoring và quyền channel vẫn chưa được xác minh; không đọc giá trị secret.
- [x] Chủ dự án xác nhận ngày 2026-12-28 rằng primary/backup chấp nhận rota đề xuất: thứ Hai–thứ Sáu, 09:00–17:00 `Asia/Ho_Chi_Minh`, trừ ngày nghỉ lễ theo lịch Việt Nam; escalation thực tế vẫn cần kiểm tra trong tabletop.
- [x] Chủ dự án xác nhận hai operator chấp nhận mục tiêu triage không quá 8 giờ làm việc; xử lý alert ngoài giờ và escalation chưa được diễn tập.
- [ ] Server-side `GUILD_REPORT_OPERATOR_IDS`, monitoring, log sanitization và retention đã cấu hình/kiểm tra; chỉ xác nhận được secret name trong project đang gắn nhãn production, giá trị chưa được đọc/kiểm tra. `guild-report-operator` được liệt kê `ACTIVE` nhưng allowlist và endpoint chưa được kiểm tra độc lập. Không ghi giá trị vào checklist/repository. Xem mục “Cấu hình `GUILD_REPORT_OPERATOR_IDS`”.

### Diễn tập staging

- [ ] Đã diễn tập bằng synthetic case qua Environment `stg` trên project dùng chung, không dùng tài khoản hoặc dữ liệu thật; **chưa thực hiện**. Read-only preflight hiện xác nhận migrations/function đã có trên hosted, test-token secret name tồn tại và report gate vẫn off; chưa gửi alert do ngoài khung rota 09:00–17:00 `Asia/Ho_Chi_Minh`. Không mở intake hoặc chèn report giả; chỉ tổ chức trong giờ rota.
- [ ] Operator chính triage trong SLA; **chưa diễn tập**, thời điểm/kết quả: chưa có.
- [ ] Đã thử escalation tới operator dự phòng; **chưa diễn tập**, kết quả: chưa có.
- [ ] Đã xác minh alert/log không chứa report text, PII hoặc credentials; local automated tests kiểm tra payload, nhưng chưa có synthetic alert delivery hosted để kiểm tra thực tế logs và delivery.
- [ ] Artifact diễn tập chỉ chứa environment, timestamps, kết quả và lỗi đã khử định danh; **chưa có artifact vì chưa diễn tập**.

### Mẫu phản hồi tổng hợp

```text
dev/stg/prod project refs: cả ba đang là nxvpfznwywgakzfufsti; chủ dự án duyệt dùng ref chung qua Environment stg cho alert-route change, chấp nhận khả năng ảnh hưởng production
GitHub Environments đã xác minh: dev/stg/prod có; deployment branch policy chỉ cho protected branches; required reviewer có nhưng prevent_self_review=false; repository public
Branch master: PR + 1 approval, dismiss stale approvals, cấm force-push/xóa; required signatures/admin enforcement tắt; không có ruleset
Variables stg: SUPABASE_ENVIRONMENT=stg, SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti, ALLOW_MIGRATION_DEPLOY=true; secret values không đọc
Operator chính / backup: chủ dự án xác nhận đã chỉ định, có tài khoản riêng và sẵn sàng; danh tính/UUID không lưu trong repo, chưa kiểm tra độc lập
Alert channel + người theo dõi: chủ dự án báo đã tạo private Slack #guild-safety-alerts và cấu hình webhook; quyền channel chưa xác minh độc lập; secret names webhook/dispatch/test token có, dispatcher active và cron chạy; chưa có delivery test
Rota: chủ dự án xác nhận primary/backup chấp nhận lịch đề xuất Thứ Hai–Thứ Sáu, 09:00–17:00 Asia/Ho_Chi_Minh; alert ngoài giờ bắt đầu tính lúc 09:00 ngày làm việc kế tiếp; escalation chưa diễn tập
Allowlist GUILD_REPORT_OPERATOR_IDS/logging/monitoring đã xác minh: secret name có trong project production; giá trị chưa đọc, operator Edge Function đang ACTIVE nhưng allowlist/endpoint chưa được kiểm tra, logging/monitoring chưa xác minh
Staging tabletop: chưa thực hiện; operator responsibility/channel đã được chủ dự án xác nhận, migrations/dispatcher đã có trên hosted và test-token secret name tồn tại; delivery chưa kiểm chứng, chỉ tổ chức trong giờ rota
```

## Diễn tập và tiêu chí pass

Thực hiện tabletop cho alert-route qua Environment `stg` trên project ref dùng chung sau khi operator, rota, alert channel và test token được xác minh, trước khi mở report intake; dùng synthetic case, không dùng tài khoản/dữ liệu thật. Synthetic route và DB guards hiện có automated local assertions; migrations và dispatcher hiện đã được liệt kê trên hosted, nhưng Slack delivery, logging và SLA chưa được nghiệm thu và tiếp tục pending trong T5b-staging-alert/T6b/T9.

- Operator chính nhận synthetic alert, thực hiện các bước triage trên runbook trong SLA; backup được kiểm tra escalation.
- Xác nhận nội dung alert không chứa PII/report text và operator không chuyển nội dung sang kênh ngoài đã duyệt.
- Xác nhận đường nhận alert còn hoạt động và biết cách báo sự cố khi alert route không sẵn sàng.
- Lưu artifact diễn tập chỉ gồm environment, thời điểm bắt đầu/triage, kết quả pass/fail và lỗi đã khử định danh; không lưu nội dung report hoặc UUID người dùng.

T6 chỉ được đóng khi operator/backup và rota đã được xác nhận, alert route/monitoring hoạt động, GitHub target/protection được xác minh, diễn tập có timestamp chứng minh SLA đạt và không còn lỗi privacy/access control. Chủ dự án đã duyệt dùng Environment `stg` trên project ref hiện tại dùng chung để kiểm chứng route trước T6; thay đổi có thể ảnh hưởng production. Không chạy Environment `prod`, không deploy operator endpoint, không gửi report thật và giữ `report_intake_enabled_at` là `NULL`. Mọi lần bật intake cần phê duyệt riêng.