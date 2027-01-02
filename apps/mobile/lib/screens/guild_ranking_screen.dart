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

class GuildRankingScreen extends StatefulWidget {
  const GuildRankingScreen({super.key, required this.membership, this.service});

  final GuildMembership membership;
  final GuildService? service;

  @override
  State<GuildRankingScreen> createState() => _GuildRankingScreenState();
}

class _GuildRankingScreenState extends State<GuildRankingScreen> {
  late final GuildService _service = widget.service ?? SupabaseGuildService();
  GuildRankingPreference? _preference;
  List<GuildRankingEntry> _entries = const [];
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
      final preference = await _service.getMyGuildRankingPreference(
        widget.membership.guildId,
      );
      final entries = preference.optedIn
          ? await _service.getMonthlyGuildRanking(widget.membership.guildId)
          : const <GuildRankingEntry>[];
      if (!mounted) return;
      setState(() {
        _preference = preference;
        _entries = entries;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = guildErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateParticipation({required bool optedIn}) async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
      if (!optedIn && _preference != null) {
        _preference = GuildRankingPreference(
          guildId: _preference!.guildId,
          optedIn: false,
          monthUtc: _preference!.monthUtc,
        );
        _entries = const [];
      }
    });
    try {
      await _service.setGuildRankingOptIn(
        widget.membership.guildId,
        optedIn: optedIn,
      );
      await _load();
    } catch (error) {
      if (mounted) setState(() => _errorMessage = guildErrorMessage(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _confirmOptOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ẩn khỏi bảng xếp hạng?'),
        content: const Text(
          'Biệt danh và điểm của bạn sẽ được ẩn ngay. XP, cấp độ và chỉ số cá nhân không đổi. Nếu tham gia lại, điểm trước thời điểm bật lại sẽ không được tính.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ở lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ẩn khỏi bảng'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _updateParticipation(optedIn: false);
    }
  }

  Future<void> _confirmOptIn() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tham gia bảng tháng?'),
        content: const Text(
          'Biệt danh nhân vật, XP hợp lệ từ nhiệm vụ và thứ hạng của bạn trong tháng (múi giờ quốc tế, UTC) sẽ hiển thị với các thành viên cùng bang hội đã bật bảng xếp hạng. Email, họ tên thật, vị trí và dữ liệu sức khỏe sẽ không hiển thị. Bạn có thể ẩn mình bất cứ lúc nào.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đồng ý tham gia'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _updateParticipation(optedIn: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AppSystemTitle(
          eyebrow: 'BANG HỘI / TỰ NGUYỆN',
          title: 'Xếp hạng',
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(label: 'Đang tải trạng thái xếp hạng.')
            : _errorMessage != null
            ? AppStateView(
                icon: AppIcons.cloudOff,
                title: 'Chưa tải được xếp hạng',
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
                      child: _preference!.optedIn
                          ? _buildRanking()
                          : _buildDisclosure(),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeading() {
    final month = _preference!.monthUtc;
    return AppSectionHeader(
      eyebrow: 'BANG HỘI / THAM GIA TỰ NGUYỆN',
      title: 'Bảng tháng',
      description:
          'Tháng ${month.month.toString().padLeft(2, '0')}/${month.year} (múi giờ quốc tế, UTC)',
      trailing: Icon(
        AppIcons.guild,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildDisclosure() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeading(),
        const SizedBox(height: AppTokens.space4),
        AppCard(
          hudFrame: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Bạn chưa tham gia bảng tháng này.',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.space2),
              const Text(
                'Sau khi bạn tham gia, các thành viên cùng bang hội đã bật bảng xếp hạng sẽ thấy biệt danh nhân vật, XP hợp lệ do Hệ thống tính từ nhiệm vụ trong ứng dụng và thứ hạng của bạn trong tháng (múi giờ quốc tế, UTC).',
              ),
              const SizedBox(height: AppTokens.space2),
              const Text(
                'Email, họ tên thật, số bước chân, dữ liệu sức khỏe, vị trí và lịch sử nhiệm vụ sẽ không hiển thị. Tham gia bảng không làm thay đổi XP, cấp độ hay chỉ số của bạn. Bạn có thể ẩn mình bất cứ lúc nào.',
              ),
              const SizedBox(height: AppTokens.space2),
              const Text(
                'Nếu trong nhóm có ít người, các thành viên có thể đoán hoạt động của bạn dựa vào biệt danh và điểm tháng.',
              ),
              const SizedBox(height: AppTokens.space4),
              AppPrimaryButton(
                onPressed: _isBusy ? null : _confirmOptIn,
                isLoading: _isBusy,
                child: const Text('Tham gia bảng tháng này'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRanking() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeading(),
        const SizedBox(height: AppTokens.space3),
        const AppCard(
          child: Text(
            'Bảng chỉ hiển thị thành viên đã tự nguyện tham gia. Hệ thống tính điểm từ XP hợp lệ trong tháng. Ẩn mình khỏi bảng không làm thay đổi XP, cấp độ hay chỉ số cá nhân.',
          ),
        ),
        const SizedBox(height: AppTokens.space3),
        if (_entries.isEmpty)
          const AppCard(child: Text('Chưa có dữ liệu xếp hạng trong kỳ này.'))
        else
          for (final entry in _entries) ...[
            _buildRankingEntry(entry),
            const SizedBox(height: AppTokens.space2),
          ],
        const SizedBox(height: AppTokens.space2),
        Align(
          alignment: Alignment.center,
          child: TextButton(
            onPressed: _isBusy ? null : _confirmOptOut,
            child: const Text('Ẩn tôi khỏi bảng'),
          ),
        ),
      ],
    );
  }

  Widget _buildRankingEntry(GuildRankingEntry entry) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(AppTokens.space3),
      child: Semantics(
        container: true,
        label: 'Hạng ${entry.rank}, ${entry.nickname}, ${entry.totalXp} XP',
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Hạng ${entry.rank}',
                style: textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppTokens.space1),
              Text(
                entry.nickname,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.space1),
              Text('${entry.totalXp} XP'),
            ],
          ),
        ),
      ),
    );
  }
}
