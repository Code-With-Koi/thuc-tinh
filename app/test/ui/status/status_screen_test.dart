import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:thuc_tinh/models/profile_model.dart';
import 'package:thuc_tinh/screens/status_screen.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';
import 'package:thuc_tinh/ui/core/widgets/app_primary_button.dart';

ProfileModel _profile() {
  return ProfileModel(
    id: 'profile-status-test',
    userId: 'user-status-test',
    nickname: 'Minh Anh',
    characterClass: 'scholar',
    level: 4,
    xp: 37,
    str: 3,
    intStat: 7,
    fin: 5,
  );
}

Widget _app(Widget home, {bool largeText = false}) {
  return MaterialApp(
    theme: AppTheme.light,
    builder: (context, child) => FBasicTheme(
      data: AppTheme.foruiLight,
      child: largeText
          ? MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.8)),
              child: child!,
            )
          : child!,
    ),
    home: home,
  );
}

void main() {
  testWidgets('renders character profile, XP progress and all three stats', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(StatusScreen(profile: _profile()), largeText: true),
    );

    expect(find.text('Trạng thái nhân vật'), findsOneWidget);
    expect(find.text('Minh Anh'), findsOneWidget);
    expect(find.text('Học giả · Cấp 4'), findsOneWidget);
    expect(find.text('37 / 100 XP'), findsOneWidget);
    expect(find.text('Chỉ số hiện tại'), findsOneWidget);
    expect(find.text('STR'), findsOneWidget);
    expect(find.text('Thể lực'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('INT'), findsOneWidget);
    expect(find.text('Trí tuệ'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('FIN'), findsOneWidget);
    expect(find.text('Tài chính'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('Nhiệm vụ hôm nay'), findsOneWidget);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Xóa tài khoản'), findsNothing);
    expect(
      tester.widget<AppPrimaryButton>(find.byType(AppPrimaryButton)).onPressed,
      isNotNull,
    );

    final progress = tester.widget<Semantics>(
      find.bySemanticsLabel('Tiến trình kinh nghiệm'),
    );
    expect(progress.properties.value, '37 trên 100 XP');
    expect(tester.takeException(), isNull);
  });
}
