import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/utils/app_icons.dart';
import 'package:thuc_tinh/ui/core/widgets/system_artwork.dart';

void main() {
  testWidgets(
    'original system artwork fits both themes, compact and wide layouts, and large text',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      for (final width in [320.0, 900.0]) {
        tester.view.physicalSize = Size(width, 720);
        for (final theme in [AppTheme.light, AppTheme.dark]) {
          for (final textScale in [1.0, 1.8]) {
            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: child!,
                ),
                home: Scaffold(
                  body: SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final kind in SystemArtworkKind.values) ...[
                            SystemArtwork(
                              kind: kind,
                              icon: AppIcons.shield,
                              eyebrow: 'Hệ thống / Dữ liệu',
                              title: 'Hồ sơ nhân vật',
                              detail: 'Chiến binh · Cấp 4',
                              readout: '1/5 phân đoạn',
                            ),
                            const SizedBox(height: 16),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );

            for (final kind in SystemArtworkKind.values) {
              expect(
                find.byKey(ValueKey('system-artwork-${kind.name}')),
                findsOneWidget,
              );
            }
            expect(find.text('Hồ sơ nhân vật'), findsNWidgets(3));
            expect(tester.takeException(), isNull);
          }
        }
      }
    },
  );
}
