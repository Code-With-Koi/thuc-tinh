import 'package:material_ui/material_ui.dart';

import '../models/guild_models.dart';
import '../services/guild_service.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/utils/app_icons.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_primary_button.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/guilds/guild_error_messages.dart';

class GuildReportScreen extends StatefulWidget {
  const GuildReportScreen({
    super.key,
    required this.membership,
    required this.service,
  });

  final GuildMembership membership;
  final GuildService service;

  @override
  State<GuildReportScreen> createState() => _GuildReportScreenState();
}

class _GuildReportScreenState extends State<GuildReportScreen> {
  String? _selectedReasonCode;
  String? _submittedReportId;
  GuildReportReceipt? _receipt;
  String? _errorMessage;
  bool _isBusy = false;

  Future<void> _submit() async {
    final reasonCode = _selectedReasonCode;
    if (reasonCode == null || _isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      final submitted = await widget.service.submitGuildReport(
        widget.membership.guildId,
        reasonCode,
      );
      if (!mounted) return;
      setState(() {
        _submittedReportId = submitted.reportId;
        _errorMessage = null;
      });
      final receipt = await widget.service.getMyGuildReportReceipt(
        submitted.reportId,
      );
      if (!mounted) return;
      setState(() => _receipt = receipt);
    } catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = _submittedReportId == null
              ? guildErrorMessage(error)
              : 'Báo cáo đã gửi nhưng chưa tải được biên nhận. Hãy làm mới trạng thái.',
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _refreshReceipt() async {
    final reportId = _submittedReportId;
    if (reportId == null || _isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      final updated = await widget.service.getMyGuildReportReceipt(reportId);
      if (!mounted) return;
      setState(() => _receipt = updated);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = guildErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bảo vệ thành viên')),
      body: SafeArea(
        child: ListView(
          children: [
            AppPageContent(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppSystemTitle(
                    eyebrow: 'BANG HỘI / AN TOÀN',
                    title: 'Báo cáo vấn đề',
                  ),
                  const SizedBox(height: AppTokens.space4),
                  if (_submittedReportId == null)
                    _buildForm()
                  else
                    _buildReceipt(),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppTokens.space3),
                    AppCard(child: Text(_errorMessage!)),
                  ],
                ],
              ),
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
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chọn lý do phù hợp. Không nhập nội dung tự do hoặc thông tin cá nhân.',
              ),
              const SizedBox(height: AppTokens.space2),
              IgnorePointer(
                ignoring: _isBusy,
                child: RadioGroup<String>(
                  groupValue: _selectedReasonCode,
                  onChanged: (value) =>
                      setState(() => _selectedReasonCode = value),
                  child: Column(
                    children: [
                      _reasonOption('safety_concern', 'An toàn'),
                      _reasonOption(
                        'coercion_or_harassment',
                        'Ép buộc hoặc quấy rối',
                      ),
                      _reasonOption('privacy_concern', 'Quyền riêng tư'),
                      _reasonOption('other', 'Vấn đề khác'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        const AppCard(
          child: Text(
            'Máy chủ quyết định có tiếp nhận báo cáo hay không. Nếu intake đang đóng, chưa có báo cáo nào được gửi.',
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        AppPrimaryButton(
          onPressed: _selectedReasonCode == null || _isBusy ? null : _submit,
          isLoading: _isBusy,
          child: const Text('Gửi báo cáo'),
        ),
      ],
    );
  }

  Widget _buildReceipt() {
    final receipt = _receipt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionHeader(
          eyebrow: 'BIÊN NHẬN / RIÊNG TƯ',
          title: 'Biên nhận báo cáo',
          description: 'Chỉ bạn có thể xem trạng thái của báo cáo này.',
        ),
        const SizedBox(height: AppTokens.space3),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                receipt == null
                    ? 'Trạng thái: Chưa tải được'
                    : 'Trạng thái: ${_statusLabel(receipt.status)}',
              ),
              if (receipt != null) ...[
                const SizedBox(height: AppTokens.space1),
                Text('Gửi lúc ${_formatReportTime(receipt.createdAt)}'),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        OutlinedButton.icon(
          onPressed: _isBusy ? null : _refreshReceipt,
          icon: _isBusy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(AppIcons.sync),
          label: const Text('Làm mới trạng thái'),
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

  String _statusLabel(String status) {
    return switch (status) {
      'received' => 'Đã tiếp nhận',
      'triaging' => 'Đang xem xét',
      'actioned' => 'Đã xử lý',
      'closed' => 'Đã đóng',
      _ => 'Đang cập nhật',
    };
  }

  String _formatReportTime(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} · $hour:$minute';
  }
}
