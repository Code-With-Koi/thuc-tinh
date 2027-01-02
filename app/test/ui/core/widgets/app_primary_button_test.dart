import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/widgets/app_primary_button.dart';

const _borderKey = ValueKey('app-primary-button-emphasis-border');

CustomPainter _borderPainter(WidgetTester tester) =>
    tester.widget<CustomPaint>(find.byKey(_borderKey)).painter!;

Future<void> _pumpButton(
  WidgetTester tester, {
  ThemeData? theme,
  bool emphasized = true,
  bool reduceMotion = false,
  bool tickerEnabled = true,
  bool disabled = false,
  bool isLoading = false,
  TextScaler? textScaler,
  VoidCallback? onPressed,
}) async {
  final appTheme = theme ?? AppTheme.light;
  await tester.pumpWidget(
    MaterialApp(
      theme: appTheme,
      builder: (context, child) => FBasicTheme(
        data: appTheme.brightness == Brightness.dark
            ? AppTheme.foruiDark
            : AppTheme.foruiLight,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion, textScaler: textScaler),
          child: child!,
        ),
      ),
      home: Scaffold(
        body: TickerMode(
          enabled: tickerEnabled,
          child: Center(
            child: AppPrimaryButton(
              emphasized: emphasized,
              onPressed: disabled ? null : onPressed ?? () {},
              isLoading: isLoading,
              child: const Text('Tiếp tục'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'animates emphasized CTA in both themes and keeps it actionable',
    (tester) async {
      var tapCount = 0;
      final semantics = tester.ensureSemantics();

      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await _pumpButton(tester, theme: theme, onPressed: () => tapCount++);
        await tester.pump(const Duration(milliseconds: 250));
        final initialPainter = _borderPainter(tester);
        await tester.pump(const Duration(seconds: 1));

        expect(identical(_borderPainter(tester), initialPainter), isTrue);
        expect(tester.binding.transientCallbackCount, greaterThan(0));
        expect(
          tester.getSize(find.byType(FButton)).height,
          greaterThanOrEqualTo(48),
        );
        expect(
          tester.getSemantics(find.text('Tiếp tục')),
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

        await tester.tap(find.byType(FButton));
        await tester.pump(const Duration(milliseconds: 110));
      }

      expect(tapCount, 2);
      semantics.dispose();
    },
  );

  testWidgets('does not animate by default or when reduced motion is enabled', (
    tester,
  ) async {
    await _pumpButton(tester, emphasized: false);
    expect(find.byKey(_borderKey), findsNothing);

    await _pumpButton(tester, reduceMotion: true);
    final initialPainter = _borderPainter(tester);
    await tester.pump(const Duration(seconds: 5));

    expect(_borderPainter(tester).shouldRepaint(initialPainter), isFalse);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pauses for disabled, loading, and disabled ticker states', (
    tester,
  ) async {
    for (final state in [
      (disabled: true, isLoading: false, tickerEnabled: true),
      (disabled: false, isLoading: true, tickerEnabled: true),
      (disabled: false, isLoading: false, tickerEnabled: false),
    ]) {
      await _pumpButton(
        tester,
        disabled: state.disabled,
        isLoading: state.isLoading,
        tickerEnabled: state.tickerEnabled,
      );
      final initialPainter = _borderPainter(tester);
      await tester.pump(const Duration(seconds: 3));

      expect(_borderPainter(tester).shouldRepaint(initialPainter), isFalse);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('stops and resumes animation with app lifecycle', (tester) async {
    await _pumpButton(tester);
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('fits a narrow screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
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
        home: const Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: AppPrimaryButton(
                emphasized: true,
                onPressed: _noop,
                child: Text('Tiếp tục để hoàn thành khảo sát'),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Tiếp tục để hoàn thành khảo sát'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
