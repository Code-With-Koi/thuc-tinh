typedef GuildJson = Map<String, dynamic>;

String _requiredString(GuildJson json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('Missing guild field: $key');
  }
  return value;
}

DateTime _requiredDateTime(GuildJson json, String key) {
  final rawValue = _requiredString(json, key);
  final dateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(rawValue);
  if (dateOnly != null) {
    return DateTime.utc(
      int.parse(dateOnly[1]!),
      int.parse(dateOnly[2]!),
      int.parse(dateOnly[3]!),
    );
  }
  final value = DateTime.tryParse(rawValue);
  if (value == null) throw FormatException('Invalid guild date: $key');
  return value.toUtc();
}

DateTime? _optionalDateTime(GuildJson json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String) throw FormatException('Invalid guild date: $key');
  return DateTime.tryParse(value)?.toUtc();
}

GuildJson _asGuildJson(Object? value) {
  if (value is! Map) throw const FormatException('Invalid guild response');
  return Map<String, dynamic>.from(value);
}

List<GuildJson> _asGuildJsonList(Object? value) {
  if (value is! List) throw const FormatException('Invalid guild list');
  return value.map(_asGuildJson).toList(growable: false);
}

class PendingAdminTransfer {
  const PendingAdminTransfer({
    required this.requestId,
    required this.fromNickname,
  });

  final String requestId;
  final String fromNickname;

  factory PendingAdminTransfer.fromJson(GuildJson json) {
    return PendingAdminTransfer(
      requestId: _requiredString(json, 'request_id'),
      fromNickname: _requiredString(json, 'from_nickname'),
    );
  }
}

class GuildMembership {
  const GuildMembership({
    required this.guildId,
    required this.membershipId,
    required this.nickname,
    required this.role,
    required this.status,
    required this.joinedAt,
    this.pendingAdminTransfer,
  });

  final String guildId;
  final String membershipId;
  final String nickname;
  final String role;
  final String status;
  final DateTime joinedAt;
  final PendingAdminTransfer? pendingAdminTransfer;

  bool get isAdmin => role == 'admin';

  factory GuildMembership.fromJson(GuildJson json) {
    final transfer = json['pending_admin_transfer'];
    return GuildMembership(
      guildId: _requiredString(json, 'guild_id'),
      membershipId: _requiredString(json, 'membership_id'),
      nickname: _requiredString(json, 'nickname'),
      role: _requiredString(json, 'role'),
      status: _requiredString(json, 'status'),
      joinedAt: _requiredDateTime(json, 'joined_at'),
      pendingAdminTransfer: transfer == null
          ? null
          : PendingAdminTransfer.fromJson(_asGuildJson(transfer)),
    );
  }
}

class GuildJoinRequest {
  const GuildJoinRequest({
    required this.requestId,
    required this.status,
    required this.requestedAt,
    this.reviewedAt,
  });

  final String requestId;
  final String status;
  final DateTime requestedAt;
  final DateTime? reviewedAt;

  factory GuildJoinRequest.fromJson(GuildJson json) {
    return GuildJoinRequest(
      requestId: _requiredString(json, 'request_id'),
      status: _requiredString(json, 'status'),
      requestedAt: _requiredDateTime(json, 'requested_at'),
      reviewedAt: _optionalDateTime(json, 'reviewed_at'),
    );
  }
}

class GuildAdminRequest {
  const GuildAdminRequest({required this.requestId, required this.requestedAt});

  final String requestId;
  final DateTime requestedAt;

  factory GuildAdminRequest.fromJson(GuildJson json) {
    return GuildAdminRequest(
      requestId: _requiredString(json, 'request_id'),
      requestedAt: _requiredDateTime(json, 'requested_at'),
    );
  }
}

class GuildAdminMember {
  const GuildAdminMember({required this.membershipId, required this.nickname});

  final String membershipId;
  final String nickname;

  factory GuildAdminMember.fromJson(GuildJson json) {
    return GuildAdminMember(
      membershipId: _requiredString(json, 'membership_id'),
      nickname: _requiredString(json, 'nickname'),
    );
  }
}

class GuildGoalProgress {
  const GuildGoalProgress({
    required this.questId,
    required this.title,
    required this.completionCount,
  });

  final String questId;
  final String title;
  final int completionCount;

  factory GuildGoalProgress.fromJson(GuildJson json) {
    final count = json['completion_count'];
    if (count is! num) throw const FormatException('Invalid completion count');
    return GuildGoalProgress(
      questId: _requiredString(json, 'quest_id'),
      title: _requiredString(json, 'title'),
      completionCount: count.toInt(),
    );
  }
}

class GuildOverview {
  const GuildOverview({
    required this.guildId,
    required this.monthUtc,
    required this.goals,
    this.members = const [],
  });

  final String guildId;
  final DateTime monthUtc;
  final List<GuildGoalProgress> goals;
  final List<GuildRosterMember> members;

  factory GuildOverview.fromJson(GuildJson json) {
    final goals = json['goals'];
    final members = json['members'];
    return GuildOverview(
      guildId: _requiredString(json, 'guild_id'),
      monthUtc: _requiredDateTime(json, 'month_utc'),
      goals: _asGuildJsonList(goals)
          .map(GuildGoalProgress.fromJson)
          .toList(growable: false),
      members: _asGuildJsonList(members)
          .map(GuildRosterMember.fromJson)
          .toList(growable: false),
    );
  }
}

class GuildRosterMember {
  const GuildRosterMember({required this.nickname});

  final String nickname;

  factory GuildRosterMember.fromJson(GuildJson json) {
    return GuildRosterMember(nickname: _requiredString(json, 'nickname'));
  }
}

class GuildRankingPreference {
  const GuildRankingPreference({
    required this.guildId,
    required this.optedIn,
    required this.monthUtc,
  });

  final String guildId;
  final bool optedIn;
  final DateTime monthUtc;

  factory GuildRankingPreference.fromJson(GuildJson json) {
    final optedIn = json['opted_in'];
    if (optedIn is! bool) {
      throw const FormatException('Invalid ranking preference');
    }
    return GuildRankingPreference(
      guildId: _requiredString(json, 'guild_id'),
      optedIn: optedIn,
      monthUtc: _requiredDateTime(json, 'month_utc'),
    );
  }
}

class GuildRankingEntry {
  const GuildRankingEntry({
    required this.monthUtc,
    required this.nickname,
    required this.totalXp,
    required this.rank,
  });

  final DateTime monthUtc;
  final String nickname;
  final int totalXp;
  final int rank;

  factory GuildRankingEntry.fromJson(GuildJson json) {
    final totalXp = json['total_xp'];
    final rank = json['rank'];
    if (totalXp is! num ||
        totalXp < 0 ||
        totalXp % 1 != 0 ||
        rank is! num ||
        rank < 1 ||
        rank % 1 != 0) {
      throw const FormatException('Invalid ranking score');
    }
    return GuildRankingEntry(
      monthUtc: _requiredDateTime(json, 'month_utc'),
      nickname: _requiredString(json, 'nickname'),
      totalXp: totalXp.toInt(),
      rank: rank.toInt(),
    );
  }
}

class GuildReportReceipt {
  const GuildReportReceipt({
    required this.reportId,
    required this.status,
    required this.createdAt,
    this.triagedAt,
    this.closedAt,
  });

  final String reportId;
  final String status;
  final DateTime createdAt;
  final DateTime? triagedAt;
  final DateTime? closedAt;

  factory GuildReportReceipt.fromJson(GuildJson json) {
    final status = _requiredString(json, 'status');
    if (!const {
      'received',
      'triaging',
      'actioned',
      'closed',
    }.contains(status)) {
      throw const FormatException('Invalid guild report status');
    }
    return GuildReportReceipt(
      reportId: _requiredString(json, 'report_id'),
      status: status,
      createdAt: _requiredDateTime(json, 'created_at'),
      triagedAt: _optionalDateTime(json, 'triaged_at'),
      closedAt: _optionalDateTime(json, 'closed_at'),
    );
  }
}
