import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../data/repositories/settings_repository.dart';

/// Local reminders: morning plan, evening reflection, Sunday review.
/// Permission is only requested when the user turns reminders on.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  /// Called with a route ('/today', '/reflect', '/week/review') on tap.
  static void Function(String route)? onRoute;
  static String? _pendingRoute;

  static const _channelId = 'kinwii_reminders';
  static const _channelName = 'Kinwii Reminders';
  static const _channelDesc = 'Planning, reflection and weekly review reminders';

  static const _morningId = 100;
  static const _eveningId = 200;
  static const _weeklyId = 300;

  Future<void> init() async {
    tz.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fall back to UTC.
    }

    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: ios,
      ),
      onDidReceiveNotificationResponse: (r) => _open(r.payload),
    );

    try {
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp == true) {
        _pendingRoute = launch!.notificationResponse?.payload;
      }
    } catch (_) {}
  }

  static void _open(String? payload) {
    if (payload == null) return;
    final handler = onRoute;
    if (handler == null) {
      _pendingRoute = payload;
    } else {
      handler(payload);
    }
  }

  /// Call once the router is ready to handle a cold-start tap.
  static void flushPending() {
    final route = _pendingRoute;
    _pendingRoute = null;
    if (route != null) onRoute?.call(route);
  }

  /// Returns true if the user allowed notifications.
  Future<bool> requestPermission() async {
    final ios = await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    final android = await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    return ios ?? android ?? false;
  }

  /// Whether the OS lets Kinwii notify: true, false, or null if unknown.
  Future<bool?> isPermitted() async {
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return (await ios.checkPermissions())?.isEnabled;
    final android =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return android?.areNotificationsEnabled();
  }

  /// Reschedule everything from settings.
  Future<void> apply(AppSettings s) async {
    await _plugin.cancelAll();
    if (!s.remindersConfigured) return;
    if (s.morning.enabled) {
      await _daily(_morningId, s.morning.time, 'Plan your day',
          'Pick today\'s focus. Two minutes is enough.', '/today');
    }
    if (s.evening.enabled) {
      await _daily(_eveningId, s.evening.time, 'Time to reflect',
          'What did you learn today? What will you do differently?', '/reflect');
    }
    if (s.weekly.enabled) {
      await _plugin.zonedSchedule(
        id: _weeklyId,
        title: 'Weekly review',
        body: 'Look back on your week and plan the next one.',
        scheduledDate: _next(s.weekly.time, weekday: DateTime.sunday),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: '/week/review',
      );
    }
  }

  Future<void> _daily(
      int id, TimeOfDay time, String title, String body, String payload) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _next(time),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
        ),
        iOS: DarwinNotificationDetails(),
      );

  tz.TZDateTime _next(TimeOfDay time, {int? weekday}) {
    final now = tz.TZDateTime.now(tz.local);
    var t = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (weekday != null) {
      while (t.weekday != weekday) {
        t = t.add(const Duration(days: 1));
      }
    }
    if (t.isBefore(now)) t = t.add(Duration(days: weekday == null ? 1 : 7));
    return t;
  }
}
