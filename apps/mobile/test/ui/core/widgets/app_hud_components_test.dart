import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/utils/app_icons.dart';
import 'package:thuc_tinh/ui/core/utils/character_class_icons.dart';
import 'package:thuc_tinh/ui/core/widgets/app_brand_mark.dart';
import 'package:thuc_tinh/ui/core/widgets/app_card.dart';
import 'package:thuc_tinh/ui/core/widgets/app_loading_view.dart';
import 'package:thuc_tinh/ui/core/widgets/app_section_header.dart';
import 'package:thuc_tinh/ui/core/widgets/app_system_title.dart';

void main() {
  test('character class icons use the shared Phosphor icon mapping', () {
    expect(CharacterClassIcons.forClass('warrior'), AppIcons.shield);
    expect(CharacterClassIcons.forClass('scholar'), AppIcons.books);
    expect(CharacterClassIcons.forClass('merchant'), AppIcons.wallet);
    expect(CharacterClassIcons.forClass('unknown'), AppIcons.person);
  });

  testWidgets('loading state is announced as a live region', (tester) async {
    final semantics = tester.ensureSemantics();
    const label = 'Đang tải tiến trình nhân vật';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) =>
            FBasicTheme(data: AppTheme.foruiLight, child: child!),
        home: const Scaffold(body: AppLoadingView(label: label)),
      ),
    );

    final liveRegion = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == label &&
          widget.properties.liveRegion == true,
    );
    expect(liveRegion, findsOneWidget);
    expect(find.byType(AppBrandMark), findsOneWidget);
    expect(
      tester
          .getSemantics(liveRegion)
          .getSemanticsData()
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    semantics.dispose();
  });

  testWidgets(
    'HUD components fit both themes, compact and wide layouts, and large text',
    (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final width in [320.0, 900.0]) {
        tester.view.physicalSize = Size(width, 640);
        for (final theme in [AppTheme.light, AppTheme.dark]) {
          for (final textScale in [1.0, 1.8]) {
            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                builder: (context, child) => FBasicTheme(
                  data: theme.brightness == Brightness.dark
                      ? AppTheme.foruiDark
                      : AppTheme.foruiLight,
                  child: MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.linear(textScale)),
                    child: child!,
                  ),
                ),
                home: Scaffold(
                  appBar: AppBar(
                    title: const AppSystemTitle(
                      eyebrow: 'HỆ THỐNG / TRẠNG THÁI',
                      title: 'Trạng thái nhân vật',
                    ),
                  ),
                  body: SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          AppCard(
                            hudFrame: true,
                            child: AppSectionHeader(
                              eyebrow: 'TIẾN TRÌNH / NHÂN VẬT',
                              title: 'Dữ liệu tiến trình hiện tại',
                              description:
                                  'Các thay đổi được xác nhận bởi Hệ thống.',
                              trailing: const Icon(AppIcons.shield),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const SizedBox(
                            height: 400,
                            child: AppLoadingView(
                              label: 'Đang tải tiến trình nhân vật',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();

            expect(find.byType(FCard), findsNWidgets(2));
            expect(find.byType(AppSystemTitle), findsOneWidget);
            expect(find.byType(AppBrandMark), findsNWidgets(2));
            expect(find.text('Trạng thái nhân vật'), findsOneWidget);
            expect(find.text('Đang tải tiến trình nhân vật'), findsOneWidget);
            expect(
              tester
                  .getSemantics(find.byType(AppSystemTitle))
                  .getSemanticsData()
                  .flagsCollection
                  .isHeader,
              isTrue,
            );
            expect(tester.takeException(), isNull);
          }
        }
      }
      tester.view.resetPhysicalSize();
      semantics.dispose();
    },
  );
}
