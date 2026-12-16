import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User-controlled notification preferences (persisted in SharedPreferences).
@immutable
class NotificationPreferences {
  final bool masterEnabled;
  final bool dailyReminder;
  final int dailyHour;
  final int dailyMinute;
  final bool budgetAlerts;
  final bool debtReminders;
  final bool subscriptionReminders;
  final bool khumsReminders;
  final bool goalsAndPurchases;
  final bool monthlyReport;
  final bool backupReminder;

  const NotificationPreferences({
    this.masterEnabled = true,
    this.dailyReminder = true,
    this.dailyHour = 21,
    this.dailyMinute = 0,
    this.budgetAlerts = true,
    this.debtReminders = true,
    this.subscriptionReminders = true,
    this.khumsReminders = true,
    this.goalsAndPurchases = true,
    this.monthlyReport = true,
    this.backupReminder = true,
  });

  TimeOfDay get dailyTime => TimeOfDay(hour: dailyHour, minute: dailyMinute);

  NotificationPreferences copyWith({
    bool? masterEnabled,
    bool? dailyReminder,
    int? dailyHour,
    int? dailyMinute,
    bool? budgetAlerts,
    bool? debtReminders,
    bool? subscriptionReminders,
    bool? khumsReminders,
    bool? goalsAndPurchases,
    bool? monthlyReport,
    bool? backupReminder,
  }) {
    return NotificationPreferences(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      dailyReminder: dailyReminder ?? this.dailyReminder,
      dailyHour: dailyHour ?? this.dailyHour,
      dailyMinute: dailyMinute ?? this.dailyMinute,
      budgetAlerts: budgetAlerts ?? this.budgetAlerts,
      debtReminders: debtReminders ?? this.debtReminders,
      subscriptionReminders:
          subscriptionReminders ?? this.subscriptionReminders,
      khumsReminders: khumsReminders ?? this.khumsReminders,
      goalsAndPurchases: goalsAndPurchases ?? this.goalsAndPurchases,
      monthlyReport: monthlyReport ?? this.monthlyReport,
      backupReminder: backupReminder ?? this.backupReminder,
    );
  }

  static const _p = 'notif_pref_';

  static NotificationPreferences fromPrefs(SharedPreferences prefs) {
    const d = NotificationPreferences();
    return NotificationPreferences(
      masterEnabled: prefs.getBool('${_p}master') ?? d.masterEnabled,
      dailyReminder: prefs.getBool('${_p}daily') ?? d.dailyReminder,
      dailyHour: prefs.getInt('${_p}daily_hour') ?? d.dailyHour,
      dailyMinute: prefs.getInt('${_p}daily_minute') ?? d.dailyMinute,
      budgetAlerts: prefs.getBool('${_p}budget') ?? d.budgetAlerts,
      debtReminders: prefs.getBool('${_p}debt') ?? d.debtReminders,
      subscriptionReminders:
          prefs.getBool('${_p}subscription') ?? d.subscriptionReminders,
      khumsReminders: prefs.getBool('${_p}khums') ?? d.khumsReminders,
      goalsAndPurchases: prefs.getBool('${_p}goals') ?? d.goalsAndPurchases,
      monthlyReport: prefs.getBool('${_p}monthly') ?? d.monthlyReport,
      backupReminder: prefs.getBool('${_p}backup') ?? d.backupReminder,
    );
  }

  Future<void> save(SharedPreferences prefs) async {
    await prefs.setBool('${_p}master', masterEnabled);
    await prefs.setBool('${_p}daily', dailyReminder);
    await prefs.setInt('${_p}daily_hour', dailyHour);
    await prefs.setInt('${_p}daily_minute', dailyMinute);
    await prefs.setBool('${_p}budget', budgetAlerts);
    await prefs.setBool('${_p}debt', debtReminders);
    await prefs.setBool('${_p}subscription', subscriptionReminders);
    await prefs.setBool('${_p}khums', khumsReminders);
    await prefs.setBool('${_p}goals', goalsAndPurchases);
    await prefs.setBool('${_p}monthly', monthlyReport);
    await prefs.setBool('${_p}backup', backupReminder);
  }
}

class NotificationPreferencesNotifier extends Notifier<NotificationPreferences> {
  @override
  NotificationPreferences build() {
    _load();
    return const NotificationPreferences();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = NotificationPreferences.fromPrefs(prefs);
  }

  Future<void> update(NotificationPreferences Function(NotificationPreferences) fn) async {
    final next = fn(state);
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await next.save(prefs);
  }
}

final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesNotifier, NotificationPreferences>(
  NotificationPreferencesNotifier.new,
);
