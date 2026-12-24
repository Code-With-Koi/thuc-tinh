class ProfileModel {
  final String id;
  final String userId;
  final String nickname;
  final String characterClass; // 'warrior', 'scholar', 'merchant'
  final int level;
  final int xp;
  final int str;
  final int intStat;
  final int fin;
  final bool ageVerified;
  final String? surveyGoal;
  final int? surveyFreeMinutes;
  final String? surveyActivityLevel;

  ProfileModel({
    required this.id,
    required this.userId,
    required this.nickname,
    required this.characterClass,
    required this.level,
    required this.xp,
    required this.str,
    required this.intStat,
    required this.fin,
    required this.ageVerified,
    this.surveyGoal,
    this.surveyFreeMinutes,
    this.surveyActivityLevel,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      nickname: json['nickname'] as String? ?? 'Thợ săn',
      characterClass: json['class'] as String? ?? 'warrior',
      level: json['level'] as int? ?? 1,
      xp: json['xp'] as int? ?? 0,
      str: json['str'] as int? ?? 1,
      intStat: json['int'] as int? ?? 1,
      fin: json['fin'] as int? ?? 1,
      ageVerified: json['age_verified'] as bool? ?? true,
      surveyGoal: json['survey_goal'] as String?,
      surveyFreeMinutes: json['survey_free_minutes'] as int?,
      surveyActivityLevel: json['survey_activity_level'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'nickname': nickname,
      'class': characterClass,
      'level': level,
      'xp': xp,
      'str': str,
      'int': intStat,
      'fin': fin,
      'age_verified': ageVerified,
      'survey_goal': surveyGoal,
      'survey_free_minutes': surveyFreeMinutes,
      'survey_activity_level': surveyActivityLevel,
    };
  }

  String get classNameVietnamese {
    switch (characterClass) {
      case 'warrior':
        return 'Chiến binh';
      case 'scholar':
        return 'Học giả';
      case 'merchant':
        return 'Thương nhân';
      default:
        return 'Tân thủ';
    }
  }
}
