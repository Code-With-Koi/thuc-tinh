import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/widgets/app_card.dart';
import 'package:thuc_tinh/ui/core/widgets/app_section_header.dart';
import 'package:thuc_tinh/ui/core/widgets/app_system_title.dart';

void main() {
  testWidgets('HUD panel and headers fit compact screens and large text',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      for (final textScale in [1.0, 1.8]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(320, 640),
                textScaler: TextScaler.linear(textScale),
              ),
              child: Scaffold(
                appBar: AppBar(
                  title: const AppSystemTitle(
                    eyebrow: 'HỆ THỐNG / TRẠNG THÁI',
                    title: 'Trạng thái nhân vật',
                  ),
                ),
                body: const SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: AppCard(
                    hudFrame: true,
                    child: AppSectionHeader(
                      eyebrow: 'TIẾN TRÌNH / NHÂN VẬT',
                      title: 'Dữ liệu tiến trình hiện tại',
                      description: 'Các thay đổi được xác nhận bởi Hệ thống.',
                      trailing: Icon(Icons.shield_outlined),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(AppCard), findsOneWidget);
        expect(find.byType(AppSystemTitle), findsOneWidget);
        expect(find.text('Trạng thái nhân vật'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AppCard),
            matching: find.byType(CustomPaint),
          ),
          findsWidgets,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });
}
