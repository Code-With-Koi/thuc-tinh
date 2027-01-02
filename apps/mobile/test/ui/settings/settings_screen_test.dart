import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:health/health.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thuc_tinh/screens/settings_information_screen.dart';
import 'package:thuc_tinh/screens/settings_screen.dart';
import 'package:thuc_tinh/screens/login_screen.dart';
import 'package:thuc_tinh/services/auth_and_profile_service.dart';
import 'package:thuc_tinh/services/health_service.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';

class _FakeHealthService extends HealthService {
  bool granted = false;
  bool permissionUnavailable = false;
  bool stepReadFails = false;
  HealthConnectSdkStatus healthConnectStatus =
      HealthConnectSdkStatus.sdkAvailable;
  Completer<HealthPermissionStatus>? permissionStatusCompleter;
  int permissionStatusCalls = 0;
  int installHealthConnectCalls = 0;
  int requestCount = 0;

  @override
  Future<bool> requestPermission() async {
    requestCount++;
    granted = true;
    return true;
  }

  @override
  Future<HealthConnectSdkStatus?> getHealthConnectSdkStatus() async =>
      healthConnectStatus;

  @override
  Future<void> installHealthConnect() async {
    installHealthConnectCalls++;
  }

  @override
  Future<HealthPermissionStatus> getPermissionStatus() {
    permissionStatusCalls++;
    final completer = permissionStatusCompleter;
    if (completer != null) {
      permissionStatusCompleter = null;
      return completer.future;
    }
    return Future.value(
      healthConnectStatus ==
              HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired
          ? HealthPermissionStatus.providerInstallRequired
          : healthConnectStatus != HealthConnectSdkStatus.sdkAvailable
          ? HealthPermissionStatus.providerUnavailable
          : permissionUnavailable
          ? HealthPermissionStatus.unavailable
          : granted
          ? HealthPermissionStatus.granted
          : HealthPermissionStatus.denied,
    );
  }

  @override
  Future<int?> getTodaySteps() async {
    if (stepReadFails) throw StateError('Private platform details');
    return granted ? 1240 : null;
  }
}

class _FakeAuthAndProfileService extends AuthAndProfileService {
  _FakeAuthAndProfileService() : super(client: Supabase.instance.client);

  int deleteCount = 0;

  @override
  Future<bool> deleteUserAccount() async {
    deleteCount++;
    return true;
  }
}

Widget _app(Widget home) {
  return MaterialApp(
    theme: AppTheme.light,
    builder: (context, child) => FBasicTheme(
      data: AppTheme.foruiLight,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
    ),
    home: home,
  );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://localhost:54321',
      publishableKey: 'test-key',
    );
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => Supabase.instance.client.auth.stopAutoRefresh());

  testWidgets('refreshes health permission and steps after app resumes', (
    tester,
  ) async {
    final healthService = _FakeHealthService();
    await tester.pumpWidget(_app(SettingsScreen(healthService: healthService)));
    await tester.pumpAndSettle();

    expect(
      find.text('Chưa cấp quyền truy cập dữ liệu sức khỏe.'),
      findsOneWidget,
    );

    healthService.granted = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('1240 bước'), findsOneWidget);
    expect(tester.takeException(), isNull);
    Supabase.instance.client.auth.stopAutoRefresh();
  });

  testWidgets(
    'retries permission refresh when resume races an in-flight read',
    (tester) async {
      final initialPermission = Completer<HealthPermissionStatus>();
      final healthService = _FakeHealthService()
        ..permissionStatusCompleter = initialPermission;
      await tester.pumpWidget(
        _app(SettingsScreen(healthService: healthService)),
      );
      await tester.pump();

      healthService.granted = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      initialPermission.complete(HealthPermissionStatus.denied);
      await tester.pumpAndSettle();

      expect(healthService.permissionStatusCalls, 2);
      expect(find.text('1240 bước'), findsOneWidget);
      expect(tester.takeException(), isNull);
      Supabase.instance.client.auth.stopAutoRefresh();
    },
  );

  testWidgets('refreshes permission after the user grants access', (
    tester,
  ) async {
    final healthService = _FakeHealthService();
    await tester.pumpWidget(_app(SettingsScreen(healthService: healthService)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cấp quyền và đồng bộ'));
    await tester.pumpAndSettle();

    expect(healthService.requestCount, 1);
    expect(find.text('1240 bước'), findsOneWidget);
  });

  testWidgets('distinguishes unavailable permission status from denial', (
    tester,
  ) async {
    final healthService = _FakeHealthService()..permissionUnavailable = true;
    await tester.pumpWidget(_app(SettingsScreen(healthService: healthService)));
    await tester.pumpAndSettle();

    expect(
      find.text('Không thể kiểm tra quyền sức khỏe. Hãy thử đồng bộ lại.'),
      findsOneWidget,
    );
    expect(find.text('Giờ nhắc'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'offers Health Connect installation when the provider is missing',
    (tester) async {
      final healthService = _FakeHealthService()
        ..healthConnectStatus =
            HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired;
      await tester.pumpWidget(
        _app(SettingsScreen(healthService: healthService)),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Cần cài hoặc cập nhật Health Connect để đồng bộ bước chân.'),
        findsOneWidget,
      );
      expect(find.text('Cài Health Connect'), findsOneWidget);
      expect(healthService.requestCount, 0);

      await tester.tap(find.text('Cài Health Connect'));
      await tester.pump();
      expect(healthService.installHealthConnectCalls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows a safe message when an authorized step read fails', (
    tester,
  ) async {
    final healthService = _FakeHealthService()
      ..granted = true
      ..stepReadFails = true;
    await tester.pumpWidget(_app(SettingsScreen(healthService: healthService)));
    await tester.pumpAndSettle();

    expect(
      find.text('Không thể đọc dữ liệu bước chân. Hãy thử đồng bộ lại.'),
      findsOneWidget,
    );
    expect(find.textContaining('Private platform details'), findsNothing);
    expect(find.text('Giờ nhắc'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deletes the account from Settings after confirmation', (
    tester,
  ) async {
    final authService = _FakeAuthAndProfileService();
    await tester.pumpWidget(
      _app(
        SettingsScreen(
          authService: authService,
          healthService: _FakeHealthService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Xóa tài khoản')).dy, lessThan(600));
    await tester.tap(find.text('Xóa tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Xóa tài khoản?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Xóa tài khoản'));
    await tester.pumpAndSettle();

    expect(authService.deleteCount, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('shows an explicit unavailable state for each information page', (
    tester,
  ) async {
    const pages = [
      (SettingsInformationPage.appInfo, 'Thông tin ứng dụng'),
      (SettingsInformationPage.policy, 'Chính sách'),
      (SettingsInformationPage.rights, 'Quyền và nghĩa vụ'),
      (SettingsInformationPage.faq, 'Câu hỏi thường gặp'),
    ];

    for (final (page, title) in pages) {
      await tester.pumpWidget(_app(SettingsInformationScreen(page: page)));
      expect(find.text(title), findsOneWidget);
      expect(find.text('Nội dung chưa khả dụng'), findsOneWidget);
      expect(
        find.text(
          'Trang này sẽ được cập nhật khi website chính thức dành cho Thức Tỉnh sẵn sàng.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
