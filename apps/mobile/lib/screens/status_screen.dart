import 'package:material_ui/material_ui.dart';

import '../models/profile_model.dart';
import '../services/auth_and_profile_service.dart';
import '../services/quest_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/utils/app_icons.dart';
import '../ui/core/utils/character_class_icons.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_primary_button.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/core/widgets/app_stat_card.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/core/widgets/system_artwork.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';
import 'login_screen.dart';
import 'quests_screen.dart';
import 'stories_screen.dart';
import 'settings_screen.dart';
import 'guilds_screen.dart';

class StatusScreen extends StatefulWidget {
  final ProfileModel profile;
  final QuestService? questService;
  final Future<ProfileModel?> Function()? profileLoader;

  const StatusScreen({
    super.key,
    required this.profile,
    this.questService,
    this.profileLoader,
  });

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  late final AuthAndProfileService _authService = AuthAndProfileService();
  late ProfileModel _currentProfile;
  bool _isRefreshingProfile = false;

  @override
  void initState() {
    super.initState();
    _currentProfile = widget.profile;
  }

  Future<void> _openQuests() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => QuestsScreen(
          questService: widget.questService,
          initialLevel: _currentProfile.level,
        ),
      ),
    );
    if (!mounted) return;
    await _refreshProfile();
  }

  Future<void> _refreshProfile() async {
    setState(() => _isRefreshingProfile = true);
    try {
      final profile =
          await (widget.profileLoader?.call() ?? _authService.fetchMyProfile());
      if (!mounted || profile == null) return;
      setState(() => _currentProfile = profile);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Không thể làm mới trạng thái nhân vật.'),
          action: SnackBarAction(label: 'Thử lại', onPressed: _refreshProfile),
        ),
      );
    } finally {
      if (mounted) setState(() => _isRefreshingProfile = false);
    }
  }

  Future<void> _handleSignOut() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const AppSystemTitle(
          eyebrow: 'HỆ THỐNG / TỔNG QUAN',
          title: 'Trạng thái nhân vật',
        ),
        bottom: _isRefreshingProfile
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(AppIcons.signOut),
            tooltip: 'Đăng xuất',
            onPressed: _handleSignOut,
          ),
        ],
        elevation: 0,
      ),
      body: SystemAtmosphereBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: AppPageContent(
              padding: const EdgeInsets.all(AppTokens.space4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Character Header Card
                  AppCard(
                    padding: EdgeInsets.zero,
                    borderColor: colors.primary,
                    hudFrame: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SystemArtwork(
                          kind: SystemArtworkKind.character,
                          icon: CharacterClassIcons.forClass(
                            _currentProfile.characterClass,
                          ),
                          eyebrow: 'Hồ sơ / Nhân vật',
                          title: _currentProfile.nickname,
                          detail:
                              '${_currentProfile.classNameVietnamese} · Cấp ${_currentProfile.level}',
                        ),
                        Padding(
                          padding: const EdgeInsets.all(AppTokens.space4),
                          child: Column(
                            children: [
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: AppTokens.space3,
                                runSpacing: AppTokens.space1,
                                children: [
                                  Text(
                                    'Cấp ${_currentProfile.level}',
                                    style: context.appText.titleSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${_currentProfile.xp} / 100 XP',
                                    style: context.appText.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTokens.space2),
                              Semantics(
                                label: 'Tiến trình kinh nghiệm',
                                value: '${_currentProfile.xp} trên 100 XP',
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    AppTokens.radiusInput,
                                  ),
                                  child: LinearProgressIndicator(
                                    value: (_currentProfile.xp / 100.0)
                                        .clamp(0, 1)
                                        .toDouble(),
                                    backgroundColor: colors.surface,
                                    color: colors.primary,
                                    minHeight: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space5),

                  const AppSectionHeader(
                    eyebrow: 'THUỘC TÍNH / NHÂN VẬT',
                    title: 'Chỉ số hiện tại',
                  ),
                  const SizedBox(height: AppTokens.space3),

                  // Stat Cards
                  Row(
                    children: [
                      _buildStatTile('STR', 'Thể lực', _currentProfile.str),
                      const SizedBox(width: AppTokens.space2),
                      _buildStatTile('INT', 'Trí tuệ', _currentProfile.intStat),
                      const SizedBox(width: AppTokens.space2),
                      _buildStatTile('FIN', 'Tài chính', _currentProfile.fin),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space5),

                  AppPrimaryButton(
                    emphasized: true,
                    onPressed: _openQuests,
                    child: const Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppTokens.space2,
                      children: [
                        Icon(AppIcons.check),
                        Text('Nhiệm vụ hôm nay'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space2),
                  const SizedBox(height: AppTokens.space4),
                  const AppSectionHeader(
                    eyebrow: 'HỆ THỐNG / ĐIỀU HƯỚNG',
                    title: 'Điểm truy cập',
                    description:
                        'Mở các khu vực đang hoạt động trong hệ thống.',
                  ),
                  const SizedBox(height: AppTokens.space3),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _buildNavigationTile(
                          icon: AppIcons.guild,
                          title: 'Bang hội riêng tư',
                          subtitle: 'Nhóm nhỏ và tiến trình tổng hợp',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GuildsScreen(),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        _buildNavigationTile(
                          icon: AppIcons.story,
                          title: 'Cốt truyện chương 1',
                          subtitle: 'Kho lưu trữ truyện đã mở khóa',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const StoriesScreen(),
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        _buildNavigationTile(
                          icon: AppIcons.settings,
                          title: 'Cài đặt',
                          subtitle: 'Thiết bị, nhắc việc và tài khoản',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile(String code, String name, int value) {
    return Expanded(
      child: AppStatCard(code: code, label: name, value: value),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: 72,
      leading: Icon(icon, color: colors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(AppIcons.arrowRight),
      onTap: onTap,
    );
  }
}
