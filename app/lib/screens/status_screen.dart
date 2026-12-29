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
  bool _isDeleting = false;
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

  Future<void> _handleConfirmDeleteAccount() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final colors = Theme.of(ctx).colorScheme;
        return AlertDialog(
          icon: Icon(AppIcons.warning, color: colors.error),
          title: const Text('Xóa tài khoản?'),
          content: const Text(
            'Hành động này sẽ xóa vĩnh viễn nhân vật, chỉ số và toàn bộ dữ liệu cá nhân của bạn khỏi Hệ thống Thức Tỉnh. Hành động này không thể hoàn tác.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              child: const Text('Xóa tài khoản'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await _authService.deleteUserAccount();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dữ liệu cá nhân và tài khoản đã được xóa hoàn toàn.'),
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Xóa tài khoản thất bại: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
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
                    borderColor: colors.primary,
                    hudFrame: true,
                    child: Column(
                      children: [
                        Text(
                          'HỒ SƠ NHÂN VẬT',
                          style: context.appText.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space3),
                        Icon(
                          CharacterClassIcons.forClass(
                            _currentProfile.characterClass,
                          ),
                          size: 56,
                          color: colors.primary,
                        ),
                        const SizedBox(height: AppTokens.space3),
                        Text(
                          _currentProfile.nickname,
                          textAlign: TextAlign.center,
                          style: context.appText.headlineSmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space1),
                        Text(
                          'Chức nghiệp: ${_currentProfile.classNameVietnamese}',
                          style: context.appText.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space4),

                        // Level & XP Bar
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

                  // Nút Mở danh sách nhiệm vụ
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

                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GuildsScreen()),
                      );
                    },
                    icon: const Icon(AppIcons.guild),
                    label: const Text('Bang hội riêng tư'),
                  ),
                  const SizedBox(height: AppTokens.space2),

                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StoriesScreen(),
                        ),
                      );
                    },
                    icon: const Icon(AppIcons.story),
                    label: const Text('Cốt truyện chương 1'),
                  ),
                  const SizedBox(height: AppTokens.space2),

                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(AppIcons.settings),
                    label: const Text('Sức khỏe và nhắc việc'),
                  ),
                  const SizedBox(height: AppTokens.space5),

                  AppCard(
                    hudFrame: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Quản lý tài khoản và dữ liệu',
                          style: context.appText.titleSmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space2),
                        Text(
                          'Bạn có thể xóa tài khoản và dữ liệu cá nhân bất cứ lúc nào.',
                          style: context.appText.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space3),
                        OutlinedButton.icon(
                          onPressed: _isDeleting
                              ? null
                              : _handleConfirmDeleteAccount,
                          icon: _isDeleting
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.error,
                                  ),
                                )
                              : const Icon(AppIcons.delete),
                          label: Text(
                            _isDeleting ? 'Đang xóa…' : 'Xóa tài khoản',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.error,
                            side: BorderSide(color: colors.error),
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
}
