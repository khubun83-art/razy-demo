import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'progress.dart';

const reminderTitle = 'ถึงเวลาสร้างบอทแล้ว';
const reminderBody = 'เรียนสักบทวันนี้เพื่อรักษาไฟและทำเป้าหมายรายวันให้ครบ';

/// A daily reminder on the phone. The default one uses local notifications;
/// tests swap in their own.
abstract class Reminders {
  Future<bool> requestPermission();

  /// Reminds first at [first], then every day at that time.
  Future<void> schedule(
    DateTime first, {
    required String title,
    required String body,
  });

  Future<void> cancel();
}

Reminders reminders = LocalReminders();

/// The next time to remind. Someone who already studied today waits for
/// tomorrow, and a time that has passed (or is now) also means tomorrow.
DateTime nextReminder(DateTime now, int minutes, {required bool studiedToday}) {
  final today = DateTime(now.year, now.month, now.day, 0, minutes);
  return studiedToday || !today.isAfter(now)
      ? DateTime(now.year, now.month, now.day + 1, 0, minutes)
      : today;
}

/// Keeps the scheduled reminder in step with the learner's settings and with
/// whether they have studied today.
class ReminderSync {
  ReminderSync(this.progress, this.reminders, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final LearnerProgress progress;
  final Reminders reminders;
  final DateTime Function() _clock;
  String? _last;

  void start() {
    progress.addListener(_changed);
    _changed();
  }

  void dispose() => progress.removeListener(_changed);

  void _changed() {
    final now = _clock();
    final signature =
        '${progress.reminderOn}|${progress.reminderMinutes}|'
        '${progress.studiedToday}|${now.year}-${now.month}-${now.day}';
    if (signature == _last) return;
    _last = signature;
    if (progress.reminderOn) {
      reminders.schedule(
        nextReminder(
          now,
          progress.reminderMinutes,
          studiedToday: progress.studiedToday,
        ),
        title: reminderTitle,
        body: reminderBody,
      );
    } else {
      reminders.cancel();
    }
  }
}

class LocalReminders implements Reminders {
  static const _id = 1;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _init();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (error) {
      debugPrint('Could not ask for notifications: $error');
      return false;
    }
  }

  @override
  Future<void> schedule(
    DateTime first, {
    required String title,
    required String body,
  }) async {
    try {
      await _init();
      await _plugin.zonedSchedule(
        id: _id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(first, tz.local),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder',
            'เตือนให้เรียน',
            channelDescription: 'เตือนให้เรียนทุกวันตามเวลาที่ตั้งไว้',
          ),
        ),
        // Close to the time is enough, and needs no special permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (error) {
      debugPrint('Could not schedule the reminder: $error');
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await _init();
      await _plugin.cancel(id: _id);
    } catch (error) {
      debugPrint('Could not cancel the reminder: $error');
    }
  }
}
