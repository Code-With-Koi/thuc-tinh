import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile_model.dart';

class AuthAndProfileService {
  AuthAndProfileService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;
  bool get hasSession => _client.auth.currentSession != null;

  Future<bool> hasCurrentAgeAttestation() async {
    final response = await _client.rpc('has_current_age_attestation');
    return response == true;
  }

  Future<void> attestAge16Plus() async {
    final response = await _client.rpc('attest_age_16_plus');
    if (response != true) {
      throw StateError('Age attestation was not recorded.');
    }
  }

  Future<void> sendOtpEmail(String email) async {
    await _client.auth.signInWithOtp(
      email: email,
      emailRedirectTo: null,
    );
  }

  Future<void> verifyOtp({
    required String email,
    required String token,
  }) async {
    await _client.auth.verifyOTP(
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
