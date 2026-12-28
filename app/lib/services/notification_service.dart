import 'dart:io';

import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_schedule.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _kNotifEnabled = 'notif_enabled';
  static const String _kNotifTime = 'notif_time';
  static const String _kLegacyNotifHour = 'notif_hour';
  static const String _kLegacyNotifMinute = 'notif_minute';

  static bool _isTimeZoneReady = false;
  static Future<void>? _initialization;
  static String? _initializationError;

  static bool get isTimeZoneReady => _isTimeZoneReady;

  static String? get initializationError => _initializationError;

  static Future<void> init() => _initialization ??= _initialize();

  static Future<void> _initialize() async {
    _initializationError = null;
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    try {
      await _notificationsPlugin.initialize(initSettings);
      timezone_data.initializeTimeZones();
      final timeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZone.identifier));
      _isTimeZoneReady = true;
    } catch (error) {
      _isTimeZoneReady = false;
      _initializationError =
          'Không thể khởi tạo thông báo hoặc xác định múi giờ: $error';
      return;
    }

    try {
      if (_isTimeZoneReady && await isEnabled()) {
        final time = await getReminderTime();
        await scheduleDailyReminder(hour: time.hour, minute: time.minute);
      }
    } catch (error) {
      _initializationError = 'Không thể khôi phục lịch nhắc: $error';
    }
  }

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kNotifEnabled) ?? false;
  }

  static Future<TimeOfDay> getReminderTime() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTime = prefs.getString(_kNotifTime);
    if (savedTime != null) {
      final parts = savedTime.split(':');
      if (parts.length == 2) {
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour != null &&
            minute != null &&
            hour >= 0 &&
            hour < 24 &&
            minute >= 0 &&
            minute < 60) {
          return TimeOfDay(hour: hour, minute: minute);
        }
      }
    }

    final legacyHour = prefs.getInt(_kLegacyNotifHour) ?? 8;
    final legacyMinute = prefs.getInt(_kLegacyNotifMinute) ?? 0;
    if (legacyHour >= 0 &&
        legacyHour < 24 &&
        legacyMinute >= 0 &&
        legacyMinute < 60) {
      return TimeOfDay(hour: legacyHour, minute: legacyMinute);
    }

    return const TimeOfDay(hour: 8, minute: 0);
  }

  static Future<void> setEnabled(
    bool enabled, {
    int hour = 8,
    int minute = 0,
  }) async {
    final time = TimeOfDay(hour: hour, minute: minute);
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw ArgumentError('Giờ nhắc không hợp lệ.');
    }

    if (enabled) {
      await init();
      if (!_isTimeZoneReady) {
        throw StateError(
          _initializationError ?? 'Không thể xác định múi giờ của thiết bị.',
        );
      }
      if (!await _requestNotificationPermission()) {
        throw StateError('Bạn chưa cấp quyền gửi thông báo cho ứng dụng.');
      }
      await scheduleDailyReminder(hour: time.hour, minute: time.minute);
    } else {
      await cancelReminder();
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotifEnabled, enabled);
    await prefs.setString(_kNotifTime, _formatTime(time));
  }

  static Future<void> setReminderTime(TimeOfDay time) async {
    if (await isEnabled()) {
      await setEnabled(true, hour: time.hour, minute: time.minute);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kNotifTime, _formatTime(time));
  }

  static Future<bool> _requestNotificationPermission() async {
    if (Platform.isAndroid) {
      final result = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      return result ?? true;
    }

    if (Platform.isIOS) {
      final result = await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? true;
    }

    return true;
  }

  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    if (!_isTimeZoneReady) {
      throw StateError(
        _initializationError ?? 'Không thể xác định múi giờ của thiết bị.',
      );
    }

    const androidDetails = AndroidNotificationDetails(
      'daily_quest_channel',
      'Nhắc nhở nhiệm vụ hằng ngày',
      channelDescription: 'Nhắc nhở bạn hoàn thành nhiệm vụ RPG hôm nay',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);
    final scheduledDate = ReminderSchedule.nextOccurrence(
      location: tz.local,
      now: DateTime.now(),
      hour: hour,
      minute: minute,
    );

    await _notificationsPlugin.zonedSchedule(
      0,
      'Hệ Thống Thức Tỉnh',
      'Hãy dành thời gian hoàn thành nhiệm vụ hôm nay.',
      scheduledDate,
      details,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.wallClockTime,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelReminder() async {
    await _notificationsPlugin.cancel(0);
  }

  static String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
