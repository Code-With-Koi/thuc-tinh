import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/story_model.dart';

class StoryService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<StoryModel>> getUnlockedStories() async {
    final response = await _client.rpc('get_unlocked_stories');
    final List<dynamic> data = response as List<dynamic>;
    return data
        .map((item) => StoryModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
