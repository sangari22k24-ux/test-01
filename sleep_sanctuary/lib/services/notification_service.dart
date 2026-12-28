import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/routine_item.dart';
import '../models/screen_time_settings.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int screenTimeNotificationId = 1001;
  static const String _screenChannelId = 'screen_time_reminders';
  static const String _routineChannelId = 'bedtime_routine_reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    try {
      tz.initializeTimeZones();
      final localTz = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTz.identifier));
    } catch (e) {
      debugPrint('Timezone initialization fallback to UTC: $e');
      tz.initializeTimeZones();
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: initSettings);
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    await initialize();
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return false;
    final granted = await androidPlugin.requestNotificationsPermission();
    return granted ?? false;
  }

  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false;
    await initialize();
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return false;
    return await androidPlugin.areNotificationsEnabled() ?? false;
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> scheduleScreenTimeReminder({
    required ScreenTimeSettings settings,
    required int bedtimeHour,
    required int bedtimeMinute,
  }) async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.cancel(id: screenTimeNotificationId);

    if (!settings.enabled) return;

    final time = settings.effectiveReminderTime(
      bedtimeHour: bedtimeHour,
      bedtimeMinute: bedtimeMinute,
    );

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _screenChannelId,
        'Screen Time Reminders',
        channelDescription:
            'Gentle reminders to reduce late-night screen use before bedtime.',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );

    try {
      await _plugin.zonedSchedule(
        id: screenTimeNotificationId,
        title: 'Time to Wind Down Screens',
        body: settings.activeMessage,
        scheduledDate: _nextInstanceOfTime(time.hour, time.minute),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents:
            settings.repeatDaily ? DateTimeComponents.time : null,
      );
    } catch (e) {
      debugPrint('Could not schedule screen time reminder: $e');
    }
  }

  int _routineNotificationId(String itemId) {
    return 2000 + (itemId.hashCode.abs() % 50000);
  }

  Future<void> scheduleRoutineReminder({
    required RoutineItem item,
    required int bedtimeHour,
    required int bedtimeMinute,
  }) async {
    if (kIsWeb) return;
    await initialize();
    final notifId = _routineNotificationId(item.id);
    await _plugin.cancel(id: notifId);

    if (!item.isEnabled || !item.reminderEnabled) return;

    final time = item.scheduledTime(
      bedtimeHour: bedtimeHour,
      bedtimeMinute: bedtimeMinute,
    );

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _routineChannelId,
        'Bedtime Routine Reminders',
        channelDescription:
            'Scheduled reminders for your evening wind-down checklist.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      ),
    );

    try {
      await _plugin.zonedSchedule(
        id: notifId,
        title: 'Bedtime Routine: ${item.title}',
        body: item.subtitle,
        scheduledDate: _nextInstanceOfTime(time.hour, time.minute),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Could not schedule routine reminder: $e');
    }
  }

  Future<void> cancelRoutineReminder(String itemId) async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.cancel(id: _routineNotificationId(itemId));
  }

  Future<void> showTestNotification({required String message}) async {
    if (kIsWeb) return;
    await initialize();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _screenChannelId,
        'Screen Time Reminders',
        channelDescription:
            'Gentle reminders to reduce late-night screen use before bedtime.',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );
    await _plugin.show(
      id: 9001,
      title: 'SleepSanctuary Reminder Preview',
      body: message,
      notificationDetails: details,
    );
  }
}
