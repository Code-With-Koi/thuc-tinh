import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuc_tinh/models/quest_model.dart';
import 'package:thuc_tinh/screens/quests_screen.dart';
import 'package:thuc_tinh/services/quest_service.dart';
import 'package:thuc_tinh/ui/core/theme/app_theme.dart';

class _FakeQuestService extends QuestService {
  _FakeQuestService(
    this.quests, {
    this.loadingCompleter,
    this.failFirstLoad = false,
    this.failCompletion = false,
  });

  final List<QuestModel> quests;
  final Completer<List<QuestModel>>? loadingCompleter;
  final bool failFirstLoad;
  final bool failCompletion;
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
    return {
      'xp_awarded': 15,
      'level': 1,
      'xp': 15,
      'stat': 'int',
      'new_stat_value': 2,
    };
  }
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

Widget _app(QuestService service, {bool largeText = false}) {
  return MaterialApp(
    theme: AppTheme.light,
    builder: (context, child) => largeText
        ? MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.5),
            ),
            child: child!,
          )
        : child!,
    home: QuestsScreen(questService: service),
  );
}

void main() {
  testWidgets('quest screen shows loading then loaded content', (tester) async {
    final completer = Completer<List<QuestModel>>();
    final service = _FakeQuestService(
      [_quizQuest()],
      loadingCompleter: completer,
    );

    await tester.pumpWidget(_app(service));
    expect(find.text('Đang tải nhiệm vụ'), findsOneWidget);

    completer.complete([_quizQuest()]);
    await tester.pumpAndSettle();
    expect(find.text('Giải câu đố logic'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('load error offers retry and then displays quests',
      (tester) async {
    final service = _FakeQuestService([_quizQuest()], failFirstLoad: true);

    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();
    expect(find.text('Không thể tải nhiệm vụ'), findsOneWidget);

    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Giải câu đố logic'), findsOneWidget);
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

    await tester.pumpWidget(_app(service, largeText: true));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Trả lời câu hỏi'));
    await tester.tap(find.text('Trả lời câu hỏi'));
    await tester.pumpAndSettle();

    expect(find.text('Nếu A lớn hơn B và B lớn hơn C, điều gì đúng?'),
        findsOneWidget);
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
    expect(tester.takeException(), isNull);
  });

  testWidgets('server rejection leaves the quiz retryable', (tester) async {
    final service = _FakeQuestService(
      [_quizQuest()],
      failCompletion: true,
    );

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
