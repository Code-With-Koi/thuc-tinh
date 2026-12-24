class StoryModel {
  final int segment;
  final int requiredLevel;
  final String title;
  final bool unlocked;
  final String intro;
  final String? body;

  StoryModel({
    required this.segment,
    required this.requiredLevel,
    required this.title,
    required this.unlocked,
    required this.intro,
    this.body,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      segment: json['segment'] as int,
      requiredLevel: json['required_level'] as int,
      title: json['title'] as String,
      unlocked: json['unlocked'] as bool,
      intro: json['intro'] as String,
      body: json['body'] as String?,
    );
  }
}
