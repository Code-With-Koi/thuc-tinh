import 'package:material_ui/material_ui.dart';

import '../models/guild_models.dart';
import '../services/guild_service.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/utils/app_icons.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_primary_button.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/guilds/guild_error_messages.dart';

class GuildReportScreen extends StatefulWidget {
  const GuildReportScreen({super.key, required this.guildId, this.service});

  final String guildId;
  final GuildService? service;

  @override
  State<GuildReportScreen> createState() => _GuildReportScreenState();
}

class _GuildReportScreenState extends State<GuildReportScreen> {
  static const _reasons = [
    (code: 'safety_concern', label: 'Lo ngại về an toàn'),
    (code: 'coercion_or_harassment', label: 'Ép buộc hoặc quấy rối'),
    (code: 'privacy_concern', label: 'Quyền riêng tư'),
    (code: 'other', label: 'Lý do khác'),
  ];

  late final GuildService _service = widget.service ?? SupabaseGuildService();
  String? _selectedReasonCode;
  String? _errorMessage;
  GuildReportReceipt? _receipt;
  bool _isBusy = false;
  bool _intakeDisabled = false;

  Future<void> _submit() async {
    final reasonCode = _selectedReasonCode;
    if (_isBusy || _intakeDisabled || reasonCode == null) return;

    setState(() => _isBusy = true);
    try {
      final receipt = await _service.submitGuildReport(
        widget.guildId,
        reasonCode,
      );
      if (!mounted) return;
      setState(() {
        _receipt = receipt;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = guildErrorMessage(error);
        _intakeDisabled = isGuildReportIntakeDisabled(error);
      });
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _refreshReceipt() async {
    final receipt = _receipt;
    if (_isBusy || receipt == null) return;

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      final updated = await _service.getMyGuildReportReceipt(receipt.reportId);
      if (!mounted) return;
      setState(() => _receipt = updated);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = guildErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Báo cáo bang hội')),
      body: SafeArea(
        child: ListView(
          children: [
            AppPageContent(
              child: _receipt == null ? _buildForm() : _buildReceipt(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          eyebrow: 'AN TOÀN / BANG HỘI',
          title: 'Báo cáo vấn đề',
          description: 'Chọn lý do phù hợp để gửi tới đội vận hành.',
        ),
        const SizedBox(height: AppTokens.space3),
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Báo cáo gắn với tài khoản của bạn và chỉ người vận hành được phân quyền mới xử lý; đây không phải báo cáo ẩn danh.',
              ),
              SizedBox(height: AppTokens.space2),
              Text(
                'Biểu mẫu chỉ gửi mã lý do, không có nội dung tự do hay tệp đính kèm. Máy chủ sẽ kiểm tra cổng tiếp nhận; nếu cổng đang đóng thì không tạo báo cáo.',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        AppCard(
          padding: const EdgeInsets.all(AppTokens.space2),
          child: RadioGroup<String>(
            groupValue: _selectedReasonCode,
            onChanged: (value) {
              if (!_isBusy && !_intakeDisabled) {
                setState(() => _selectedReasonCode = value);
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final reason in _reasons)
                  RadioListTile<String>(
                    value: reason.code,
                    contentPadding: EdgeInsets.zero,
                    title: Text(reason.label),
                  ),
              ],
            ),
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: AppTokens.space3),
          AppCard(
            borderColor: Theme.of(context).colorScheme.error,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  AppIcons.warning,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: AppTokens.space2),
                Expanded(child: Text(_errorMessage!)),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppTokens.space3),
        AppPrimaryButton(
          onPressed: _selectedReasonCode == null || _isBusy || _intakeDisabled
              ? null
              : _submit,
          isLoading: _isBusy,
          child: const Text('Gửi báo cáo'),
        ),
      ],
    );
  }

  Widget _buildReceipt() {
    final receipt = _receipt!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          eyebrow: 'AN TOÀN / TRẠNG THÁI',
          title: 'Đã tiếp nhận báo cáo',
        ),
        const SizedBox(height: AppTokens.space3),
        AppCard(
          hudFrame: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    AppIcons.shieldCheck,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: AppTokens.space2),
                  Expanded(
                    child: Text(
                      _statusLabel(receipt.status),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space2),
              Text('Gửi lúc ${_formatTime(receipt.createdAt)}'),
              const SizedBox(height: AppTokens.space2),
              const Text(
                'Đây là trạng thái hiện tại, chưa phải kết luận xử lý cuối cùng.',
              ),
            ],
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: AppTokens.space3),
          AppCard(child: Text(_errorMessage!)),
        ],
        const SizedBox(height: AppTokens.space3),
        OutlinedButton.icon(
          onPressed: _isBusy ? null : _refreshReceipt,
          icon: _isBusy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(AppIcons.sync),
          label: Text(_isBusy ? 'Đang cập nhật…' : 'Cập nhật trạng thái'),
        ),
      ],
    );
  }

  String _statusLabel(String status) => switch (status) {
    'received' => 'Đã tiếp nhận',
    'triaging' => 'Đang được xem xét',
    'actioned' => 'Đã có xử lý',
    'closed' => 'Đã kết thúc',
    _ => 'Trạng thái đang được cập nhật',
  };
}

String _formatTime(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$day/$month/${local.year} · $hour:$minute';
}
