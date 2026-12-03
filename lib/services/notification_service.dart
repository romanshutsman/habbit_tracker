import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:habbit_tracker/domain/models/habbit.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const _channelId = 'habbit_reminders';
  static const _channelName = 'Habit reminders';
  static const _channelDescription = 'Daily habit reminder time';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return;
    }

    tzdata.initializeTimeZones();
    final name = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(name));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(settings);

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      const channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    _initialized = true;
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  int _idFor(String habbitId) => habbitId.hashCode;

  NotificationDetails _details() => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

  tz.TZDateTime _nextDaily(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (next.isBefore(now)) {
      next = next.add(const Duration(days: 1));
    }
    return next;
  }

  Future<void> scheduleHabbit(Habbit habbit) async {
    if (kIsWeb) return;
    if (!_initialized) await init();
    if (habbit.isCompleted) {
      await cancelHabbit(habbit.id);
      return;
    }

    final when = _nextDaily(habbit.remindAt.hour, habbit.remindAt.minute);
    await _plugin.zonedSchedule(
      _idFor(habbit.id),
      habbit.name,
      habbit.description,
      when,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelHabbit(String habbitId) async {
    if (kIsWeb) return;
    await _plugin.cancel(_idFor(habbitId));
  }

  /// Debug: `await NotificationService().showTestNotification();`
  Future<void> showTestNotification() async {
    if (!_initialized) await init();
    await _plugin.show(
      999,
      'Test',
      'Notifications work',
      _details(),
    );
  }

  Future<void> rescheduleAll(Iterable<Habbit> habits) async {
    if (kIsWeb) return;
    if (!_initialized) await init();

    for (final h in habits) {
      if (h.isCompleted) {
        await cancelHabbit(h.id);
      } else {
        await scheduleHabbit(h);
      }
    }
  }
}