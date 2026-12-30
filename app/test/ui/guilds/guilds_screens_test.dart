import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thuc_tinh/models/guild_models.dart';
import 'package:thuc_tinh/screens/guild_report_screen.dart';
import 'package:thuc_tinh/screens/guild_overview_screen.dart';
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
    expect(find.textContaining('Không hiển thị tên thật'), findsOneWidget);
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
    expect(find.text('Hành giả của tôi'), findsOneWidget);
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
      find.textContaining('Máy chủ quyết định có tiếp nhận'),
      findsOneWidget,
    );
    expect(find.text('Báo cáo vấn đề'), findsOneWidget);
    expect(find.text('Hành giả khác'), findsNothing);
    expect(service.adminMemberCalls, 0);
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
      expect(service.reportReceiptReads, 1);
      expect(find.text('Trạng thái: Đã tiếp nhận'), findsOneWidget);
      expect(find.text('opaque-report-id'), findsNothing);

      await tester.tap(find.text('Làm mới trạng thái'));
      await tester.pumpAndSettle();

      expect(service.requestedReceiptId, 'opaque-report-id');
      expect(service.reportReceiptReads, 2);
      expect(find.text('Trạng thái: Đang xem xét'), findsOneWidget);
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
      _app(GuildReportScreen(membership: _membership(), service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('An toàn'));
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
      _app(GuildReportScreen(membership: _membership(), service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('An toàn'));
    await tester.pump();
    await tester.tap(find.text('Gửi báo cáo'));
    await tester.pumpAndSettle();

    expect(service.submittedReportGuildId, 'opaque-guild-id');
    expect(service.reportReceiptReads, 1);
    expect(
      find.text(
        'Báo cáo đã gửi nhưng chưa tải được biên nhận. Hãy làm mới trạng thái.',
      ),
      findsOneWidget,
    );
    expect(find.text('Gửi báo cáo'), findsNothing);

    service.receiptFailure = null;
    await tester.tap(find.text('Làm mới trạng thái'));
    await tester.pumpAndSettle();

    expect(service.reportReceiptReads, 2);
    expect(find.text('Trạng thái: Đang xem xét'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin controls show aliases, never opaque request identifiers', (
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

    expect(find.text('Yêu cầu 1'), findsOneWidget);
    expect(find.text('Hành giả khác'), findsOneWidget);
    expect(find.text('opaque-request-id'), findsNothing);
    expect(find.text('opaque-membership-id'), findsNothing);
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
              fromAlias: 'Hành giả quản trị',
            ),
          ),
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chấp nhận chuyển quyền'));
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
    'guild entry and overview fit compact/wide, both themes, large text',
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
              membership: _membership(),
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
    alias: 'Hành giả của tôi',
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
  String? submittedReportGuildId;
  String? submittedReportReasonCode;
  String? requestedReceiptId;
  int reportReceiptReads = 0;
  String? acceptedTransferGuildId;
  String? leftGuildId;
  String? removedGuildId;
  String? removedMembershipId;
  String? removalReasonCode;
  String? transferGuildId;
  String? transferTargetMembershipId;
  String? reviewedRequestId;
  bool? reviewAccepted;
  List<GuildMembership> guilds = const [];
  Object? listFailure;
  Object? reportFailure;
  Object? receiptFailure;

  @override
  Future<void> acceptAdminTransfer(String guildId) async {
    acceptedTransferGuildId = guildId;
  }

  @override
  Future<GuildReportReceipt> submitGuildReport(
    String guildId,
    String reasonCode,
  ) async {
    submittedReportGuildId = guildId;
    submittedReportReasonCode = reasonCode;
    if (reportFailure != null) throw reportFailure!;
    return GuildReportReceipt(
      reportId: 'opaque-report-id',
      status: 'received',
      createdAt: DateTime.utc(2026, 12, 30, 12),
    );
  }

  @override
  Future<GuildReportReceipt> getMyGuildReportReceipt(String reportId) async {
    reportReceiptReads++;
    requestedReceiptId = reportId;
    if (receiptFailure != null) throw receiptFailure!;
    return GuildReportReceipt(
      reportId: 'opaque-report-id',
      status: reportReceiptReads == 1 ? 'received' : 'triaging',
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
    );
  }

  @override
  Future<List<GuildAdminMember>> listAdminMembers(String guildId) async {
    adminMemberCalls++;
    return const [
      GuildAdminMember(
        membershipId: 'opaque-membership-id',
        alias: 'Hành giả của tôi',
      ),
      GuildAdminMember(
        membershipId: 'opaque-other-membership-id',
        alias: 'Hành giả khác',
      ),
    ];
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
