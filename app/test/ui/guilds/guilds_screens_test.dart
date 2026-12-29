import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thuc_tinh/models/guild_models.dart';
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
      find.textContaining('Tiếp nhận báo cáo đang tạm đóng'),
      findsOneWidget,
    );
    expect(find.text('Gửi báo cáo'), findsNothing);
    expect(find.text('Hành giả khác'), findsNothing);
    expect(service.adminMemberCalls, 0);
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

GuildMembership _membership({String role = 'member'}) {
  return GuildMembership(
    guildId: 'opaque-guild-id',
    membershipId: 'opaque-membership-id',
    alias: 'Hành giả của tôi',
    role: role,
    status: 'active',
    joinedAt: DateTime.utc(2026, 12, 1),
  );
}

class _FakeGuildService implements GuildService {
  int joinRequestsSent = 0;
  int adminMemberCalls = 0;
  int createGuildCalls = 0;
  String? reviewedRequestId;
  bool? reviewAccepted;
  List<GuildMembership> guilds = const [];
  Object? listFailure;

  @override
  Future<void> acceptAdminTransfer(String guildId) async {}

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
  Future<void> leaveGuild(String guildId) async {}

  @override
  Future<void> removeMember(
    String guildId,
    String membershipId,
    String reasonCode,
  ) async {}

  @override
  Future<void> requestAdminTransfer(
    String guildId,
    String targetMembershipId,
  ) async {}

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
