import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:freezer_app/domain/reminder.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// The weekly reminder. The phone shows it, so the app can be closed.
abstract interface class Reminders {
  /// Asks for permission if the phone needs it. False when it is refused.
  Future<bool> allow();

  /// Whether the phone lets this app show notifications now.
  Future<bool> allowed();

  /// Shows [text] every Sunday at 5 PM, in place of any earlier text.
  Future<void> schedule(ReminderText text);

  Future<void> cancel();
}

class PhoneReminders implements Reminders {
  static const _id = 1;

  final _plugin = FlutterLocalNotificationsPlugin();

  late final Future<void> _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_reminder'),
    ),
  );

  /// Calls run one after another, so the newest list always wins.
  Future<void> _queue = Future.value();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();

  @override
  Future<bool> allow() async {
    await _ready;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> allowed() async {
    await _ready;
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<void> schedule(ReminderText text) => _enqueue(() async {
    await _plugin.zonedSchedule(
      id: _id,
      title: text.title,
      body: text.body,
      scheduledDate: await _nextTime(),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_reminder',
          'Weekly reminder',
          channelDescription: 'What to eat first, on Sundays',
        ),
      ),
      // A few minutes late is fine. Exact alarms need a special permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  });

  @override
  Future<void> cancel() => _enqueue(() => _plugin.cancel(id: _id));

  Future<void> _enqueue(Future<void> Function() call) {
    final result = _queue.then((_) => _ready).then((_) => call());
    // One failed call must not stop the later ones.
    _queue = result.catchError((_) {});
    return result;
  }

  Future<tz.TZDateTime> _nextTime() async {
    final next = nextReminder(DateTime.now());
    tz.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      return tz.TZDateTime(
        tz.getLocation(zone.identifier),
        next.year,
        next.month,
        next.day,
        next.hour,
      );
    } on tz.LocationNotFoundException {
      // A zone without a name, such as GMT+3, has no clock changes either.
      return tz.TZDateTime.from(next, tz.UTC);
    }
  }
}
