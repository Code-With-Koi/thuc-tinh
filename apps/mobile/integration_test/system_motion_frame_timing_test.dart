import 'dart:ui' show FrameTiming;

import 'package:forui/forui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thuc_tinh/models/profile_model.dart';
import 'package:thuc_tinh/screens/status_screen.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';

ProfileModel _profile() {
  return ProfileModel(
    id: 'profile-performance-test',
    userId: 'user-performance-test',
    nickname: 'QA Perf',
    characterClass: 'warrior',
    level: 1,
    xp: 0,
    str: 2,
    intStat: 1,
    fin: 1,
  );
}

Widget _app() {
  return MaterialApp(
    theme: AppTheme.light,
    builder: (context, child) =>
        FBasicTheme(data: AppTheme.foruiLight, child: child!),
    home: StatusScreen(profile: _profile()),
  );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets(
    'captures profile frame timing while the QA Status screen is active',
    (tester) async {
      await tester.pumpWidget(_app());
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Trạng thái nhân vật'), findsOneWidget);
      expect(find.text('QA Perf'), findsOneWidget);

      final frameTimings = <FrameTiming>[];
      void recordFrameTimings(List<FrameTiming> batch) {
        frameTimings.addAll(batch);
      }

      binding.addTimingsCallback(recordFrameTimings);
      try {
        await binding.watchPerformance(() async {
          await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(seconds: 12));
          });
        }, reportKey: 'status_frame_timing');
      } finally {
        binding.removeTimingsCallback(recordFrameTimings);
      }

      const frameBudget = Duration(microseconds: 16700);
      final slowFrameIndices = <int>[];
      var currentSlowFrames = 0;
      var maxConsecutiveSlowFrames = 0;
      for (var index = 0; index < frameTimings.length; index++) {
        if (frameTimings[index].totalSpan > frameBudget) {
          slowFrameIndices.add(index);
          currentSlowFrames++;
          if (currentSlowFrames > maxConsecutiveSlowFrames) {
            maxConsecutiveSlowFrames = currentSlowFrames;
          }
        } else {
          currentSlowFrames = 0;
        }
      }

      binding.reportData = {
        ...?binding.reportData,
        'status_total_span': {
          'frame_budget_us': frameBudget.inMicroseconds,
          'frame_count': frameTimings.length,
          'slow_frame_count': slowFrameIndices.length,
          'slow_frame_ratio': frameTimings.isEmpty
              ? 0.0
              : slowFrameIndices.length / frameTimings.length,
          'max_consecutive_slow_frames': maxConsecutiveSlowFrames,
          'slow_frame_indices': slowFrameIndices,
          'frame_timings_us': [
            for (final timing in frameTimings)
              {
                'build': timing.buildDuration.inMicroseconds,
                'raster': timing.rasterDuration.inMicroseconds,
                'total_span': timing.totalSpan.inMicroseconds,
              },
          ],
        },
      };
      expect(frameTimings, isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
