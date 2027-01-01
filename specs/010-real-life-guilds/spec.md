# 010 - Bang hội gắn với mục tiêu đời thực
Trạng thái: Quyết định sản phẩm và contract schema/API/RLS đã duyệt; T6b được chủ dự án chấp nhận hoàn tất ngày 2026-12-29 với waiver tabletop backup được ghi nhận (không phải handoff đã kiểm thử); T5b-hosted hoàn tất ngày 2026-12-30 theo phạm vi release/probe đã ghi nhận: hai Edge Functions được deploy có provenance, operator probe sau deploy trả `400`, RPC danh sách đọc-only trả `200` với danh sách rỗng và intake vẫn đóng. Không có report hiện hành để kiểm tra trạng thái hoặc thử triage thực tế; không suy ra report cũ đã đóng. T7/T9 hoàn tất trong phạm vi triển khai và xác minh kỹ thuật đã duyệt; report intake vẫn đóng, chưa phát hành social feature lên production.

## Mục tiêu
Đề xuất cách người chơi tự nguyện tham gia nhóm nhỏ để cùng duy trì các mục tiêu đời thực, trong khi bảo vệ dữ liệu cá nhân và không biến app thành mạng xã hội mở.

## Câu chuyện người dùng
- Là người chơi từ 16 tuổi, tôi muốn tham gia nhóm riêng với người mình tin cậy để cùng giữ nhịp các mục tiêu lành mạnh.
- Là thành viên, tôi muốn xem tiến trình nhóm ở mức vừa đủ mà không phải công khai lịch sinh hoạt, vị trí hoặc dữ liệu sức khỏe.
- Là người dùng, tôi muốn rời nhóm hoặc kiểm soát việc tham gia mà không bị phạt trong tiến trình cá nhân.

## Phạm vi đề xuất
- Nhóm tự nguyện, mặc định riêng tư và tham gia bằng lời mời; tập trung vào mục tiêu/tác vụ đời thực có sẵn trong phạm vi đã duyệt.
- Quy mô tối đa 12 thành viên; chỉ chia sẻ tiến độ tổng hợp của nhóm ở mọi quy mô, không hiển thị trạng thái hoàn thành của từng cá nhân.
- Người dùng từ 16 tuổi; người lập là quản trị viên duy nhất. Mã mời dùng một lần, hết hạn sau 7 ngày và tạo yêu cầu chờ quản trị viên duyệt.
- Quản trị viên có thể duyệt/từ chối yêu cầu, thu hồi mã chưa dùng và loại thành viên đã tham gia kèm lý do audit; nhóm vận hành triage báo cáo trong 1 ngày làm việc.
- Chỉ dùng mục tiêu từ quest catalog an toàn hiện có; không có XP hoặc phần thưởng riêng cho bang hội.
- Trạng thái thành viên và tiến trình nhóm tối thiểu; không công khai profile hoặc dữ liệu cá nhân ngoài lựa chọn đã đồng ý.
- Đề xuất giai đoạn đầu không có chat riêng, voice, chia sẻ vị trí, đồng bộ danh bạ, thanh toán hoặc bảng xếp hạng công khai.

## Quy tắc
1. Người dùng từ 16 tuổi; tham gia là tùy chọn, rời nhóm không làm mất XP/cấp/chỉ số cá nhân.
2. Không hiển thị trường tên pháp lý, email, vị trí, lịch sử sức khỏe hoặc bước chân chính xác cho thành viên khác. Nickname nhân vật do người chơi chọn có thể nhận diện cá nhân, vì vậy phải nói rõ trước khi gửi yêu cầu join rằng nickname sẽ hiển thị cho thành viên active cùng guild sau khi được duyệt; ranking chỉ chia sẻ nickname theo opt-in `011`.
3. Chỉ server quyết định membership, quyền truy cập, nhiệm vụ nhóm và mọi phần thưởng; mọi bảng mới bật RLS, client không ghi trực tiếp dữ liệu guild.
4. Không để thành viên giao nhiệm vụ nguy hiểm, ép buộc, bất hợp pháp hoặc gây hại; cấm nhịn ăn, tập quá sức, mất ngủ và thử thách mạo hiểm.
5. Thành viên có thể tự rời; báo cáo được nhóm vận hành triage trong 1 ngày làm việc, có thể khóa lời mời và xử lý membership; không mở intake hoặc phát hành trước khi có quy trình vận hành.
6. Contract schema/API/RLS đã duyệt; việc duyệt contract không cấp quyền tạo migration, Edge Function, app API hay phát hành.

## Tiêu chí chấp nhận đề xuất
- **AC1:** Người dùng chỉ thấy/tham gia nhóm theo quyền server xác nhận; người ngoài không đọc được danh sách thành viên hoặc mục tiêu riêng.
- **AC2:** Người dùng có thể rời nhóm; thao tác không thay đổi tiến trình cá nhân và được phản hồi rõ.
- **AC3:** Dữ liệu chia sẻ tối thiểu, có giải thích và lựa chọn tham gia; không chia sẻ vị trí, danh bạ hay dữ liệu sức khỏe thô.
- **AC4:** Mọi mục tiêu/nhiệm vụ nhóm tuân thủ danh sách an toàn; hành vi gây hại có luồng báo cáo/xử lý đã xác định trước khi phát hành.
- **AC5:** Backend kiểm tra quyền sở hữu/thành viên và mọi bảng mới bật RLS; không có đường client sửa XP/cấp/chỉ số.
- **AC6:** Widget/DB tests có assertion cho mời/tham gia/rời nhóm, từ chối truy cập trái phép, quyền riêng tư và trạng thái lỗi.
- **AC7 (amendment):** RPC trả nickname hồ sơ chỉ cho caller là active member cùng guild; `get_guild_overview` thêm roster nickname-only, admin member list giữ membership ID opaque cho thao tác. Pending/non-member không đọc nickname; response không chứa email hoặc user ID. Xóa tài khoản phải xóa nickname khỏi các response server.

## Ngoài phạm vi
- Chat, feed nội dung công khai, voice, theo dõi vị trí, thanh toán, nhóm mở tìm kiếm công khai hoặc quyền tự ghi tiến trình.
- Xếp hạng thành viên (spec `011`) và nhiệm vụ tự tạo (spec `012`) là feature riêng, không thuộc contract guild này.

## Quyết định và contract đã duyệt
- Mọi người dùng đủ điều kiện có thể lập nhóm; người lập là quản trị viên duy nhất. Mã một lần hết hạn sau 7 ngày tạo một yêu cầu; mã bị tiêu thụ khi gửi yêu cầu, quản trị viên duyệt/từ chối, và có thể thu hồi mã chưa dùng.
- Một người có thể ở nhiều guild. Mỗi guild tối đa 12 thành viên active; mỗi guild có đúng một admin active. Admin có thành viên active khác phải xin/chờ người nhận đồng ý chuyển admin trước khi tự rời; theo amendment 2026-12-30, admin duy nhất có thể tự nguyện đóng guild và rời. Admin được loại thành viên với reason code audit. Riêng khi admin xóa tài khoản, server chuyển admin tự động cho thành viên active lâu nhất; nếu không còn thành viên khác thì đóng guild. Xóa tài khoản không bị chặn.
- Amendment đã duyệt: lưu lời mời chuyển admin trong `guild_admin_transfer_requests`, tham chiếu hai membership opaque, lưu trạng thái và thời điểm; mỗi guild chỉ có một yêu cầu pending. Không lưu thêm user ID.
- Mục tiêu chỉ lấy từ quest catalog an toàn đã duyệt, tối đa ba quest cho mỗi tháng UTC; không có XP/phần thưởng riêng. Member lists/transfer states dùng nickname cho membership active; overview chỉ thêm roster nickname-only cùng tổng completion theo quest/kỳ, không trả tiến độ cá nhân. Không chat/liên hệ riêng.
- Mã mời token một lần, chỉ lưu hash, hết hạn sau 7 ngày; gửi yêu cầu tiêu thụ mã. Chỉ admin duyệt/từ chối; RPC kiểm tra capacity trong transaction khi duyệt.
- Người dùng 16–17 tuổi được tham gia theo cùng quy tắc; server yêu cầu self-attestation 16+ hiện hành từ `001`, không thu ngày sinh và không gọi đây là xác minh tuổi độc lập.
- Báo cáo tới nhóm vận hành, triage trong 1 ngày làm việc; quy trình có quyền khóa lời mời và xử lý thành viên. Khi rời nhóm, membership ngừng chia sẻ ngay, giữ audit tối thiểu 30 ngày; xóa tài khoản gỡ dữ liệu guild có thể nhận diện, chỉ giữ tổng hợp không thể nhận diện.
- Báo cáo dùng reason code, không nhận free text; chỉ operator được xác thực server-side đọc nội dung case và xử lý. SLA vận hành là cổng phát hành, không được xem là đã có đội trực chỉ vì contract được duyệt.
- T5b local fail-closed amendment: invite suspension được server lưu và cưỡng chế; report intake có cổng server-side mặc định tắt. Reporter chỉ nhận receipt/status của chính mình; operator actions đi qua Edge Function với JWT đã xác thực và allowlist server-side; allowlist rỗng từ chối tất cả.
- `pg_cron` chạy purge report đã đóng sau 30 ngày và audit hết hạn hằng ngày. Việc bật report intake, cấu hình allowlist operator thật hoặc deploy hosted không nằm trong amendment local và cần T6b cùng phê duyệt riêng.
- Yêu cầu triển khai môi trường đã chốt: tách `dev`, `stg`, `prod`, dùng GitHub Actions cho migration CI/CD; không tự deploy theo push và không bật report intake trước khi operator/SLA đạt. Scaffold workflow không thay thế việc provision project, secrets, approvals, rota và diễn tập trên hosted services.
- Quy tắc bảng, RPC, RLS, audit/deletion được cụ thể hóa trong `plan.md`; phê duyệt contract không cho phép migration hoặc phát hành.

## Amendment đã duyệt — T5b local fail-closed scaffold
- Cho phép triển khai/test local operator endpoint, report receipt, cổng intake và retention trước khi hoàn tất readiness vận hành; không cho phép deploy hosted hoặc bật intake.
- `guilds.invites_suspended_at` chặn tạo invite và thu hồi invite chưa dùng; operator có thể phục hồi việc tạo invite nhưng không phục hồi token đã thu hồi.
- `guilds.report_intake_enabled_at` mặc định `NULL`; RPC submission từ chối khi chưa được bật server-side. Không có RPC client-side để bật intake; thao tác bật trong hosted cần được duyệt riêng sau T6b.
- Job `pg_cron` hằng ngày chạy purge report đóng đã quá hạn và audit hết retention. Operator allowlist chưa cấu hình nên Edge Function deny-by-default; không gửi, log hoặc lưu free text.

## Amendment đã duyệt — Slack alert outbox local
- Chủ dự án chọn Slack Free và báo đã tạo private channel `#guild-safety-alerts`; việc này chưa được xác minh độc lập. Amendment chỉ cho phép scaffold local, không cho phép deploy hosted hoặc bật report intake.
- Trigger `AFTER INSERT` trên `guild_reports` tạo một dòng `guild_report_alert_outbox` trong cùng transaction, không đổi chữ ký `submit_guild_report`. Outbox chỉ lưu report UUID opaque, correlation UUID ngẫu nhiên, timestamp, số lần thử, thời điểm thử kế tiếp, lease và trạng thái gửi; không sao chép reason code, actor, guild hay văn bản báo cáo.
- Bảng bật RLS và không cấp quyền trực tiếp cho client. RPC claim/complete/retry chỉ cấp `service_role`; dispatcher Edge Function xác thực bearer dispatch token riêng, lấy webhook URL từ secret `GUILD_REPORT_SLACK_WEBHOOK_URL`, và chỉ gửi event `guild_report_received` cùng report ID, timestamp và correlation ID. Lỗi lưu bằng mã tổng quát, retry exponential backoff; giao nhận at-least-once nên có thể có alert trùng nếu Slack nhận nhưng phản hồi bị mất.
- `pg_cron` gọi dispatcher mỗi phút qua `pg_net` và Vault. Chủ dự án đã duyệt cài extension local `pg_net` (0.20.4); Vault giữ `guild_report_alert_project_url` và dispatch token, không dùng service-role key trong request queue. Job no-op nếu thiếu Vault secrets; webhook/dispatch secrets không có trong repo.
- Slack chỉ nhận metadata tối thiểu; không gửi report text, PII, alias, UUID người dùng, reason code hay credentials. Hosted secret/deploy/schedule, xác minh channel, tabletop và bật intake vẫn chờ các cổng T6b/phê duyệt riêng.

## Amendment đã duyệt — synthetic-only alert test route local
- Thêm event code cố định `guild_alert_dispatch_test` vào outbox; chỉ event này được phép có `report_id = NULL`, các report event vẫn bắt buộc tham chiếu report. Không thêm report giả hoặc gọi `submit_guild_report`.
- `enqueue_guild_report_alert_test()` không nhận tham số và chỉ `service_role` được gọi; từ chối nếu có guild nào mở report intake, giới hạn một event mỗi 10 phút và tái sử dụng event đang pending. RPC claim test chỉ lấy event tổng hợp; bảng vẫn bật RLS và không cấp quyền trực tiếp.
- `guild-report-alert-dispatcher` chấp nhận `GUILD_REPORT_ALERT_TEST_TOKEN` riêng, tối thiểu 64 ký tự và khác dispatch token. Test request chỉ là `POST` với body `{}`; caller không chọn event code, recipient, URL hoặc payload. Token test chỉ enqueue/claim event tổng hợp; retry/backoff dùng outbox hiện có, test rows được purge sau 30 ngày.
- Slack chỉ nhận event code cố định, synthetic alert ID do server tạo, timestamp và correlation ID; không có report/user/guild ID, reason code hoặc nội dung người dùng. Không ghi secret hay payload vào log.
- Amendment chỉ cho phép implementation và automated verification local; Edge Runtime/Slack delivery hosted, cấu hình test token, tabletop và mọi deploy vẫn pending riêng. Giữ mọi `report_intake_enabled_at` là `NULL`; không chạy Environment `prod`.

## Amendment đã duyệt — nguồn tín hiệu monitoring server-side local
- Chủ dự án duyệt ngày 2026-12-29 bổ sung nguồn heartbeat tổng hợp cho Better Stack; chỉ triển khai và kiểm thử local trong amendment này. Không cho phép cấu hình Better Stack, đặt Vault/Edge Function secrets, deploy hosted, bật log drain hoặc thay đổi report intake.
- PostgreSQL kiểm tra mỗi 5 phút report ở trạng thái `received` chưa triage và report alert outbox chưa gửi. Khi tuổi đạt ít nhất 2 giờ, nguồn gửi heartbeat lỗi với mã tĩnh `1` (triage) hoặc `2` (alert delivery); nếu không có backlog quá hạn thì gửi heartbeat khỏe. Chỉ gửi HTTP GET tới URL heartbeat bí mật; request dùng URL nhà cung cấp làm thông tin xác thực, nhưng không gửi report text, PII, alias, UUID, số lượng, raw logs hoặc nội dung chẩn đoán.
- URL heartbeat chỉ được đọc từ Supabase Vault (`guild_report_betterstack_heartbeat_url`), giới hạn đúng hostname HTTPS Better Stack; thiếu secret thì không gửi request, URL sai định dạng thì fail closed. Hai hàm ở schema `private`, không cấp quyền cho API/client/service_role; chỉ job `pg_cron` do migration tạo được gọi chúng.
- Ngưỡng 2 giờ là thời gian thực đã trôi qua (wall-clock), cảnh báo sớm cho trigger escalation đã thống nhất ở 4 giờ; nó không thay thế SLA 8 giờ làm việc. Source local tự nó không chứng minh người nhận/monitor hosted đã cấu hình. Deployment provenance được ghi nhận riêng trong release T6c ngày 2026-12-30; không dùng điều đó để suy ra mọi cổng hosted hoặc tabletop đã đạt.

## Amendment đã duyệt — workflow deploy Edge Functions thủ công
- Chủ dự án duyệt ngày 2026-12-30 tạo workflow release thủ công riêng cho `guild-report-operator` và `guild-report-alert-dispatcher`; phạm vi này cho phép tạo workflow scaffold, không tự cho phép chạy workflow hoặc deploy hosted trong lượt triển khai.
- Workflow chỉ nhận `workflow_dispatch` trên nhánh `master`, dùng GitHub Environment `stg`, xác thực `SUPABASE_ENVIRONMENT=stg` và project ref `nxvpfznwywgakzfufsti`, và chỉ cho chọn một trong hai function hoặc cả hai. Đây là project dùng chung với `dev`/`prod`, được Supabase gắn nhãn `production`; `stg` không phải môi trường cô lập và lần deploy có thể ảnh hưởng production. Không có target `dev`/`prod`, không deploy theo push/PR.
- Trước khi chạy, cần cấu hình Environment `stg` với `SUPABASE_ENVIRONMENT`, `SUPABASE_PROJECT_REF`, `ALLOW_EDGE_FUNCTION_DEPLOY=true` sau phê duyệt deploy cụ thể, và secret riêng `SUPABASE_FUNCTIONS_ACCESS_TOKEN` có quyền tối thiểu cần thiết cho Functions deploy. Workflow fail-closed khi target/ref, opt-in, xác nhận project dùng chung hoặc credential sai/thiếu; GitHub Environment protection phải được cấu hình/duy trì ngoài workflow. Không đưa token vào repo hoặc log.
- Workflow deploy đúng function được chọn bằng Supabase CLI `--use-api --yes`; `--yes` chỉ dùng sau preflight và xác nhận `yes` riêng cho project dùng chung trong mỗi lần dispatch. Không dùng `--prune`, không override `verify_jwt` bằng cờ CLI, không sửa Edge Function secrets, database, migrations hoặc `report_intake_enabled_at`. Từng lần chạy thành công ghi function, commit SHA, target và run URL vào Actions summary để tạo deployment provenance, đồng thời ghi metadata/version sau deploy trong log của run.
- Tạo scaffold không chứng minh function đã deploy, không đóng `T5b-hosted` và không cho phép bật report intake. Mỗi lần chạy hosted là thao tác riêng cần được chủ dự án cho phép, review target/protection/changes trước khi dispatch; không chạy Environment `prod`.
- Ghi nhận release ngày 2026-12-30: GitHub Actions run `52580353679` hoàn tất thành công từ `master`, commit `062923380d532ffc1556502cb76c844dfe5ee787`, target `stg`/project ref dùng chung; cả `guild-report-operator` và `guild-report-alert-dispatcher` được deploy và metadata sau deploy báo `ACTIVE` v1. Run URL: https://github.com/Code-With-Koi/thuc-tinh/actions/runs/52580353679. Hậu kiểm được báo gồm operator probe `400`, intake vẫn đóng và RPC list đọc-only `200` với danh sách rỗng; `T5b-hosted` hoàn tất cho phạm vi release/auth/RPC đọc-only. Không có report hiện hành để thử triage thực tế, không suy ra trạng thái report cũ hoặc cho phép bật intake.

## Amendment đã duyệt — admin duy nhất tự rời guild
- Chủ dự án duyệt ngày 2026-12-30 cho phép admin duy nhất tự nguyện rời guild bằng cách đóng guild trong cùng transaction; chữ ký RPC `leave_guild(p_guild_id)` không đổi. Nếu còn bất kỳ membership active nào khác, admin vẫn phải chuyển quyền và được người nhận chấp thuận trước khi rời.
- Khi admin duy nhất rời: đặt guild `closed`, tắt report intake, thu hồi invite chưa dùng, từ chối yêu cầu tham gia đang chờ và yêu cầu chuyển admin đang chờ, kết thúc membership với `status='left'`/`end_reason='self_leave'`, và ghi audit cho việc đóng guild cùng việc rời. Các report, goals và audit lịch sử không bị xóa; retention hiện hành tiếp tục áp dụng.
- Máy chủ khóa guild và xác định membership active trong transaction; trạng thái client không được dùng làm quyền quyết định. UI phải yêu cầu xác nhận rõ rằng thao tác đóng guild và không thể tham gia lại bằng invite cũ; nếu có thành viên khác thì vẫn yêu cầu chuyển quyền trước.
- Chỉ áp dụng qua migration bổ sung có pgTAP; không deploy hosted hoặc mở report intake theo amendment này.
- Xác minh local ngày 2026-12-30: pgTAP `010_guild_solo_admin_leave.test.sql` đạt 14/14; emulator Android với Supabase local tạo guild thử, xác nhận admin duy nhất, đóng/rời qua dialog đã cảnh báo hậu quả; sau đó guild không còn trong danh sách. Truy vấn local chỉ đọc xác nhận guild `closed`, intake `NULL`, không còn membership active và membership admin kết thúc bằng `self_leave`. Không deploy hosted, không mở intake; T9/release tổng thể vẫn là cổng riêng.

## Đề xuất giao diện Nháp — chưa triển khai
- Các màn dự kiến: điểm vào Bang hội; trạng thái chưa tham gia; tiếp nhận/tham gia lời mời theo phương thức được duyệt; tổng quan nhóm chỉ với dữ liệu chia sẻ đã đồng thuận; xác nhận rời nhóm; báo cáo chỉ khi đã duyệt quy trình xử lý.
- Mọi trạng thái thành viên, lời mời và tiến độ phải đến từ server; không dựng danh sách/thành viên/hoạt động giả. Không hiển thị tên thật, vị trí, lịch sử sức khỏe hay bước chân thô.
- Loading/error/empty, quyền bị từ chối, lời mời hết hạn và kết quả rời nhóm cần có trạng thái riêng, không gây áp lực tham gia.
- Dùng Forui/Phosphor theo amendment `009` đã duyệt sau khi T9 xác minh tương thích; amendment UI không thay đổi contract guild hoặc cấp quyền migration.

## Amendment đã duyệt — T7 local report submit/receipt UI
- Chủ dự án duyệt trong phiên ngày 2026-12-30 cho phép xây và kiểm thử submit/receipt UI local trước khi hoàn tất `T5b-hosted`; không đồng nghĩa với nghiệm thu operator workflow hoặc cho phép phát hành.
- UI chỉ gửi reason code qua RPC `submit_guild_report` đã duyệt, không nhận free text và không tải/dựng danh sách thành viên để chọn subject. Receipt/status chỉ đọc từ `get_my_guild_report_receipt` cho report ID vừa được server trả về.
- `report_intake_enabled_at` vẫn do server cưỡng chế và mặc định tắt; UI không có thao tác bật intake. Khi intake đóng, UI phải nói rõ chưa có report nào được gửi. Không deploy hosted, đổi schema/API, cấu hình secret hay mở report intake theo amendment này.

## Amendment đã duyệt — nickname trong guild
- Chủ dự án duyệt ngày 2026-12-31 thay alias ngẫu nhiên bằng `profiles.nickname` trong mọi response RPC trước đây trả `alias`/`from_alias` cho chủ thể đang active: guild create/list, review đã accept, admin member list và transfer status. `get_guild_overview` trả thêm `members: [{nickname}]` cho roster các membership active, không chứa membership/user ID. Không trả nickname cho requester có request pending.
- Chỉ active members cùng guild được nhận nickname. Không hiển thị email, tên pháp lý, auth/user ID hoặc membership ID như danh tính; vẫn dùng opaque membership IDs cho thao tác cần thiết. Không mở public discovery.
- Disclosure ở luồng gửi yêu cầu join phải nói rõ nickname nhân vật có thể nhận diện sẽ hiển thị cho thành viên active nếu admin chấp nhận; member có thể dừng chia sẻ bằng cách rời guild. Không thay đổi quyền truy cập của pending requester.
- Không đổi database schema trong amendment; cập nhật contract response API và implementation/tests server để lấy nickname từ profile. Xóa tài khoản tiếp tục scrub dữ liệu nhận diện và phải khiến nickname không còn xuất hiện trong mọi RPC guild.