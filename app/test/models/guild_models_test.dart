import 'package:flutter_test/flutter_test.dart';
import 'package:thuc_tinh/models/guild_models.dart';

void main() {
  test('parses server membership and pending transfer payload', () {
    final membership = GuildMembership.fromJson({
      'guild_id': 'opaque-guild-id',
      'membership_id': 'opaque-membership-id',
      'alias': 'Hành giả 6a9c1ef23210',
      'role': 'member',
      'status': 'active',
      'joined_at': '2026-12-28T13:00:00Z',
      'pending_admin_transfer': {
        'request_id': 'opaque-transfer-id',
        'from_alias': 'Hành giả f2e68f3c7b10',
      },
    });

    expect(membership.isAdmin, isFalse);
    expect(membership.alias, 'Hành giả 6a9c1ef23210');
    expect(membership.joinedAt, DateTime.utc(2026, 12, 28, 13));
    expect(membership.pendingAdminTransfer?.fromAlias, 'Hành giả f2e68f3c7b10');
  });

  test('parses only server aggregate goal data', () {
    final overview = GuildOverview.fromJson({
      'guild_id': 'opaque-guild-id',
      'month_utc': '2026-12-01',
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
  });

  test('parses minimal report receipt status and timestamps', () {
    final receipt = GuildReportReceipt.fromJson({
      'report_id': 'opaque-report-id',
      'status': 'triaging',
      'created_at': '2026-12-28T13:00:00Z',
      'triaged_at': '2026-12-28T14:00:00Z',
      'closed_at': null,
    });

    expect(receipt.reportId, 'opaque-report-id');
    expect(receipt.status, 'triaging');
    expect(receipt.createdAt, DateTime.utc(2026, 12, 28, 13));
    expect(receipt.triagedAt, DateTime.utc(2026, 12, 28, 14));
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
        'status': 'received',
      }),
      throwsFormatException,
    );
  });
}
