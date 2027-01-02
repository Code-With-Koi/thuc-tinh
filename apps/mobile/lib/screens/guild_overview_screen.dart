import 'package:material_ui/material_ui.dart';

import '../models/guild_models.dart';
import '../services/guild_service.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/utils/app_icons.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_loading_view.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_primary_button.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/core/widgets/app_state_view.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/guilds/guild_error_messages.dart';
import 'guild_ranking_screen.dart';
import 'guild_report_screen.dart';

class GuildOverviewScreen extends StatefulWidget {
  const GuildOverviewScreen({
    super.key,
    required this.membership,
    this.service,
  });

  final GuildMembership membership;
  final GuildService? service;

  @override
  State<GuildOverviewScreen> createState() => _GuildOverviewScreenState();
}

class _GuildOverviewScreenState extends State<GuildOverviewScreen> {
  late final GuildService _service = widget.service ?? SupabaseGuildService();
  GuildOverview? _overview;
  List<GuildAdminRequest> _requests = const [];
  List<GuildAdminMember> _members = const [];
  bool _isLoading = true;
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final overview = await _service.getOverview(widget.membership.guildId);
      final requests = widget.membership.isAdmin
          ? await _service.listJoinRequests(widget.membership.guildId)
          : const <GuildAdminRequest>[];
      final members = widget.membership.isAdmin
          ? await _service.listAdminMembers(widget.membership.guildId)
          : const <GuildAdminMember>[];
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _requests = requests;
        _members = members;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = guildErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _runAction(
    Future<void> Function() action, {
    required String successMessage,
    bool leaveScreen = false,
  }) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await action();
      if (!mounted) return;
      if (leaveScreen) {
        Navigator.pop(context);
        return;
      }
      _showMessage(successMessage);
      await _load();
    } catch (error) {
      if (mounted) _showMessage(guildErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _reviewRequest(
    GuildAdminRequest request, {
    required bool accept,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(accept ? 'Duyệt yêu cầu?' : 'Từ chối yêu cầu?'),
        content: Text(
          accept
              ? 'Người gửi sẽ trở thành thành viên nếu nhóm còn chỗ.'
              : 'Yêu cầu này sẽ được đánh dấu là chưa được chấp nhận.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(accept ? 'Duyệt' : 'Từ chối'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAction(
      () => _service.reviewJoinRequest(request.requestId, accept: accept),
      successMessage: accept ? 'Đã duyệt yêu cầu.' : 'Đã từ chối yêu cầu.',
    );
  }

  Future<void> _requestTransfer(GuildAdminMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đề nghị chuyển quyền?'),
        content: Text(
          'Quyền quản trị sẽ chỉ chuyển sau khi ${member.nickname} chấp nhận. Bạn vẫn là quản trị viên cho tới lúc đó.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Gửi đề nghị'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAction(
      () => _service.requestAdminTransfer(
        widget.membership.guildId,
        member.membershipId,
      ),
      successMessage: 'Đã gửi đề nghị chuyển quyền.',
    );
  }

  Future<void> _removeMember(GuildAdminMember member) async {
    final reasonCode = await showDialog<String>(
      context: context,
      builder: (_) => const _RemovalReasonDialog(),
    );
    if (reasonCode == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          AppIcons.warning,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Loại thành viên?'),
        content: Text(
          '${member.nickname} sẽ rời nhóm ngay. Tiến trình cá nhân không bị ảnh hưởng.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Loại thành viên'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAction(
      () => _service.removeMember(
        widget.membership.guildId,
        member.membershipId,
        reasonCode,
      ),
      successMessage: 'Đã cập nhật thành viên.',
    );
  }

  Future<void> _acceptTransfer() async {
    final fromNickname = widget.membership.pendingAdminTransfer?.fromNickname;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nhận quyền quản trị?'),
        content: Text(
          '${fromNickname ?? 'Quản trị viên'} đề nghị chuyển quyền cho bạn. Bạn có thể để quyết định này lại sau.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Chấp nhận'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAction(
      () => _service.acceptAdminTransfer(widget.membership.guildId),
      successMessage: 'Bạn đã trở thành quản trị viên.',
      leaveScreen: true,
    );
  }

  Future<void> _leaveGuild() async {
    final isClosingGuild = widget.membership.isAdmin;
    if (isClosingGuild && _hasOtherActiveMembers) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isClosingGuild ? 'Đóng bang hội và rời?' : 'Rời bang hội?'),
        content: Text(
          isClosingGuild
              ? 'Bang hội sẽ đóng; lời mời chưa dùng và yêu cầu đang chờ sẽ bị hủy. Thao tác này không thể khôi phục. Tiến trình cá nhân của bạn không thay đổi.'
              : 'Bạn sẽ ngừng chia sẻ tiến trình với nhóm. XP, cấp độ và chỉ số cá nhân không thay đổi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ở lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: isClosingGuild
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  )
                : null,
            child: Text(isClosingGuild ? 'Đóng và rời' : 'Rời nhóm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runAction(
      () => _service.leaveGuild(widget.membership.guildId),
      successMessage: 'Bạn đã rời bang hội.',
      leaveScreen: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppSystemTitle(
          eyebrow: 'TỔNG QUAN / TỔNG HỢP',
          title: 'Bang hội',
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(label: 'Đang tải tổng quan bang hội.')
            : _errorMessage != null
            ? AppStateView(
                icon: AppIcons.cloudOff,
                title: 'Chưa tải được tổng quan',
                message: _errorMessage,
                actionLabel: 'Thử lại',
                onAction: _load,
              )
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    AppPageContent(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildPrivacyNotice(),
                          const SizedBox(height: AppTokens.space4),
                          _buildOverview(),
                          const SizedBox(height: AppTokens.space3),
                          _buildRankingAction(),
                          if (widget.membership.pendingAdminTransfer !=
                              null) ...[
                            const SizedBox(height: AppTokens.space3),
                            _buildPendingTransfer(),
                          ],
                          if (widget.membership.isAdmin) ...[
                            const SizedBox(height: AppTokens.space5),
                            _buildJoinRequests(),
                            const SizedBox(height: AppTokens.space5),
                            _buildAdminMembers(),
                          ],
                          const SizedBox(height: AppTokens.space5),
                          _buildReportNotice(),
                          const SizedBox(height: AppTokens.space4),
                          _buildLeaveAction(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPrivacyNotice() {
    return const AppCard(
      child: Text(
        'Tổng quan này chỉ hiển thị mục tiêu và lượt hoàn thành của nhóm. Bảng xếp hạng là tùy chọn riêng; ở nhóm ít thành viên, dữ liệu tổng hợp vẫn có thể khiến người khác suy đoán hoạt động cá nhân.',
      ),
    );
  }

  Widget _buildRankingAction() {
    return AppCard(
      hudFrame: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Bảng xếp hạng tự nguyện',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppTokens.space2),
          const Text(
            'Biệt danh nhân vật, XP hợp lệ và thứ hạng tháng chỉ hiển thị với thành viên cùng bang hội đã bật bảng xếp hạng. Tháng được tính theo múi giờ quốc tế (UTC).',
          ),
          const SizedBox(height: AppTokens.space3),
          AppPrimaryButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GuildRankingScreen(
                    membership: widget.membership,
                    service: _service,
                  ),
                ),
              );
            },
            child: const Text('Mở bảng xếp hạng'),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview() {
    final overview = _overview!;
    final month = overview.monthUtc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          eyebrow:
              'HỒ SƠ / ${widget.membership.isAdmin ? 'QUẢN TRỊ' : 'THÀNH VIÊN'}',
          title: widget.membership.nickname,
          description:
              'Tổng hợp tháng ${month.month.toString().padLeft(2, '0')}/${month.year} (múi giờ quốc tế, UTC)',
          trailing: Icon(
            widget.membership.isAdmin ? AppIcons.shield : AppIcons.person,
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        const AppSectionHeader(
          eyebrow: 'BANG HỘI / THÀNH VIÊN',
          title: 'Người chơi',
          description: 'Biệt danh nhân vật chỉ hiển thị với người đang tham gia bang hội.',
        ),
        const SizedBox(height: AppTokens.space2),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var index = 0; index < overview.members.length; index++) ...[
                ListTile(
                  leading: const Icon(AppIcons.person),
                  title: Text(overview.members[index].nickname),
                ),
                if (index < overview.members.length - 1)
                  const Divider(height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space4),
        if (overview.goals.isEmpty)
          const AppCard(
            child: Text(
              'Tháng này chưa có mục tiêu nhóm. Khi mục tiêu được thiết lập, tiến trình chỉ hiển thị dưới dạng tổng hợp.',
            ),
          )
        else
          for (final goal in overview.goals) ...[
            AppCard(
              padding: const EdgeInsets.all(AppTokens.space3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    AppIcons.check,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: AppTokens.space2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.title,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppTokens.space1),
                        Text(
                          '${goal.completionCount} lượt hoàn thành trong nhóm',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.space2),
          ],
      ],
    );
  }

  Widget _buildPendingTransfer() {
    final fromNickname = widget.membership.pendingAdminTransfer?.fromNickname;
    return AppCard(
      hudFrame: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Đề nghị chuyển quyền quản trị',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppTokens.space2),
          Text('${fromNickname ?? 'Quản trị viên'} đang chờ bạn quyết định.'),
          const SizedBox(height: AppTokens.space3),
          AppPrimaryButton(
            onPressed: _isBusy ? null : _acceptTransfer,
            isLoading: _isBusy,
            child: const Text('Chấp nhận chuyển quyền'),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinRequests() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          eyebrow: 'QUẢN TRỊ / DUYỆT',
          title: 'Yêu cầu đang chờ',
          description: _requests.isEmpty
              ? 'Chưa có yêu cầu nào cần bạn xem.'
              : 'Danh sách không hiển thị danh tính người gửi.',
        ),
        if (_requests.isNotEmpty) ...[
          const SizedBox(height: AppTokens.space3),
          for (var index = 0; index < _requests.length; index++) ...[
            _JoinRequestReviewCard(
              ordinal: index + 1,
              request: _requests[index],
              isBusy: _isBusy,
              onAccept: () => _reviewRequest(_requests[index], accept: true),
              onDecline: () => _reviewRequest(_requests[index], accept: false),
            ),
            const SizedBox(height: AppTokens.space2),
          ],
        ],
      ],
    );
  }

  Widget _buildAdminMembers() {
    final otherMembers = _members
        .where(
          (member) => member.membershipId != widget.membership.membershipId,
        )
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          eyebrow: 'QUẢN TRỊ / THÀNH VIÊN',
          title: 'Thành viên',
          description: 'Biệt danh nhân vật của thành viên đang tham gia.',
        ),
        const SizedBox(height: AppTokens.space3),
        if (otherMembers.isEmpty)
          const AppCard(
            child: Text('Hiện chưa có thành viên khác trong bang hội.'),
          )
        else
          for (final member in otherMembers) ...[
            _AdminMemberCard(
              member: member,
              isBusy: _isBusy,
              onTransfer: () => _requestTransfer(member),
              onRemove: () => _removeMember(member),
            ),
            const SizedBox(height: AppTokens.space2),
          ],
      ],
    );
  }

  Widget _buildReportNotice() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.shield,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: AppTokens.space2),
              Expanded(
                child: Text(
                  'Bảo vệ thành viên',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space2),
          const Text(
            'Máy chủ kiểm tra cổng tiếp nhận trước khi tạo báo cáo. Nếu cổng đang đóng, báo cáo sẽ không được gửi.',
          ),
          const SizedBox(height: AppTokens.space3),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => GuildReportScreen(
                    guildId: widget.membership.guildId,
                    service: _service,
                  ),
                ),
              );
            },
            icon: const Icon(AppIcons.shield),
            label: const Text('Báo cáo vấn đề'),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveAction() {
    if (widget.membership.isAdmin) {
      if (!_hasOtherActiveMembers) {
        return OutlinedButton.icon(
          onPressed: _isBusy ? null : _leaveGuild,
          icon: const Icon(AppIcons.signOut),
          label: const Text('Đóng bang hội và rời'),
        );
      }
      return const AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(AppIcons.lock),
            SizedBox(width: AppTokens.space2),
            Expanded(
              child: Text(
                'Quản trị viên cần chuyển quyền và được người nhận chấp thuận trước khi rời nhóm.',
              ),
            ),
          ],
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: _isBusy ? null : _leaveGuild,
      icon: const Icon(AppIcons.signOut),
      label: const Text('Rời bang hội'),
    );
  }

  bool get _hasOtherActiveMembers => _members.any(
    (member) => member.membershipId != widget.membership.membershipId,
  );
}

class _JoinRequestReviewCard extends StatelessWidget {
  const _JoinRequestReviewCard({
    required this.ordinal,
    required this.request,
    required this.isBusy,
    required this.onAccept,
    required this.onDecline,
  });

  final int ordinal;
  final GuildAdminRequest request;
  final bool isBusy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Yêu cầu $ordinal',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppTokens.space1),
          Text('Gửi lúc ${_formatGuildTime(request.requestedAt)}'),
          const SizedBox(height: AppTokens.space2),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppTokens.space2,
            runSpacing: AppTokens.space2,
            children: [
              TextButton(
                onPressed: isBusy ? null : onDecline,
                child: const Text('Từ chối'),
              ),
              FilledButton(
                onPressed: isBusy ? null : onAccept,
                child: const Text('Duyệt'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminMemberCard extends StatelessWidget {
  const _AdminMemberCard({
    required this.member,
    required this.isBusy,
    required this.onTransfer,
    required this.onRemove,
  });

  final GuildAdminMember member;
  final bool isBusy;
  final VoidCallback onTransfer;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(member.nickname, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppTokens.space2),
          Wrap(
            spacing: AppTokens.space2,
            runSpacing: AppTokens.space2,
            children: [
              OutlinedButton.icon(
                onPressed: isBusy ? null : onTransfer,
                icon: const Icon(AppIcons.transfer),
                label: const Text('Đề nghị chuyển quyền'),
              ),
              TextButton.icon(
                onPressed: isBusy ? null : onRemove,
                icon: const Icon(AppIcons.delete),
                label: const Text('Loại thành viên'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RemovalReasonDialog extends StatefulWidget {
  const _RemovalReasonDialog();

  @override
  State<_RemovalReasonDialog> createState() => _RemovalReasonDialogState();
}

class _RemovalReasonDialogState extends State<_RemovalReasonDialog> {
  String? _reasonCode;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Chọn lý do quản trị'),
      content: RadioGroup<String>(
        groupValue: _reasonCode,
        onChanged: (value) => setState(() => _reasonCode = value),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _reasonOption('safety_concern', 'An toàn'),
              _reasonOption('coercion_or_harassment', 'Ép buộc hoặc quấy rối'),
              _reasonOption('privacy_concern', 'Quyền riêng tư'),
              _reasonOption('other', 'Lý do khác'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _reasonCode == null
              ? null
              : () => Navigator.pop(context, _reasonCode),
          child: const Text('Tiếp tục'),
        ),
      ],
    );
  }

  Widget _reasonOption(String code, String label) {
    return RadioListTile<String>(
      value: code,
      contentPadding: EdgeInsets.zero,
      title: Text(label),
    );
  }
}

String _formatGuildTime(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/${local.year} · $hour:$minute';
}
