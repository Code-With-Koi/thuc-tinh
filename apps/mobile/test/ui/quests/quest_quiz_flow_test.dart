import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:thuc_tinh/models/profile_model.dart';
import 'package:thuc_tinh/models/quest_model.dart';
import 'package:thuc_tinh/screens/quests_screen.dart';
import 'package:thuc_tinh/screens/status_screen.dart';
import 'package:thuc_tinh/services/quest_service.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';

class _FakeQuestService extends QuestService {
  _FakeQuestService(
    this.quests, {
    this.loadingCompleter,
    this.failFirstLoad = false,
    this.failCompletion = false,
    this.completionResult,
  });

  final List<QuestModel> quests;
  final Completer<List<QuestModel>>? loadingCompleter;
  final bool failFirstLoad;
  final bool failCompletion;
  final Map<String, dynamic>? completionResult;
  int _loadCount = 0;
  String? completedQuestId;
  String? completionMode;
  String? answerId;

  @override
  Future<List<QuestModel>> getDailyQuests() async {
    _loadCount++;
    if (_loadCount == 1 && loadingCompleter != null) {
      return loadingCompleter!.future;
    }
    if (_loadCount == 1 && failFirstLoad) {
      throw StateError('Mất kết nối');
    }
    return quests;
  }

  @override
  Future<Map<String, dynamic>> completeQuest(
    String userQuestId, {
    required String completionMode,
    String? answerId,
  }) async {
    completedQuestId = userQuestId;
    this.completionMode = completionMode;
    this.answerId = answerId;
    if (failCompletion) throw StateError('Đáp án không hợp lệ');
    return completionResult ??
        {
          'xp_awarded': 15,
          'level': 1,
          'xp': 15,
          'stat': 'int',
          'new_stat_value': 2,
        };
  }
}

QuestModel _selfQuest() {
  return QuestModel(
    userQuestId: 'uq-self-1',
    questId: 'q-self',
    title: 'Hoàn thành một việc nhỏ',
    stat: 'str',
    minutes: 5,
    verifyType: 'self',
    xpReward: 10,
    xpAwarded: 0,
    day: '2026-12-23',
  );
}

ProfileModel _profile({int level = 1, int xp = 95, int str = 1}) {
  return ProfileModel(
    id: 'profile-1',
    userId: 'user-1',
    nickname: 'Người chơi',
    characterClass: 'warrior',
    level: level,
    xp: xp,
    str: str,
    intStat: 1,
    fin: 1,
  );
}

QuestModel _quizQuest() {
  return QuestModel(
    userQuestId: 'uq-quiz-1',
    questId: 'q22',
    title: 'Giải câu đố logic',
    stat: 'int',
    minutes: 5,
    verifyType: 'quiz',
    xpReward: 15,
    xpAwarded: 0,
    day: '2026-12-23',
    quizQuestion: 'Nếu A lớn hơn B và B lớn hơn C, điều gì đúng?',
    quizOptions: const [
      QuestQuizOption(id: 'a', text: 'A nhỏ hơn C.'),
      QuestQuizOption(id: 'b', text: 'A lớn hơn C.'),
      QuestQuizOption(id: 'c', text: 'A bằng C.'),
      QuestQuizOption(id: 'd', text: 'Không thể so sánh A và C.'),
    ],
  );
}

Widget _app(
  QuestService service, {
  double textScale = 1.0,
  bool darkTheme = false,
}) {
  final theme = darkTheme ? AppTheme.dark : AppTheme.light;
  return MaterialApp(
    theme: theme,
    builder: (context, child) => FBasicTheme(
      data: darkTheme ? AppTheme.foruiDark : AppTheme.foruiLight,
      child: textScale != 1.0
          ? MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            )
          : child!,
    ),
    home: QuestsScreen(questService: service),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized()
      .platformDispatcher
      .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
    disableAnimations: true,
  );

  testWidgets('quest screen shows loading then loaded content', (tester) async {
    final completer = Completer<List<QuestModel>>();
    final service = _FakeQuestService([
      _quizQuest(),
    ], loadingCompleter: completer);

    await tester.pumpWidget(_app(service));
    expect(find.text('Đang tải nhiệm vụ'), findsOneWidget);

    completer.complete([_quizQuest()]);
    await tester.pumpAndSettle();
    expect(find.text('Giải câu đố logic'), findsOneWidget);
    expect(find.byKey(const ValueKey('system-artwork-quest')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large-text quest hero keeps copy separate from HUD artwork', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _FakeQuestService([_quizQuest()]);

    await tester.pumpWidget(_app(service, textScale: 1.8, darkTheme: true));
    await tester.pumpAndSettle();

    final description = find.text('Hoàn thành theo nhịp phù hợp với bạn.');
    final artworkRegion = find.byKey(
      const ValueKey('system-artwork-quest-visual-region'),
    );
    expect(description, findsOneWidget);
    expect(artworkRegion, findsOneWidget);
    expect(
      tester.getRect(description).overlaps(tester.getRect(artworkRegion)),
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('load error offers retry and then displays quests', (
    tester,
  ) async {
    final service = _FakeQuestService([_quizQuest()], failFirstLoad: true);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    expect(find.text('Không thể tải nhiệm vụ'), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Giải câu đố logic'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('level up announces the newly unlocked story segment', (
    tester,
  ) async {
    final service = _FakeQuestService(
      [_selfQuest()],
      completionResult: {
        'xp_awarded': 10,
        'level': 2,
        'xp': 5,
        'stat': 'str',
        'new_stat_value': 2,
      },
    );

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoàn thành nhiệm vụ'));
    await tester.pumpAndSettle();

    expect(find.text('Lên cấp 2!'), findsOneWidget);
    expect(find.text('Nhận được: +10 XP'), findsOneWidget);
    expect(find.text('Chỉ số STR tăng lên: 2'), findsOneWidget);
    expect(find.textContaining('Phân đoạn 2'), findsOneWidget);
    expect(find.text('Cấp 2 · 5 / 100 XP'), findsOneWidget);
    expect(find.textContaining('Tính năng đã mở khóa'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('status reloads server profile after returning from quests', (
    tester,
  ) async {
    final service = _FakeQuestService(
      [_selfQuest()],
      completionResult: {
        'xp_awarded': 10,
        'level': 2,
        'xp': 5,
        'stat': 'str',
        'new_stat_value': 2,
      },
    );
    var profileFetches = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) =>
            FBasicTheme(data: AppTheme.foruiLight, child: child!),
        home: StatusScreen(
          profile: _profile(),
          questService: service,
          profileLoader: () async {
            profileFetches++;
            return _profile(level: 2, xp: 5, str: 2);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cấp 1'), findsOneWidget);

    await tester.tap(find.text('Nhiệm vụ hôm nay'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoàn thành nhiệm vụ'));
    await tester.pumpAndSettle();
    expect(find.text('Lên cấp 2!'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(profileFetches, 1);
    expect(find.text('Cấp 2'), findsOneWidget);
    expect(find.text('5 / 100 XP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'quiz answer is submitted with quiz mode on a narrow large-text layout',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = _FakeQuestService([_quizQuest()]);

      await tester.pumpWidget(_app(service, textScale: 1.5));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Trả lời câu hỏi'));
      await tester.tap(find.text('Trả lời câu hỏi'));
      await tester.pumpAndSettle();

      expect(
        find.text('Nếu A lớn hơn B và B lớn hơn C, điều gì đúng?'),
        findsOneWidget,
      );
      final submitButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Gửi đáp án'),
      );
      expect(submitButton.onPressed, isNull);

      await tester.ensureVisible(find.text('A lớn hơn C.'));
      await tester.tap(find.text('A lớn hơn C.'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gửi đáp án'));
      await tester.pumpAndSettle();

      expect(service.completedQuestId, 'uq-quiz-1');
      expect(service.completionMode, 'quiz');
      expect(service.answerId, 'b');
      expect(find.text('Nhiệm vụ hoàn thành'), findsOneWidget);
      expect(find.text('Nhận được: +15 XP'), findsOneWidget);
      expect(find.text('Chỉ số INT tăng lên: 2'), findsOneWidget);
      expect(find.text('Cấp 1 · 15 / 100 XP'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('server rejection leaves the quiz retryable', (tester) async {
    final service = _FakeQuestService([_quizQuest()], failCompletion: true);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trả lời câu hỏi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A nhỏ hơn C.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi đáp án'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Đáp án không hợp lệ'), findsOneWidget);
    expect(find.text('Trả lời câu hỏi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
