import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:pockaw/core/router/app_router.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Android channels — split by importance so users can tune them from system settings.
enum NotificationChannel {
  budget('pockaw_budget_alerts', 'تنبيهات الميزانية', Importance.high),
  commitments('pockaw_commitments', 'الديون والخمس', Importance.high),
  reminders('pockaw_reminders', 'التذكيرات', Importance.defaultImportance),
  reports('pockaw_reports', 'التقارير والإنجازات', Importance.low);

  final String id;
  final String label;
  final Importance importance;
  const NotificationChannel(this.id, this.label, this.importance);
}

/// Low-level wrapper around flutter_local_notifications.
///
/// Payload format: a GoRouter location (e.g. `/debt-details/5`).
/// Special case: `goal:<id>` → pushes [Routes.goalDetails] with `extra: id`.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static String? _pendingLaunchPayload;

  static bool get isSupported =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Quiet hours: nothing is delivered between 22:00 and 08:30.
  static const int quietStartHour = 22;
  static const int quietEndHour = 8;
  static const int quietEndMinute = 30;

  static Future<void> initialize() async {
    if (_initialized || !isSupported) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Baghdad'));
      }

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );

      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (r) => handlePayload(r.payload),
      );

      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        for (final c in NotificationChannel.values) {
          await android.createNotificationChannel(
            AndroidNotificationChannel(c.id, c.label, importance: c.importance),
          );
        }
      }

      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _pendingLaunchPayload = launch!.notificationResponse?.payload;
      }
      _initialized = true;
    } catch (e, st) {
      debugPrint('NotificationService init failed: $e\n$st');
    }
  }

  /// Call once the router/UI is ready to consume a cold-start tap.
  static void consumeLaunchPayload() {
    final p = _pendingLaunchPayload;
    _pendingLaunchPayload = null;
    if (p != null) {
      Future.delayed(const Duration(milliseconds: 800), () => handlePayload(p));
    }
  }

  static void handlePayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      if (payload.startsWith('goal:')) {
        final id = int.tryParse(payload.substring(5));
        if (id != null) router.push('/goal-details', extra: id);
        return;
      }
      router.push(payload);
    } catch (e) {
      debugPrint('Notification navigation failed: $e');
    }
  }

  static Future<bool> requestPermission() async {
    if (!isSupported) return false;
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ??
        false;
  }

  static NotificationDetails _details(NotificationChannel c, String body) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        c.id,
        c.label,
        importance: c.importance,
        priority: c.importance == Importance.high
            ? Priority.high
            : Priority.defaultPriority,
        styleInformation: BigTextStyleInformation(body),
        icon: '@mipmap/launcher_icon',
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  static bool isQuiet(DateTime t) {
    final mins = t.hour * 60 + t.minute;
    return t.hour >= quietStartHour ||
        mins < quietEndHour * 60 + quietEndMinute;
  }

  /// Shifts a time out of quiet hours to the next 08:30.
  static DateTime outOfQuietHours(DateTime t) {
    if (!isQuiet(t)) return t;
    var day = DateTime(t.year, t.month, t.day);
    if (t.hour >= quietStartHour) day = day.add(const Duration(days: 1));
    return DateTime(day.year, day.month, day.day, quietEndHour, quietEndMinute);
  }

  /// Shows now, or defers to 08:30 if currently in quiet hours.
  static Future<void> showRespectingQuietHours({
    required int id,
    required String title,
    required String body,
    required NotificationChannel channel,
    String? payload,
  }) async {
    if (!_initialized) return;
    final now = DateTime.now();
    if (isQuiet(now)) {
      await schedule(
        id: id,
        title: title,
        body: body,
        at: outOfQuietHours(now),
        channel: channel,
        payload: payload,
        respectQuietHours: false,
      );
      return;
    }
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details(channel, body),
      payload: payload,
    );
  }

  static Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required NotificationChannel channel,
    String? payload,
    bool respectQuietHours = true,
  }) async {
    if (!_initialized) return;
    final when = respectQuietHours ? outOfQuietHours(at) : at;
    if (!when.isAfter(DateTime.now())) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(when, tz.local),
        notificationDetails: _details(channel, body),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );
    } catch (e) {
      debugPrint('Failed to schedule notification $id: $e');
    }
  }

  static Future<List<int>> pendingIds() async {
    if (!_initialized) return [];
    final list = await _plugin.pendingNotificationRequests();
    return list.map((e) => e.id).toList();
  }

  static Future<void> cancel(int id) async {
    if (!_initialized) return;
    await _plugin.cancel(id: id);
  }

  static Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }
}
