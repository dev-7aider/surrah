import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pockaw/core/database/database_provider.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/budget/data/model/budget_model.dart';
import 'package:pockaw/features/debt/data/model/debt_model.dart';
import 'package:pockaw/features/notifications/data/model/notification_item.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kNotificationsHistoryKey = 'pockaw_notification_history_v1';
const String _kDismissedSmartAlertsKey = 'pockaw_dismissed_smart_alerts_v1';

class NotificationsNotifier extends Notifier<List<NotificationItem>> {
  @override
  List<NotificationItem> build() {
    _loadNotifications();
    return const [];
  }

  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_kNotificationsHistoryKey) ?? [];

    if (rawList.isEmpty) {
      // Seed with initial friendly welcome & tips notifications
      final initialItems = [
        NotificationItem(
          id: 'welcome_pockaw',
          title: 'مرحباً بك في Pockaw!',
          body: 'رفيقك المالي الذكي لإدارة المصاريف، الميزانيات، والديون بدقة وسهولة.',
          type: NotificationType.system,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          isRead: false,
          route: Routes.notificationSettings,
          routeLabel: 'تخصيص الإشعارات',
        ),
        NotificationItem(
          id: 'tip_daily_logging',
          title: 'نصيحة مالية: سجّل أولاً بأول',
          body: 'تسجيل المصاريف فور حدوثها يمنحك رؤية واضحة وميزانية محكمة تدوم طوال الشهر.',
          type: NotificationType.reminder,
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          isRead: true,
          route: Routes.transactionForm,
          routeLabel: 'إضافة معاملة',
        ),
      ];
      state = initialItems;
      await _saveNotifications();
    } else {
      final items = rawList
          .map((itemStr) {
            try {
              return NotificationItem.fromJson(
                  jsonDecode(itemStr) as Map<String, dynamic>);
            } catch (_) {
              return null;
            }
          })
          .whereType<NotificationItem>()
          .toList();
      state = items;
    }
  }

  Future<void> _saveNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = state.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_kNotificationsHistoryKey, jsonList);
  }

  Future<void> addNotification(NotificationItem item) async {
    if (state.any((n) => n.id == item.id)) return;
    state = [item, ...state];
    await _saveNotifications();
  }

  Future<void> markAsRead(String id) async {
    state = state.map((item) {
      if (item.id == id) {
        return item.copyWith(isRead: true);
      }
      return item;
    }).toList();
    await _saveNotifications();
  }

  Future<void> markAllAsRead() async {
    state = state.map((item) => item.copyWith(isRead: true)).toList();
    await _saveNotifications();
  }

  Future<void> deleteNotification(String id) async {
    state = state.where((item) => item.id != id).toList();
    final prefs = await SharedPreferences.getInstance();
    final dismissed = prefs.getStringList(_kDismissedSmartAlertsKey) ?? [];
    if (!dismissed.contains(id)) {
      dismissed.add(id);
      await prefs.setStringList(_kDismissedSmartAlertsKey, dismissed);
    }
    await _saveNotifications();
  }

  Future<void> clearAll() async {
    state = const [];
    await _saveNotifications();
  }
}

final notificationsNotifierProvider =
    NotifierProvider<NotificationsNotifier, List<NotificationItem>>(
  NotificationsNotifier.new,
);

final _budgetsStreamProvider = StreamProvider<List<BudgetModel>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.budgetDao.watchAllBudgets();
});

final _debtsStreamProvider = StreamProvider<List<DebtModel>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.debtDao.watchAllDebts();
});

final _subscriptionsStreamProvider =
    StreamProvider<List<SubscriptionModel>>((ref) {
      final db = ref.watch(databaseProvider);
      return db.subscriptionDao.watchAllSubscriptions();
    });

/// Combined notifications provider:
/// Merges persisted notifications with dynamic live alerts from the database!
final notificationsProvider = Provider<List<NotificationItem>>((ref) {
  final persistedList = ref.watch(notificationsNotifierProvider);
  final List<NotificationItem> dynamicAlerts = [];
  final now = DateTime.now();

  // 1. Live Budget Alerts (Watch budgets)
  final budgetsAsync = ref.watch(_budgetsStreamProvider);
  budgetsAsync.whenData((budgets) {
    for (final b in budgets) {
      if (b.amount <= 0) continue;
      final categoryName = b.category.title;
      final alertId = 'budget_live_${b.id}_${now.month}_${now.year}';
      if (!persistedList.any((p) => p.id == alertId)) {
        // Friendly informative budget reminder
        dynamicAlerts.add(
          NotificationItem(
            id: alertId,
            title: 'ميزانية $categoryName',
            body: 'الميزانية المخصصة: ${b.amount.toStringAsFixed(0)} د.ع. تابع مصاريفك بانتظام لتجنب التجاوز.',
            type: NotificationType.budget,
            createdAt: now,
            isRead: false,
            route: Routes.budgetDetails,
            routeLabel: 'تفاصيل الميزانية',
          ),
        );
      }
    }
  });

  // 2. Live Debt Reminders (Upcoming or Overdue)
  final debtsAsync = ref.watch(_debtsStreamProvider);
  debtsAsync.whenData((debts) {
    for (final d in debts) {
      if (d.isCompleted) continue;
      if (d.dueDate == null) continue;
      final daysDiff = d.dueDate!.difference(now).inDays;
      if (daysDiff <= 3) {
        final debtId = 'debt_live_${d.id}_${d.dueDate!.day}';
        if (!persistedList.any((p) => p.id == debtId)) {
          final isOverdue = daysDiff < 0;
          final amount = d.remainingAmount > 0 ? d.remainingAmount : d.totalAmount;
          dynamicAlerts.add(
            NotificationItem(
              id: debtId,
              title: isOverdue
                  ? 'دين مستحق متأخر: ${d.personName}'
                  : 'موعد استحقاق دين: ${d.personName}',
              body: isOverdue
                  ? 'تأخر موعد سداد دين بقيمة ${amount.toStringAsFixed(0)} د.ع منذ ${daysDiff.abs()} يوم.'
                  : 'يقترب موعد سداد دين بقيمة ${amount.toStringAsFixed(0)} د.ع خلال ${daysDiff == 0 ? "اليوم" : "$daysDiff أيام"}.',
              type: NotificationType.debt,
              createdAt: now,
              isRead: false,
              route: Routes.debtList,
              routeLabel: 'عرض الديون',
            ),
          );
        }
      }
    }
  });

  // 3. Live Subscription Expiry Reminders
  final subscriptionsAsync = ref.watch(_subscriptionsStreamProvider);
  subscriptionsAsync.whenData((subs) {
    for (final s in subs) {
      if (!s.isActive || !s.reminderEnabled || s.id == null) continue;
      final days = s.daysRemaining;
      final threshold = s.remindBeforeDays > 0 ? s.remindBeforeDays : 0;
      if (days <= threshold) {
        final subAlertId =
            'sub_live_${s.id}_${s.endDate.year}_${s.endDate.month}_${s.endDate.day}';
        if (!persistedList.any((p) => p.id == subAlertId)) {
          final isExpired = days < 0;
          final cur = s.currency == 'IQD' ? 'د.ع' : s.currency;
          dynamicAlerts.add(
            NotificationItem(
              id: subAlertId,
              title: isExpired
                  ? 'اشتراك منتهي: ${s.title}'
                  : days == 0
                      ? 'ينتهي اليوم: ${s.title}'
                      : 'قرب انتهاء اشتراك: ${s.title}',
              body: isExpired
                  ? 'انتهى اشتراك "${s.title}" (${s.cycle.label(isArabic: true)}) منذ ${days.abs()} يوم بمبلغ ${s.amount.toStringAsFixed(0)} $cur.'
                  : days == 0
                      ? 'اليوم موعد انتهاء/تجديد اشتراك "${s.title}" (${s.cycle.label(isArabic: true)}) بمبلغ ${s.amount.toStringAsFixed(0)} $cur.'
                      : 'باقي $days يوم على انتهاء اشتراك "${s.title}" (${s.cycle.label(isArabic: true)}) بمبلغ ${s.amount.toStringAsFixed(0)} $cur.',
              type: NotificationType.subscription,
              createdAt: now,
              isRead: false,
              route: '${Routes.subscriptionDetails}/${s.id}',
              routeLabel: 'تفاصيل الاشتراك',
            ),
          );
        }
      }
    }
  });

  // Combine and sort by createdAt descending
  final all = <NotificationItem>[...dynamicAlerts, ...persistedList];
  all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return all;
});

/// Unread notifications count (for the notification bell badge)
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider);
  return list.where((item) => !item.isRead).length;
});
