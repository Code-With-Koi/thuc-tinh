# Vận hành báo cáo bang hội — T6

Trạng thái: **T6b được chủ dự án chấp nhận hoàn tất ngày 2026-12-29 với waiver tabletop backup được ghi ở cuối runbook; backup handoff không được kiểm thử. `T5b-hosted` hoàn tất ngày 2026-12-30 trong phạm vi release/auth/RPC đọc-only đã ghi nhận; không có report hiện hành để thử triage thực tế.** Report intake vẫn tắt; điều này không cho phép bật intake hoặc tự cấp phép deploy. Bản nghiệm thu cuối tài liệu là trạng thái mới nhất; các checklist trước đó là lịch sử.

## Những gì đã được chuẩn bị trong repository

- `.github/workflows/supabase-ci.yml` chạy Deno check/test cho operator và alert-dispatcher functions, `supabase db lint` và pgTAP trên stack local cô lập khi có pull request thay đổi `supabase/`.
- `.github/workflows/supabase-deploy.yml` chỉ chạy thủ công; giới hạn target ở `dev`, `stg`, `prod`; kiểm tra cấu hình target-specific; preview migration trước khi áp dụng; không deploy Edge Function hoặc bật report intake. Workflow riêng `.github/workflows/supabase-functions-deploy.yml` đã deploy thành công hai function vào `stg` theo run `52580353679` ngày 2026-12-30; release và kiểm tra hậu deploy được ghi ở cuối runbook. Workflow không tự bật report intake.
- Local có report/operator RPC, Slack alert outbox/dispatcher và synthetic-only test route. Read-only hosted preflight ngày 2026-12-28 xác nhận `guild-report-operator` và `guild-report-alert-dispatcher` đang `ACTIVE`; migrations `20261228000001`–`20261228000003` đã áp dụng; `report_intake_enabled_at` vẫn off. Cron `guild-report-alert-dispatch` chạy mỗi phút và job cleanup đang active. Name-only check xác nhận các secret names webhook, dispatch token và test token; không đọc giá trị. Synthetic-only Slack delivery được xác nhận ngày 2026-12-28 (HTTP `200`, `synthetic=true`, `delivered=1`, `retry_scheduled=0`; chủ dự án xác nhận tin nhắn xuất hiện trong Slack). Tại preflight đó, deployment provenance chưa được xác minh; provenance sau đó được ghi nhận trong release T6c ngày 2026-12-30 ở cuối runbook. Monitoring và delivery của alert từ report thật vẫn chưa xác minh. Hai tệp source triển khai của dispatcher được đối chiếu sau preflight và khớp source local; các thay đổi local chưa qua nhánh được bảo vệ. Local verification: Deno dispatcher tests 16/16, `deno check`/`deno fmt --check` pass, pgTAP 10 tệp/266 assertions pass, `supabase db lint --schema public` sạch; Edge Runtime local 1.80.0 smoke test trả GET 405, bearer sai 401, body khác `{}` 400 và bearer test hợp lệ khi thiếu webhook 503.
- Chủ dự án đã duyệt dùng ref `nxvpfznwywgakzfufsti` qua Environment `stg` để kiểm tra migration outbox/alert dispatcher; ref này dùng chung bởi `dev`, `stg`, `prod`, vì vậy thay đổi có thể ảnh hưởng production. Chỉ dùng Environment `stg` cho phạm vi alert-route đã duyệt; không chạy Environment `prod`, không deploy operator endpoint, không gửi report thật và không bật intake.
- Preflight lúc 17:04 ICT ngày 2026-12-28 xác nhận cả ba Environment cùng trỏ ref trên. Lần kiểm tra đó xác nhận riêng `stg` có `ALLOW_MIGRATION_DEPLOY=true`; không dùng `dev`/`prod`. Database report gate được xác minh read-only là off. Theo trạng thái GitHub đã ghi nhận, `stg` chỉ cho protected branches và yêu cầu reviewer `ankoi0310`, nhưng `prevent_self_review=false`. Name-only check xác nhận secret names webhook, dispatch và test token; không đọc giá trị. Remote có đủ ba migration alert/test, dispatcher đang `ACTIVE` và cron alert đang chạy; tại thời điểm preflight này Slack delivery chưa được xác minh. Source dispatcher đã được đối chiếu với source local sau preflight; deployment commit/provenance vẫn chưa xác minh và working tree chưa qua nhánh được bảo vệ.
- Local database dùng `pg_cron` chạy purge report đã đóng quá hạn và audit hết retention mỗi ngày lúc 03:17 UTC; metadata thực thi cron hosted được ghi trong lần recheck bổ sung bên dưới, còn monitoring chưa được xác minh.
- GitHub read-only recheck lúc 17:04 ICT ngày 2026-12-28: `dev`, `stg`, `prod` đều có protected-branch policy với hai protection rules và cùng project ref; variables khớp tên environment, `ALLOW_MIGRATION_DEPLOY=true`. Cả ba có tên secret `SUPABASE_ACCESS_TOKEN` và `SUPABASE_DB_PASSWORD`. Riêng `stg` có required reviewer `ankoi0310` nhưng `prevent_self_review=false`; branch `master` yêu cầu PR cùng một approval, dismiss stale reviews, cấm force-push/xóa branch, còn admin enforcement và required signatures tắt. Chỉ kiểm tra metadata/tên; không đọc secret values hoặc xác minh hiệu lực.
- Supabase read-only recheck lúc 17:04 ICT ngày 2026-12-28 trên ref `nxvpfznwywgakzfufsti` (CLI xác định project là `production`): `guild-report-operator` ACTIVE v4, `guild-report-alert-dispatcher` ACTIVE v2; secret names cho operator, webhook, dispatch token và test token hiện diện. Lệnh liệt kê secrets trả thêm digest metadata nhưng không trả plaintext; digest không được lưu vào tài liệu. Hosted migration history có `20261228000001`–`20261228000003`; migration local `20261228000004` (ranking `011`) chưa có trên hosted và không được áp dụng trong task này. Truy vấn SQL `--read-only` xác nhận `all_report_intake_disabled=true`. Những kiểm tra này không xác minh allowlist values, Slack delivery, log/monitoring hoặc SLA tabletop.
- Đối chiếu read-only bổ sung ngày 2026-12-28: source hai tệp triển khai của `guild-report-alert-dispatcher` khớp với source local; hosted deployment commit/provenance chưa được xác minh. Truy vấn metadata cron read-only trên ref production, với database clock `2026-12-28 10:59:41 UTC`, cho thấy trong 24 giờ database gần nhất `guild-report-alert-dispatch` có 947/947 lượt `succeeded`, `guild-report-retention-purge` và `guild-report-alert-test-cleanup` mỗi job có 1 lượt `succeeded`, không có lượt `failed`. Kết quả chỉ xác nhận cron command hoàn tất; không chứng minh dispatcher xử lý HTTP thành công, Slack nhận alert, log/monitoring hoặc SLA. Không truy vấn payload/log hay secret values.
- Recheck chỉ đọc khoảng 18:46 ICT ngày 2026-12-28: GitHub API xác nhận `dev`, `stg`, `prod` vẫn giới hạn deployment vào protected branches, có required reviewer và `prevent_self_review=false`; variables `stg` vẫn là `SUPABASE_ENVIRONMENT=stg`, ref `nxvpfznwywgakzfufsti`, `ALLOW_MIGRATION_DEPLOY=true`. `supabase functions list` xác nhận project ref dùng chung (CLI gắn nhãn `production`), `guild-report-operator` ACTIVE v4 và `guild-report-alert-dispatcher` ACTIVE v2. Chỉ kiểm tra metadata/variables; không liệt kê secrets, truy vấn SQL/log, gọi endpoint, gửi alert, deploy hoặc đổi cấu hình. Recheck này không chứng minh allowlist, report gate, Slack delivery, monitoring hay SLA tabletop và không làm T6b đạt; synthetic alert/tabletop vẫn pending theo yêu cầu tạm hoãn và ngoài rota.
- Recheck chỉ đọc lúc 19:08 ICT ngày 2026-12-28: GitHub Environment `stg` vẫn có protected-branch policy/required reviewer; variables là `SUPABASE_ENVIRONMENT=stg`, `SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti`, `ALLOW_MIGRATION_DEPLOY=true`. Supabase CLI liệt kê project gắn nhãn `production`, `guild-report-operator` ACTIVE v4 và `guild-report-alert-dispatcher` ACTIVE v2. SQL `--read-only` trả `enabled_guilds=0`, `total_guilds=0`; kiểm tra name-only cho thấy tiến trình caller không có `GUILD_REPORT_ALERT_TEST_TOKEN`. Không đọc secret values, gọi endpoint, gửi alert, deploy hoặc đổi cấu hình. Chủ dự án xác nhận primary/backup đồng ý rota 24/7 tạm từ ngày 2026-12-28 đến khi hoàn tất kiểm tra; synthetic delivery và SLA vẫn chưa được chứng minh.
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
| Secret | `SUPABASE_DB_URL` | URL PostgreSQL Session pooler của đúng project; giữ kín, không đọc/in giá trị. |

Lấy URL trong Supabase Dashboard → **Connect** → **Session pooler** (IPv4, port `5432`), không dùng Direct connection hoặc Transaction pooler. Lưu toàn bộ URL trong secret `SUPABASE_DB_URL` của GitHub Environment; nếu mật khẩu có ký tự đặc biệt, phải percent-encode theo định dạng URL. Workflow kiểm tra username có khớp `postgres.<SUPABASE_PROJECT_REF>` và host/port là Session pooler mà không in URL. Cần cấu hình secret trong từng Environment trước khi chạy workflow tại đó; chỉ cần cấu hình `stg` để chạy target `stg`. Không dán URL vào chat, workflow YAML, log hoặc artifacts.

Cấu hình trong GitHub Settings: giới hạn branch được phép deploy theo release policy của repository (default branch `master`); Environment `stg` chỉ cho protected branches và có required reviewer `ankoi0310`, nhưng `prevent_self_review=false`, nên lượt deploy do cùng reviewer khởi tạo có thể được chính người đó duyệt. Lần kiểm tra ngày 2026-12-28 xác nhận `SUPABASE_ENVIRONMENT=stg`, `SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti`, `ALLOW_MIGRATION_DEPLOY=true`; secrets deploy có tên nhưng chưa xác minh giá trị/hiệu lực. Project ref cũng là target của `dev` và `prod`; đây là thay đổi trên project dùng chung, không phải staging isolation. Branch `master` có protection riêng: yêu cầu PR và một approval, dismiss approval cũ, cấm force-push/xóa branch; required signatures và admin enforcement tắt, không có ruleset. Branch protection không thay thế Environment reviewer protection.

Workflow yêu cầu `ALLOW_MIGRATION_DEPLOY=true`; biến này không tự chứng minh có reviewer approval. Environment approval diễn ra trước job; dry-run và apply chạy liên tiếp trong job đã duyệt, không có lượt duyệt riêng sau dry-run. Vì target là project dùng chung có thể ảnh hưởng production, phải review migration qua pull request và target-specific dry-run trước khi chạy. Migration có thể không đảo ngược tự động. Workflow chỉ áp migrations, không deploy Edge Functions, Auth config hoặc secrets. Với alert-route change, chỉ dùng target `stg`. Read-only preflight xác nhận ba migration đã áp dụng và dispatcher active; source của dispatcher đã được đối chiếu với local, nhưng deployment commit/provenance chưa xác minh. Synthetic-only Slack delivery đã được xác nhận như ghi trong mục kết quả; không lặp lại deploy hoặc bypass quy trình.

## Operator, allowlist và bảo vệ dữ liệu

Người dùng xác nhận ngày 2026-12-28 rằng operator primary và backup đã được chỉ định, có thể tham gia tabletop và chấp nhận rota đề xuất. Đây là xác nhận của chủ dự án, chưa được kiểm chứng độc lập; không lưu danh tính hoặc UUID trong repository. Kiểm tra cùng ngày xác nhận secret name `GUILD_REPORT_OPERATOR_IDS` tồn tại nhưng không đọc giá trị nên chưa thể xác minh UUID, định dạng hoặc liên hệ với hai operator. `guild-report-operator` đang được liệt kê `ACTIVE` trên project dùng chung; trạng thái này không chứng minh allowlist đúng hoặc endpoint đã được nghiệm thu. Trước khi nhận report, cần tài khoản Auth riêng cho từng operator và UUID được allowlist ở server. Không dùng tài khoản chia sẻ; không đặt UUID/token trong app hoặc log. Allowlist unset/rỗng hoặc có bất kỳ phần tử sai định dạng nào sẽ từ chối tất cả operator. Service-role key chỉ dùng trong runtime server do Supabase quản lý; không copy vào app, workflow secrets hoặc tài liệu.

Ngày 2026-12-28, chủ dự án chọn Slack Free và báo đã tạo private channel `#guild-safety-alerts`, giới hạn cho primary/backup và người quản trị được ủy quyền. Membership/quyền channel chưa được kiểm tra độc lập. Chủ dự án báo đã tạo webhook và nhập secret; name-only checks xác nhận tên secrets tồn tại, nhưng URL/value không được đọc. Một synthetic alert đã được xác nhận xuất hiện trong Slack ngày 2026-12-28; việc này không xác minh quyền thành viên/kênh độc lập hoặc route cho alert report thật. Slack Free cho phép truy cập lịch sử 90 ngày; nội dung cũ hơn một năm sẽ bị xóa. Alert report chỉ chứa report ID opaque, timestamp, correlation ID và event code; synthetic test chỉ chứa event code cố định, synthetic alert ID, timestamp và correlation ID — không gửi report text, PII, alias, UUID hoặc credentials. Xem [Slack Free](https://slack.com/pricing/free) và [chính sách retention](https://slack.com/help/articles/203457187-Customize-data-retention-in-Slack).

Để cấu hình hosted webhook, workspace admin cần tạo Slack app, bật **Incoming Webhooks**, rồi cài app vào đúng private channel (người cài phải là thành viên channel). URL webhook là secret: chỉ cấu hình trực tiếp trong Supabase Edge Function Secrets của project `nxvpfznwywgakzfufsti`, không đưa URL vào repo, log hoặc chat. Xem [Slack Incoming Webhooks](https://api.slack.com/messaging/webhooks). Local scaffold đã triển khai: trigger tạo outbox cùng transaction, dispatcher dùng dispatch bearer token riêng, và job `pg_cron` gọi mỗi phút qua `pg_net`; local Vault chưa được cấu hình nên job local vẫn no-op. Name-only checks hosted ngày 2026-12-28 xác nhận `GUILD_REPORT_SLACK_WEBHOOK_URL`, `GUILD_REPORT_ALERT_DISPATCH_TOKEN` và `GUILD_REPORT_ALERT_TEST_TOKEN` tồn tại; không đọc bất kỳ secret value nào. Dispatcher đang active; synthetic-only Slack delivery đã được xác nhận như ghi bên dưới. Project dùng chung nên secrets và function deployment có hiệu lực trên project đó, không riêng một môi trường. Report intake vẫn tắt.

### Synthetic-only alert test route

Đường test đã được triển khai và kiểm thử tự động trên local. Edge Runtime local smoke test ngày 2026-12-28 xác nhận GET trả 405, bearer sai trả 401, body khác `{}` trả 400, và bearer test hợp lệ nhưng thiếu webhook trả 503; hosted dispatcher đang active. Synthetic-only delivery hosted được xác nhận ngày 2026-12-28 (chi tiết bên dưới). Name-only check xác nhận secret `GUILD_REPORT_ALERT_TEST_TOKEN` tồn tại; giá trị không được đọc. Chỉ người vận hành được ủy quyền mới gọi `guild-report-alert-dispatcher` bằng bearer test token dài ít nhất 64 ký tự và khác `GUILD_REPORT_ALERT_DISPATCH_TOKEN`; token chỉ lưu trong Supabase Edge Function Secrets, không gửi qua chat, repo, GitHub logs hoặc artifacts. Request cố định là `POST` với body `{}`; không nhận event, recipient, URL hay metadata từ caller. Rota chuẩn là 09:00–17:00 `Asia/Ho_Chi_Minh`; tuy nhiên, theo xác nhận của chủ dự án ngày 2026-12-28, primary và backup đồng ý trực tạm thời 24/7 đến khi hoàn tất kiểm tra `T5b-staging-alert`/`T6b`, sau đó trở lại rota chuẩn. Đây là xác nhận của chủ dự án, chưa được kiểm chứng độc lập; không tự chứng minh SLA hoặc delivery của report thật.

RPC server-side chỉ enqueue event `guild_alert_dispatch_test`, không tạo `guild_reports` và không gọi `submit_guild_report`. Enqueue bị từ chối nếu bất kỳ guild nào có `report_intake_enabled_at` khác `NULL`; giới hạn một event mỗi 10 phút, tái sử dụng event đang pending và dọn test rows sau 30 ngày. Test-token branch chỉ claim event tổng hợp; cron/outbox retry hiện hữu xử lý backoff. Slack chỉ nhận event code, synthetic alert ID do server tạo, timestamp và correlation ID. Giữ intake tắt; không tạo report giả để thử.

Phản hồi `200` với `delivered=1` chỉ cho biết dispatcher nhận xác nhận giao Slack; `202` nghĩa là event còn queued/đang được xử lý; `409` nghĩa là test route bị khóa do intake đang bật; `429` là cooldown. Không coi test local/mock là bằng chứng Slack hoặc hosted delivery.

#### Kết quả synthetic-only delivery hosted — 2026-12-28

- Request trên ref `nxvpfznwywgakzfufsti` qua phạm vi `stg` đã duyệt trả HTTP `200`: `synthetic=true`, `delivered=1`, `retry_scheduled=0`.
- Chủ dự án xác nhận tin nhắn `Guild safety alert: guild_alert_dispatch_test` xuất hiện trong Slack; thời điểm `Received` là `2026-12-28T14:08:28.634Z` (21:08:28.634 ICT). Nội dung được cung cấp chỉ có event code tổng hợp, synthetic alert ID, timestamp và correlation ID; không có report text hoặc PII.
- Đây là bằng chứng cho một synthetic alert được dispatcher xác nhận giao và được nhìn thấy trong Slack, không phải kiểm chứng độc lập mọi quyền thành viên/kênh, hosted deployment provenance, log sanitization/monitoring, alert từ report thật, tabletop hoặc SLA. Không gửi request lặp lại chỉ để xác nhận.

### Cấu hình `GUILD_REPORT_OPERATOR_IDS`

1. Chỉ định operator primary và backup; mỗi người dùng tài khoản Supabase Auth cá nhân. Lấy UUID trong Dashboard của **đúng project** tại **Authentication → Users**. Không gửi mật khẩu, token hoặc service-role key; UUID chỉ chia sẻ riêng với người cấu hình được ủy quyền, không commit vào repository.
2. Với từng hosted project được phê duyệt, mở **Project Dashboard → Edge Functions → Secrets** và thêm secret `GUILD_REPORT_OPERATOR_IDS` với giá trị là UUID phân cách bằng dấu phẩy, không kèm tên/vai trò. Primary và backup hiện có cùng quyền operator.
3. Có thể cấu hình qua Supabase CLI nếu đã xác minh đúng project ref và đã đăng nhập bằng tài khoản được phép:

   ```powershell
   supabase secrets set --project-ref 'PROJECT_REF' 'GUILD_REPORT_OPERATOR_IDS=UUID_PRIMARY,UUID_BACKUP'
   ```

4. Kiểm tra cấu hình bằng tên secret trong Dashboard hoặc `supabase secrets list --project-ref 'PROJECT_REF'`; không đọc, in hoặc lưu giá trị secret vào log/artifact. Secrets Edge Function được cấu hình riêng cho từng project, không phải GitHub Environment variable/secret và không thay thế `SUPABASE_ACCESS_TOKEN` hay `SUPABASE_DB_URL` dùng trong quy trình migration.
5. Handler chuẩn hóa chữ hoa/thường và khoảng trắng quanh UUID. Nếu danh sách rỗng/unset hoặc chỉ một phần tử sai định dạng UUID chuẩn, toàn bộ allowlist trở thành rỗng và request operator bị từ chối. Không dùng dấu chấm phẩy, xuống dòng, tên hiển thị hoặc role trong danh sách.

Secret name đã được xác nhận tồn tại nhưng giá trị không được đọc/kiểm chứng; chưa có bằng chứng allowlist chứa đúng UUID operator. `guild-report-operator` đang active nhưng chưa được kiểm tra qua endpoint; không đưa UUID giả vào để thử. Secret không tự mở `guilds.report_intake_enabled_at` và không hoàn tất T6b. Việc operator endpoint/allowlist vẫn thuộc T5b-hosted sau T6b và phê duyệt riêng; không redeploy endpoint trong alert-route change. Service-role key chỉ dùng trong runtime server do Supabase quản lý; không copy vào app, workflow secrets hoặc tài liệu.

Logging chỉ giữ event code, kết quả/HTTP status, timestamp, thời lượng và correlation ID ngẫu nhiên. Không log report body, reason code nếu không cần, auth UUID/email, alias, guild/user IDs, JWT/Authorization headers, invite token, service key hoặc request payload. Không ghi exception có thể chứa request/body; sanitize lỗi trước log. Đề xuất retention log vận hành tối đa 30 ngày, đồng bộ với nguyên tắc tối thiểu dữ liệu; cần xác minh ở cấu hình hosted trước khi mở intake.

## Rota và SLA — chủ dự án xác nhận, kiểm chứng vận hành còn pending

- Khung trực đề xuất: thứ Hai–thứ Sáu, 09:00–17:00 `Asia/Ho_Chi_Minh`, trừ ngày nghỉ lễ theo lịch Việt Nam.
- Có một primary và một backup được chỉ định bằng UUID; primary nhận alert, backup nhận escalation khi primary không xác nhận.
- Mục tiêu triage theo rota chuẩn: trong tối đa 8 giờ làm việc kể từ khi alert đến trong khung trực; nếu đến ngoài giờ theo rota chuẩn, đồng hồ bắt đầu lúc 09:00 ngày làm việc kế tiếp. Ngoại lệ trực 24/7 tạm thời được chủ dự án xác nhận ngày 2026-12-28 đến khi hoàn tất `T5b-staging-alert`/`T6b`; ngoại lệ này không tự thay đổi mục tiêu SLA 8 giờ làm việc. Ưu tiên case `safety_concern` và `coercion_or_harassment`; SLA chỉ được coi là có hiệu lực sau khi operator và kênh nhận alert xác nhận.
- Alert route phải được monitor; cảnh báo khi report chưa triage tiến gần 4 giờ làm việc, khi operator endpoint lỗi liên tục, hoặc khi không có người nhận alert. Không gửi nội dung report vào thông báo.

Ngày 2026-12-28, chủ dự án xác nhận primary và backup đồng ý tạm thời trực 24/7 từ ngày này đến khi hoàn tất kiểm tra `T5b-staging-alert`/`T6b`; đây là ngoại lệ tạm thời cho rota chuẩn đã xác nhận trước đó, sau kiểm tra sẽ trở lại khung thứ Hai–thứ Sáu 09:00–17:00. Đây là xác nhận của chủ dự án, chưa được kiểm chứng độc lập. Synthetic-only Slack delivery đã được xác nhận riêng; lịch trực và escalation thực tế vẫn cần kiểm tra trong tabletop. Không được đánh dấu T6 đạt hoặc bật tính năng chỉ dựa trên xác nhận rota hay delivery test.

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
- [ ] Secret `SUPABASE_DB_URL` dùng Session pooler phải được thêm vào mỗi Environment cần chạy workflow; **chưa xác minh secret đã có, giá trị, hiệu lực hoặc project scope**. Tên `SUPABASE_DB_PASSWORD` cũ không còn được workflow dùng. Không đọc hoặc cung cấp secret values.
- [x] GitHub API xác nhận `dev`, `stg`, `prod` đều giới hạn deployment vào protected branches và có required reviewer; `prevent_self_review=false` ở cả ba, nên self-review vẫn có thể xảy ra. Repository hiện public. Riêng branch `master` có protection: PR bắt buộc, 1 approval, dismiss stale approvals, cấm force-push và xóa branch; required signatures và admin enforcement đang tắt. Không có ruleset; branch protection này không thay thế reviewer protection của Environments.
- [x] Project target/ref hiện tại được xác nhận; scope đã duyệt chấp nhận project dùng chung cho alert-route change, giữ intake off và không sử dụng report thật. Read-only preflight ngày 2026-12-28 xác nhận không guild nào bật `report_intake_enabled_at`; migrations `20261228000001`–`20261228000003` đã áp dụng trên hosted.

### Operator, rota và cảnh báo

- [x] Operator chính được chỉ định và đã xác nhận trách nhiệm; chủ dự án xác nhận ngày 2026-12-28, danh tính/UUID không lưu trong repository và chưa được kiểm tra độc lập.
- [x] Operator dự phòng được chỉ định và đã xác nhận trách nhiệm; chủ dự án xác nhận ngày 2026-12-28, danh tính/UUID không lưu trong repository và chưa được kiểm tra độc lập.
- [x] Chủ dự án xác nhận cả hai operator dùng tài khoản cá nhân riêng và sẵn sàng tham gia tabletop; chưa kiểm tra độc lập danh tính tài khoản.
- [x] Chủ dự án báo đã tạo private channel Slack Free `#guild-safety-alerts` ngày 2026-12-28; quyền thành viên chưa được xác minh độc lập.
- [x] Automated Deno tests xác nhận report/test payload chỉ dùng metadata allowlist; test event không có report ID, reason code/PII, và không nhận metadata từ caller. Đây là test với fetch mock, không phải Slack delivery thật.
- [x] Hosted dispatcher `ACTIVE`; name-only preflight xác nhận secret names webhook/dispatch/test token và cron alert active. Không đọc secret values.
- [x] Synthetic-only `POST {}` qua route hosted được xác nhận bằng HTTP `200` (`synthetic=true`, `delivered=1`, `retry_scheduled=0`) và tin nhắn xuất hiện trong Slack lúc `2026-12-28T14:08:28.634Z` UTC; xem kết quả chi tiết ở trên.
- [ ] Monitoring, hosted log sanitization và quyền thành viên/kênh chưa được xác minh độc lập; synthetic delivery không chứng minh delivery của alert phát sinh từ report thật.
- [x] Chủ dự án xác nhận ngày 2026-12-28 rằng primary/backup chấp nhận rota chuẩn: thứ Hai–thứ Sáu, 09:00–17:00 `Asia/Ho_Chi_Minh`, trừ ngày nghỉ lễ theo lịch Việt Nam; ngày 2026-12-28 xác nhận thêm ngoại lệ tạm trực 24/7 đến khi hoàn tất kiểm tra `T5b-staging-alert`/`T6b`, sau đó trở lại rota chuẩn. Xác nhận không thay cho kiểm tra escalation trong tabletop.
- [x] Chủ dự án xác nhận hai operator chấp nhận mục tiêu triage không quá 8 giờ làm việc; xử lý alert ngoài giờ và escalation chưa được diễn tập.
- [ ] Server-side `GUILD_REPORT_OPERATOR_IDS`, monitoring, log sanitization và retention đã cấu hình/kiểm tra; chỉ xác nhận được secret name trong project đang gắn nhãn production, giá trị chưa được đọc/kiểm tra. `guild-report-operator` được liệt kê `ACTIVE` nhưng allowlist và endpoint chưa được kiểm tra độc lập. Không ghi giá trị vào checklist/repository. Xem mục “Cấu hình `GUILD_REPORT_OPERATOR_IDS`”.

### Diễn tập staging

- [x] Đã kiểm tra synthetic-only route qua Environment `stg` trên project dùng chung, không dùng tài khoản hoặc dữ liệu thật; response và tin nhắn Slack được xác nhận ngày 2026-12-28, chi tiết ở mục kết quả delivery. Không mở intake hoặc chèn report giả. Đây không thay thế tabletop triage/escalation của T6b.
- [ ] Operator chính triage trong SLA; **chưa diễn tập**, thời điểm/kết quả: chưa có.
- [ ] Đã thử escalation tới operator dự phòng; **chưa diễn tập**, kết quả: chưa có.
- [ ] Đã xác minh alert/log không chứa report text, PII hoặc credentials; tin synthetic được xác nhận chỉ chứa metadata allowlist, nhưng hosted logs chưa được kiểm tra độc lập. Local automated tests kiểm tra payload.
- [ ] Artifact tabletop chỉ chứa environment, timestamps, kết quả và lỗi đã khử định danh; bằng chứng synthetic route được ghi trong runbook, nhưng tabletop artifact chưa có.

### Mẫu phản hồi tổng hợp

```text
dev/stg/prod project refs: cả ba đang là nxvpfznwywgakzfufsti; chủ dự án duyệt dùng ref chung qua Environment stg cho alert-route change, chấp nhận khả năng ảnh hưởng production
GitHub Environments đã xác minh: dev/stg/prod có; deployment branch policy chỉ cho protected branches; required reviewer có nhưng prevent_self_review=false; repository public
Branch master: PR + 1 approval, dismiss stale approvals, cấm force-push/xóa; required signatures/admin enforcement tắt; không có ruleset
Variables stg: SUPABASE_ENVIRONMENT=stg, SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti, ALLOW_MIGRATION_DEPLOY=true; secret values không đọc
Operator chính / backup: chủ dự án xác nhận đã chỉ định, có tài khoản riêng và sẵn sàng; danh tính/UUID không lưu trong repo, chưa kiểm tra độc lập
Alert channel + người theo dõi: chủ dự án báo đã tạo private Slack #guild-safety-alerts và cấu hình webhook; synthetic-only delivery được xác nhận (200, delivered=1) và tin nhắn xuất hiện lúc 2026-12-28T14:08:28.634Z UTC; quyền channel, monitoring và logs chưa xác minh độc lập
Rota: rota chuẩn Thứ Hai–Thứ Sáu, 09:00–17:00 Asia/Ho_Chi_Minh; chủ dự án xác nhận primary/backup đồng ý ngoại lệ tạm trực 24/7 từ 2026-12-28 đến khi hoàn tất T5b-staging-alert/T6b, sau đó quay về rota chuẩn; escalation chưa diễn tập
Allowlist GUILD_REPORT_OPERATOR_IDS/logging/monitoring đã xác minh: secret name có trong project production; giá trị chưa đọc, operator Edge Function đang ACTIVE nhưng allowlist/endpoint chưa được kiểm tra, logging/monitoring chưa xác minh
Staging tabletop: chưa thực hiện; synthetic-only alert route đã được xác nhận giao và hiển thị trong Slack ngày 2026-12-28; operator responsibility/channel và rota tạm 24/7 do chủ dự án xác nhận, nhưng allowlist, quyền channel, logs/monitoring, escalation và SLA vẫn chưa kiểm chứng
```

## Diễn tập và tiêu chí pass

Thực hiện tabletop cho alert-route qua Environment `stg` trên project ref dùng chung sau khi operator, rota, alert channel và test token được xác minh, trước khi mở report intake; dùng synthetic case, không dùng tài khoản/dữ liệu thật. Synthetic route và DB guards có automated local assertions; synthetic-only Slack delivery hosted đã được xác nhận ngày 2026-12-28. Hosted logging/monitoring, operator workflow, tabletop/SLA và delivery của alert từ report thật vẫn pending trong T6b/T5b-hosted/T9.

- Operator chính nhận synthetic alert, thực hiện các bước triage trên runbook trong SLA; backup được kiểm tra escalation.
- Xác nhận nội dung alert không chứa PII/report text và operator không chuyển nội dung sang kênh ngoài đã duyệt.
- Xác nhận đường nhận alert còn hoạt động và biết cách báo sự cố khi alert route không sẵn sàng.
- Lưu artifact diễn tập chỉ gồm environment, thời điểm bắt đầu/triage, kết quả pass/fail và lỗi đã khử định danh; không lưu nội dung report hoặc UUID người dùng.

T6 chỉ được đóng khi operator/backup và rota đã được xác nhận, alert route/monitoring hoạt động, GitHub target/protection được xác minh, diễn tập có timestamp chứng minh SLA đạt và không còn lỗi privacy/access control. Chủ dự án đã duyệt dùng Environment `stg` trên project ref hiện tại dùng chung để kiểm chứng route trước T6; thay đổi có thể ảnh hưởng production. Không chạy Environment `prod`, không deploy operator endpoint, không gửi report thật và giữ `report_intake_enabled_at` là `NULL`. Mọi lần bật intake cần phê duyệt riêng.
### Recheck chỉ đọc — 2026-12-28, 21:20 ICT

- GitHub API xác nhận `dev`, `stg`, `prod` vẫn có protected-branch policy và required reviewer; `prevent_self_review=false`. `stg` variables vẫn là `SUPABASE_ENVIRONMENT=stg`, `SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti`, `ALLOW_MIGRATION_DEPLOY=true`; secret names `SUPABASE_ACCESS_TOKEN` và `SUPABASE_DB_PASSWORD` hiện diện ở `stg`. Không xác minh giá trị/hiệu lực.
- Supabase CLI xác nhận project ref `nxvpfznwywgakzfufsti` (được gắn nhãn `production`), `guild-report-alert-dispatcher` ACTIVE v5 và `guild-report-operator` ACTIVE v8. Read-only migration history hiện có `20261228000004` (ranking `011`), khác recheck trước; không có migration/deploy nào được chạy trong lượt kiểm tra này.
- SQL `--read-only` trả `enabled_guilds=0`, `total_guilds=0`; ba cron job alert-dispatch, retention-purge và synthetic-test-cleanup đều active. Không đọc secret values, logs/payload hoặc gọi endpoint.
- Kết quả chỉ xác nhận metadata/trạng thái hiện tại; không xác minh allowlist, source/deployment provenance, quyền thành viên/kênh, hosted log sanitization/monitoring, operator triage/escalation hoặc SLA. Giữ T6b pending, không bật report intake; không chạy Environment `prod`.

## Danh mục bằng chứng còn thiếu để đóng T6b

### Recheck chỉ đọc — 2026-12-29, 14:32 ICT

- Supabase CLI xác nhận project ref `nxvpfznwywgakzfufsti` (được gắn nhãn `production`), `guild-report-alert-dispatcher` ACTIVE v5 và `guild-report-operator` ACTIVE v8. Không deploy Edge Function trong lượt recheck này.
- `supabase migration list --remote` cho thấy 18 migration local/remote khớp đến `20261228000004`; không áp dụng migration. SQL `--read-only` trả `total_guilds=0`, `enabled_guilds=0`, và 3 cron job liên quan đang active.
- GitHub API xác nhận Environment `stg` có protected-branch policy và required reviewer (một reviewer; `prevent_self_review=false`), variables `SUPABASE_ENVIRONMENT=stg`, `SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti`, `ALLOW_MIGRATION_DEPLOY=true`; secret names `SUPABASE_ACCESS_TOKEN` và `SUPABASE_DB_PASSWORD` hiện diện. Không đọc secret values.
- Repository chỉ có workflow CI và workflow triển khai migration; `supabase-deploy.yml` chạy `supabase db push`, không triển khai Edge Functions. Vì vậy metadata ACTIVE/version không xác định source/commit đang chạy; provenance vẫn pending.
- Trong buổi nghiệm thu trước, chủ dự án báo allowlist, membership/quyền Slack, route webhook và kiểm tra log privacy đã được xác nhận; primary/backup đồng ý SLA 8 giờ làm việc và trigger tabletop chuyển ngay nếu primary không thể triage hoặc khi chưa triage sau 4 giờ. Đây là xác nhận của người dùng, chưa có artifact đã khử định danh được lưu/đối chiếu độc lập trong runbook.
- Monitoring owner xác nhận hiện chưa có dịch vụ/monitor được cấu hình. Tabletop chưa được thực hiện: chưa có timestamp/kết quả do primary hoặc backup cung cấp. Các mục này, cùng provenance và artifact cho xác nhận quyền/allowlist/log, vẫn giữ pending.
- Không đọc secret values, logs/payload hoặc thông tin cá nhân; không gọi endpoint, gửi alert, deploy hay thay đổi hosted configuration. Report intake vẫn off.

Checklist này tách bằng chứng đã có khỏi các cổng còn phải kiểm chứng. Mục `Đạt` chỉ được đánh dấu sau khi có artifact tương ứng; xác nhận metadata, secret name, test local hoặc synthetic delivery không thay cho các mục vận hành bên dưới. Chỉ thực hiện kiểm tra hosted theo phạm vi đã duyệt qua Environment `stg` trên ref dùng chung `nxvpfznwywgakzfufsti`; mọi thay đổi có thể ảnh hưởng production. Không chạy Environment `prod`, không bật report intake, không tạo report giả, và không gửi thêm alert nếu không có nhu cầu kiểm thử được operator phê duyệt.

### Recheck chỉ đọc — 2026-12-29, 15:31 ICT

- Supabase CLI xác nhận project ref `nxvpfznwywgakzfufsti` (được gắn nhãn `production`), dispatcher ACTIVE v5, operator ACTIVE v8; 18 migration local/remote khớp tới `20261228000004`. SQL `--read-only` trả `total_guilds=0`, `enabled_guilds=0` và 3 cron job liên quan active.
- GitHub `stg` có branch policy và required reviewer (1 reviewer, `prevent_self_review=false`); variables target vẫn trỏ ref dùng chung, secret CI chỉ được kiểm tra theo tên. API không trả workflow run nào; repository có hai workflow CI/migration, workflow migration chỉ chạy `supabase db push`, không triển khai Edge Functions. Không có bằng chứng nối hosted function versions với source/commit đã duyệt; provenance vẫn pending.
- Các xác nhận trước đây của chủ dự án về allowlist, quyền Slack, log privacy, SLA và trigger vẫn chưa có artifact độc lập đã khử định danh trong runbook. Monitoring owner báo chưa có monitor; tabletop chưa chạy và chưa có timestamp/result từ primary hoặc backup.
- Không đọc secret values, log/payload hoặc thông tin cá nhân; không gọi endpoint, gửi alert, deploy hay đổi hosted configuration. Report intake vẫn off; T5b-hosted và T6b giữ pending.

### Recheck chỉ đọc — 2026-12-29, 17:20 ICT

- GitHub Actions run `52499268933` hoàn tất thành công ngày 2026-12-29 lúc 17:17 ICT, workflow migration chạy từ `master` commit `6f8767d5d4d1bd4fc36827f04c6cbe2c09f1cfcd` với job `Deploy migrations to stg`. Remote migration history hiện có `20261229000001`; project ref `nxvpfznwywgakzfufsti` được Supabase gắn nhãn `production` và dùng chung bởi `dev`/`stg`/`prod`.
- GitHub API hiện trả `stg` không có protection rules hoặc deployment branch policy. Không có bằng chứng approval độc lập trong metadata đã kiểm tra; không suy ra rằng lượt deploy được duyệt độc lập. Thành công của workflow không tự đáp ứng cổng bảo vệ deployment của T6b.
- SQL chỉ đọc xác nhận `total_guilds=0`, `enabled_guilds=0`; job `guild-report-betterstack-heartbeat` active với lịch `*/5 * * * *`; tên Vault secret `guild_report_betterstack_heartbeat_url` hiện diện (chỉ kiểm tra metadata, không đọc giá trị). Trong 30 phút gần nhất có 6 lần cron `succeeded`, 0 lần không thành công, lần kết thúc mới nhất lúc 17:20 ICT. Cron `succeeded` chỉ chứng minh hàm cron kết thúc; không chứng minh HTTP heartbeat được Better Stack nhận.
- Ảnh Slack do chủ dự án cung cấp ghi “New test incident for Slack integration”, cause “Testing alert”, incident started lúc 5:17:48 PM (ảnh không hiển thị múi giờ). Đây là bằng chứng test của đường Better Stack → Slack, không chứng minh nguồn heartbeat Supabase gửi định kỳ hoặc monitor đang nhận check-in. Chủ dự án đã báo monitor hiển thị `Up` trước đó; lần check-in gần nhất và chuỗi check-in định kỳ chưa được đối chiếu độc lập.
- Không đọc secret values, raw logs/payload hoặc gọi function endpoint trong lần recheck này. T6b vẫn pending: còn thiếu đối chiếu heartbeat check-in thực, deployment protection/approval, provenance source của hai Edge Functions, artifact vận hành đã khử định danh và tabletop có timestamp primary/backup.

### Recheck chỉ đọc — 2026-12-29, 17:28 ICT

- Supabase CLI liệt kê `guild-report-alert-dispatcher` ACTIVE v5 (updated `2026-12-27 19:12:15 UTC`) và `guild-report-operator` ACTIVE v8 (updated `2026-12-28 13:37:30 UTC`). Dùng `supabase functions download --use-api` tải source hiện hành từ project; nội dung `index.ts` và `handler.ts` của cả hai function khớp với source trong working tree tại `HEAD` `94b2f0640d7551ae3e2ea8df99002fe4f7540e03`.
- Kết quả trên xác nhận tương ứng nội dung source hiện hành với commit đó; không có deployment record hoặc reviewer metadata chứng minh version được publish từ lần chạy/approval cụ thể. Vì vậy source comparison đã có, nhưng cổng approval/deployment provenance vẫn pending. GitHub Environment `stg` chưa có protection rules/deployment branch policy theo lần kiểm tra trước.
- GitHub branch-protection API xác nhận `master` không yêu cầu PR approval (`required_approving_review_count=0`) hoặc status checks; stale review dismissal bật, force-push/xóa bị cấm, còn admin enforcement tắt. Environment `stg` không có protection rules/deployment branch policy. Vì vậy chưa có approval gate độc lập được chứng minh cho migration workflow.
- Bản tải tạm đã được xóa sau khi so sánh. Không deploy, gọi endpoint, đọc secret values/raw logs hoặc thay đổi hosted config; report intake vẫn off. Monitoring check-in định kỳ, tabletop primary/backup có timestamp và artifact vận hành đã khử định danh vẫn chưa được cung cấp.

### Cập nhật theo xác nhận của chủ dự án

- Chủ dự án chỉ có thể tự làm reviewer/nắm quy trình; không có reviewer độc lập. Run `52499268933` cũng không có bằng chứng duyệt độc lập. Không tự cấu hình reviewer gate bằng chính tài khoản người chạy và không đánh dấu cổng approval đạt.
- Chủ dự án báo Better Stack đã nhận heartbeat lúc 20:45 và 20:50 ICT ngày 2026-12-29. Recheck read-only lúc 20:52 xác nhận cron heartbeat thành công lúc 20:40, 20:45 và 20:50; `net._http_response` ghi nhận HTTP 200 không timeout mỗi phút, với hai phản hồi ở các phút 20:40, 20:45 và 20:50. Sự trùng nhịp phù hợp với heartbeat nhưng chưa quy kết được: cron dispatcher riêng cũng gửi HTTP POST mỗi phút, còn metadata phản hồi không ghi URL đích hoặc liên kết request với cron job. Chưa có mốc Better Stack thứ ba/lịch sử monitor được đối chiếu trực tiếp; cổng monitoring vẫn pending. Gói miễn phí được chủ dự án xác nhận; primary đã nhận test notification nhưng backup chưa được cấu hình/test.
- Chủ dự án báo allowlist/operator permission chưa được cấu hình vì nghĩ cần profile. Handler xác thực bearer qua Supabase Auth `/auth/v1/user`, lấy Auth user ID rồi so với `GUILD_REPORT_OPERATOR_IDS` (`handler.ts`); không truy vấn bảng `profiles`. Không cần tạo profile cho mục đích allowlist, nhưng người có quyền phải cấu hình kín allowlist và xác nhận hiệu lực. Hiện giữ cổng pending; không gửi UUID hoặc giá trị secret.
- Chủ dự án xác nhận chỉ primary được Slack access check lúc 21:08 ICT ngày 2026-12-28; chưa có xác nhận backup. Log review và cả hai nhánh tabletop chưa chạy. Better Stack region/retention/access chưa được xác minh hoặc duyệt; trạng thái từng trường được ghi trong bảng dưới đây.
- Recheck read-only cuối phiên ngày 2026-12-29 vẫn cho `total_guilds=0`, `enabled_guilds=0`; cron `guild-report-betterstack-heartbeat` active với lịch `*/5 * * * *`. Không có thay đổi hosted trong phiên; intake vẫn off.

### Cách lấy thông tin còn thiếu

#### Better Stack — trường cần cung cấp

Thông tin bên dưới được ghi theo xác nhận của chủ dự án trong phiên ngày 2026-12-29. Chưa có thời điểm xác nhận chính xác cho các mục; không dùng thời điểm kiểm tra quyền Slack làm thời điểm test notification Better Stack.

| Trường | Giá trị đã ghi nhận / còn thiếu |
|---|---|
| Gói và ngân sách | Chủ dự án xác nhận đang dùng gói miễn phí, gói hiện tại đủ monitor/người nhận cần thiết và không phát sinh phí hoặc yêu cầu thẻ. Tên hiển thị chính xác của gói và các giới hạn sử dụng chưa được ghi lại; xác nhận chỉ áp dụng cấu hình hiện tại. |
| Khu vực dữ liệu | Chủ dự án chưa tìm thấy thông tin trong Billing. Privacy policy công khai nói dữ liệu cá nhân được xử lý chủ yếu tại EU nhưng có thể chuyển ngoài EEA; tuyên bố chung này không xác định region riêng cho Heartbeats, subprocessors/điều khoản áp dụng hoặc người duyệt quyền riêng tư. Chưa phê duyệt khu vực cụ thể. |
| Thời hạn lưu/xóa | Chưa xác minh thời gian lưu mặc định và khả năng xóa monitor/incident. Theo yêu cầu đề xuất thay vì hỏi lại, khuyến nghị giới hạn dữ liệu vận hành cần giữ tối đa 7 ngày; đây là đề xuất, không phải cấu hình đã áp dụng, và cần ghi nhận giới hạn nếu gói không cho chỉnh retention. |
| Quyền truy cập | Chủ dự án báo tài khoản Better Stack hiện chỉ có owner; backup được báo nhận notification nhưng chưa có tài khoản đăng nhập riêng. MFA/SSO và quy trình thu hồi quyền chưa xác minh. |
| Người nhận/escalation | Chủ dự án báo đã thêm backup làm recipient; backup nhận test notification của monitor lúc 17:17 ICT ngày 2026-12-29. Đây là lời xác nhận chưa có artifact độc lập. Chưa xác minh cấu hình escalation khi primary không ack/không khả dụng hoặc backup có thể nhận incident thật; timestamp 21:08 ICT ngày 2026-12-28 là xác nhận quyền Slack, không phải test Better Stack. |
| Check-in | Recheck trực tiếp lúc 21:30 ICT ngày 2026-12-29 xác nhận monitor hiển thị `Expected every 5 minutes`, khớp cron `*/5 * * * *`; cấu hình chu kỳ trước đó đã sửa. Chủ dự án báo URL heartbeat cũ đã bị thu hồi, URL mới được lưu vào Vault; không đọc giá trị hoặc xác minh độc lập. Chưa có timestamp/check-in sequence độc lập sau khi xoay credential, và phản hồi HTTP trong `net._http_response` không thể quy kết riêng cho heartbeat do dispatcher cũng gửi HTTP. |

Không nhập/đính kèm API key, heartbeat URL, webhook URL, credentials hoặc ảnh có URL. Xác nhận về gói miễn phí và việc primary nhận test notification không tự chứng minh khu vực, retention, quyền truy cập, backup/escalation hay heartbeat định kỳ từ Supabase.

#### Supabase — kiểm tra log privacy không xuất log thô

1. Mở Supabase Dashboard của project dùng chung `nxvpfznwywgakzfufsti` → **Edge Functions**; lần lượt mở `guild-report-operator` và `guild-report-alert-dispatcher`, rồi chọn mục **Logs** (tên/nơi đặt có thể khác theo phiên bản Dashboard). Chỉ dùng quyền đã được cấp; không bật Log Drain hoặc xuất dữ liệu sang Better Stack.
2. Chọn khoảng thời gian ngắn, xác định trước (ví dụ quanh một invocation đã biết và một cửa sổ gần đây). Rà log được hiển thị tại chỗ; không tải CSV, sao chép raw lines, chụp màn hình chứa nội dung hoặc mở rộng sang toàn bộ database logs.
3. Kiểm tra xem có report text, tên/email/số điện thoại, alias, user/guild UUID, JWT, `Authorization`, token, webhook/heartbeat URL hoặc thông tin đăng nhập không. Nếu thấy bất kỳ dữ liệu nhạy cảm nào, dừng, không chép lại, báo theo quy trình incident và giữ cổng fail/pending.
4. Ghi artifact tối thiểu: function, khoảng thời gian/múi giờ, vai trò người rà, các nhóm dữ liệu đã kiểm tra và `đạt/không đạt`. Không ghi raw log hoặc chi tiết payload. Không tìm thấy dòng log trong cửa sổ không có hoạt động thì ghi `không đủ mẫu`, không kết luận pass.

Kiểm tra source hiện hành không tìm thấy lệnh `console.log/info/warn/error` trong hai function, nhưng điều đó không thay thế việc rà platform invocation logs hoặc chứng minh toàn bộ runtime logs sạch.

### Bằng chứng hiện có — không thay thế các cổng còn thiếu

- [x] Target/ref và một số variable/secret names đã được xác nhận bằng metadata. Recheck mới nhất lúc 17:20 ICT không thấy protection rules hoặc deployment branch policy trên `stg`; cổng approval hiện chưa đạt. Secret values không được đọc.
- [x] Project metadata liệt kê operator `ACTIVE` v8 và dispatcher `ACTIVE` v5; function version/status không tự chứng minh source/deployment provenance hay quyền truy cập hiệu lực.
- [x] Chủ dự án xác nhận có operator chính/dự phòng và rota tạm 24/7 đến khi kết thúc kiểm tra; đây không phải bằng chứng triage/escalation hoặc SLA đã đạt.
- [x] Synthetic-only alert đã được dispatcher xác nhận `delivered=1` và chủ dự án xác nhận thấy trong Slack; việc này không xác minh quyền thành viên/kênh, alert từ report thật, logs/monitoring hoặc tabletop.
- [x] Lần kiểm tra read-only gần nhất ghi `enabled_guilds=0`, `total_guilds=0` và các cron job liên quan active; cron thành công không chứng minh Slack delivery hoặc monitoring.
- [x] Hosted heartbeat scaffold hiện diện: migration `20261229000001`, Vault secret name hiện diện, job `*/5` active và các lần cron gần nhất thành công; ảnh test incident xác nhận Better Stack → Slack. Recheck read-only lúc 20:52 ICT thấy cron heartbeat chạy thành công ở 20:40/20:45/20:50, cùng các HTTP 200 không timeout mỗi phút và hai phản hồi ở các mốc 5 phút. Vì cron dispatcher cũng gửi HTTP POST mỗi phút và `net._http_response` không ghi URL đích/liên kết job, các phản hồi này không xác định riêng heartbeat. Hai check-in 20:45/20:50 do chủ dự án cung cấp khớp lịch nhưng chưa có đối chiếu trực tiếp monitor/mốc thứ ba; cổng monitoring vẫn pending.
- [x] Source tải trực tiếp của dispatcher v5 và operator v8 khớp nội dung source tại commit `94b2f0640d7551ae3e2ea8df99002fe4f7540e03`; chưa có deployment record/approval độc lập cho lần publish, nên riêng cổng approval vẫn pending.

### Checklist trạng thái lịch sử trước nghiệm thu cuối

| Trạng thái | Cổng | Bằng chứng tối thiểu để đánh dấu đạt | Artifact an toàn cần lưu |
|---|---|---|---|
| [ ] | GitHub target, approvals và deploy credentials | Chủ dự án xác nhận lúc 22:28 ICT ngày 2026-12-29 rằng dự án chỉ có một thành viên và chấp nhận ngoại lệ solo-owner, không yêu cầu reviewer thứ hai cho cổng này. Đây là waiver/risk acceptance, không phải review độc lập; GitHub policy không đổi và không có quyền deploy mới được cấp. Cổng tổng hợp vẫn pending cho tới khi target/ref và việc dùng credentials trong workflow được xác minh; không deploy chỉ để tạo bằng chứng. | Ghi quyết định ngoại lệ theo vai trò và thời điểm; nếu có workflow run phù hợp, ghi run ID/link, environment, ref và kết quả đã khử dữ liệu. Không lưu secret, digest hoặc token. |
| [ ] | Hosted source/deployment provenance | Đã tải source hiện hành: dispatcher v5 và operator v8 khớp nội dung tại commit `94b2f0640d7551ae3e2ea8df99002fe4f7540e03`. Chủ dự án cung cấp thêm commit `6f8767d5d4d1bd4fc36827f04c6cbe2c09f1cfcd`, nhưng đó là migration workflow; workflow không deploy Edge Functions. Chưa có deployment record/reviewer approval nối version với lần publish được duyệt. | Tên function, version, commit/release reference, kết quả so sánh và thời điểm kiểm tra; không lưu credentials. |
| [ ] | Operator identity và allowlist có hiệu lực | Chủ dự án hiện báo allowlist đã cấu hình/đạt; chưa có artifact độc lập hoặc kết quả kiểm tra authorization an toàn. Không cần `profiles`; đối chiếu kín Auth user ID, không đưa UUID/secret vào artifact và không thử bằng service-role key/tài khoản chia sẻ. | Xác nhận người quản lý secret, thời điểm và kết quả đã khử định danh; không lưu giá trị allowlist. |
| [ ] | Quyền Slack channel và route | Workspace admin xác nhận `#guild-safety-alerts` là private, đúng workspace, primary/backup và người được ủy quyền có quyền cần thiết; xác nhận webhook/app được cài vào đúng channel. Tin synthetic đã thấy không thay xác minh quyền thành viên. | Xác nhận admin hoặc ảnh chụp đã che danh tính không cần thiết; tuyệt đối không lưu webhook URL. |
| [ ] | Hosted log privacy/sanitization | Chủ dự án báo operator không có invocation trong cửa sổ xem nên không đủ mẫu; dispatcher được báo “all pass” nhưng thiếu khung thời gian và danh mục trường đã rà. Chưa thể kết luận privacy pass cho cả hai function; nếu thấy dữ liệu nhạy cảm, dừng và xử lý theo quy trình incident. | Function, khoảng thời gian/múi giờ, vai trò người rà, các nhóm trường và pass/fail; không đính kèm raw logs/payload. |
| [ ] | Monitoring và phát hiện lỗi | Monitor hiện hiển thị chu kỳ 5 phút khớp job `*/5`; chủ dự án báo đã xoay URL/cập nhật Vault và backup nhận test notification lúc 17:17 ICT. Chưa có check-in sequence độc lập sau rotation, xác nhận escalation khi primary không ack/không khả dụng, hoặc kiểm tra cảnh báo an toàn cho lỗi/backlog. | Cấu hình và timestamp đã che dữ liệu, nguồn/check-in liên tục sau rotation, kết quả test notification/escalation; không chứa URL/credentials. |
| [ ] | Tabletop primary triage | Chạy tabletop bằng kịch bản tổng hợp, không tạo report hoặc bật intake; ghi mốc bắt đầu/nhận, xác nhận, bắt đầu triage và kết thúc. Tính thời gian theo SLA được duyệt (tối đa 8 giờ làm việc theo rota chuẩn); rota tạm 24/7 không tự đổi SLA. | Artifact tối thiểu gồm environment, timestamp, pass/fail và lỗi đã khử định danh; không ghi nội dung report hay UUID. |
| [ ] | Escalation tới backup | Trước tabletop, operator thống nhất trigger/escalation path; diễn tập chuyển trách nhiệm primary → backup và ghi thời điểm, xác nhận nhận việc, kết quả. Không suy diễn trigger chưa được thống nhất; thiếu trigger rõ ràng thì giữ pending. | Cùng artifact tabletop, chỉ ghi vai trò và timestamp, không ghi danh tính/UUID. |
| [ ] | Intake gate và privacy/access-control closure | Read-only xác nhận trước/sau các kiểm tra rằng `report_intake_enabled_at` vẫn `NULL`; tổng kết không còn lỗi privacy/access-control chưa xử lý. Nếu có lỗi hoặc intake bật ngoài dự kiến, dừng hoạt động, báo operator và giữ T6b pending; không tự bật/tắt gate. | Kết quả truy vấn chỉ trạng thái tổng hợp và thời điểm; không lưu dữ liệu guild/user. |

### Điều kiện đóng T6b

- [ ] Tất cả cổng bắt buộc ở bảng trên có bằng chứng đạt, người vận hành/owner xem xét artifact, và mọi lỗi privacy/access-control được xử lý hoặc có quyết định rõ ràng được duyệt.
- [ ] Artifact chỉ chứa thông tin tối thiểu đã khử định danh; không lưu credentials, secret values/digests, UUID người dùng/operator, report text, raw payload hoặc raw logs trong repo.
- [ ] `report_intake_enabled_at` vẫn `NULL`; cập nhật checklist/runbook và `tasks.md` sau khi xác minh. Nếu một cổng chưa đạt hoặc chưa có artifact, giữ T6b pending; T6b không tự cấp phép bật intake, deploy ngoài phạm vi đã duyệt hoặc chạy Environment `prod`.

## Checklist phê duyệt Better Stack cho monitoring T6b

**Trạng thái hiện tại: chủ dự án đã duyệt Better Stack cho tín hiệu tổng hợp server-side ngày 2026-12-29; migration nguồn heartbeat đã được áp dụng hosted qua workflow `52499268933`, Vault secret name hiện diện và cron đang active.** Điều này chưa chứng minh Better Stack nhận check-in từ job. Ảnh test incident chỉ xác nhận tích hợp Better Stack → Slack. Không bật log drain hoặc gửi report data. Project ref `nxvpfznwywgakzfufsti` được dùng chung bởi `dev`/`stg`/`prod` và được gắn nhãn `production`; không coi `stg` là môi trường cô lập.

### Nguồn tín hiệu server-side — scaffold local và recheck hosted

- Migration `20261229000001_guild_report_monitoring_signal.sql` tạo các hàm nội bộ trong schema `private` và lịch `pg_cron` mỗi 5 phút. Tín hiệu chuyển sang degraded nếu có report `received` chưa triage ít nhất 2 giờ hoặc report alert outbox chưa gửi ít nhất 2 giờ; nếu không thì healthy. Ngưỡng 2 giờ tính theo wall-clock, là cảnh báo sớm chứ không thay trigger backup 4 giờ hoặc SLA 8 giờ làm việc; phải đối chiếu với rota chuẩn/ngày nghỉ trước hosted activation.
- Healthy gửi GET tới Better Stack heartbeat URL; degraded gửi GET tới cùng URL với mã kết thúc tĩnh `/1` (report chưa triage) hoặc `/2` (alert chưa giao). Request không có body, số lượng, report text, PII, alias, UUID, raw logs hay dữ liệu chẩn đoán; URL do Better Stack cấp chứa secret trong đường dẫn nên chỉ được đọc từ Supabase Vault với tên `guild_report_betterstack_heartbeat_url` và không được ghi log. Thiếu secret thì cron no-op, URL không đúng HTTPS hostname/path được hỗ trợ thì fail closed.
- Hàm trạng thái và hàm gửi nằm trong schema `private`; không cấp quyền cho `anon`, `authenticated` hoặc `service_role`, không thêm endpoint client. Job được tạo trong migration; test local kiểm tra logic trạng thái, boundary 2 giờ, loại trừ report đã triage/alert đã gửi/synthetic event, quyền truy cập và lịch chạy.
- Hosted recheck ngày 2026-12-29 lúc 17:20 ICT xác nhận migration, Vault secret name và lịch cron active; 6 lần gần nhất cron hoàn tất. Ảnh test incident Slack chỉ xác nhận tích hợp Better Stack → Slack. Recheck read-only lúc 20:52 ICT xác nhận cron heartbeat thành công lúc 20:40/20:45/20:50; bảng `net._http_response` có HTTP 200 không timeout mỗi phút và hai phản hồi ở các mốc 5 phút. Vì job dispatcher cũng gọi HTTP mỗi phút, còn metadata response không có URL đích/liên kết cron job, kết quả chỉ tương thích với việc heartbeat được gửi, không quy kết độc lập được. Chủ dự án báo Better Stack nhận lúc 20:45 và 20:50 nhưng chưa có timestamp thứ ba/lịch sử monitor được đối chiếu trực tiếp. Cổng monitoring và T6b vẫn pending.
- Đối chiếu trực tiếp trang monitor Better Stack sau khi đăng nhập ngày 2026-12-29 (khoảng 21:20 ICT): monitor `thuc-tinh-guild-report-health` hiển thị `Up`, 100% availability, 0 incidents, heartbeat gần nhất 4 phút trước và biểu đồ có các lần nhận lặp lại trong khoảng 17:00–21:00. Giao diện không đưa timestamp từng điểm ra phần văn bản có thể kiểm chứng; do đó không ghi nhận ba mốc chính xác hoặc quy kết độc lập từng điểm cho job Supabase. Cấu hình hiển thị `Expected every 1 day`, không khớp job `*/5 * * * *`; không đổi cấu hình trong lần đối chiếu này, giữ cổng monitoring/T6b pending.
- Trang chi tiết monitor đã hiển thị URL heartbeat đầy đủ trong nội dung phiên trợ lý. Không lưu hoặc trích lại giá trị; coi URL là credential đã lộ. Chủ dự án sau đó báo đã xoay/thu hồi URL cũ và cập nhật URL mới trong Vault; giá trị không được đọc và thao tác chưa được xác minh độc lập. Không thực hiện thao tác hosted nào trong lần đối chiếu; report intake vẫn off.
- Recheck trực tiếp sau khi tải lại trang lúc 21:30 ICT ngày 2026-12-29: cấu hình monitor hiện hiển thị `Expected every 5 minutes`, khớp lịch job Supabase `*/5 * * * *`; sai lệch chu kỳ trước đó đã được sửa. Lần kiểm tra này chỉ xác nhận cấu hình hiển thị, không xác minh timestamp từng check-in, chuỗi nhận liên tục hoặc nguồn request. Chủ dự án sau đó báo đã xoay URL cũ/cập nhật Vault và backup nhận notification lúc 17:17 ICT; chưa có check-in độc lập sau rotation. Không thay đổi hosted config/Vault hoặc gọi endpoint.
- Cập nhật theo xác nhận của chủ dự án sau recheck: allowlist operator được báo là đã cấu hình/đạt; backup đã được thêm làm recipient và nhận test notification của monitor lúc 17:17 ICT ngày 2026-12-29. Chủ dự án báo tài khoản Better Stack hiện chỉ có owner; MFA/SSO và thu hồi quyền chưa xác minh. Đây là lời xác nhận, không kèm artifact độc lập. Log operator không có invocation nên không đủ mẫu để kết luận pass; log dispatcher được báo “all pass” nhưng thiếu khung thời gian và danh mục trường đã rà. Tabletop primary/backup chưa chạy.
- Chủ dự án cung cấp commit `6f8767d5d4d1bd4fc36827f04c6cbe2c09f1cfcd` làm provenance. Commit này gắn với workflow migration; nội dung `.github/workflows/supabase-deploy.yml` chỉ chạy `supabase db push`/`migration list`, không deploy Edge Functions. Vì vậy commit này không chứng minh provenance/publish approval của operator hoặc dispatcher; source comparison đã ghi ở trên không thay thế deployment record.
- Chính sách Better Stack: chủ dự án chưa tìm thấy thông tin khu vực trong Billing. Privacy policy công khai nói dữ liệu cá nhân được xử lý chủ yếu tại EU nhưng có thể chuyển ngoài EEA; đây là tuyên bố chung, không xác nhận region/retention riêng cho Heartbeats hoặc tài khoản này ([Better Stack Uptime Privacy](https://uptime.betterstack.com/privacy)). Theo yêu cầu đề xuất thay vì hỏi lại, khuyến nghị giới hạn dữ liệu vận hành cần giữ tối đa 7 ngày và không bật log drain; chưa có bằng chứng gói hiện tại hỗ trợ cấu hình/xóa sau 7 ngày, nên retention thực tế vẫn pending.

### Các mục chủ dự án và chủ sở hữu cần duyệt

- [x] **Mục đích và phạm vi:** Better Stack được chọn cho T6b với tín hiệu tổng hợp về report triage và alert delivery; không mở rộng sang thu thập toàn bộ log.
- [x] **Quyết định xuất log:** chỉ gửi tín hiệu sức khỏe tối thiểu, không bật log drain. URL heartbeat là thông tin xác thực, chỉ giữ trong Vault, không lưu trong repo hoặc log.
- [x] **Khử dữ liệu trước khi rời Supabase (source):** source chỉ gửi heartbeat hoặc mã lỗi cố định `/1`/`/2`, không có body/PII/ID/report text; pgTAP local xác minh các mã và không gọi network. Hosted metadata hiện xác nhận Vault secret name và job active; chưa xác minh check-in thực tại Better Stack. Không bật log drain.
- [ ] **Khu vực và điều khoản dữ liệu:** chưa duyệt region/điều khoản áp dụng. Privacy policy công khai chỉ nói dữ liệu cá nhân được xử lý chủ yếu tại EU, có thể chuyển ngoài EEA; không xác định riêng vị trí Heartbeats. Đề xuất retention tối đa 7 ngày chưa được áp dụng; retention mặc định và khả năng xóa của gói hiện tại chưa xác minh.
- [ ] **Quyền truy cập:** chủ dự án báo chỉ owner có tài khoản Better Stack; backup nhận test notification lúc 17:17 ICT ngày 2026-12-29 nhưng không có xác nhận backup có login. MFA/SSO, quyền admin và quy trình thu hồi chưa xác minh.
- [x] **Gói và chi phí:** chủ dự án xác nhận gói hiện dùng là miễn phí, đủ monitor/người nhận cần thiết và không phát sinh phí hoặc cần thẻ. Tên gói/giới hạn cụ thể chưa được ghi; phạm vi xác nhận chỉ là cấu hình hiện tại, không phải nâng cấp hoặc mở rộng sử dụng.
- [x] **Tín hiệu và ngưỡng (contract/source):** heartbeat mỗi 5 phút; báo degraded nếu report chưa triage hoặc alert outbox chưa gửi ít nhất 2 giờ; mã `/1` hoặc `/2` chỉ phân biệt hai tình trạng, không kèm nội dung. Chủ dự án đã duyệt amendment `010` ngày 2026-12-29; migration local áp dụng, pgTAP 13 tệp/336 assertions và lint `public,private` đạt. Hosted migration/job và Vault secret name hiện diện theo recheck 17:20 ICT; chưa xác minh check-in thực, người nhận/escalation hoặc mức phù hợp của ngưỡng wall-clock với rota/holiday schedule.
- [ ] **Người nhận và escalation:** chủ dự án báo backup đã là recipient và nhận test notification lúc 17:17 ICT ngày 2026-12-29; chưa xác nhận cấu hình escalation/acknowledgment hoặc đường primary→backup khi có incident. Test notification không thay tabletop hoặc chứng minh nguồn heartbeat Supabase. Thông báo chỉ nên chứa tên tín hiệu, môi trường, timestamp và mã tương quan ngẫu nhiên nếu cần; không kèm report text hay định danh.
- [ ] **Kiểm thử và dừng:** primary/backup test notification được báo là đã nhận; monitor chu kỳ 5 phút đã được xác nhận hiển thị. Chưa có check-in sequence sau credential rotation, tabletop, bằng chứng thử escalation, hoặc biên bản cách tắt monitor/xóa dữ liệu. Không gửi thêm tín hiệu/alert chỉ để lấp bằng chứng nếu chưa được duyệt.
- [ ] **Ảnh hưởng production:** chủ dự án và người quản lý Supabase xác nhận rõ cấu hình trên project dùng chung có thể ảnh hưởng production; mọi thay đổi phải qua quy trình duyệt/triển khai tương ứng. Không dùng Environment `prod` hoặc thay đổi hosted config trong bước phê duyệt này.

### Biên bản quyết định

| Vai trò phê duyệt | Quyết định và bằng chứng tối thiểu |
|---|---|
| Chủ dự án / người chịu trách nhiệm dịch vụ | Chọn nhà cung cấp, mục đích, phạm vi và chấp nhận rủi ro project dùng chung. |
| Chủ sở hữu Supabase / logging | Xác nhận nguồn dữ liệu, phương án lọc trước khi xuất, quyền truy cập và phương án tắt. |
| Người duyệt quyền riêng tư / bảo mật | Duyệt loại dữ liệu, khu vực xử lý, retention, điều khoản và rủi ro chia sẻ với bên thứ ba. |
| Chủ ngân sách / procurement | Duyệt gói, chi phí và người sở hữu tài khoản thanh toán. |
| Monitoring owner cùng primary/backup | Duyệt tín hiệu, ngưỡng, người nhận, escalation và bài kiểm tra an toàn. |

```text
Better Stack — quyết định phê duyệt T6b:
Ngày/giờ ICT: 2026-12-29; thời điểm xác nhận chính xác chưa được cung cấp
Kết luận: duyệt có điều kiện nhà cung cấp/phạm vi tín hiệu tổng hợp; chưa duyệt đầy đủ chính sách dữ liệu và chưa nghiệm thu T6b
Phạm vi: tín hiệu tổng hợp server-side; không bật log drain
Dữ liệu được phép rời Supabase và bằng chứng lọc trước khi xuất: heartbeat khỏe hoặc mã lỗi cố định `/1`/`/2`, không có body; source giới hạn dữ liệu, nhưng khu vực xử lý/điều khoản chưa xác minh
Khu vực xử lý / retention / quyền truy cập đã duyệt: chưa xác minh; privacy policy công khai chỉ nêu xử lý dữ liệu cá nhân chủ yếu ở EU và có thể chuyển ngoài EEA, không xác nhận riêng Heartbeats. Đề xuất giữ dữ liệu vận hành tối đa 7 ngày chưa áp dụng; chủ dự án báo chỉ owner có tài khoản, MFA/SSO chưa xác minh
Gói / chi phí / chủ ngân sách: chủ dự án xác nhận gói hiện tại miễn phí, đủ monitor/người nhận hiện tại, không phát sinh phí hoặc yêu cầu thẻ; tên gói/giới hạn chưa ghi; chủ dự án là người xác nhận
Tín hiệu, ngưỡng, owner và người nhận theo vai trò: monitor hiển thị chu kỳ 5 phút khớp cron `*/5`; degraded khi backlog đạt 2 giờ wall-clock; chủ dự án báo backup nhận test notification lúc 17:17 ICT ngày 2026-12-29; escalation/monitoring owner chưa xác minh
Phép thử an toàn và tiêu chí pass: primary/backup test notification được báo là đã nhận; credential được báo đã xoay/cập nhật Vault; chưa có check-in sequence độc lập sau rotation, xác nhận escalation, hoặc tabletop
Phê duyệt còn thiếu hoặc điều kiện phải hoàn thành: region/điều khoản riêng cho Heartbeats, retention/xóa, MFA/thu hồi, escalation, check-in sau rotation, log privacy, provenance, tabletop primary/backup và reviewer độc lập
Quyết định triển khai riêng: checklist này không cấp thêm quyền triển khai; không bật log drain hoặc report intake
```

Không ghi tên cá nhân, UUID, secret, API/ingest token, webhook URL, raw log hoặc report text vào biên bản/repository. Phê duyệt nhà cung cấp không đồng nghĩa phê duyệt cấu hình hay chuyển dữ liệu: chỉ triển khai sau khi điều kiện được hoàn tất và có phê duyệt triển khai riêng. Nếu bất kỳ mục bắt buộc nào chưa đạt, giữ monitoring và T6b pending, không bật log drain và không bật `report_intake_enabled_at`.

## Recheck chỉ đọc T5b-hosted — 2026-12-28, khoảng 22:38 ICT

- `supabase migration list --linked` trả về project `nxvpfznwywgakzfufsti`, được gắn nhãn `production`; mọi migration version trong danh sách local đều khớp remote, gồm `20261227000005` và các migration đến `20261228000004`.
- `supabase functions list` liệt kê `guild-report-alert-dispatcher` ACTIVE v5 (updated `2026-12-27 19:12:15 UTC`) và `guild-report-operator` ACTIVE v8 (updated `2026-12-28 13:37:30 UTC`). Project ref đang dùng chung cho `dev`/`stg`/`prod`, không phải staging cô lập.
- Metadata này xác nhận migration/function versions hiện diện trên hosted, nhưng không chứng minh source commit/release provenance, allowlist có hiệu lực, hosted report handling hoặc operator endpoint hoạt động đúng. T5b-hosted vẫn pending theo dependency T6b và phê duyệt riêng.
- Chỉ kiểm tra danh sách; không đọc secret values, gọi function endpoint, deploy, thay đổi cấu hình hoặc bật report intake. Giữ `report_intake_enabled_at` là `NULL`.

## Nghiệm thu T6b 2026-12-29

**Kết luận:** T6b được chủ dự án chấp nhận hoàn tất với ngoại lệ có ghi nhận. Đây là quyết định nghiệm thu/risk acceptance của chủ dự án, không phải xác nhận độc lập mọi artifact và không biến nhánh backup đã miễn thành handoff đã pass. T5b-hosted vẫn là task riêng; không bật report intake hoặc dùng kết luận này làm quyền deploy.

- **Các cổng ngoài tabletop:** chủ dự án xác nhận đã đạt các mục còn lại, gồm heartbeat credential hiện hành, nguồn và kiểm tra healthy/degraded đối chiếu giữa Supabase và Better Stack, privacy/retention tối đa 7 ngày, allowlist operator và các cổng readiness còn lại. Các xác nhận này là owner-attested; chi tiết bí mật không được đưa vào repo. Recheck read-only trong phiên xác nhận trên project dùng chung `production`: `total_guilds=0`, `enabled_guilds=0`, heartbeat job `active=true`, schedule `*/5 * * * *`.
- **Tabletop primary:** chủ dự án báo bài tập case hư cấu ngày 2026-12-29 bắt đầu/nhận lúc 10:44 ICT và kết thúc lúc 10:51 ICT, tổng thời gian 7 phút. Chủ dự án xác nhận đã đi qua các bước triage mô phỏng; kết quả nằm trong SLA tối đa 8 giờ làm việc. Không tạo report, không gửi alert, không gọi function/endpoint và không cần chạy Edge Function local cho tabletop. Timestamp riêng cho từng bước triage và chi tiết quyết định giả định không được ghi lại.
- **Tabletop backup:** chủ dự án chọn chấp nhận waiver cho nhánh backup. Nhánh này **không chạy**, vì vậy không có bằng chứng backup nhận handoff hoặc hoàn tất triage; waiver chỉ đóng task theo risk acceptance, không phải kết quả kiểm thử.
- **Giới hạn:** kết quả trên không bật `report_intake_enabled_at`, không nghiệm thu xử lý report thật, không đóng `T5b-hosted`/`T7`/`T9`, và không chứng minh backup handoff. Nếu chính sách phát hành sau này bắt buộc kiểm thử handoff thật, cần mở lại cổng tabletop backup trước khi bật intake.

## Recheck chỉ đọc T5b-hosted — 2026-12-29, 23:16 ICT

- Supabase CLI xác nhận target `nxvpfznwywgakzfufsti` được gắn nhãn `production`; `guild-report-alert-dispatcher` ACTIVE v5 và `guild-report-operator` ACTIVE v8. Migration list local/remote khớp 19 phiên bản đến `20261229000001`.
- Truy vấn chỉ đọc xác nhận `total_guilds=0`, `enabled_guilds=0`, heartbeat job active với lịch `*/5 * * * *`. Tên Edge Function Secret `GUILD_REPORT_OPERATOR_IDS` có mặt theo name-only check; không đọc giá trị. Đây không chứng minh allowlist chứa đúng Auth user hoặc có hiệu lực. Chủ dự án đã attestation allowlist đạt trong nghiệm thu T6b.
- Source function tại `HEAD` khớp commit `94b2f0640d7551ae3e2ea8df99002fe4f7540e03`, source commit này đã được đối chiếu với bản tải hosted trong recheck trước đó. Không có deployment record nối function version hiện tại với lần publish/approval cụ thể; không suy ra provenance từ trạng thái ACTIVE hoặc source match.
- Handler operator xác thực bearer và allowlist trước khi phân loại action; action không hỗ trợ trả `400` trước khi gọi RPC. Đây là probe có thể xác minh đường Auth/allowlist mà không đọc/sửa report, nhưng vẫn là lời gọi hosted cần bearer operator cá nhân. Chưa chạy probe vì phiên này chưa được cấp bearer qua cơ chế kín.
- Không deploy, gọi operator endpoint, đọc secret values/logs hoặc thay đổi hosted config trong lần recheck. T6b đã được chấp nhận hoàn tất có waiver; `T5b-hosted` vẫn pending vì chưa có phép xác minh hosted operator, allowlist hiệu lực và deployment provenance. Giữ report intake tắt; việc bật intake cần phê duyệt riêng.

## Kết quả probe operator hosted — 2026-12-29

- Chủ dự án báo probe với action không hỗ trợ nhận HTTP `400`; thời điểm chính xác chưa được cung cấp. Theo thứ tự trong `guild-report-operator/handler.ts`, handler xác thực bearer qua Supabase Auth, so Auth user ID với `GUILD_REPORT_OPERATOR_IDS`, kiểm tra service credentials, rồi mới đọc body và từ chối action không hỗ trợ với `400` trước khi gọi RPC.
- Kết quả xác nhận authorization path cho tài khoản đã dùng: token được Auth chấp nhận và Auth user ID đó có trong allowlist đang chạy. Probe không gọi RPC, không đọc/sửa report và không bật intake. Nó không xác minh allowlist của tài khoản khác, chức năng triage thực tế hoặc deployment provenance.
- `T5b-hosted` vẫn pending: chưa có deployment record nối operator/dispatcher version hiện tại với commit/release và lần publish được duyệt. Không deploy hoặc gọi thêm endpoint để tạo bằng chứng; giữ report intake tắt và mọi lần bật cần phê duyệt riêng.

## Workflow deploy Edge Functions thủ công — release 2026-12-30

Chủ dự án duyệt workflow riêng và sau đó workflow đã được chạy thành công. Environment `stg` trỏ project ref `nxvpfznwywgakzfufsti`, đang dùng chung với `dev`/`prod` và được Supabase gắn nhãn `production`; không coi `stg` là staging cô lập. Lần deploy đã thay đổi Edge Functions đang phục vụ project dùng chung.

### Bằng chứng release

- GitHub Actions run [52580353679](https://github.com/Code-With-Koi/thuc-tinh/actions/runs/52580353679) được dispatch từ `master`, commit `062923380d532ffc1556502cb76c844dfe5ee787`, hoàn tất thành công lúc 2026-12-30 00:58 ICT (`Asia/Ho_Chi_Minh`).
- Preflight, deploy, metadata verification và ghi provenance đều thành công. Đã deploy `guild-report-operator` và `guild-report-alert-dispatcher`; bước metadata sau deploy báo cả hai `ACTIVE` v1 trên target đã duyệt.
- Source directories của hai function không đổi giữa commit deploy `0629233…` và commit `94b2f06…` từng được đối chiếu với source tải từ hosted. Đây là nối nội dung source với release; không khẳng định CI đã chạy trong cùng workflow.
- GitHub check runs cho commit deploy chỉ liệt kê job deploy này; không có check run `Supabase CI` trên commit đó. Workflow deploy không chạy kiểm thử sản phẩm.
- Workflow không áp migration, đổi secrets runtime hoặc `report_intake_enabled_at`.
- Chủ dự án báo probe operator sau deploy trả HTTP `400` ngày 2026-12-30; thời điểm chính xác và response artifact không được cung cấp. Theo thứ tự handler, action không hỗ trợ bị từ chối sau Auth/allowlist và trước RPC, nên probe không đọc/sửa report.

### Recheck chỉ đọc sau release — 2026-12-30

- Supabase CLI xác nhận target `nxvpfznwywgakzfufsti` là project dùng chung được gắn nhãn `production`; `guild-report-operator` và `guild-report-alert-dispatcher` đều `ACTIVE v1`. `supabase migration list` cho thấy cả 19 migration local/remote khớp.
- Truy vấn chỉ đọc sau deploy trả `total_guilds=0`, `enabled_guilds=0`; không bật/tắt intake.
- Một lần đọc `list_guild_reports` giới hạn 1 qua operator trả HTTP `200`. Lượt đầu được báo `ResultCount=1`, nhưng parser một lớp không đáng tin cậy; lần đọc tiếp theo giải mã đúng response trả danh sách rỗng (`ResultCount=0`). Vì vậy hiện không có report nào được liệt kê để xem trạng thái hoặc triage. Không suy ra một report cũ đã được đóng; không đọc/sửa report hoặc gọi action xử lý.
- Kiểm thử Deno hiện tại đạt `guild-report-operator` 12/12 và `guild-report-alert-dispatcher` 16/16. Không chạy lại pgTAP trong lần recheck này vì Docker daemon không khả dụng; suite local trước đó đã có kết quả đạt được ghi ở phần lịch sử.
- Kết luận: provenance, Auth/allowlist path, RPC đọc-only và intake gate đã có bằng chứng; `T5b-hosted` hoàn tất trong phạm vi release/authorization/read-only verification. Operator list hiện rỗng nên không có report hiện hành để thử chuyển trạng thái hoặc triage hosted; các test local kiểm tra logic transition, nhưng không khẳng định đã xử lý report thật. Report intake vẫn đóng; không có report content, ID hoặc response raw nào được lưu.

### Cấu hình cần có cho các lần chạy tiếp theo

- Trong GitHub → repository → **Settings → Environments → stg**, xác nhận target vẫn đúng theo release approval và cấu hình protection/reviewer theo policy. Workflow sử dụng protection đang cấu hình ở Environment; YAML không tự tạo reviewer gate.
- Environment variables phải có `SUPABASE_ENVIRONMENT=stg` và `SUPABASE_PROJECT_REF=nxvpfznwywgakzfufsti`. Workflow kiểm tra chính xác cả hai; ref khác sẽ fail trước lệnh deploy.
- Thêm variable `ALLOW_EDGE_FUNCTION_DEPLOY=true` chỉ khi đã duyệt một lần deploy cụ thể; nó là opt-in bổ sung, không thay approval/review. Sau lần chạy, đặt lại `false` hoặc xóa variable để đóng cổng mặc định.
- Thêm secret riêng `SUPABASE_FUNCTIONS_ACCESS_TOKEN` trong Environment `stg`, với quyền tối thiểu cần cho Edge Functions deploy và metadata read (`edge_functions_write`, `edge_functions_read`, cùng `projects_read` nếu CLI yêu cầu). Workflow migration tiếp tục dùng `SUPABASE_ACCESS_TOKEN`; không thay hoặc dùng chung token migration cho deploy Functions. Không dùng `service_role`, DB password, webhook/heartbeat URL hoặc token runtime của function; không chia sẻ/in secret. Workflow này không cần `SUPABASE_DB_URL`.
- Edge Function runtime secrets được quản lý riêng trong Supabase và không được workflow đọc/ghi. Xác nhận các secret cần cho function đã có sẵn qua quy trình quản lý secret; không đưa chúng vào GitHub Actions.

### Cách khởi chạy khi có phê duyệt riêng

1. Đảm bảo source đã được review/merge vào `master`; workflow chỉ cho chạy job trên `refs/heads/master` và chỉ có trigger `workflow_dispatch`, không chạy theo push hoặc pull request.
2. Trong GitHub **Actions → Supabase Edge Function deployment → Run workflow**, chọn branch `master`, chọn `guild-report-operator`, `guild-report-alert-dispatcher` hoặc `both`, rồi bật checkbox xác nhận rằng `stg` deploy vào project dùng chung. Checkbox được bật sẽ truyền `true`; để trống (`false`) sẽ dừng preflight trước deploy. Branch khác, target/ref sai, thiếu opt-in hoặc thiếu credential cũng sẽ dừng.
3. Job dùng Environment `stg`, Supabase CLI 3.5.0 và `--use-api --yes`; `--yes` bỏ xác nhận tương tác của CLI, nên chỉ chạy sau khi đã duyệt target và bật checkbox xác nhận project dùng chung. Chỉ deploy đúng function được chọn. Không dùng `--prune`, không override JWT verification bằng flag, không áp migration, không đổi runtime secrets hoặc `report_intake_enabled_at`. Không chạy Environment `prod`.
4. Khi thành công, lưu link workflow run nội bộ. Actions summary ghi target/ref, function(s), commit SHA và run URL; bước `Verify deployed Function metadata` ghi danh sách function/version/status sau deploy. Cặp summary + CLI metadata là artifact để nối bản source commit với version hosted. Không lưu Access Token vào summary/artifact.
5. Release, operator authorization probe và RPC đọc-only đã được xác nhận; lần đọc operator mới nhất trả danh sách rỗng và recheck read-only trả `0` guild/`0` intake bật. `T5b-hosted` được đánh dấu hoàn tất cho phạm vi release và xác minh operator/list; không có report hiện hành để thử triage thực tế, không xác nhận trạng thái của một report cũ và không coi đây là SLA/production activation. Không tạo report thật, đọc nội dung report hoặc tự bật intake.

Trước mọi lần deploy tiếp theo, xác nhận target/protection/secret còn đúng và có phê duyệt riêng. Vì target dùng chung production, không bật `ALLOW_EDGE_FUNCTION_DEPLOY` chỉ để thử; không chạy Environment `prod`.