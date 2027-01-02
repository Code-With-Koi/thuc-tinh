import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thuc_tinh/models/guild_models.dart';
import 'package:thuc_tinh/screens/guild_report_screen.dart';
import 'package:thuc_tinh/screens/guild_overview_screen.dart';
import 'package:thuc_tinh/screens/guild_ranking_screen.dart';
import 'package:thuc_tinh/screens/guilds_screen.dart';
import 'package:thuc_tinh/services/guild_service.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';

void main() {
  testWidgets('empty guild state offers create and invite actions', (
    tester,
  ) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(_app(GuildsScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Chưa tham gia bang hội'), findsOneWidget);
    expect(find.text('Tạo bang hội'), findsOneWidget);
    expect(find.text('Nhập mã mời'), findsOneWidget);
    expect(find.textContaining('nhóm ít người'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('backend failure uses a safe message instead of raw details', (
    tester,
  ) async {
    final service = _FakeGuildService()
      ..listFailure = StateError('Authorization Bearer private-token');
    await tester.pumpWidget(_app(GuildsScreen(service: service)));
    await tester.pumpAndSettle();

    expect(
      find.text('Hệ thống chưa thể hoàn tất thao tác. Hãy thử lại sau.'),
      findsOneWidget,
    );
    expect(find.textContaining('private-token'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('creating a guild reloads its server-assigned membership', (
    tester,
  ) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(_app(GuildsScreen(service: service)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tạo bang hội'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo bang hội').last);
    await tester.pumpAndSettle();

    expect(service.createGuildCalls, 1);
    expect(find.text('Mây QA'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('invalid invite is blocked before calling the service', (
    tester,
  ) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(_app(GuildsScreen(service: service)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nhập mã mời'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'bad-code');
    await tester.tap(find.text('Gửi yêu cầu'));
    await tester.pumpAndSettle();

    expect(find.text('Kiểm tra lại mã mời.'), findsOneWidget);
    expect(service.joinRequestsSent, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('valid invite sends a join request', (tester) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(_app(GuildsScreen(service: service)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nhập mã mời'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'a' * 64);
    await tester.tap(find.text('Gửi yêu cầu'));
    await tester.pumpAndSettle();
    expect(find.text('Chia sẻ biệt danh nhân vật?'), findsOneWidget);
    expect(
      find.textContaining('Chỉ sau khi quản trị viên duyệt yêu cầu'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        RegExp(r'\b(active|nickname)\b', caseSensitive: false),
      ),
      findsNothing,
    );
    expect(service.joinRequestsSent, 0);
    await tester.tap(find.text('Gửi yêu cầu').last);
    await tester.pumpAndSettle();

    expect(service.joinRequestsSent, 1);
    expect(find.textContaining('Đã gửi yêu cầu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('overview shows aggregate counts without member activity', (
    tester,
  ) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(
      _app(GuildOverviewScreen(membership: _membership(), service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đi bộ nhẹ nhàng'), findsOneWidget);
    expect(find.text('4 lượt hoàn thành trong nhóm'), findsOneWidget);
    expect(
      find.textContaining('Máy chủ kiểm tra cổng tiếp nhận'),
      findsOneWidget,
    );
    expect(find.text('Báo cáo vấn đề'), findsOneWidget);
    expect(find.text('Gửi báo cáo'), findsNothing);
    expect(find.text('Sao QA'), findsNothing);
    expect(service.adminMemberCalls, 0);

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mở bảng xếp hạng'));
    await tester.pumpAndSettle();
    expect(find.text('Xếp hạng'), findsOneWidget);
    expect(find.text('Bạn chưa tham gia bảng tháng này.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final reportAction = find.text('Báo cáo vấn đề');
    await tester.ensureVisible(reportAction);
    await tester.pumpAndSettle();
    await tester.tap(reportAction);
    await tester.pumpAndSettle();
    expect(find.text('Báo cáo bang hội'), findsOneWidget);
    expect(find.textContaining('không phải báo cáo ẩn danh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('overview displays the server roster with nicknames only', (
    tester,
  ) async {
    final service = _FakeGuildService()
      ..overviewMembers = const [
        GuildRosterMember(nickname: 'Mây QA'),
        GuildRosterMember(nickname: 'Sao QA'),
      ];
    await tester.pumpWidget(
      _app(GuildOverviewScreen(membership: _membership(), service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Người chơi'), findsOneWidget);
    expect(find.text('Mây QA'), findsNWidgets(2));
    expect(find.text('Sao QA'), findsOneWidget);
    expect(find.textContaining('opaque-'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ranking explains sharing in simple Vietnamese before entries', (
    tester,
  ) async {
    final service = _FakeGuildService()
      ..rankingEntries = [
        GuildRankingEntry(
          monthUtc: DateTime.utc(2026, 12),
          nickname: 'Mây QA',
          totalXp: 80,
          rank: 1,
        ),
        GuildRankingEntry(
          monthUtc: DateTime.utc(2026, 12),
          nickname: 'Sao QA',
          totalXp: 80,
          rank: 1,
        ),
        GuildRankingEntry(
          monthUtc: DateTime.utc(2026, 12),
          nickname: 'Trăng QA',
          totalXp: 25,
          rank: 3,
        ),
      ];
    await tester.pumpWidget(
      _app(GuildRankingScreen(membership: _membership(), service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bạn chưa tham gia bảng tháng này.'), findsOneWidget);
    expect(find.textContaining('bước chân'), findsOneWidget);
    expect(find.textContaining('đoán hoạt động'), findsOneWidget);
    expect(find.text('Tháng 12/2026 (múi giờ quốc tế, UTC)'), findsOneWidget);
    expect(find.text('Mây QA'), findsNothing);
    expect(service.rankingListCalls, 0);

    await tester.tap(find.text('Tham gia bảng tháng này'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Biệt danh nhân vật, XP hợp lệ từ nhiệm vụ và thứ hạng của bạn trong tháng (múi giờ quốc tế, UTC) sẽ hiển thị với các thành viên cùng bang hội đã bật bảng xếp hạng. Email, họ tên thật, vị trí và dữ liệu sức khỏe sẽ không hiển thị. Bạn có thể ẩn mình bất cứ lúc nào.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        RegExp(r'\b(active|opt-in|nickname|guild)\b', caseSensitive: false),
      ),
      findsNothing,
    );
    expect(service.optInCalls, 0);
    await tester.tap(find.text('Đồng ý tham gia'));
    await tester.pumpAndSettle();

    expect(service.optInCalls, 1);
    expect(service.rankingListCalls, 1);
    expect(find.text('Mây QA'), findsOneWidget);
    expect(find.text('Sao QA'), findsOneWidget);
    expect(find.text('Hạng 1'), findsNWidgets(2));
    expect(find.text('Hạng 3'), findsOneWidget);
    expect(find.text('Ẩn tôi khỏi bảng'), findsOneWidget);
    expect(find.textContaining('chuỗi ngày'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ranking shows loading while the server resolves preference', (
    tester,
  ) async {
    final preferenceCompleter = Completer<GuildRankingPreference>();
    final service = _FakeGuildService()
      ..rankingPreferenceCompleter = preferenceCompleter;
    await tester.pumpWidget(
      _app(GuildRankingScreen(membership: _membership(), service: service)),
    );
    await tester.pump();

    expect(find.text('Đang tải trạng thái xếp hạng.'), findsOneWidget);
    expect(find.text('Tham gia bảng tháng này'), findsNothing);

    preferenceCompleter.complete(
      GuildRankingPreference(
        guildId: 'opaque-guild-id',
        optedIn: false,
        monthUtc: DateTime.utc(2026, 12),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bạn chưa tham gia bảng tháng này.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ranking opt-out is confirmed and removes the board locally', (
    tester,
  ) async {
    final updateCompleter = Completer<void>();
    final service = _FakeGuildService()
      ..rankingPreference = GuildRankingPreference(
        guildId: 'opaque-guild-id',
        optedIn: true,
        monthUtc: DateTime.utc(2026, 12),
      )
      ..rankingUpdateCompleter = updateCompleter;
    await tester.pumpWidget(
      _app(GuildRankingScreen(membership: _membership(), service: service)),
    );
    await tester.pumpAndSettle();

    final hideAction = find.text('Ẩn tôi khỏi bảng');
    await tester.ensureVisible(hideAction);
    await tester.pumpAndSettle();
    await tester.tap(hideAction);
    await tester.pumpAndSettle();
    expect(find.text('Ẩn khỏi bảng xếp hạng?'), findsOneWidget);
    expect(find.textContaining('điểm trước thời điểm bật lại'), findsOneWidget);

    await tester.tap(find.text('Ẩn khỏi bảng'));
    await tester.pump();

    final boardHiddenBeforeServerResponse = find
        .text('Mây QA')
        .evaluate()
        .isEmpty;
    final disclosureShownBeforeServerResponse = find
        .text('Bạn chưa tham gia bảng tháng này.')
        .evaluate()
        .isNotEmpty;
    updateCompleter.complete();
    await tester.pumpAndSettle();

    expect(service.optOutCalls, 1);
    expect(boardHiddenBeforeServerResponse, isTrue);
    expect(disclosureShownBeforeServerResponse, isTrue);
    expect(service.rankingPreference.optedIn, isFalse);
    expect(find.text('Bạn chưa tham gia bảng tháng này.'), findsOneWidget);
    expect(find.text('Mây QA'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ranking preference errors do not look like an opt-in state', (
    tester,
  ) async {
    final service = _FakeGuildService()
      ..rankingStatusFailure = const PostgrestException(
        message: 'Authorization Bearer private-token',
      );
    await tester.pumpWidget(
      _app(GuildRankingScreen(membership: _membership(), service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa tải được xếp hạng'), findsOneWidget);
    expect(
      find.text('Hệ thống chưa thể hoàn tất thao tác. Hãy thử lại sau.'),
      findsOneWidget,
    );
    expect(find.text('Tham gia bảng tháng này'), findsNothing);
    expect(find.textContaining('private-token'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'empty ranking is neutral and the screen fits narrow large text',
    (tester) async {
      final originalSize = tester.view.physicalSize;
      final originalDevicePixelRatio = tester.view.devicePixelRatio;
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.physicalSize = originalSize;
        tester.view.devicePixelRatio = originalDevicePixelRatio;
      });
      final service = _FakeGuildService()
        ..rankingPreference = GuildRankingPreference(
          guildId: 'opaque-guild-id',
          optedIn: true,
          monthUtc: DateTime.utc(2026, 12),
        )
        ..rankingEntries = const [];
      await tester.pumpWidget(
        _app(
          GuildRankingScreen(membership: _membership(), service: service),
          textScale: 1.8,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Chưa có dữ liệu xếp hạng trong kỳ này.'),
        findsOneWidget,
      );
      expect(find.text('Ẩn tôi khỏi bảng'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('report submission uses a reason code and shows server receipt', (
    tester,
  ) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(
      _app(GuildReportScreen(guildId: 'opaque-guild-id', service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TextFormField), findsNothing);
    expect(find.textContaining('không phải báo cáo ẩn danh'), findsOneWidget);
    await tester.tap(find.text('Ép buộc hoặc quấy rối'));
    await tester.pumpAndSettle();
    final submitButton = find.text('Gửi báo cáo');
    await tester.ensureVisible(submitButton);
    await tester.pumpAndSettle();
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(service.submittedGuildId, 'opaque-guild-id');
    expect(service.submittedReasonCode, 'coercion_or_harassment');
    expect(find.text('Đã tiếp nhận báo cáo'), findsOneWidget);
    expect(find.text('Đã tiếp nhận'), findsOneWidget);
    expect(find.text('opaque-report-id'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('closed intake shows no receipt and prevents another submit', (
    tester,
  ) async {
    final service = _FakeGuildService()..reportIntakeDisabled = true;
    await tester.pumpWidget(
      _app(GuildReportScreen(guildId: 'opaque-guild-id', service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lo ngại về an toàn'));
    await tester.pumpAndSettle();
    final submitButton = find.text('Gửi báo cáo');
    await tester.ensureVisible(submitButton);
    await tester.pumpAndSettle();
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(service.submitReportCalls, 1);
    expect(find.text('Đã tiếp nhận báo cáo'), findsNothing);
    expect(
      find.text(
        'Tiếp nhận báo cáo đang tạm đóng. Chưa có báo cáo nào được gửi.',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Gửi báo cáo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi báo cáo'));
    await tester.pumpAndSettle();
    expect(service.submitReportCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('receipt status refreshes through the reporter-only service', (
    tester,
  ) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(
      _app(GuildReportScreen(guildId: 'opaque-guild-id', service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quyền riêng tư'));
    await tester.pumpAndSettle();
    final submitButton = find.text('Gửi báo cáo');
    await tester.ensureVisible(submitButton);
    await tester.pumpAndSettle();
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cập nhật trạng thái'));
    await tester.pumpAndSettle();

    expect(service.receiptLookups, 1);
    expect(find.text('Đang được xem xét'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'report submission shows a private receipt and refreshes status',
    (tester) async {
      final service = _FakeGuildService();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 1200);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        _app(GuildOverviewScreen(membership: _membership(), service: service)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Báo cáo vấn đề'));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);
      await tester.tap(find.text('Quyền riêng tư'));
      await tester.pump();
      await tester.tap(find.text('Gửi báo cáo'));
      await tester.pumpAndSettle();

      expect(service.submittedReportGuildId, 'opaque-guild-id');
      expect(service.submittedReportReasonCode, 'privacy_concern');
      expect(service.reportReceiptReads, 0);
      expect(find.text('Đã tiếp nhận'), findsOneWidget);
      expect(find.text('opaque-report-id'), findsNothing);

      await tester.tap(find.text('Cập nhật trạng thái'));
      await tester.pumpAndSettle();

      expect(service.requestedReceiptId, 'opaque-report-id');
      expect(service.reportReceiptReads, 1);
      expect(find.text('Đang được xem xét'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('closed report intake does not show a receipt', (tester) async {
    final service = _FakeGuildService()
      ..reportFailure = const PostgrestException(
        message: 'Guild report intake is disabled',
      );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      _app(GuildReportScreen(guildId: 'opaque-guild-id', service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lo ngại về an toàn'));
    await tester.pump();
    await tester.tap(find.text('Gửi báo cáo'));
    await tester.pumpAndSettle();

    expect(service.submittedReportGuildId, 'opaque-guild-id');
    expect(
      find.text(
        'Tiếp nhận báo cáo đang tạm đóng. Chưa có báo cáo nào được gửi.',
      ),
      findsOneWidget,
    );
    expect(find.text('Báo cáo đã được tiếp nhận'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('receipt read failure cannot resubmit an accepted report', (
    tester,
  ) async {
    final service = _FakeGuildService()
      ..receiptFailure = StateError('temporary receipt read failure');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      _app(GuildReportScreen(guildId: 'opaque-guild-id', service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lo ngại về an toàn'));
    await tester.pump();
    await tester.tap(find.text('Gửi báo cáo'));
    await tester.pumpAndSettle();

    expect(service.submittedReportGuildId, 'opaque-guild-id');
    expect(service.reportReceiptReads, 0);
    expect(find.text('Đã tiếp nhận'), findsOneWidget);
    expect(find.text('Gửi báo cáo'), findsNothing);

    await tester.tap(find.text('Cập nhật trạng thái'));
    await tester.pumpAndSettle();
    expect(service.reportReceiptReads, 1);
    expect(
      find.text('Hệ thống chưa thể hoàn tất thao tác. Hãy thử lại sau.'),
      findsOneWidget,
    );

    service.receiptFailure = null;
    await tester.tap(find.text('Cập nhật trạng thái'));
    await tester.pumpAndSettle();

    expect(service.reportReceiptReads, 2);
    expect(find.text('Đang được xem xét'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'admin controls show nicknames, never opaque request identifiers',
    (tester) async {
      final service = _FakeGuildService();
      await tester.pumpWidget(
        _app(
          GuildOverviewScreen(
            membership: _membership(role: 'admin'),
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Yêu cầu 1'), findsOneWidget);
      expect(find.text('Sao QA'), findsOneWidget);
      expect(find.text('opaque-request-id'), findsNothing);
      expect(find.text('opaque-membership-id'), findsNothing);
      expect(find.text('Đóng bang hội và rời'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('sole admin can close and leave after explicit confirmation', (
    tester,
  ) async {
    final service = _FakeGuildService()
      ..adminMembers = const [
        GuildAdminMember(
          membershipId: 'opaque-membership-id',
          nickname: 'Mây QA',
        ),
      ];
    await tester.pumpWidget(
      _app(
        GuildOverviewScreen(
          membership: _membership(role: 'admin'),
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final closeButton = find.text('Đóng bang hội và rời');
    expect(closeButton, findsOneWidget);
    await tester.ensureVisible(closeButton);
    await tester.pumpAndSettle();
    await tester.tap(closeButton);
    await tester.pumpAndSettle();

    expect(find.text('Đóng bang hội và rời?'), findsOneWidget);
    expect(find.textContaining('không thể khôi phục'), findsOneWidget);
    await tester.tap(find.text('Đóng và rời'));
    await tester.pumpAndSettle();

    expect(service.leaveGuildCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin can approve an opaque request without exposing its id', (
    tester,
  ) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(
      _app(
        GuildOverviewScreen(
          membership: _membership(role: 'admin'),
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final approveButton = find.text('Duyệt');
    await tester.ensureVisible(approveButton);
    await tester.pumpAndSettle();
    await tester.tap(approveButton);
    await tester.pumpAndSettle();
    final confirmButton = find.text('Duyệt').last;
    await tester.ensureVisible(confirmButton);
    await tester.pumpAndSettle();
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(service.reviewedRequestId, 'opaque-request-id');
    expect(service.reviewAccepted, isTrue);
    expect(find.text('opaque-request-id'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('member can leave after confirming the privacy consequence', (
    tester,
  ) async {
    final service = _FakeGuildService();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      _app(GuildOverviewScreen(membership: _membership(), service: service)),
    );
    await tester.pumpAndSettle();

    final leaveButton = find.text('Rời bang hội');
    await tester.ensureVisible(leaveButton);
    await tester.pumpAndSettle();
    await tester.tap(leaveButton);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('XP, cấp độ và chỉ số cá nhân không thay đổi.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Rời nhóm'));
    await tester.pumpAndSettle();

    expect(service.leftGuildId, 'opaque-guild-id');
    expect(tester.takeException(), isNull);
  });

  testWidgets('member can accept a pending admin transfer', (tester) async {
    final service = _FakeGuildService();
    await tester.pumpWidget(
      _app(
        GuildOverviewScreen(
          membership: _membership(
            pendingAdminTransfer: const PendingAdminTransfer(
              requestId: 'opaque-transfer-id',
              fromNickname: 'Sao QA',
            ),
          ),
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final acceptTransferButton = find.text('Chấp nhận chuyển quyền');
    await tester.ensureVisible(acceptTransferButton);
    await tester.pumpAndSettle();
    await tester.tap(acceptTransferButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chấp nhận'));
    await tester.pumpAndSettle();

    expect(service.acceptedTransferGuildId, 'opaque-guild-id');
    expect(find.text('opaque-transfer-id'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin transfer request targets the selected opaque membership', (
    tester,
  ) async {
    final service = _FakeGuildService();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      _app(
        GuildOverviewScreen(
          membership: _membership(role: 'admin'),
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final transferButton = find.text('Đề nghị chuyển quyền');
    await tester.ensureVisible(transferButton);
    await tester.pumpAndSettle();
    await tester.tap(transferButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi đề nghị'));
    await tester.pumpAndSettle();

    expect(service.transferGuildId, 'opaque-guild-id');
    expect(service.transferTargetMembershipId, 'opaque-other-membership-id');
    expect(find.text('opaque-other-membership-id'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin removal sends only the selected reason code', (
    tester,
  ) async {
    final service = _FakeGuildService();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1200);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      _app(
        GuildOverviewScreen(
          membership: _membership(role: 'admin'),
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final removeButton = find.text('Loại thành viên');
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(removeButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quyền riêng tư'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loại thành viên').last);
    await tester.pumpAndSettle();

    expect(service.removedGuildId, 'opaque-guild-id');
    expect(service.removedMembershipId, 'opaque-other-membership-id');
    expect(service.removalReasonCode, 'privacy_concern');
    expect(find.text('opaque-other-membership-id'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'guild entry, overview, and ranking fit compact/wide with large text',
    (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final width in [320.0, 900.0]) {
        tester.view.physicalSize = Size(width, 760);
        for (final theme in [AppTheme.light, AppTheme.dark]) {
          for (final scale in [1.0, 1.8]) {
            await tester.pumpWidget(
              _app(
                GuildsScreen(service: _FakeGuildService()),
                theme: theme,
                textScale: scale,
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('Chưa tham gia bang hội'), findsOneWidget);
            expect(tester.takeException(), isNull);

            if (width == 320 && scale == 1.8) {
              final createButton = find.text('Tạo bang hội');
              await tester.ensureVisible(createButton);
              await tester.pumpAndSettle();
              await tester.tap(createButton);
              await tester.pumpAndSettle();
              expect(find.text('Tạo bang hội riêng?'), findsOneWidget);
              expect(tester.takeException(), isNull);
              await tester.tap(find.text('Để sau'));
              await tester.pumpAndSettle();
            }

            await tester.pumpWidget(
              _app(
                GuildOverviewScreen(
                  membership: _membership(role: 'admin'),
                  service: _FakeGuildService(),
                ),
                theme: theme,
                textScale: scale,
              ),
            );
            await tester.pumpAndSettle();
            expect(find.textContaining('Tổng hợp tháng'), findsOneWidget);
            expect(find.text('Bang hội'), findsOneWidget);
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(
              _app(
                GuildRankingScreen(
                  membership: _membership(),
                  service: _FakeGuildService(),
                ),
                theme: theme,
                textScale: scale,
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('Bảng tháng'), findsOneWidget);
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(
              _app(
                GuildReportScreen(
                  guildId: 'opaque-guild-id',
                  service: _FakeGuildService(),
                ),
                theme: theme,
                textScale: scale,
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('Báo cáo vấn đề'), findsOneWidget);
            expect(find.text('Gửi báo cáo'), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        }
      }
      tester.view.resetPhysicalSize();
      semantics.dispose();
    },
  );

  testWidgets('report form fits compact and wide layouts with large text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final width in [320.0, 900.0]) {
      tester.view.physicalSize = Size(width, 760);
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          _app(
            GuildReportScreen(
              guildId: 'opaque-guild-id',
              service: _FakeGuildService(),
            ),
            theme: theme,
            textScale: 1.8,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Gửi báo cáo'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
    tester.view.resetPhysicalSize();
    semantics.dispose();
  });
}

Widget _app(Widget home, {ThemeData? theme, double textScale = 1}) {
  final selectedTheme = theme ?? AppTheme.light;
  return MaterialApp(
    theme: selectedTheme,
    home: home,
    builder: (context, child) => FBasicTheme(
      data: selectedTheme.brightness == Brightness.dark
          ? AppTheme.foruiDark
          : AppTheme.foruiLight,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    ),
  );
}

GuildMembership _membership({
  String role = 'member',
  PendingAdminTransfer? pendingAdminTransfer,
}) {
  return GuildMembership(
    guildId: 'opaque-guild-id',
    membershipId: 'opaque-membership-id',
    nickname: 'Mây QA',
    role: role,
    status: 'active',
    joinedAt: DateTime.utc(2026, 12, 1),
    pendingAdminTransfer: pendingAdminTransfer,
  );
}

class _FakeGuildService implements GuildService {
  int joinRequestsSent = 0;
  int adminMemberCalls = 0;
  int createGuildCalls = 0;
  int submitReportCalls = 0;
  int receiptLookups = 0;
  int reportReceiptReads = 0;
  int leaveGuildCalls = 0;
  String? reviewedRequestId;
  String? submittedGuildId;
  String? submittedReasonCode;
  String? submittedReportGuildId;
  String? submittedReportReasonCode;
  String? requestedReceiptId;
  String? leftGuildId;
  String? acceptedTransferGuildId;
  String? removedGuildId;
  String? removedMembershipId;
  String? removalReasonCode;
  String? transferGuildId;
  String? transferTargetMembershipId;
  bool? reviewAccepted;
  bool reportIntakeDisabled = false;
  Object? reportFailure;
  Object? receiptFailure;
  int rankingPreferenceCalls = 0;
  int rankingListCalls = 0;
  int optInCalls = 0;
  int optOutCalls = 0;
  Completer<void>? rankingUpdateCompleter;
  List<GuildMembership> guilds = const [];
  List<GuildRosterMember> overviewMembers = const [];
  GuildRankingPreference rankingPreference = GuildRankingPreference(
    guildId: 'opaque-guild-id',
    optedIn: false,
    monthUtc: DateTime.utc(2026, 12),
  );
  List<GuildRankingEntry> rankingEntries = [
    GuildRankingEntry(
      monthUtc: DateTime.utc(2026, 12),
      nickname: 'Mây QA',
      totalXp: 80,
      rank: 1,
    ),
  ];
  List<GuildAdminMember> adminMembers = const [
    GuildAdminMember(membershipId: 'opaque-membership-id', nickname: 'Mây QA'),
    GuildAdminMember(
      membershipId: 'opaque-other-membership-id',
      nickname: 'Sao QA',
    ),
  ];
  Object? listFailure;
  Object? rankingStatusFailure;
  Object? rankingListFailure;
  Object? rankingUpdateFailure;
  Completer<GuildRankingPreference>? rankingPreferenceCompleter;

  @override
  Future<void> acceptAdminTransfer(String guildId) async {
    acceptedTransferGuildId = guildId;
  }

  @override
  Future<GuildReportReceipt> submitGuildReport(
    String guildId,
    String reasonCode,
  ) async {
    submitReportCalls++;
    submittedGuildId = guildId;
    submittedReasonCode = reasonCode;
    submittedReportGuildId = guildId;
    submittedReportReasonCode = reasonCode;
    if (reportIntakeDisabled) {
      throw const PostgrestException(
        message: 'Guild report intake is disabled',
      );
    }
    if (reportFailure != null) throw reportFailure!;
    return GuildReportReceipt(
      reportId: 'opaque-report-id',
      status: 'received',
      createdAt: DateTime.utc(2026, 12, 30, 12),
    );
  }

  @override
  Future<GuildReportReceipt> getMyGuildReportReceipt(String reportId) async {
    receiptLookups++;
    reportReceiptReads++;
    requestedReceiptId = reportId;
    if (receiptFailure != null) throw receiptFailure!;
    return GuildReportReceipt(
      reportId: 'opaque-report-id',
      status: 'triaging',
      createdAt: DateTime.utc(2026, 12, 30, 12),
      triagedAt: DateTime.utc(2026, 12, 30, 13),
    );
  }

  @override
  Future<void> createGuild() async {
    createGuildCalls++;
    guilds = [_membership(role: 'admin')];
  }

  @override
  Future<String> createInvite(String guildId) async => 'a' * 64;

  @override
  Future<GuildOverview> getOverview(String guildId) async {
    return GuildOverview(
      guildId: guildId,
      monthUtc: DateTime.utc(2026, 12),
      goals: const [
        GuildGoalProgress(
          questId: 'approved-quest',
          title: 'Đi bộ nhẹ nhàng',
          completionCount: 4,
        ),
      ],
      members: overviewMembers,
    );
  }

  @override
  Future<GuildRankingPreference> getMyGuildRankingPreference(
    String guildId,
  ) async {
    rankingPreferenceCalls++;
    if (rankingStatusFailure != null) throw rankingStatusFailure!;
    if (rankingPreferenceCompleter != null) {
      return rankingPreferenceCompleter!.future;
    }
    return rankingPreference;
  }

  @override
  Future<void> setGuildRankingOptIn(
    String guildId, {
    required bool optedIn,
  }) async {
    if (rankingUpdateFailure != null) throw rankingUpdateFailure!;
    if (optedIn) {
      optInCalls++;
    } else {
      optOutCalls++;
    }
    if (rankingUpdateCompleter != null) {
      await rankingUpdateCompleter!.future;
    }
    rankingPreference = GuildRankingPreference(
      guildId: guildId,
      optedIn: optedIn,
      monthUtc: rankingPreference.monthUtc,
    );
  }

  @override
  Future<List<GuildRankingEntry>> getMonthlyGuildRanking(String guildId) async {
    rankingListCalls++;
    if (rankingListFailure != null) throw rankingListFailure!;
    return rankingEntries;
  }

  @override
  Future<List<GuildAdminMember>> listAdminMembers(String guildId) async {
    adminMemberCalls++;
    return adminMembers;
  }

  @override
  Future<List<GuildAdminRequest>> listJoinRequests(String guildId) async {
    return [
      GuildAdminRequest(
        requestId: 'opaque-request-id',
        requestedAt: DateTime.utc(2026, 12, 28, 12),
      ),
    ];
  }

  @override
  Future<List<GuildJoinRequest>> listMyJoinRequests() async => const [];

  @override
  Future<List<GuildMembership>> listMyGuilds() async {
    if (listFailure != null) throw listFailure!;
    return guilds;
  }

  @override
  Future<void> leaveGuild(String guildId) async {
    leaveGuildCalls++;
    leftGuildId = guildId;
  }

  @override
  Future<void> removeMember(
    String guildId,
    String membershipId,
    String reasonCode,
  ) async {
    removedGuildId = guildId;
    removedMembershipId = membershipId;
    removalReasonCode = reasonCode;
  }

  @override
  Future<void> requestAdminTransfer(
    String guildId,
    String targetMembershipId,
  ) async {
    transferGuildId = guildId;
    transferTargetMembershipId = targetMembershipId;
  }

  @override
  Future<void> requestGuildJoin(String inviteCode) async {
    joinRequestsSent++;
  }

  @override
  Future<void> reviewJoinRequest(
    String requestId, {
    required bool accept,
  }) async {
    reviewedRequestId = requestId;
    reviewAccepted = accept;
  }
}
