import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/quest_model.dart';

class QuestService {
  QuestService({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabaseClient => _client ?? Supabase.instance.client;

  Future<List<QuestModel>> getDailyQuests() async {
    final response = await _supabaseClient.rpc('get_daily_quests');
    final List<dynamic> data = response as List<dynamic>;
    return data
        .map((item) => QuestModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Map<String, dynamic>> completeQuest(
    String userQuestId, {
    required String completionMode,
    String? answerId,
  }) async {
    final response = await _supabaseClient.rpc('complete_quest', params: {
      'p_user_quest_id': userQuestId,
      'p_completion_mode': completionMode,
      'p_answer_id': answerId,
    });
    return Map<String, dynamic>.from(response as Map);
  }
}
