import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/guild_models.dart';

abstract interface class GuildService {
  Future<List<GuildMembership>> listMyGuilds();
  Future<List<GuildJoinRequest>> listMyJoinRequests();
  Future<void> createGuild();
  Future<String> createInvite(String guildId);
  Future<void> requestGuildJoin(String inviteCode);
  Future<List<GuildAdminRequest>> listJoinRequests(String guildId);
  Future<void> reviewJoinRequest(String requestId, {required bool accept});
  Future<List<GuildAdminMember>> listAdminMembers(String guildId);
  Future<void> requestAdminTransfer(String guildId, String targetMembershipId);
  Future<void> acceptAdminTransfer(String guildId);
  Future<GuildOverview> getOverview(String guildId);
  Future<GuildRankingPreference> getMyGuildRankingPreference(String guildId);
  Future<void> setGuildRankingOptIn(String guildId, {required bool optedIn});
  Future<List<GuildRankingEntry>> getMonthlyGuildRanking(String guildId);
  Future<GuildReportReceipt> submitGuildReport(
    String guildId,
    String reasonCode,
  );
  Future<GuildReportReceipt> getMyGuildReportReceipt(String reportId);
  Future<void> leaveGuild(String guildId);
  Future<void> removeMember(
    String guildId,
    String membershipId,
    String reasonCode,
  );
  Future<GuildReportReceipt> submitGuildReport(
    String guildId,
    String reasonCode,
  );
  Future<GuildReportReceipt> getMyGuildReportReceipt(String reportId);
}

class SupabaseGuildService implements GuildService {
  SupabaseGuildService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<List<GuildMembership>> listMyGuilds() async {
    final response = await _client.rpc('list_my_guilds');
    return _jsonList(response)
        .map(GuildMembership.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<GuildJoinRequest>> listMyJoinRequests() async {
    final response = await _client.rpc('list_my_guild_join_requests');
    return _jsonList(response)
        .map(GuildJoinRequest.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> createGuild() async {
    await _client.rpc('create_guild');
  }

  @override
  Future<String> createInvite(String guildId) async {
    final response = await _client.rpc(
      'create_guild_invite',
      params: {'p_guild_id': guildId},
    );
    if (response is! String || response.length != 64) {
      throw const FormatException('Invalid invitation response');
    }
    return response;
  }

  @override
  Future<void> requestGuildJoin(String inviteCode) async {
    await _client.rpc(
      'request_guild_join',
      params: {'p_invite_code': inviteCode},
    );
  }

  @override
  Future<List<GuildAdminRequest>> listJoinRequests(String guildId) async {
    final response = await _client.rpc(
      'list_guild_join_requests',
      params: {'p_guild_id': guildId},
    );
    return _jsonList(response)
        .map(GuildAdminRequest.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> reviewJoinRequest(
    String requestId, {
    required bool accept,
  }) async {
    await _client.rpc(
      'review_guild_join_request',
      params: {
        'p_request_id': requestId,
        'p_decision': accept ? 'accept' : 'decline',
      },
    );
  }

  @override
  Future<List<GuildAdminMember>> listAdminMembers(String guildId) async {
    final response = await _client.rpc(
      'list_guild_admin_members',
      params: {'p_guild_id': guildId},
    );
    return _jsonList(response)
        .map(GuildAdminMember.fromJson)
        .toList(growable: false);
  }

  @override
  Future<void> requestAdminTransfer(
    String guildId,
    String targetMembershipId,
  ) async {
    await _client.rpc(
      'request_guild_admin_transfer',
      params: {
        'p_guild_id': guildId,
        'p_target_membership_id': targetMembershipId,
      },
    );
  }

  @override
  Future<void> acceptAdminTransfer(String guildId) async {
    final accepted = await _client.rpc(
      'accept_guild_admin_transfer',
      params: {'p_guild_id': guildId},
    );
    if (accepted != true) throw StateError('Admin transfer was not accepted.');
  }

  @override
  Future<GuildOverview> getOverview(String guildId) async {
    final response = await _client.rpc(
      'get_guild_overview',
      params: {'p_guild_id': guildId},
    );
    return GuildOverview.fromJson(_jsonMap(response));
  }

  @override
  Future<GuildRankingPreference> getMyGuildRankingPreference(
    String guildId,
  ) async {
    final response = await _client.rpc(
      'get_my_guild_ranking_preference',
      params: {'p_guild_id': guildId},
    );
    return GuildRankingPreference.fromJson(_jsonMap(response));
  }

  @override
  Future<void> setGuildRankingOptIn(
    String guildId, {
    required bool optedIn,
  }) async {
    final response = await _client.rpc(
      'set_guild_ranking_opt_in',
      params: {'p_guild_id': guildId, 'p_enabled': optedIn},
    );
    final result = _jsonMap(response);
    if (result['guild_id'] != guildId || result['opted_in'] != optedIn) {
      throw const FormatException('Invalid ranking preference response');
    }
  }

  @override
  Future<List<GuildRankingEntry>> getMonthlyGuildRanking(String guildId) async {
    final response = await _client.rpc(
      'get_monthly_guild_ranking',
      params: {'p_guild_id': guildId},
    );
    return _jsonList(response)
        .map(GuildRankingEntry.fromJson)
        .toList(growable: false);
  }

  @override
  Future<GuildReportReceipt> submitGuildReport(
    String guildId,
    String reasonCode,
  ) async {
    final response = await _client.rpc(
      'submit_guild_report',
      params: {
        'p_guild_id': guildId,
        'p_reason_code': reasonCode,
        'p_subject_membership_id': null,
      },
    );
    return GuildReportReceipt.fromJson(_jsonMap(response));
  }

  @override
  Future<GuildReportReceipt> getMyGuildReportReceipt(String reportId) async {
    final response = await _client.rpc(
      'get_my_guild_report_receipt',
      params: {'p_report_id': reportId},
    );
    return GuildReportReceipt.fromJson(_jsonMap(response));
  }

  @override
  Future<void> leaveGuild(String guildId) async {
    final left = await _client.rpc(
      'leave_guild',
      params: {'p_guild_id': guildId},
    );
    if (left != true) throw StateError('Guild leave was not completed.');
  }

  @override
  Future<void> removeMember(
    String guildId,
    String membershipId,
    String reasonCode,
  ) async {
    final removed = await _client.rpc(
      'remove_guild_member',
      params: {
        'p_guild_id': guildId,
        'p_membership_id': membershipId,
        'p_reason_code': reasonCode,
      },
    );
    if (removed != true) throw StateError('Member removal was not completed.');
  }

  @override
  Future<GuildReportReceipt> submitGuildReport(
    String guildId,
    String reasonCode,
  ) async {
    final response = await _client.rpc(
      'submit_guild_report',
      params: {
        'p_guild_id': guildId,
        'p_reason_code': reasonCode,
        'p_subject_membership_id': null,
      },
    );
    return GuildReportReceipt.fromJson(_jsonMap(response));
  }

  @override
  Future<GuildReportReceipt> getMyGuildReportReceipt(String reportId) async {
    final response = await _client.rpc(
      'get_my_guild_report_receipt',
      params: {'p_report_id': reportId},
    );
    return GuildReportReceipt.fromJson(_jsonMap(response));
  }
}

GuildJson _jsonMap(Object? value) {
  if (value is! Map) throw const FormatException('Invalid guild response');
  return Map<String, dynamic>.from(value);
}

List<GuildJson> _jsonList(Object? value) {
  if (value is! List) throw const FormatException('Invalid guild list');
  return value.map(_jsonMap).toList(growable: false);
}
