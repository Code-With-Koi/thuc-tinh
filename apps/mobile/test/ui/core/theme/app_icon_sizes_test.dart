import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/theme/app_tokens.dart';
import 'package:thuc_tinh/ui/core/utils/app_icons.dart';
import 'package:thuc_tinh/ui/core/widgets/system_artwork.dart';

void main() {
  testWidgets('shared icon sizes remain consistent across themes and widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      expect(theme.iconTheme.size, AppTokens.iconStandard);

      for (final (width, expectedSize) in [
        (320.0, AppTokens.iconStandard),
        (640.0, AppTokens.iconFeature),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: width,
                  child: const SystemArtwork(
                    kind: SystemArtworkKind.character,
                    icon: AppIcons.person,
                    eyebrow: 'HỒ SƠ / NHÂN VẬT',
                    title: 'Nhân vật',
                    detail: 'Cấp 1',
                  ),
                ),
              ),
            ),
          ),
        );

        final artwork = find.byKey(const ValueKey('system-artwork-character'));
        final icon = tester.widget<Icon>(
          find.descendant(of: artwork, matching: find.byType(Icon)),
        );
        expect(icon.size, expectedSize);
        expect(tester.takeException(), isNull);
      }
    }
  });
}
