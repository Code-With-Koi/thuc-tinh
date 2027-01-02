import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:thuc_tinh/services/reminder_schedule.dart';

void main() {
  late tz.Location location;
  setUpAll(() {
    timezone_data.initializeTimeZones();
    location = tz.getLocation('Asia/Ho_Chi_Minh');
  });

  group('ReminderSchedule.nextOccurrence', () {
    test('uses the selected time later today in the device timezone', () {
      final result = ReminderSchedule.nextOccurrence(
        location: location,
        now: DateTime.utc(2026, 1, 1, 0),
        hour: 8,
        minute: 30,
      );

      expect(result.year, 2026);
      expect(result.month, 1);
      expect(result.day, 1);
      expect(result.hour, 8);
      expect(result.minute, 30);
    });

    test('schedules tomorrow when the selected time has passed', () {
      final result = ReminderSchedule.nextOccurrence(
        location: location,
        now: tz.TZDateTime(location, 2026, 1, 1, 8),
        hour: 8,
        minute: 0,
      );

      expect(result.day, 2);
      expect(result.hour, 8);
      expect(result.minute, 0);
    });

    test('rolls over to the next month', () {
      final result = ReminderSchedule.nextOccurrence(
        location: location,
        now: tz.TZDateTime(location, 2026, 1, 31, 23, 59),
        hour: 8,
        minute: 0,
      );

      expect(result.month, 2);
      expect(result.day, 1);
    });

    test('rejects invalid time values', () {
      expect(
        () => ReminderSchedule.nextOccurrence(
          location: location,
          now: DateTime.utc(2026),
          hour: 24,
          minute: 0,
        ),
        throwsArgumentError,
      );
    });
  });
}
