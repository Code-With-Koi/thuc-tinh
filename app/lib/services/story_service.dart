import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/story_model.dart';

class StoryService {
  StoryService({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabaseClient => _client ?? Supabase.instance.client;

  Future<List<StoryModel>> getUnlockedStories() async {
    final response = await _supabaseClient.rpc('get_unlocked_stories');
    final List<dynamic> data = response as List<dynamic>;
    return data
        .map((item) => StoryModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
