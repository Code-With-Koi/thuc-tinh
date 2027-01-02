import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/widgets/system_atmosphere_background.dart';

void main() {
  testWidgets('paints with both themes without blocking child interactions', (
    tester,
  ) async {
    var tapCount = 0;

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SystemAtmosphereBackground(
              child: Center(
                child: TextButton(
                  onPressed: () => tapCount++,
                  child: const Text('Mở nhiệm vụ'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));

      expect(
        find.byKey(const ValueKey('system-atmosphere-painter')),
        findsOneWidget,
      );
      final staticBoundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('system-atmosphere-repaint-boundary')),
      );
      final motionBoundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('system-atmosphere-motion-repaint-boundary')),
      );
      expect(motionBoundary.size.width, lessThan(staticBoundary.size.width));
      expect(find.text('Mở nhiệm vụ'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Mở nhiệm vụ'));
      await tester.pump();
    }

    expect(tapCount, 2);
  });

  testWidgets('keeps the static atmosphere painter clean during animation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: SystemAtmosphereBackground(child: SizedBox.expand()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    final initialPainter = tester
        .widget<CustomPaint>(
          find.byKey(const ValueKey('system-atmosphere-painter')),
        )
        .painter!;

    await tester.pump(const Duration(milliseconds: 16));
    final updatedPainter = tester
        .widget<CustomPaint>(
          find.byKey(const ValueKey('system-atmosphere-painter')),
        )
        .painter!;

    expect(updatedPainter.shouldRepaint(initialPainter), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stops ticking between scheduled meteor streaks', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: SystemAtmosphereBackground(child: SizedBox.expand()),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1100));

    expect(
      find.byKey(const ValueKey('system-atmosphere-meteors')),
      findsOneWidget,
    );
    expect(tester.binding.transientCallbackCount, 0);

    await tester.pump(const Duration(milliseconds: 8500));

    expect(
      find.byKey(const ValueKey('system-atmosphere-meteors')),
      findsOneWidget,
    );
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders visible atmospheric details in both themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: SystemAtmosphereBackground(child: SizedBox.expand()),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 16));

      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('system-atmosphere-repaint-boundary')),
      );
      final alpha = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        try {
          final pixels = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final x = (image.width * 0.88).floor();
          final y = (image.height * 0.14).floor();
          return pixels!.getUint8((y * image.width + x) * 4 + 3);
        } finally {
          image.dispose();
        }
      });

      expect(alpha, greaterThan(40));
    }
  });

  testWidgets('keeps a static fallback when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(
          body: SystemAtmosphereBackground(
            child: Center(child: Text('Trạng thái tĩnh')),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Trạng thái tĩnh'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('system-atmosphere-painter')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('system-atmosphere-orbit-marker')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('system-atmosphere-meteors')),
      findsOneWidget,
    );
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stops and resumes animation with app lifecycle', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: SystemAtmosphereBackground(child: SizedBox.expand()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.binding.transientCallbackCount, greaterThan(0));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
    expect(
      find.byKey(const ValueKey('system-atmosphere-meteors')),
      findsOneWidget,
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    expect(
      find.byKey(const ValueKey('system-atmosphere-meteors')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('stops animation when ticker mode is disabled', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: TickerMode(
            enabled: false,
            child: SystemAtmosphereBackground(child: SizedBox.expand()),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));

    expect(tester.binding.transientCallbackCount, 0);
    expect(
      find.byKey(const ValueKey('system-atmosphere-meteors')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test(
    'schedules five non-overlapping meteor streaks in a 48-second cycle',
    () {
      expect(
        SystemAtmosphereBackground.meteorCycleDuration,
        const Duration(seconds: 48),
      );
      expect(SystemAtmosphereBackground.meteorStreakCount, 5);
      expect(SystemAtmosphereBackground.meteorProgressesAt(0.01), {
        0: closeTo(0.48, 0.001),
      });
      expect(SystemAtmosphereBackground.meteorProgressesAt(0.19), isEmpty);
      expect(SystemAtmosphereBackground.meteorProgressesAt(0.21).keys, [1]);
      expect(SystemAtmosphereBackground.meteorProgressesAt(0.99), isEmpty);
      for (var sample = 0; sample <= 1000; sample++) {
        expect(
          SystemAtmosphereBackground.meteorProgressesAt(sample / 1000).length,
          lessThanOrEqualTo(1),
        );
      }
    },
  );

  testWidgets('fits narrow screens with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.8)),
          child: child!,
        ),
        home: const Scaffold(
          body: SystemAtmosphereBackground(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nội dung cuộn vẫn dễ đọc với cỡ chữ lớn trên màn hình nhỏ.',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Nội dung cuộn'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
