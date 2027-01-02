import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thuc_tinh/services/notification_service.dart';

const _notificationChannel =
    MethodChannel('dexterous.com/flutter/local_notifications');
const _timezoneChannel = MethodChannel('flutter_timezone');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NotificationService.getReminderTime', () {
    test('reads the current stored time format', () async {
      SharedPreferences.setMockInitialValues({'notif_time': '06:45'});

      expect(
        await NotificationService.getReminderTime(),
        const TimeOfDay(hour: 6, minute: 45),
      );
    });

    test('reads the legacy hour and minute settings', () async {
      SharedPreferences.setMockInitialValues({
        'notif_hour': 7,
        'notif_minute': 15,
      });

      expect(
        await NotificationService.getReminderTime(),
        const TimeOfDay(hour: 7, minute: 15),
      );
    });

    test('uses the safe default for malformed stored and legacy times',
        () async {
      SharedPreferences.setMockInitialValues({
        'notif_time': '-1:75',
        'notif_hour': 99,
        'notif_minute': -1,
      });

      expect(
        await NotificationService.getReminderTime(),
        const TimeOfDay(hour: 8, minute: 0),
      );
    });
  });

  test('init restores the saved reminder in the device timezone', () async {
    SharedPreferences.setMockInitialValues({
      'notif_enabled': true,
      'notif_time': '06:45',
    });
    final previousPlatform = debugDefaultTargetPlatformOverride;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = previousPlatform;
    });

    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_notificationChannel, (call) async {
      calls.add(call);
      return call.method == 'initialize' ? true : null;
    });
    messenger.setMockMethodCallHandler(
      _timezoneChannel,
      (call) async => 'Asia/Ho_Chi_Minh',
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(_notificationChannel, null);
      messenger.setMockMethodCallHandler(_timezoneChannel, null);
    });

    await NotificationService.init();

    expect(
      NotificationService.isTimeZoneReady,
      isTrue,
      reason: NotificationService.initializationError,
    );
    expect(calls.map((call) => call.method), ['initialize', 'zonedSchedule']);
    final schedule = calls.last.arguments as Map<dynamic, dynamic>;
    expect(schedule['timeZoneName'], 'Asia/Ho_Chi_Minh');
    expect(
      schedule['scheduledDateTime'],
      matches(RegExp(r'T06:45:00$')),
    );
    expect(
      schedule['matchDateTimeComponents'],
      DateTimeComponents.time.index,
    );

    await NotificationService.setReminderTime(
      const TimeOfDay(hour: 7, minute: 15),
    );

    final updatedSchedule = calls
        .where((call) => call.method == 'zonedSchedule')
        .last
        .arguments as Map<dynamic, dynamic>;
    expect(updatedSchedule['timeZoneName'], 'Asia/Ho_Chi_Minh');
    expect(
      updatedSchedule['scheduledDateTime'],
      matches(RegExp(r'T07:15:00$')),
    );
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('notif_enabled'), isTrue);
    expect(preferences.getString('notif_time'), '07:15');
  });
}
