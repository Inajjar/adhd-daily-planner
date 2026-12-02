import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Local notifications: the daily "start your day" reminder and the
/// end-of-session alert for Focus Mode.
///
/// Every call is best-effort: failures (missing permission, plugin not
/// available in tests) are logged and never thrown to the UI.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int _dailyReminderId = 1;
  static const int _focusEndId = 2;

  static const NotificationDetails _details = NotificationDetails(
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentSound: true,
    ),
    android: AndroidNotificationDetails(
      'planner_reminders',
      'Reminders',
      channelDescription: 'Daily planning and focus reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }
    try {
      tz_data.initializeTimeZones();
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (error) {
      debugPrint('NotificationService: timezone setup failed: $error');
    }

    try {
      await _plugin.initialize(
        const InitializationSettings(
          // Permission is requested explicitly after onboarding, not at launch.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _isInitialized = true;
    } catch (error) {
      debugPrint('NotificationService: init failed: $error');
    }
  }

  Future<bool> requestPermission() async {
    // Screenshot builds (DEMO_DATA) must not show the system prompt.
    if (const bool.fromEnvironment('DEMO_DATA')) {
      return false;
    }
    await initialize();
    if (!_isInitialized) {
      return false;
    }
    try {
      final ios =
          _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >();
      if (ios != null) {
        return await ios.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      final android =
          _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (error) {
      debugPrint('NotificationService: permission request failed: $error');
      return false;
    }
  }

  /// Schedules a reminder every day at [time] ("HH:mm", local time).
  Future<void> scheduleDailyReminder(String time) async {
    await initialize();
    if (!_isInitialized) {
      return;
    }
    final parts = time.split(':');
    final hour = int.tryParse(parts.first) ?? 8;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 30 : 30;

    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        _dailyReminderId,
        'Ready to start your day?',
        'Open your plan and pick just one small task.',
        next,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (error) {
      debugPrint('NotificationService: daily reminder failed: $error');
    }
  }

  Future<void> cancelDailyReminder() => _cancel(_dailyReminderId);

  /// Alerts the user when a focus session ends, even if the app is closed.
  Future<void> scheduleFocusEnd({
    required DateTime endsAt,
    required String taskTitle,
  }) async {
    await initialize();
    if (!_isInitialized) {
      return;
    }
    try {
      await _plugin.zonedSchedule(
        _focusEndId,
        'Focus session done 🎉',
        'Nice work on "$taskTitle". Come back to log it.',
        tz.TZDateTime.from(endsAt, tz.local),
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (error) {
      debugPrint('NotificationService: focus reminder failed: $error');
    }
  }

  Future<void> cancelFocusEnd() => _cancel(_focusEndId);

  Future<void> _cancel(int id) async {
    if (!_isInitialized) {
      return;
    }
    try {
      await _plugin.cancel(id);
    } catch (error) {
      debugPrint('NotificationService: cancel $id failed: $error');
    }
  }
}
