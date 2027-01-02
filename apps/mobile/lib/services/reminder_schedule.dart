import 'package:timezone/timezone.dart' as tz;

abstract final class ReminderSchedule {
  static tz.TZDateTime nextOccurrence({
    required tz.Location location,
    required DateTime now,
    required int hour,
    required int minute,
  }) {
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw ArgumentError('Giờ nhắc không hợp lệ.');
    }

    final localNow = tz.TZDateTime.from(now, location);
    final today = tz.TZDateTime(
      location,
      localNow.year,
      localNow.month,
      localNow.day,
      hour,
      minute,
    );

    if (today.isAfter(localNow)) return today;

    return tz.TZDateTime(
      location,
      localNow.year,
      localNow.month,
      localNow.day + 1,
      hour,
      minute,
    );
  }
}
