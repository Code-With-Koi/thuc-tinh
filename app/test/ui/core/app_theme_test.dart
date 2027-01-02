import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:thuc_tinh/models/profile_model.dart';
import 'package:thuc_tinh/services/health_service.dart';
import 'package:thuc_tinh/screens/auth_check_screen.dart';
import 'package:thuc_tinh/screens/login_screen.dart';
import 'package:thuc_tinh/screens/onboarding_screen.dart';
import 'package:thuc_tinh/screens/settings_screen.dart';
import 'package:thuc_tinh/screens/status_screen.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/widgets/app_state_view.dart';

class _FakeHealthService extends HealthService {
  @override
  Future<int?> getTodaySteps() async => null;

  @override
  Future<HealthPermissionStatus> getPermissionStatus() async =>
      HealthPermissionStatus.denied;

  @override
  Future<bool> requestPermission() async => false;
}

double _contrastRatio(Color foreground, Color background) {
  double luminance(Color color) {
    double linearize(double channel) => channel <= 0.04045
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();

    return 0.2126 * linearize(color.r) +
        0.7152 * linearize(color.g) +
        0.0722 * linearize(color.b);
  }

  final first = luminance(foreground);
  final second = luminance(background);
  return (first > second ? first + 0.05 : second + 0.05) /
      (first > second ? second + 0.05 : first + 0.05);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://127.0.0.1:54321',
      publishableKey: 'widget-test-key',
    );
  });

  test('provides distinct light and dark semantic schemes', () {
    expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(
      AppTheme.light.colorScheme.primary,
      isNot(AppTheme.dark.colorScheme.primary),
    );
  });

  test(
    'uses the approved blue palette with accessible primary and HUD colors',
    () {
      final light = AppTheme.light.colorScheme;
      final dark = AppTheme.dark.colorScheme;

      expect(light.primary, const Color(0xFF174EA6));
      expect(light.surface, const Color(0xFFF4F7FC));
      expect(light.surfaceContainerHighest, Colors.white);
      expect(dark.primary, const Color(0xFF8FC7FF));
      expect(dark.surface, const Color(0xFF071421));
      expect(dark.surfaceContainerHighest, const Color(0xFF102238));
      expect(light.tertiary, const Color(0xFF0E7490));
      expect(dark.tertiary, const Color(0xFF59D6E8));

      for (final colors in [light, dark]) {
        expect(
          _contrastRatio(colors.onPrimary, colors.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(colors.tertiary, colors.surfaceContainerHighest),
          greaterThanOrEqualTo(4.5),
        );
      }
    },
  );

  test('maps Material semantic colors into both Forui themes', () {
    final themePairs = [
      (material: AppTheme.light, forui: AppTheme.foruiLight),
      (material: AppTheme.dark, forui: AppTheme.foruiDark),
    ];

    for (final pair in themePairs) {
      final materialColors = pair.material.colorScheme;
      final foruiColors = pair.forui.colors;

      expect(foruiColors.brightness, materialColors.brightness);
      expect(foruiColors.background, materialColors.surface);
      expect(foruiColors.foreground, materialColors.onSurface);
      expect(foruiColors.primary, materialColors.primary);
      expect(foruiColors.card, materialColors.surfaceContainerHighest);
      expect(foruiColors.border, materialColors.outlineVariant);
      expect(foruiColors.error, materialColors.error);
    }
  });

  test('keeps text and card outlines at accessible contrast', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final colors = theme.colorScheme;
      expect(
        _contrastRatio(colors.onSurface, colors.surfaceContainerHighest),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(colors.onSurfaceVariant, colors.surfaceContainerHighest),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(colors.primary, colors.surfaceContainerHighest),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(colors.outlineVariant, colors.surfaceContainerHighest),
        greaterThanOrEqualTo(3),
      );
    }
  });

  testWidgets('shared state view works with both themes and action', (
    tester,
  ) async {
    var actionCount = 0;
    final semantics = tester.ensureSemantics();

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          builder: (context, child) => FBasicTheme(
            data: theme.brightness == Brightness.dark
                ? AppTheme.foruiDark
                : AppTheme.foruiLight,
            child: child!,
          ),
          home: Scaffold(
            body: AppStateView(
              icon: Icons.cloud_off_outlined,
              title: 'Không thể tải dữ liệu',
              message: 'Kiểm tra kết nối rồi thử lại.',
              actionLabel: 'Thử lại',
              onAction: () => actionCount++,
            ),
          ),
        ),
      );

      expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
      expect(
        tester.getSize(find.byType(FButton)).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSemantics(find.text('Thử lại')),
        matchesSemantics(
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasSelectedState: true,
        ),
      );
      await tester.tap(find.widgetWithText(FButton, 'Thử lại'));
      await tester.pump(const Duration(milliseconds: 110));
    }

    expect(actionCount, 2);
    semantics.dispose();
  });

  testWidgets(
    'auth check shows loading then routes signed-out users to login',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) =>
              FBasicTheme(data: AppTheme.foruiLight, child: child!),
          home: const AuthCheckScreen(),
        ),
      );

      expect(find.text('Đang đồng bộ hồ sơ'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Địa chỉ email'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('onboarding survey wraps on a narrow screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => FBasicTheme(
          data: AppTheme.foruiLight,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.8)),
            child: child!,
          ),
        ),
        home: const OnboardingScreen(),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Minh Anh');
    tester.testTextInput.hide();
    await tester.pump();
    await tester.ensureVisible(find.text('Tiếp theo'));
    await tester.tap(find.byType(FButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Thời gian rảnh mỗi ngày'), findsOneWidget);
    expect(find.text('Mức độ vận động hiện tại'), findsOneWidget);
    expect(find.text('Thường xuyên'), findsOneWidget);
    await tester.ensureVisible(find.text('Tiếp theo'));
    await tester.tap(find.byType(FButton).last);
    await tester.pumpAndSettle();

    expect(find.text('Chiến binh (Warrior)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login remains usable on a narrow screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => FBasicTheme(
          data: AppTheme.foruiLight,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.8)),
            child: child!,
          ),
        ),
        home: const LoginScreen(),
      ),
    );

    expect(find.text('Thức Tỉnh'), findsOneWidget);
    expect(find.text('Địa chỉ email'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'settings keeps reminder controls accessible on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          builder: (context, child) => FBasicTheme(
            data: AppTheme.foruiDark,
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.8)),
              child: child!,
            ),
          ),
          home: SettingsScreen(healthService: _FakeHealthService()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Giờ nhắc'), findsOneWidget);
      expect(find.byType(SwitchListTile), findsOneWidget);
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
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('status screen lays out without overflow across both themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profile = ProfileModel(
      id: 'profile-id',
      userId: 'user-id',
      nickname: 'Minh Anh',
      characterClass: 'warrior',
      level: 1,
      xp: 20,
      str: 2,
      intStat: 1,
      fin: 1,
      surveyGoal: 'STR',
      surveyFreeMinutes: 15,
      surveyActivityLevel: 'Vừa phải',
    );

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          builder: (context, child) => FBasicTheme(
            data: theme.brightness == Brightness.dark
                ? AppTheme.foruiDark
                : AppTheme.foruiLight,
            child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.8)),
              child: child!,
            ),
          ),
          home: StatusScreen(profile: profile),
        ),
      );

      expect(find.text('Chỉ số hiện tại'), findsOneWidget);
      expect(find.text('Cốt truyện chương 1'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('system-artwork-character')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
