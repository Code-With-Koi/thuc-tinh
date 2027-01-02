import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/auth_and_profile_service.dart';
import '../services/health_service.dart';
import '../services/notification_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/utils/app_icons.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';
import 'login_screen.dart';
import 'settings_information_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.healthService, this.authService});

  final HealthService? healthService;
  final AuthAndProfileService? authService;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  late final HealthService _healthService =
      widget.healthService ?? HealthService();
  late final AuthAndProfileService _authService =
      widget.authService ?? AuthAndProfileService();
  bool _isLoadingSteps = false;
  bool _refreshStepsAfterCurrentLoad = false;
  int? _todaySteps;
  HealthPermissionStatus _permissionStatus = HealthPermissionStatus.unavailable;
  bool _notifEnabled = false;
  bool _isUpdatingNotification = false;
  bool _isDeletingAccount = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 0);
  String? _stepsError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadNotificationStatus();
    _loadSteps();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_loadSteps());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadNotificationStatus() async {
    final enabled = await NotificationService.isEnabled();
    final time = await NotificationService.getReminderTime();
    if (!mounted) return;
    setState(() {
      _notifEnabled = enabled;
      _reminderTime = time;
    });
  }

  Future<void> _loadSteps({bool requestPermission = false}) async {
    if (_isLoadingSteps) {
      _refreshStepsAfterCurrentLoad = true;
      return;
    }
    setState(() {
      _isLoadingSteps = true;
      _stepsError = null;
    });
    try {
      if (requestPermission) await _healthService.requestPermission();

      final permissionStatus = await _healthService.getPermissionStatus();
      if (!mounted) return;
      if (permissionStatus != HealthPermissionStatus.granted) {
        setState(() {
          _permissionStatus = permissionStatus;
          _todaySteps = null;
          _stepsError = permissionStatus == HealthPermissionStatus.unavailable
              ? 'Không thể kiểm tra quyền sức khỏe. Hãy thử đồng bộ lại.'
              : null;
        });
        return;
      }

      final steps = await _healthService.getTodaySteps();
      if (!mounted) return;
      setState(() {
        _permissionStatus = permissionStatus;
        _todaySteps = steps;
        _stepsError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _permissionStatus = HealthPermissionStatus.unavailable;
        _todaySteps = null;
        _stepsError = 'Không thể đọc dữ liệu bước chân. Hãy thử đồng bộ lại.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingSteps = false);
        if (_refreshStepsAfterCurrentLoad) {
          _refreshStepsAfterCurrentLoad = false;
          unawaited(_loadSteps());
        }
      }
    }
  }

  String get _stepsStatusText {
    if (_stepsError != null) return _stepsError!;
    return switch (_permissionStatus) {
      HealthPermissionStatus.granted =>
        _todaySteps == null
            ? 'Đã cấp quyền · Chưa có dữ liệu hôm nay'
            : '$_todaySteps bước',
      HealthPermissionStatus.denied =>
        'Chưa cấp quyền truy cập dữ liệu sức khỏe.',
      HealthPermissionStatus.providerInstallRequired =>
        'Cần cài hoặc cập nhật Health Connect để đồng bộ bước chân.',
      HealthPermissionStatus.providerUnavailable =>
        'Health Connect không khả dụng trên thiết bị này.',
      HealthPermissionStatus.unavailable =>
        'Chưa kiểm tra được quyền sức khỏe.',
    };
  }

  Future<void> _openHealthConnectInstall() async {
    try {
      await _healthService.installHealthConnect();
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _stepsError = 'Không thể mở cửa hàng ứng dụng. Hãy cập nhật Health Connect thủ công.',
      );
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          AppIcons.warning,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Xóa tài khoản?'),
        content: const Text(
          'Hành động này sẽ xóa vĩnh viễn nhân vật, chỉ số và toàn bộ dữ liệu cá nhân của bạn khỏi Hệ thống Thức Tỉnh. Hành động này không thể hoàn tác.',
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
            child: const Text('Xóa tài khoản'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _isDeletingAccount = true);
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
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể xóa tài khoản lúc này. Hãy thử lại.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isDeletingAccount = false);
    }
  }

  void _openInformationPage(SettingsInformationPage page) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SettingsInformationScreen(page: page),
      ),
    );
  }

  Widget _informationTile(String title, SettingsInformationPage page) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppTokens.space3),
      title: Text(title),
      subtitle: const Text('Chưa khả dụng · Website đang được chuẩn bị'),
      trailing: const Icon(AppIcons.arrowRight),
      onTap: () => _openInformationPage(page),
    );
  }

  Future<void> _handleNotifToggle(bool enabled) async {
    setState(() => _isUpdatingNotification = true);
    try {
      await NotificationService.setEnabled(
        enabled,
        hour: _reminderTime.hour,
        minute: _reminderTime.minute,
      );
      if (!mounted) return;
      setState(() => _notifEnabled = enabled);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            enabled ? 'Đã bật nhắc việc hằng ngày.' : 'Đã tắt nhắc việc.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingNotification = false);
    }
  }

  Future<void> _selectReminderTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      helpText: 'Chọn giờ nhắc',
      cancelText: 'Hủy',
      confirmText: 'Lưu',
    );
    if (selectedTime == null || !mounted) return;

    setState(() => _isUpdatingNotification = true);
    try {
      await NotificationService.setReminderTime(selectedTime);
      if (!mounted) return;
      setState(() => _reminderTime = selectedTime);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingNotification = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const AppSystemTitle(
          eyebrow: 'HỆ THỐNG / CẤU HÌNH',
          title: 'Cài đặt',
        ),
      ),
      body: SystemAtmosphereBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppTokens.space4),
            children: [
              AppPageContent(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppSectionHeader(
                      eyebrow: 'CẢM BIẾN / THIẾT BỊ',
                      title: 'Bước chân hôm nay',
                      description:
                          'Số bước được đọc từ dịch vụ sức khỏe của thiết bị.',
                    ),
                    const SizedBox(height: AppTokens.space3),
                    AppCard(
                      hudFrame: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(AppIcons.steps, color: colors.primary),
                              const SizedBox(width: AppTokens.space3),
                              Expanded(
                                child: Text(
                                  _stepsStatusText,
                                  style: context.appText.titleMedium?.copyWith(
                                    color: _stepsError == null
                                        ? colors.onSurface
                                        : colors.error,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                              if (_isLoadingSteps)
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.primary,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppTokens.space2),
                          Text(
                            switch (_permissionStatus) {
                              HealthPermissionStatus.providerInstallRequired => 'Android cần Health Connect được cài đặt/cập nhật trước khi cấp quyền đọc bước.',
                              HealthPermissionStatus.providerUnavailable => 'Tính năng bước chân hiện không được hỗ trợ trên thiết bị này.',
                              _ => 'Nếu số bước chưa cập nhật, hãy kiểm tra quyền truy cập sức khỏe của thiết bị.',
                            },
                            style: context.appText.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppTokens.space2),
                          Text(
                            'Nhiệm vụ đi bộ tạm thời chưa khả dụng cho đến khi có xác minh từ máy chủ.',
                            style: context.appText.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppTokens.space3),
                          if (_permissionStatus ==
                              HealthPermissionStatus.providerInstallRequired)
                            OutlinedButton.icon(
                              onPressed: _isLoadingSteps
                                  ? null
                                  : _openHealthConnectInstall,
                              icon: const Icon(AppIcons.settings),
                              label: const Text('Cài Health Connect'),
                            )
                          else if (_permissionStatus !=
                              HealthPermissionStatus.providerUnavailable)
                            OutlinedButton.icon(
                              onPressed: _isLoadingSteps
                                  ? null
                                  : () => _loadSteps(
                                      requestPermission:
                                          _permissionStatus !=
                                          HealthPermissionStatus.granted,
                                    ),
                              icon: const Icon(AppIcons.sync),
                              label: Text(
                                _permissionStatus ==
                                        HealthPermissionStatus.granted
                                    ? 'Đồng bộ bước chân'
                                    : 'Cấp quyền và đồng bộ',
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.space6),
                    const AppSectionHeader(
                      eyebrow: 'LỊCH TRÌNH / THÔNG BÁO',
                      title: 'Nhắc việc',
                      description: 'Một lời nhắc mỗi ngày vào giờ bạn chọn.',
                    ),
                    const SizedBox(height: AppTokens.space3),
                    AppCard(
                      hudFrame: true,
                      child: Column(
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Nhắc nhiệm vụ hằng ngày'),
                            subtitle: Text(
                              _notifEnabled ? 'Đang bật' : 'Đang tắt',
                            ),
                            value: _notifEnabled,
                            onChanged: _isUpdatingNotification
                                ? null
                                : _handleNotifToggle,
                          ),
                          const Divider(height: AppTokens.space4),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            enabled: !_isUpdatingNotification,
                            title: const Text('Giờ nhắc'),
                            subtitle: Text(_reminderTime.format(context)),
                            trailing: const Icon(AppIcons.schedule),
                            onTap: _isUpdatingNotification
                                ? null
                                : _selectReminderTime,
                          ),
                          if (NotificationService.initializationError != null ||
                              !NotificationService.isTimeZoneReady) ...[
                            const SizedBox(height: AppTokens.space2),
                            Text(
                              NotificationService.initializationError ?? 'Chưa xác định được múi giờ thiết bị. Hãy thử lại trước khi bật nhắc việc.',
                              style: context.appText.bodySmall?.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.space6),
                    const AppSectionHeader(
                      eyebrow: 'TÀI KHOẢN / DỮ LIỆU',
                      title: 'Quản lý tài khoản',
                      description:
                          'Kiểm soát dữ liệu cá nhân và tài khoản của bạn.',
                    ),
                    const SizedBox(height: AppTokens.space3),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Xóa toàn bộ dữ liệu cá nhân và nhân vật khỏi tài khoản.',
                            style: context.appText.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppTokens.space3),
                          OutlinedButton.icon(
                            onPressed: _isDeletingAccount
                                ? null
                                : _confirmDeleteAccount,
                            icon: const Icon(AppIcons.delete),
                            label: Text(
                              _isDeletingAccount
                                  ? 'Đang xóa…'
                                  : 'Xóa tài khoản',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.space6),
                    const AppSectionHeader(
                      eyebrow: 'HỆ THỐNG / TÀI LIỆU',
                      title: 'Thông tin và hỗ trợ',
                      description: 'Các trang sẽ khả dụng khi website chính thức sẵn sàng.',
                    ),
                    const SizedBox(height: AppTokens.space3),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _informationTile(
                            'Thông tin ứng dụng',
                            SettingsInformationPage.appInfo,
                          ),
                          const Divider(height: 1),
                          _informationTile(
                            'Chính sách',
                            SettingsInformationPage.policy,
                          ),
                          const Divider(height: 1),
                          _informationTile(
                            'Quyền và nghĩa vụ',
                            SettingsInformationPage.rights,
                          ),
                          const Divider(height: 1),
                          _informationTile(
                            'Câu hỏi thường gặp',
                            SettingsInformationPage.faq,
                          ),
                        ],
                      ),
                    ),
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
