import 'package:flutter_test/flutter_test.dart';
import 'package:thuc_tinh/models/guild_models.dart';

void main() {
  test('parses server membership and pending transfer payload', () {
    final membership = GuildMembership.fromJson({
      'guild_id': 'opaque-guild-id',
      'membership_id': 'opaque-membership-id',
      'nickname': 'Mây QA',
      'role': 'member',
      'status': 'active',
      'joined_at': '2026-12-28T13:00:00Z',
      'pending_admin_transfer': {
        'request_id': 'opaque-transfer-id',
        'from_nickname': 'Sao QA',
      },
    });

    expect(membership.isAdmin, isFalse);
    expect(membership.nickname, 'Mây QA');
    expect(membership.joinedAt, DateTime.utc(2026, 12, 28, 13));
    expect(membership.pendingAdminTransfer?.fromNickname, 'Sao QA');
  });

  test('parses only server aggregate goal data', () {
    final overview = GuildOverview.fromJson({
      'guild_id': 'opaque-guild-id',
      'month_utc': '2026-12-01',
      'members': [
        {'nickname': 'Mây QA'},
        {'nickname': 'Sao QA'},
      ],
      'goals': [
        {
          'quest_id': 'approved-quest',
          'title': 'Đi bộ nhẹ nhàng',
          'completion_count': 4,
        },
      ],
    });

    expect(overview.monthUtc, DateTime.utc(2026, 12));
    expect(overview.goals.single.title, 'Đi bộ nhẹ nhàng');
    expect(overview.goals.single.completionCount, 4);
    expect(overview.members.map((member) => member.nickname), [
      'Mây QA',
      'Sao QA',
    ]);
  });

  test('parses caller-only ranking preference status', () {
    final preference = GuildRankingPreference.fromJson({
      'guild_id': 'opaque-guild-id',
      'opted_in': true,
      'month_utc': '2026-12-01',
    });

    expect(preference.guildId, 'opaque-guild-id');
    expect(preference.optedIn, isTrue);
    expect(preference.monthUtc, DateTime.utc(2026, 12));
  });

  test(
    'parses server ranking nickname, XP, UTC period and competition rank',
    () {
      final entry = GuildRankingEntry.fromJson({
        'month_utc': '2026-12-01',
        'nickname': 'Mây QA',
        'total_xp': 120,
        'rank': 2,
      });

      expect(entry.monthUtc, DateTime.utc(2026, 12));
      expect(entry.nickname, 'Mây QA');
      expect(entry.totalXp, 120);
      expect(entry.rank, 2);
    },
  );

  test('rejects malformed ranking status and score payloads', () {
    expect(
      () => GuildRankingPreference.fromJson({
        'guild_id': 'opaque-guild-id',
        'opted_in': 'true',
        'month_utc': '2026-12-01',
      }),
      throwsFormatException,
    );
    expect(
      () => GuildRankingEntry.fromJson({
        'month_utc': '2026-12-01',
        'nickname': 'Mây QA',
        'total_xp': -1,
        'rank': 0,
      }),
      throwsFormatException,
    );
  });

  test('parses a minimal server report receipt and status timestamps', () {
    final receipt = GuildReportReceipt.fromJson({
      'report_id': 'opaque-report-id',
      'status': 'triaging',
      'created_at': '2026-12-30T03:00:00Z',
      'triaged_at': '2026-12-30T03:10:00Z',
      'closed_at': null,
    });

    expect(receipt.reportId, 'opaque-report-id');
    expect(receipt.status, 'triaging');
    expect(receipt.createdAt, DateTime.utc(2026, 12, 30, 3));
    expect(receipt.triagedAt, DateTime.utc(2026, 12, 30, 3, 10));
    expect(receipt.closedAt, isNull);
  });

  test('rejects malformed or incomplete server payloads', () {
    expect(
      () => GuildMembership.fromJson({'guild_id': 'opaque-guild-id'}),
      throwsFormatException,
    );
    expect(
      () => GuildOverview.fromJson({
        'guild_id': 'opaque-guild-id',
        'month_utc': '2026-12-01',
        'goals': 'not-a-list',
      }),
      throwsFormatException,
    );
    expect(
      () => GuildReportReceipt.fromJson({
        'report_id': 'opaque-report-id',
        'status': 'unknown',
        'created_at': '2026-12-30T03:00:00Z',
      }),
      throwsFormatException,
    );
  });
}
