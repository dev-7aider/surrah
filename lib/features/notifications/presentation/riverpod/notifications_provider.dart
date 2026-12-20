import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pockaw/core/database/database_provider.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/localization/locale_provider.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/budget/data/model/budget_model.dart';
import 'package:pockaw/features/debt/data/model/debt_model.dart';
import 'package:pockaw/features/notifications/data/model/notification_item.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kNotificationsHistoryKey = 'pockaw_notification_history_v1';
const String _kDismissedSmartAlertsKey = 'pockaw_dismissed_smart_alerts_v1';
const String _kReadSmartAlertsKey = 'pockaw_read_smart_alerts_v1';

class NotificationsNotifier extends Notifier<List<NotificationItem>> {
  Set<String> _dismissedIds = {};
  Set<String> _readSmartIds = {};

  Set<String> get dismissedIds => _dismissedIds;
  Set<String> get readSmartIds => _readSmartIds;

  @override
  List<NotificationItem> build() {
    _loadNotifications();
    return const [];
  }

  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    _dismissedIds =
        (prefs.getStringList(_kDismissedSmartAlertsKey) ?? []).toSet();
    _readSmartIds = (prefs.getStringList(_kReadSmartAlertsKey) ?? []).toSet();
    final rawList = prefs.getStringList(_kNotificationsHistoryKey);

    if (rawList == null) {
      // Seed initial welcome & tips notifications (localized dynamically on display)
      final initialItems = [
        NotificationItem(
          id: 'welcome_pockaw',
          title: 'Welcome to SURRAH!',
          body:
              'Your smart financial companion for managing expenses, budgets, subscriptions, and debts with ease.',
          type: NotificationType.system,
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          isRead: false,
          route: Routes.notificationSettings,
          routeLabel: 'Notification Settings',
        ),
        NotificationItem(
          id: 'tip_daily_logging',
          title: 'Smart Tip: Log As You Go',
          body:
              'Recording expenses right away gives you a clear view and keeps your monthly budget on track.',
          type: NotificationType.reminder,
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          isRead: true,
          route: Routes.transactionForm,
          routeLabel: 'Add Transaction',
        ),
      ];
      state = initialItems;
      await _saveNotifications();
    } else {
      final items = rawList
          .map((itemStr) {
            try {
              return NotificationItem.fromJson(
                jsonDecode(itemStr) as Map<String, dynamic>,
              );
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
    _readSmartIds = {..._readSmartIds, id};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kReadSmartAlertsKey, _readSmartIds.toList());

    state = state.map((item) {
      if (item.id == id) {
        return item.copyWith(isRead: true);
      }
      return item;
    }).toList();
    await _saveNotifications();
  }

  Future<void> markAllAsRead() async {
    final allCurrent = ref.read(notificationsProvider);
    _readSmartIds = {
      ..._readSmartIds,
      ...allCurrent.map((e) => e.id),
    };
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kReadSmartAlertsKey, _readSmartIds.toList());

    state = state.map((item) => item.copyWith(isRead: true)).toList();
    await _saveNotifications();
  }

  Future<void> deleteNotification(String id) async {
    _dismissedIds = {..._dismissedIds, id};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _kDismissedSmartAlertsKey,
      _dismissedIds.toList(),
    );

    state = state.where((item) => item.id != id).toList();
    await _saveNotifications();
  }

  Future<void> clearAll() async {
    final allCurrent = ref.read(notificationsProvider);
    _dismissedIds = {
      ..._dismissedIds,
      ...allCurrent.map((e) => e.id),
    };
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _kDismissedSmartAlertsKey,
      _dismissedIds.toList(),
    );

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

/// Dynamically localizes built-in persisted notifications so switching app
/// language immediately updates previously cached welcome & tip items.
NotificationItem _localizeBuiltInItem(NotificationItem item, bool isAr) {
  switch (item.id) {
    case 'welcome_pockaw':
      return item.copyWith(
        title: isAr ? 'مرحباً بك في صُرّة!' : 'Welcome to SURRAH!',
        body: isAr
            ? 'رفيقك المالي الذكي لإدارة المصاريف، الميزانيات، الاشتراكات، والديون بدقة وسهولة.'
            : 'Your smart financial companion for managing expenses, budgets, subscriptions, and debts with ease.',
        routeLabel: isAr ? 'تخصيص الإشعارات' : 'Notification Settings',
      );
    case 'tip_daily_logging':
      return item.copyWith(
        title: isAr
            ? 'نصيحة مالية: سجّل أولاً بأول'
            : 'Smart Tip: Log As You Go',
        body: isAr
            ? 'تسجيل المصاريف فور حدوثها يمنحك رؤية واضحة وميزانية محكمة تدوم طوال الشهر.'
            : 'Recording expenses right away gives you a clear view and keeps your monthly budget on track.',
        routeLabel: isAr ? 'إضافة معاملة' : 'Add Transaction',
      );
    default:
      return item;
  }
}

/// Combined notifications provider:
/// Merges persisted notifications with dynamic live alerts from the database,
/// fully reactive to the user's selected app locale.
final notificationsProvider = Provider<List<NotificationItem>>((ref) {
  final savedLocale = ref.watch(localeNotifierProvider);
  final effectiveLang = savedLocale?.languageCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final isAr = effectiveLang == 'ar';
  String t(String a, String e) => isAr ? a : e;

  final persistedRaw = ref.watch(notificationsNotifierProvider);
  final notifier = ref.read(notificationsNotifierProvider.notifier);
  final dismissed = notifier.dismissedIds;
  final readSmart = notifier.readSmartIds;

  final persistedList = persistedRaw
      .where((item) => !dismissed.contains(item.id))
      .map((item) => _localizeBuiltInItem(item, isAr))
      .toList();

  final List<NotificationItem> dynamicAlerts = [];
  final now = DateTime.now();

  // 1. Live Budget Alerts
  final budgetsAsync = ref.watch(_budgetsStreamProvider);
  budgetsAsync.whenData((budgets) {
    for (final b in budgets) {
      if (b.amount <= 0) continue;
      final alertId = 'budget_live_${b.id}_${now.month}_${now.year}';
      if (dismissed.contains(alertId) ||
          persistedList.any((p) => p.id == alertId)) {
        continue;
      }

      final categoryName = isAr
          ? (b.category.titleAr.trim().isNotEmpty
              ? b.category.titleAr
              : b.category.title)
          : (b.category.titleEn.trim().isNotEmpty
              ? b.category.titleEn
              : b.category.title);
      final cur = (b.wallet.currency == 'IQD' && isAr)
          ? 'د.ع'
          : b.wallet.currency;

      dynamicAlerts.add(
        NotificationItem(
          id: alertId,
          title: t('ميزانية $categoryName', '$categoryName Budget'),
          body: t(
            'الميزانية المخصصة: ${b.amount.toPriceFormat()} $cur. تابع مصاريفك بانتظام لتجنب التجاوز.',
            'Allocated budget: ${b.amount.toPriceFormat()} $cur. Track your spending regularly to stay on target.',
          ),
          type: NotificationType.budget,
          createdAt: now,
          isRead: readSmart.contains(alertId),
          route: Routes.budgetDetails,
          routeLabel: t('تفاصيل الميزانية', 'Budget Details'),
        ),
      );
    }
  });

  // 2. Live Debt Reminders (Upcoming or Overdue)
  final activeCurrency =
      ref.watch(activeWalletProvider).asData?.value?.currency ?? 'IQD';
  final debtsAsync = ref.watch(_debtsStreamProvider);
  debtsAsync.whenData((debts) {
    for (final d in debts) {
      if (d.isCompleted || d.dueDate == null) continue;
      final daysDiff = d.dueDate!.difference(now).inDays;
      if (daysDiff <= 3) {
        final debtId = 'debt_live_${d.id}_${d.dueDate!.day}';
        if (dismissed.contains(debtId) ||
            persistedList.any((p) => p.id == debtId)) {
          continue;
        }
        final isOverdue = daysDiff < 0;
        final amount =
            d.remainingAmount > 0 ? d.remainingAmount : d.totalAmount;
        final cur =
            (activeCurrency == 'IQD' && isAr) ? 'د.ع' : activeCurrency;

        dynamicAlerts.add(
          NotificationItem(
            id: debtId,
            title: isOverdue
                ? t(
                    'دين مستحق متأخر: ${d.personName}',
                    'Overdue Debt: ${d.personName}',
                  )
                : t(
                    'موعد استحقاق دين: ${d.personName}',
                    'Upcoming Debt Due: ${d.personName}',
                  ),
            body: isOverdue
                ? t(
                    'تأخر موعد سداد دين بقيمة ${amount.toPriceFormat()} $cur منذ ${daysDiff.abs()} يوم.',
                    'A debt of ${amount.toPriceFormat()} $cur is overdue by ${daysDiff.abs()} day(s).',
                  )
                : t(
                    'يقترب موعد سداد دين بقيمة ${amount.toPriceFormat()} $cur خلال ${daysDiff == 0 ? "اليوم" : "$daysDiff أيام"}.',
                    'A debt of ${amount.toPriceFormat()} $cur is due ${daysDiff == 0 ? "today" : "in $daysDiff day(s)"}.',
                  ),
            type: NotificationType.debt,
            createdAt: now,
            isRead: readSmart.contains(debtId),
            route: Routes.debtList,
            routeLabel: t('عرض الديون', 'View Debts'),
          ),
        );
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
        if (dismissed.contains(subAlertId) ||
            persistedList.any((p) => p.id == subAlertId)) {
          continue;
        }
        final isExpired = days < 0;
        final cur = (s.currency == 'IQD' && isAr) ? 'د.ع' : s.currency;
        final cycleLabel = s.cycle.label(isArabic: isAr);

        dynamicAlerts.add(
          NotificationItem(
            id: subAlertId,
            title: isExpired
                ? t('اشتراك منتهي: ${s.title}', 'Expired Subscription: ${s.title}')
                : days == 0
                    ? t('ينتهي اليوم: ${s.title}', 'Due Today: ${s.title}')
                    : t(
                        'قرب انتهاء اشتراك: ${s.title}',
                        'Subscription Expiring Soon: ${s.title}',
                      ),
            body: isExpired
                ? t(
                    'انتهى اشتراك "${s.title}" ($cycleLabel) منذ ${days.abs()} يوم بمبلغ ${s.amount.toPriceFormat()} $cur.',
                    '"${s.title}" ($cycleLabel) expired ${days.abs()} day(s) ago (${s.amount.toPriceFormat()} $cur).',
                  )
                : days == 0
                    ? t(
                        'اليوم موعد انتهاء/تجديد اشتراك "${s.title}" ($cycleLabel) بمبلغ ${s.amount.toPriceFormat()} $cur.',
                        '"${s.title}" ($cycleLabel) is due/renewing today (${s.amount.toPriceFormat()} $cur).',
                      )
                    : t(
                        'باقي $days يوم على انتهاء اشتراك "${s.title}" ($cycleLabel) بمبلغ ${s.amount.toPriceFormat()} $cur.',
                        '"${s.title}" ($cycleLabel) expires in $days day(s) (${s.amount.toPriceFormat()} $cur).',
                      ),
            type: NotificationType.subscription,
            createdAt: now,
            isRead: readSmart.contains(subAlertId),
            route: '${Routes.subscriptionDetails}/${s.id}',
            routeLabel: t('تفاصيل الاشتراك', 'Subscription Details'),
          ),
        );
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
