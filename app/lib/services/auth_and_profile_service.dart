import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile_model.dart';

class AuthAndProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;

  Future<void> sendOtpEmail(String email) async {
    await _client.auth.signInWithOtp(
      email: email,
      emailRedirectTo: null,
    );
  }

  Future<AuthResponse> verifyOtp({
    required String email,
    required String token,
  }) async {
    return await _client.auth.verifyOTP(
      type: OtpType.email,
      token: token,
      email: email,
    );
  }

  Future<ProfileModel?> fetchMyProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final response = await _client
        .from('profiles')
        .select()
        .eq('user_id', user.id)
        .maybeSingle();

    if (response == null) return null;
    return ProfileModel.fromJson(response);
  }

  Future<ProfileModel> createInitialProfile({
    required String nickname,
    required String characterClass,
    String? goal,
    int? freeMinutes,
    String? activityLevel,
  }) async {
    final response = await _client.rpc('create_initial_profile', params: {
      'p_nickname': nickname,
      'p_class': characterClass,
      'p_goal': goal,
      'p_free_minutes': freeMinutes,
      'p_activity_level': activityLevel,
    });

    return ProfileModel.fromJson(Map<String, dynamic>.from(response));
  }

  Future<bool> deleteUserAccount() async {
    final result = await _client.rpc('delete_user_account');
    await _client.auth.signOut();
    return result as bool? ?? true;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
