import 'package:flutter/material.dart';

import '../services/health_service.dart';
import '../services/notification_service.dart';
import '../ui/core/extensions/build_context_extensions.dart';
import '../ui/core/theme/app_tokens.dart';
import '../ui/core/widgets/app_card.dart';
import '../ui/core/widgets/app_page_content.dart';
import '../ui/core/widgets/app_section_header.dart';
import '../ui/core/widgets/app_system_title.dart';
import '../ui/core/widgets/system_atmosphere_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.healthService});

  final HealthService? healthService;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final HealthService _healthService =
      widget.healthService ?? HealthService();
  bool _isLoadingSteps = false;
  int? _todaySteps;
  bool _notifEnabled = false;
  bool _isUpdatingNotification = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 0);
  String? _stepsError;

  @override
  void initState() {
    super.initState();
    _loadNotificationStatus();
    _loadSteps();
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
    setState(() {
      _isLoadingSteps = true;
      _stepsError = null;
    });
    try {
      if (requestPermission) {
        final granted = await _healthService.requestPermission();
        if (!granted) {
          if (!mounted) return;
          setState(() {
            _stepsError = 'Chưa cấp quyền truy cập dữ liệu sức khỏe.';
          });
          return;
        }
      }

      final steps = await _healthService.getTodaySteps();
      if (!mounted) return;
      setState(() {
        _todaySteps = steps;
        if (steps == null) {
          _stepsError = 'Chưa cấp quyền truy cập dữ liệu sức khỏe.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _stepsError = 'Không thể đọc dữ liệu bước chân. Hãy thử đồng bộ lại.';
      });
    } finally {
      if (mounted) setState(() => _isLoadingSteps = false);
    }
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
            content: Text(error.toString().replaceFirst('Bad state: ', ''))),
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
            content: Text(error.toString().replaceFirst('Bad state: ', ''))),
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
          eyebrow: 'THIẾT BỊ / CẤU HÌNH',
          title: 'Sức khỏe và nhắc việc',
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
                              Icon(Icons.directions_walk,
                                  color: colors.primary),
                              const SizedBox(width: AppTokens.space3),
                              Expanded(
                                child: Text(
                                  _stepsError ??
                                      (_todaySteps != null
                                          ? '$_todaySteps bước'
                                          : 'Chưa cấp quyền'),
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
                            'Nếu số bước chưa cập nhật, hãy kiểm tra quyền truy cập sức khỏe của thiết bị.',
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
                          OutlinedButton.icon(
                            onPressed: _isLoadingSteps
                                ? null
                                : () => _loadSteps(requestPermission: true),
                            icon: const Icon(Icons.sync),
                            label: Text(
                              _todaySteps == null
                                  ? 'Cấp quyền và đồng bộ'
                                  : 'Đồng bộ bước chân',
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
                            trailing: const Icon(Icons.schedule),
                            onTap: _isUpdatingNotification
                                ? null
                                : _selectReminderTime,
                          ),
                          if (NotificationService.initializationError != null ||
                              !NotificationService.isTimeZoneReady) ...[
                            const SizedBox(height: AppTokens.space2),
                            Text(
                              NotificationService.initializationError ??
                                  'Chưa xác định được múi giờ thiết bị. Hãy thử lại trước khi bật nhắc việc.',
                              style: context.appText.bodySmall?.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ],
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
