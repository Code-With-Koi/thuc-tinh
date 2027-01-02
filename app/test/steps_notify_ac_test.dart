import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:health/health.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thuc_tinh/models/quest_model.dart';
import 'package:thuc_tinh/screens/quests_screen.dart';
import 'package:thuc_tinh/screens/settings_screen.dart';
import 'package:thuc_tinh/services/health_service.dart';
import 'package:thuc_tinh/services/notification_service.dart';
import 'package:thuc_tinh/services/quest_service.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';

const _healthChannel = MethodChannel('flutter_health');
const _notificationChannel = MethodChannel(
  'dexterous.com/flutter/local_notifications',
);

class _ConfiguredHealth extends Health {
  int configureCalls = 0;
  HealthConnectSdkStatus healthConnectStatus =
      HealthConnectSdkStatus.sdkAvailable;

  @override
  Future<void> configure() async {
    configureCalls++;
  }

  @override
  Future<HealthConnectSdkStatus?> getHealthConnectSdkStatus() async =>
      healthConnectStatus;
}

class _DeniedHealthService extends HealthService {
  int permissionRequests = 0;
  int stepReads = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return false;
  }

  @override
  Future<HealthPermissionStatus> getPermissionStatus() async =>
      HealthPermissionStatus.denied;

  @override
  Future<int?> getTodaySteps() async {
    stepReads++;
    return null;
  }
}

class _SensorQuestService extends QuestService {
  int completionCalls = 0;

  @override
  Future<List<QuestModel>> getDailyQuests() async => [
    QuestModel(
      userQuestId: 'uq-q14',
      questId: 'q14',
      title: 'Đi bộ 2.000 bước',
      stat: 'str',
      minutes: 15,
      verifyType: 'sensor',
      xpReward: 10,
      xpAwarded: 0,
      day: '2026-12-24',
    ),
  ];

  @override
  Future<Map<String, dynamic>> completeQuest(
    String userQuestId, {
    required String completionMode,
    String? answerId,
  }) async {
    completionCalls++;
    throw StateError('A sensor quest must not be completed by the client.');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
    disableAnimations: true,
  );

  TestWidgetsFlutterBinding.ensureInitialized();

  group('Feature 004 acceptance tests', () {
    testWidgets(
      'AC1: settings remain usable when health permission is denied',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final healthService = _DeniedHealthService();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) =>
                FBasicTheme(data: AppTheme.foruiLight, child: child!),
            home: SettingsScreen(healthService: healthService),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(
          find.text('Chưa cấp quyền truy cập dữ liệu sức khỏe.'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Nhiệm vụ đi bộ tạm thời chưa khả dụng cho đến khi có xác minh từ máy chủ.',
          ),
          findsOneWidget,
        );
        expect(find.text('Giờ nhắc'), findsOneWidget);
        expect(find.byType(SwitchListTile), findsOneWidget);

        await tester.tap(find.text('Cấp quyền và đồng bộ'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(healthService.permissionRequests, 1);
        expect(healthService.stepReads, 0);
        expect(
          find.text('Chưa cấp quyền truy cập dữ liệu sức khỏe.'),
          findsOneWidget,
        );
        expect(find.text('Giờ nhắc'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AC1: an assigned sensor quest cannot be completed by the app',
      (tester) async {
        final questService = _SensorQuestService();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) =>
                FBasicTheme(data: AppTheme.foruiLight, child: child!),
            home: QuestsScreen(questService: questService),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Đi bộ 2.000 bước'), findsOneWidget);
        final button = tester.widget<FButton>(
          find.widgetWithText(FButton, 'Chưa thể xác minh'),
        );
        expect(button.onPress, isNull);

        await tester.tap(find.widgetWithText(FButton, 'Chưa thể xác minh'));
        await tester.pump(const Duration(milliseconds: 110));

        expect(questService.completionCalls, 0);
        expect(tester.takeException(), isNull);
      },
    );

    test('AC2: health step query starts at local midnight', () async {
      final health = _ConfiguredHealth();
      final calls = <MethodCall>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(_healthChannel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'hasPermissions' => true,
          'getTotalStepsInInterval' => 4321,
          _ => throw StateError('Unexpected health method: ${call.method}'),
        };
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(_healthChannel, null),
      );

      final steps = await HealthService(health: health).getTodaySteps();

      expect(steps, 4321);
      expect(health.configureCalls, 1);
      expect(calls.map((call) => call.method), [
        'hasPermissions',
        'getTotalStepsInInterval',
      ]);
      final query = calls.last.arguments as Map<dynamic, dynamic>;
      final start = DateTime.fromMillisecondsSinceEpoch(
        query['startTime'] as int,
      );
      final end = DateTime.fromMillisecondsSinceEpoch(query['endTime'] as int);
      expect(start.hour, 0);
      expect(start.minute, 0);
      expect(start.second, 0);
      expect(start.millisecond, 0);
      expect(end.isAfter(start), isTrue);
      expect(
        end.isBefore(DateTime.now().add(const Duration(seconds: 1))),
        isTrue,
      );
    });

    test(
      'AC3: disabling reminders cancels the notification and persists off',
      () async {
        SharedPreferences.setMockInitialValues({'notif_enabled': true});
        final previousPlatform = debugDefaultTargetPlatformOverride;
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() {
          debugDefaultTargetPlatformOverride = previousPlatform;
        });

        final calls = <MethodCall>[];
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(_notificationChannel, (call) async {
          calls.add(call);
          return null;
        });
        addTearDown(
          () => messenger.setMockMethodCallHandler(_notificationChannel, null),
        );

        await NotificationService.setEnabled(false, hour: 9, minute: 30);

        expect(calls.map((call) => call.method), ['cancel']);
        expect(calls.single.arguments, {'id': 0, 'tag': null});
        final preferences = await SharedPreferences.getInstance();
        expect(preferences.getBool('notif_enabled'), isFalse);
        expect(preferences.getString('notif_time'), '09:30');
      },
    );
  });
}
