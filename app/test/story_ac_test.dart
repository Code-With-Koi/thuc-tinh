import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:thuc_tinh/models/story_model.dart';
import 'package:thuc_tinh/screens/stories_screen.dart';
import 'package:thuc_tinh/services/story_service.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';

class _FakeStoryService extends StoryService {
  _FakeStoryService(this.stories);

  final List<StoryModel> stories;

  @override
  Future<List<StoryModel>> getUnlockedStories() async => stories;
}

StoryModel _story({
  required int segment,
  required bool unlocked,
  String? body,
}) {
  return StoryModel(
    segment: segment,
    requiredLevel: segment,
    title: 'Phân đoạn $segment',
    unlocked: unlocked,
    intro: 'Lời mở đầu $segment',
    body: body,
  );
}

void main() {
  group('Feature 003 story acceptance tests', () {
    test('maps unlocked and locked story payloads', () {
      final unlocked = StoryModel.fromJson({
        'segment': 1,
        'required_level': 1,
        'title': 'Phân đoạn 1',
        'unlocked': true,
        'intro': 'Lời mở đầu chiến binh',
        'body': 'Nội dung đã mở',
      });
      final locked = StoryModel.fromJson({
        'segment': 2,
        'required_level': 2,
        'title': 'Phân đoạn 2',
        'unlocked': false,
        'intro': 'Lời mở đầu chiến binh',
        'body': null,
      });

      expect(unlocked.unlocked, isTrue);
      expect(unlocked.body, 'Nội dung đã mở');
      expect(locked.unlocked, isFalse);
      expect(locked.body, isNull);
    });

    testWidgets('AC1-AC3: opens earned stories and keeps locked body hidden', (
      tester,
    ) async {
      final service = _FakeStoryService([
        _story(segment: 1, unlocked: true, body: 'Nội dung đã mở'),
        _story(segment: 2, unlocked: false),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) =>
              FBasicTheme(data: AppTheme.foruiLight, child: child!),
          home: StoriesScreen(storyService: service),
        ),
      );
      await tester.pump();

      expect(find.text('Phân đoạn 1'), findsOneWidget);
      expect(find.text('Phân đoạn 2'), findsOneWidget);
      expect(find.text('Mở khóa ở cấp 2'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('system-artwork-archive')),
        findsOneWidget,
      );

      final lockedTile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Phân đoạn 2'),
          matching: find.byType(ListTile),
        ),
      );
      expect(lockedTile.onTap, isNull);

      await tester.tap(find.text('Phân đoạn 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Nội dung đã mở'), findsOneWidget);

      await tester.tap(find.byTooltip('Đóng truyện'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Phân đoạn 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Nội dung đã mở'), findsOneWidget);
    });

    testWidgets('keeps the archive heading clear of its HUD illustration', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) =>
              FBasicTheme(data: AppTheme.foruiLight, child: child!),
          home: StoriesScreen(
            storyService: _FakeStoryService([
              _story(segment: 1, unlocked: true),
            ]),
          ),
        ),
      );
      await tester.pump();

      final artworkRect = tester.getRect(
        find.byKey(const ValueKey('system-artwork-archive')),
      );
      final headingRect = tester.getRect(
        find.text('Các phân đoạn đã ghi nhận'),
      );

      expect(
        headingRect.right - artworkRect.left,
        lessThanOrEqualTo(artworkRect.width * 0.62),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
