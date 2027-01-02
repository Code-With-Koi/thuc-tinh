import 'package:flutter/services.dart';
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
import 'guild_overview_screen.dart';

class GuildsScreen extends StatefulWidget {
  const GuildsScreen({super.key, this.service});

  final GuildService? service;

  @override
  State<GuildsScreen> createState() => _GuildsScreenState();
}

class _GuildsScreenState extends State<GuildsScreen> {
  late final GuildService _service = widget.service ?? SupabaseGuildService();
  List<GuildMembership> _guilds = const [];
  List<GuildJoinRequest> _requests = const [];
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
      _errorMessage = null;
      _isLoading = true;
    });
    try {
      final guilds = await _service.listMyGuilds();
      final requests = await _service.listMyJoinRequests();
      if (!mounted) return;
      setState(() {
        _guilds = guilds;
        _requests = requests;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = guildErrorMessage(error);
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _perform(
    Future<void> Function() action, {
    required String successMessage,
  }) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await action();
      if (!mounted) return;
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

  Future<void> _createGuild() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(AppIcons.person),
        title: const Text('Tạo bang hội riêng?'),
        content: const Text(
          'Bạn sẽ quản lý bang hội. Biệt danh nhân vật của bạn sẽ hiển thị với người đang tham gia bang hội. Email, họ tên thật và dữ liệu sức khỏe sẽ không được chia sẻ. Chỉ mời người bạn tin tưởng; bạn có thể rời bang hội bất cứ lúc nào để ngừng chia sẻ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tạo bang hội'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _perform(
      _service.createGuild,
      successMessage: 'Bang hội đã được tạo.',
    );
  }

  Future<void> _joinWithInvite() async {
    final inviteCode = await showDialog<String>(
      context: context,
      builder: (_) => const _InviteCodeDialog(),
    );
    if (inviteCode == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(AppIcons.person),
        title: const Text('Chia sẻ biệt danh nhân vật?'),
        content: const Text(
          'Chỉ sau khi quản trị viên duyệt yêu cầu, biệt danh nhân vật của bạn mới hiển thị với người đang tham gia bang hội. Email, họ tên thật và dữ liệu sức khỏe sẽ không được chia sẻ. Bạn có thể rời bang hội bất cứ lúc nào để ngừng chia sẻ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Gửi yêu cầu'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _perform(
      () => _service.requestGuildJoin(inviteCode),
      successMessage:
          'Đã gửi yêu cầu. Quản trị viên cần duyệt trước khi bạn tham gia.',
    );
  }

  Future<void> _acceptTransfer(GuildMembership guild) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nhận quyền quản trị?'),
        content: Text(
          '${guild.pendingAdminTransfer?.fromNickname ?? 'Quản trị viên'} đề nghị chuyển quyền cho bạn. Bạn có thể từ chối bằng cách đóng cửa sổ này.',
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
    await _perform(
      () => _service.acceptAdminTransfer(guild.guildId),
      successMessage: 'Bạn đã trở thành quản trị viên.',
    );
  }

  Future<void> _createInvite(GuildMembership guild) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      final inviteCode = await _service.createInvite(guild.guildId);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(AppIcons.key),
          title: const Text('Mã mời dùng một lần'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Mã chỉ hiển thị lần này và hết hạn sau 7 ngày. Chia sẻ riêng với người bạn tin tưởng.',
              ),
              const SizedBox(height: AppTokens.space3),
              SelectableText(
                inviteCode,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
              ),
              const SizedBox(height: AppTokens.space2),
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: inviteCode));
                  if (context.mounted) {
                    Navigator.pop(context);
                    _showMessage('Đã sao chép mã mời.');
                  }
                },
                icon: const Icon(AppIcons.copy),
                label: const Text('Sao chép mã'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) _showMessage(guildErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _openGuild(GuildMembership guild) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            GuildOverviewScreen(membership: guild, service: _service),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppSystemTitle(
          eyebrow: 'KẾT NỐI / TỰ NGUYỆN',
          title: 'Bang hội',
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(label: 'Đang tải trạng thái bang hội.')
            : _errorMessage != null
            ? AppStateView(
                icon: AppIcons.cloudOff,
                title: 'Chưa tải được bang hội',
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
                          const AppCard(
                            child: Text(
                              'Biệt danh nhân vật chỉ hiển thị với người đang tham gia bang hội. Tiến trình được xem ở dạng tổng hợp; email, họ tên thật, vị trí và dữ liệu sức khỏe sẽ không hiển thị. Trong nhóm ít người, các thành viên vẫn có thể đoán hoạt động cá nhân từ số liệu tổng hợp.',
                            ),
                          ),
                          const SizedBox(height: AppTokens.space5),
                          if (_guilds.isEmpty) ...[
                            const AppSectionHeader(
                              eyebrow: 'BẮT ĐẦU / RIÊNG TƯ',
                              title: 'Chưa tham gia bang hội',
                              description:
                                  'Bạn có thể lập nhóm riêng hoặc gửi yêu cầu bằng mã mời một lần.',
                            ),
                            const SizedBox(height: AppTokens.space3),
                            AppPrimaryButton(
                              onPressed: _isBusy ? null : _createGuild,
                              isLoading: _isBusy,
                              child: const Text('Tạo bang hội'),
                            ),
                            const SizedBox(height: AppTokens.space2),
                            OutlinedButton.icon(
                              onPressed: _isBusy ? null : _joinWithInvite,
                              icon: const Icon(AppIcons.key),
                              label: const Text('Nhập mã mời'),
                            ),
                          ] else ...[
                            AppSectionHeader(
                              eyebrow: 'THÀNH VIÊN / RIÊNG TƯ',
                              title: 'Bang hội của bạn',
                              description:
                                  'Vai trò và biệt danh nhân vật trong bang hội.',
                              trailing: IconButton(
                                tooltip: 'Nhập mã mời',
                                onPressed: _isBusy ? null : _joinWithInvite,
                                icon: const Icon(AppIcons.key),
                              ),
                            ),
                            const SizedBox(height: AppTokens.space3),
                            for (final guild in _guilds) ...[
                              _GuildMembershipCard(
                                guild: guild,
                                isBusy: _isBusy,
                                onOpen: () => _openGuild(guild),
                                onCreateInvite: () => _createInvite(guild),
                                onAcceptTransfer: () => _acceptTransfer(guild),
                              ),
                              const SizedBox(height: AppTokens.space2),
                            ],
                            OutlinedButton.icon(
                              onPressed: _isBusy ? null : _createGuild,
                              icon: const Icon(AppIcons.person),
                              label: const Text('Tạo bang hội khác'),
                            ),
                          ],
                          if (_requests.isNotEmpty) ...[
                            const SizedBox(height: AppTokens.space5),
                            const AppSectionHeader(
                              eyebrow: 'YÊU CẦU / CẬP NHẬT',
                              title: 'Yêu cầu tham gia của bạn',
                            ),
                            const SizedBox(height: AppTokens.space2),
                            for (final request in _requests) ...[
                              _JoinRequestStatusCard(request: request),
                              const SizedBox(height: AppTokens.space2),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _GuildMembershipCard extends StatelessWidget {
  const _GuildMembershipCard({
    required this.guild,
    required this.isBusy,
    required this.onOpen,
    required this.onCreateInvite,
    required this.onAcceptTransfer,
  });

  final GuildMembership guild;
  final bool isBusy;
  final VoidCallback onOpen;
  final VoidCallback onCreateInvite;
  final VoidCallback onAcceptTransfer;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppIcons.guild, color: colors.primary),
              const SizedBox(width: AppTokens.space2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guild.nickname,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space1),
                    Text(guild.isAdmin ? 'Quản trị viên' : 'Thành viên'),
                  ],
                ),
              ),
              const Icon(AppIcons.lock),
            ],
          ),
          if (guild.pendingAdminTransfer != null) ...[
            const SizedBox(height: AppTokens.space3),
            AppCard(
              padding: const EdgeInsets.all(AppTokens.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${guild.pendingAdminTransfer!.fromNickname} đề nghị chuyển quyền quản trị cho bạn.',
                  ),
                  const SizedBox(height: AppTokens.space2),
                  OutlinedButton(
                    onPressed: isBusy ? null : onAcceptTransfer,
                    child: const Text('Xem và chấp nhận'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppTokens.space3),
          OutlinedButton.icon(
            onPressed: onOpen,
            icon: const Icon(AppIcons.arrowRight),
            label: const Text('Mở tổng quan'),
          ),
          if (guild.isAdmin) ...[
            const SizedBox(height: AppTokens.space2),
            TextButton.icon(
              onPressed: isBusy ? null : onCreateInvite,
              icon: const Icon(AppIcons.key),
              label: const Text('Tạo mã mời dùng một lần'),
            ),
          ],
        ],
      ),
    );
  }
}

class _JoinRequestStatusCard extends StatelessWidget {
  const _JoinRequestStatusCard({required this.request});

  final GuildJoinRequest request;

  @override
  Widget build(BuildContext context) {
    final status = switch (request.status) {
      'pending' => 'Đang chờ quản trị viên duyệt',
      'accepted' => 'Đã được chấp nhận',
      'declined' => 'Chưa được chấp nhận',
      _ => 'Trạng thái đang được cập nhật',
    };
    return AppCard(
      padding: const EdgeInsets.all(AppTokens.space3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.schedule, size: AppTokens.iconInline),
          const SizedBox(width: AppTokens.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(status, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppTokens.space1),
                Text('Gửi lúc ${_formatGuildDate(request.requestedAt)}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InviteCodeDialog extends StatefulWidget {
  const _InviteCodeDialog();

  @override
  State<_InviteCodeDialog> createState() => _InviteCodeDialogState();
}

class _InviteCodeDialogState extends State<_InviteCodeDialog> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(context, _controller.text.trim().toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nhập mã mời'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          maxLength: 64,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
          ],
          decoration: const InputDecoration(
            labelText: 'Mã gồm 64 ký tự',
            helperText: 'Mã mời chỉ dùng một lần.',
          ),
          validator: (value) =>
              value != null &&
                  RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(value.trim())
              ? null
              : 'Kiểm tra lại mã mời.',
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Gửi yêu cầu')),
      ],
    );
  }
}

String _formatGuildDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/${local.year} · $hour:$minute';
}
