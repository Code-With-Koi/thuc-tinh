import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Map<String, dynamic>> quests;

  setUpAll(() {
    final catalog = jsonDecode(
      File('../../content/quests.json').readAsStringSync(),
    ) as List<dynamic>;
    quests = catalog
        .map((quest) => Map<String, dynamic>.from(quest as Map))
        .toList();
  });

  test('catalog has 60 unique quests and only the unapproved q14 is sensor',
      () {
    final ids = quests.map((quest) => quest['id'] as String).toSet();
    expect(quests, hasLength(60));
    expect(ids, hasLength(60));

    final sensorQuests =
        quests.where((quest) => quest['verify_type'] == 'sensor').toList();
    expect(sensorQuests.map((quest) => quest['id']), ['q14']);
    expect(sensorQuests.single['approved'], isFalse);
  });

  test('every quest matches the approved field and reward constraints', () {
    const stats = {'str', 'int', 'fin'};
    const durations = {5, 15, 30};
    const xpRewards = {'self': 10, 'quiz': 15, 'sensor': 20};

    for (final quest in quests) {
      final id = quest['id'] as String;
      final verifyType = quest['verify_type'] as String;

      expect(quest['title'], isA<String>(), reason: id);
      expect((quest['title'] as String).trim(), isNotEmpty, reason: id);
      expect(stats, contains(quest['stat']), reason: id);
      expect(durations, contains(quest['minutes']), reason: id);
      expect(xpRewards, contains(verifyType), reason: id);
      expect(quest['xp_reward'], xpRewards[verifyType], reason: id);

      if (verifyType == 'sensor') {
        expect(quest['approved'], isFalse, reason: id);
      } else {
        expect(quest.containsKey('quiz'), verifyType == 'quiz', reason: id);
      }
    }
  });

  test('unsupported sensor activities become self-reported for 10 XP', () {
    const questIds = ['q2', 'q4', 'q8', 'q10', 'q16', 'q20'];
    final byId = {for (final quest in quests) quest['id']: quest};

    for (final id in questIds) {
      expect(byId[id]?['verify_type'], 'self', reason: id);
      expect(byId[id]?['xp_reward'], 10, reason: id);
    }
  });

  test('each quiz has four unique options and one matching answer id', () {
    final quizQuests =
        quests.where((quest) => quest['verify_type'] == 'quiz').toList();
    expect(quizQuests, hasLength(15));

    final waterQuiz = quizQuests.singleWhere((quest) => quest['id'] == 'q7');
    expect(waterQuiz['title'], 'Trả lời quiz: Nhu cầu nước của cơ thể');

    for (final quest in quizQuests) {
      final quiz = Map<String, dynamic>.from(quest['quiz'] as Map);
      final options = (quiz['options'] as List<dynamic>)
          .map((option) => Map<String, dynamic>.from(option as Map))
          .toList();
      final optionIds = options.map((option) => option['id'] as String).toSet();

      expect(quiz['question'], isA<String>(), reason: quest['id'] as String);
      expect(options, hasLength(4), reason: quest['id'] as String);
      expect(optionIds, hasLength(4), reason: quest['id'] as String);
      expect(
        optionIds,
        contains(quiz['correct_option_id']),
        reason: quest['id'] as String,
      );
    }
  });
}
