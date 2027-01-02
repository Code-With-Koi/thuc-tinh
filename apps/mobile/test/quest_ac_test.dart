import 'package:flutter_test/flutter_test.dart';
import 'package:thuc_tinh/models/quest_model.dart';

void main() {
  group('Feature 002 quest model', () {
    test('maps a pending server assignment', () {
      final quest = QuestModel.fromJson({
        'user_quest_id': 'uq-1',
        'quest_id': 'q-1',
        'title': 'Hít đất 20 cái',
        'stat': 'str',
        'minutes': 5,
        'verify_type': 'self',
        'xp_reward': 10,
        'completed_at': null,
        'xp_awarded': 0,
        'day': '2026-04-21',
      });

      expect(quest.isCompleted, isFalse);
      expect(quest.statLabel, equals('STR (Thể lực)'));
      expect(quest.xpAwarded, 0);
    });

    test('maps completion state and XP returned by the server', () {
      final quest = QuestModel.fromJson({
        'user_quest_id': 'uq-2',
        'quest_id': 'q-2',
        'title': 'Đọc 10 trang sách',
        'stat': 'int',
        'minutes': 15,
        'verify_type': 'self',
        'xp_reward': 10,
        'completed_at': '2026-04-21T08:30:00Z',
        'xp_awarded': 10,
        'day': '2026-04-21',
      });

      expect(quest.isCompleted, isTrue);
      expect(quest.xpAwarded, 10);
      expect(quest.statLabel, equals('INT (Trí tuệ)'));
    });
  });
}
