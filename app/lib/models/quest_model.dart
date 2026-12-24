class QuestQuizOption {
  const QuestQuizOption({required this.id, required this.text});

  final String id;
  final String text;

  factory QuestQuizOption.fromJson(Map<String, dynamic> json) {
    return QuestQuizOption(
      id: json['id'] as String,
      text: json['text'] as String,
    );
  }
}

class QuestModel {
  final String userQuestId;
  final String questId;
  final String title;
  final String stat; // 'str', 'int', 'fin'
  final int minutes;
  final String verifyType; // 'self', 'quiz', 'sensor'
  final int xpReward;
  final String? completedAt;
  final int xpAwarded;
  final String day;
  final String? quizQuestion;
  final List<QuestQuizOption> quizOptions;

  QuestModel({
    required this.userQuestId,
    required this.questId,
    required this.title,
    required this.stat,
    required this.minutes,
    required this.verifyType,
    required this.xpReward,
    this.completedAt,
    required this.xpAwarded,
    required this.day,
    this.quizQuestion,
    this.quizOptions = const [],
  });

  factory QuestModel.fromJson(Map<String, dynamic> json) {
    return QuestModel(
      userQuestId: json['user_quest_id'] as String,
      questId: json['quest_id'] as String,
      title: json['title'] as String,
      stat: json['stat'] as String,
      minutes: json['minutes'] as int,
      verifyType: json['verify_type'] as String,
      xpReward: json['xp_reward'] as int,
      completedAt: json['completed_at'] as String?,
      xpAwarded: json['xp_awarded'] as int? ?? 0,
      day: json['day'] as String,
      quizQuestion: json['quiz_question'] as String?,
      quizOptions: (json['quiz_options'] as List<dynamic>?)
              ?.map(
                (option) => QuestQuizOption.fromJson(
                  Map<String, dynamic>.from(option as Map),
                ),
              )
              .toList() ??
          const [],
    );
  }

  bool get isCompleted => completedAt != null;

  bool get hasQuizContent =>
      quizQuestion?.trim().isNotEmpty == true && quizOptions.length == 4;

  String get statLabel {
    switch (stat) {
      case 'str':
        return 'STR (Thể lực)';
      case 'int':
        return 'INT (Trí tuệ)';
      case 'fin':
        return 'FIN (Tài chính)';
      default:
        return stat.toUpperCase();
    }
  }
}
