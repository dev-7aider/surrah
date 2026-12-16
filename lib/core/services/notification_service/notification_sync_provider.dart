import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show OrderingTerm, OrderingMode;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pockaw/core/database/database_provider.dart';
import 'package:pockaw/core/database/pockaw_database.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/localization/locale_provider.dart';
import 'package:pockaw/core/router/app_router.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/core/services/notification_service/notification_preferences.dart';
import 'package:pockaw/core/services/notification_service/notification_service.dart';
import 'package:pockaw/features/debt/data/enum/debt_type.dart';
import 'package:pockaw/features/khums/data/enum/khums_payment_status.dart';
import 'package:pockaw/features/planned_purchases/data/enum/purchase_priority.dart';
import 'package:pockaw/features/user_activity/data/enum/user_activity_action.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Notification ID ranges (keeps scheduling idempotent & cancellable).
class _Ids {
  static const dailyBase = 1100; // 1100..1106 (next 7 days)
  static const backup = 1200;
  static const monthly = 1201;
  static const debtBase = 10000; // + id*2 (+0 before, +1 due-day)
  static const khumsYearBase = 20000; // + id*2
  static const khumsInstallmentBase = 30000; // + id
  static const purchaseBase = 40000; // + id
  static const subscriptionBase = 44000; // + id*2 (+0 before expiry, +1 due day)
  static const budgetBase = 50000; // + id*2 (+0 at 80%, +1 at 100%)
  static const goalBase = 60000; // + id*2 (+0 at 50%, +1 at 100%)

  /// Anything below this is a "scheduled" reminder we fully own & rebuild.
  static const scheduledMax = 50000;
}

final notificationSyncProvider = Provider<NotificationSyncService>((ref) {
  return NotificationSyncService(ref.watch(databaseProvider), ref);
});

/// Watches data & preference changes and keeps notifications in sync.
final autoNotificationSyncProvider = Provider<void>((ref) {
  final service = ref.watch(notificationSyncProvider);
  final db = ref.watch(databaseProvider);

  ref.listen(notificationPreferencesProvider, (_, _) => service.requestSync());
  ref.listen(localeNotifierProvider, (_, _) => service.requestSync());

  final subs = <StreamSubscription>[
    db.transactionDao.watchAllTransactionsWithDetails().listen((_) => service.requestSync(checkAlerts: true)),
    db.budgetDao.watchAllBudgets().listen((_) => service.requestSync(checkAlerts: true)),
    db.debtDao.watchAllDebts().listen((_) => service.requestSync()),
    db.goalDao.watchAllGoals().listen((_) => service.requestSync(checkAlerts: true)),
    db.khumsDao.watchAllKhumsYears().listen((_) => service.requestSync()),
    db.plannedPurchaseDao.watchActivePurchases().listen((_) => service.requestSync()),
    db.subscriptionDao.watchAllSubscriptions().listen((_) => service.requestSync()),
  ];

  ref.onDispose(() {
    for (final s in subs) {
      s.cancel();
    }
    service.dispose();
  });

  Future.delayed(const Duration(seconds: 3), () {
    final currentPath = router.state.uri.toString();
    if (currentPath != Routes.splash && currentPath != Routes.onboarding) {
      NotificationService.consumeLaunchPayload();
    }
    service.requestSync(checkAlerts: true);
  });
});

class NotificationSyncService {
  final AppDatabase db;
  final Ref ref;
  NotificationSyncService(this.db, this.ref);

  Timer? _debounce;
  bool _pendingAlerts = false;
  bool _running = false;
  static const _sentKey = 'notif_sent_keys';
  static const _baselineKey = 'notif_baseline_done';

  void dispose() => _debounce?.cancel();

  void requestSync({bool checkAlerts = false}) {
    _pendingAlerts |= checkAlerts;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1500), _run);
  }

  bool get _ar {
    final locale = ref.read(localeNotifierProvider);
    final lang = locale?.languageCode ??
        PlatformDispatcher.instance.locale.languageCode;
    return lang == 'ar';
  }

  String _t(String ar, String en) => _ar ? ar : en;

  String _money(double v, String currency) {
    final sym = (currency == 'IQD' && _ar) ? 'د.ع' : currency;
    return '${v.toPriceFormat()} $sym';
  }

  Future<void> _run() async {
    if (_running) {
      requestSync(checkAlerts: _pendingAlerts);
      return;
    }
    _running = true;
    final checkAlerts = _pendingAlerts;
    _pendingAlerts = false;
    try {
      final prefs = ref.read(notificationPreferencesProvider);
      if (!prefs.masterEnabled) {
        await NotificationService.cancelAll();
        return;
      }
      await _rebuildScheduled(prefs);
      if (checkAlerts) await _checkEventAlerts(prefs);
    } catch (e, st) {
      debugPrint('Notification sync failed: $e\n$st');
    } finally {
      _running = false;
    }
  }

  // ───────────────────────── Scheduled reminders ─────────────────────────

  Future<void> _rebuildScheduled(NotificationPreferences p) async {
    // Cancel every pending scheduled reminder we own, then rebuild.
    for (final id in await NotificationService.pendingIds()) {
      if (id < _Ids.scheduledMax) await NotificationService.cancel(id);
    }
    final now = DateTime.now();

    if (p.dailyReminder) await _scheduleDaily(p, now);
    if (p.debtReminders) await _scheduleDebts(now);
    if (p.subscriptionReminders) await _scheduleSubscriptions(now);
    if (p.khumsReminders) await _scheduleKhums(now);
    if (p.goalsAndPurchases) await _schedulePurchases(now);
    if (p.monthlyReport) await _scheduleMonthly(now);
    if (p.backupReminder) await _scheduleBackup(now);
  }

  static const _dailyAr = [
    'شلون كان يومك؟ دقيقة وحدة سجّل بيها مصاريف اليوم حتى تبقى ميزانيتك مضبوطة ✍️',
    'صرفت شي اليوم؟ سجّل مصاريفك وخلّي جيبك مرتاح ☕',
    'تذكير سريع: 30 ثانية لتسجيل مصاريف اليوم تحميك من سؤال "وين راح الراتب؟" 💡',
    'لا تخلّي المصاريف الصغيرة تفلت منك، سجّلها الآن 🪙',
  ];
  static const _dailyEn = [
    "How was your day? Take a minute to log today's expenses ✍️",
    'Spent anything today? Log it and keep your budget on track ☕',
    'Quick reminder: 30 seconds now saves you from wondering where the money went 💡',
    "Don't let small expenses slip away — log them now 🪙",
  ];

  Future<void> _scheduleDaily(NotificationPreferences p, DateTime now) async {
    final txs = await db.transactionDao.watchAllTransactionsWithDetails().first;
    final today = DateTime(now.year, now.month, now.day);
    final loggedToday = txs.any((t) =>
        !t.date.isBefore(today) && t.date.isBefore(today.add(const Duration(days: 1))));

    final rnd = Random(today.millisecondsSinceEpoch);
    for (var i = 0; i < 7; i++) {
      if (i == 0 && loggedToday) continue; // smart skip
      final day = today.add(Duration(days: i));
      final at = DateTime(day.year, day.month, day.day, p.dailyHour, p.dailyMinute);
      final idx = rnd.nextInt(_dailyAr.length);
      await NotificationService.schedule(
        id: _Ids.dailyBase + i,
        title: _t('وقت التدوين اليومي', 'Daily check-in'),
        body: _ar ? _dailyAr[idx] : _dailyEn[idx],
        at: at,
        channel: NotificationChannel.reminders,
        payload: '/transaction-form?type=expense',
        // User explicitly picked this time; still clamp to quiet hours.
      );
    }
  }

  Future<void> _scheduleDebts(DateTime now) async {
    final debts = await db.debtDao.watchAllDebts().first;
    for (final d in debts) {
      if (d.id == null || d.dueDate == null || d.status == 'completed') continue;
      final remaining = (d.totalAmount - d.paidAmount).clamp(0, double.infinity).toDouble();
      if (remaining <= 0) continue;
      final due = d.dueDate!;
      final amount = _money(remaining, d.wallet.currency);
      final iOwe = d.debtType == DebtType.iOwe;
      final payload = '/debt-details/${d.id}';

      final before = DateTime(due.year, due.month, due.day, 10, 30)
          .subtract(const Duration(days: 2));
      await NotificationService.schedule(
        id: _Ids.debtBase + d.id! * 2,
        title: _t('موعد دين قريب 🤝', 'Upcoming debt 🤝'),
        body: iOwe
            ? _t('بعد يومين موعد سداد دين ${d.personName} بمبلغ $amount',
                'In 2 days: repay ${d.personName} $amount')
            : _t('بعد يومين موعد استرجاع $amount من ${d.personName}',
                'In 2 days: collect $amount from ${d.personName}'),
        at: before,
        channel: NotificationChannel.commitments,
        payload: payload,
      );
      await NotificationService.schedule(
        id: _Ids.debtBase + d.id! * 2 + 1,
        title: _t('اليوم موعد الاستحقاق 📅', 'Due today 📅'),
        body: iOwe
            ? _t('اليوم موعد سداد $amount إلى ${d.personName}',
                'Today: repay $amount to ${d.personName}')
            : _t('اليوم موعد استرجاع $amount من ${d.personName}',
                'Today: collect $amount from ${d.personName}'),
        at: DateTime(due.year, due.month, due.day, 10, 0),
        channel: NotificationChannel.commitments,
        payload: payload,
      );
    }
  }

  Future<void> _scheduleSubscriptions(DateTime now) async {
    final subs = await db.subscriptionDao.watchAllSubscriptions().first;
    for (final s in subs) {
      if (s.id == null || !s.isActive || !s.reminderEnabled) continue;
      final end = s.endDate;
      final amount = _money(s.amount, s.currency);
      final cycleText = s.cycle.label(isArabic: _ar);
      final payload = '/subscription-details/${s.id}';

      if (s.remindBeforeDays > 0) {
        final before = DateTime(end.year, end.month, end.day, 10, 0)
            .subtract(Duration(days: s.remindBeforeDays));
        final daysAr = s.remindBeforeDays == 1
            ? 'يوم واحد'
            : s.remindBeforeDays == 2
                ? 'يومين'
                : '${s.remindBeforeDays} أيام';
        await NotificationService.schedule(
          id: _Ids.subscriptionBase + s.id! * 2,
          title: _t('قرب انتهاء اشتراك 🔔', 'Subscription ending soon 🔔'),
          body: _t(
            'ينتهي اشتراك "${s.title}" ($cycleText) بعد $daysAr بمبلغ $amount.',
            '"${s.title}" ($cycleText) ends in ${s.remindBeforeDays} day(s) ($amount).',
          ),
          at: before,
          channel: NotificationChannel.commitments,
          payload: payload,
        );
      }

      await NotificationService.schedule(
        id: _Ids.subscriptionBase + s.id! * 2 + 1,
        title: _t(
          s.autoRenew
              ? 'اليوم تجديد اشتراكك 📅'
              : 'اليوم ينتهي اشتراكك 📅',
          s.autoRenew
              ? 'Subscription renews today 📅'
              : 'Subscription ends today 📅',
        ),
        body: s.autoRenew
            ? _t(
                'اليوم موعد تجديد اشتراك "${s.title}" ($cycleText) بمبلغ $amount.',
                'Today "${s.title}" ($cycleText) renews for $amount.',
              )
            : _t(
                'اليوم ينتهي اشتراك "${s.title}" ($cycleText).',
                'Today "${s.title}" ($cycleText) expires.',
              ),
        at: DateTime(end.year, end.month, end.day, 9, 30),
        channel: NotificationChannel.commitments,
        payload: payload,
      );
    }
  }

  Future<void> _scheduleKhums(DateTime now) async {
    final year = await db.khumsDao.getActiveKhumsYear();
    if (year == null) return;
    final end = year.gregorianEndDate;
    if (year.paymentStatus != KhumsPaymentStatus.paid) {
      await NotificationService.schedule(
        id: _Ids.khumsYearBase + year.id * 2,
        title: _t('رأس السنة الخمسية بعد أسبوع 🕌', 'Khums year ends in a week 🕌'),
        body: _t('جهّز جرد أموالك، باقي 7 أيام على رأس سنتك الخمسية.',
            'Prepare your asset review — 7 days left until your Khums date.'),
        at: DateTime(end.year, end.month, end.day, 11).subtract(const Duration(days: 7)),
        channel: NotificationChannel.commitments,
        payload: '/khums',
      );
      await NotificationService.schedule(
        id: _Ids.khumsYearBase + year.id * 2 + 1,
        title: _t('اليوم رأس سنتك الخمسية 🕌', 'Your Khums date is today 🕌'),
        body: _t('حان وقت حساب الخمس وتسويته.', "It's time to calculate and settle your Khums."),
        at: DateTime(end.year, end.month, end.day, 11),
        channel: NotificationChannel.commitments,
        payload: '/khums',
      );
    }

    final installments = await db.khumsDao.getInstallments(year.id);
    for (final ins in installments) {
      if (ins.isPaid) continue;
      final due = ins.dueDate;
      await NotificationService.schedule(
        id: _Ids.khumsInstallmentBase + ins.id,
        title: _t('قسط الخمس قريب', 'Khums installment due soon'),
        body: _t('القسط رقم ${ins.installmentNumber} بمبلغ ${ins.amount.toPriceFormat()} يستحق بعد يومين.',
            'Installment #${ins.installmentNumber} (${ins.amount.toPriceFormat()}) is due in 2 days.'),
        at: DateTime(due.year, due.month, due.day, 11).subtract(const Duration(days: 2)),
        channel: NotificationChannel.commitments,
        payload: '/khums/detail/${year.id}',
      );
    }
  }

  Future<void> _schedulePurchases(DateTime now) async {
    final items = await db.plannedPurchaseDao.watchActivePurchases().first;
    for (final it in items) {
      if (it.isPurchased || it.priority != PurchasePriority.desireWant) continue;
      final c = it.createdAt.add(const Duration(days: 7));
      await NotificationService.schedule(
        id: _Ids.purchaseBase + it.id,
        title: _t('تذكير ذكي 🤔', 'Smart check-in 🤔'),
        body: _t('مضى أسبوع على إضافة "${it.title}" لقائمة رغباتك. هل ما زلت تحتاجها فعلاً؟',
            'A week ago you added "${it.title}" to your wishlist. Do you still really need it?'),
        at: DateTime(c.year, c.month, c.day, 18),
        channel: NotificationChannel.reminders,
        payload: '/planned-purchases',
      );
    }
  }

  Future<void> _scheduleMonthly(DateTime now) async {
    final next = DateTime(now.year, now.month + 1, 1, 10);
    await NotificationService.schedule(
      id: _Ids.monthly,
      title: _t('ملخص شهرك جاهز 📊', 'Your monthly summary is ready 📊'),
      body: _t('شوف وين راحت فلوسك الشهر الماضي وكم وفّرت.',
          'See where your money went last month and how much you saved.'),
      at: next,
      channel: NotificationChannel.reports,
      payload: '/basic-monthly-reports',
    );
  }

  Future<void> _scheduleBackup(DateTime now) async {
    final rows = await (db.select(db.userActivities)
          ..where((a) => a.action.equals(UserActivityAction.backupCreated.nameAsString))
          ..orderBy([(a) => OrderingTerm(expression: a.timestamp, mode: OrderingMode.desc)])
          ..limit(1))
        .get();
    final last = rows.isEmpty ? null : rows.first.timestamp;

    DateTime target;
    if (last == null || now.difference(last).inDays >= 7) {
      // Next Sunday 19:00
      final daysToSunday = (DateTime.sunday - now.weekday) % 7;
      target = DateTime(now.year, now.month, now.day + daysToSunday, 19);
      if (!target.isAfter(now)) target = target.add(const Duration(days: 7));
    } else {
      final due = last.add(const Duration(days: 7));
      target = DateTime(due.year, due.month, due.day, 19);
    }
    await NotificationService.schedule(
      id: _Ids.backup,
      title: _t('بياناتك تهمنا ☁️', 'Protect your data ☁️'),
      body: _t('مضى أسبوع على آخر نسخة احتياطية. احفظ نسخة آمنة بضغطة واحدة.',
          "It's been a week since your last backup. Save a safe copy in one tap."),
      at: target,
      channel: NotificationChannel.reminders,
      payload: '/backup-restore',
    );
  }

  // ───────────────────────── Event-driven alerts ─────────────────────────

  Future<void> _checkEventAlerts(NotificationPreferences p) async {
    final sp = await SharedPreferences.getInstance();
    final sent = (sp.getStringList(_sentKey) ?? []).toSet();
    // On the very first run, record current state silently to avoid a flood.
    final baseline = !(sp.getBool(_baselineKey) ?? false);
    final before = sent.length;

    Future<void> fire(String key, Future<void> Function() send) async {
      if (sent.contains(key)) return;
      sent.add(key);
      if (!baseline) await send();
    }

    // Budgets
    if (p.budgetAlerts || baseline) {
      final budgets = await db.budgetDao.watchAllBudgets().first;
      for (final b in budgets) {
        if (b.id == null || b.amount <= 0) continue;
        final now = DateTime.now();
        if (now.isBefore(b.startDate) || now.isAfter(b.endDate.add(const Duration(days: 1)))) {
          continue;
        }
        final spent = await db.budgetDao.getSpentAmountForBudget(b);
        final ratio = spent / b.amount;
        final period = b.startDate.millisecondsSinceEpoch;
        final cat = b.category.title;
        final cur = b.wallet.currency;
        final payload = '/budget-details/${b.id}';

        if (ratio >= 1.0) {
          sent.add('budget_${b.id}_${period}_80'); // skip the 80% one
          await fire('budget_${b.id}_${period}_100', () => NotificationService.showRespectingQuietHours(
                id: _Ids.budgetBase + b.id! * 2 + 1,
                title: _t('تجاوزت الميزانية 🛑', 'Budget exceeded 🛑'),
                body: _t('تجاوزت ميزانية [$cat] بمقدار ${_money(spent - b.amount, cur)}.',
                    'You went over your [$cat] budget by ${_money(spent - b.amount, cur)}.'),
                channel: NotificationChannel.budget,
                payload: payload,
              ));
        } else if (ratio >= 0.8) {
          await fire('budget_${b.id}_${period}_80', () => NotificationService.showRespectingQuietHours(
                id: _Ids.budgetBase + b.id! * 2,
                title: _t('انتبه يا بطل ⚠️', 'Heads up ⚠️'),
                body: _t('ميزانية [$cat] وصلت ${(ratio * 100).floor()}%. باقي ${_money(b.amount - spent, cur)}.',
                    '[$cat] budget is at ${(ratio * 100).floor()}%. ${_money(b.amount - spent, cur)} left.'),
                channel: NotificationChannel.budget,
                payload: payload,
              ));
        }
      }
    }

    // Goals
    if (p.goalsAndPurchases || baseline) {
      final goals = await db.goalDao.watchAllGoals().first;
      for (final g in goals) {
        if (g.targetAmount <= 0) continue;
        final ratio = g.currentAmount / g.targetAmount;
        if (ratio >= 1.0) {
          sent.add('goal_${g.id}_50');
          await fire('goal_${g.id}_100', () => NotificationService.showRespectingQuietHours(
                id: _Ids.goalBase + g.id * 2 + 1,
                title: _t('مبروك! حققت هدفك 🎉', 'Goal reached! 🎉'),
                body: _t('وصلت لهدف "${g.title}" بالكامل. إنجاز يستاهل الاحتفال!',
                    'You fully reached "${g.title}". Worth celebrating!'),
                channel: NotificationChannel.reports,
                payload: 'goal:${g.id}',
              ));
        } else if (ratio >= 0.5) {
          await fire('goal_${g.id}_50', () => NotificationService.showRespectingQuietHours(
                id: _Ids.goalBase + g.id * 2,
                title: _t('نص الطريق 💪', 'Halfway there 💪'),
                body: _t('قطعت نص الطريق لهدف "${g.title}". استمر!',
                    'You are halfway to "${g.title}". Keep going!'),
                channel: NotificationChannel.reports,
                payload: 'goal:${g.id}',
              ));
        }
      }
    }

    if (baseline) await sp.setBool(_baselineKey, true);
    if (sent.length != before) {
      // Keep the list bounded.
      final list = sent.toList();
      await sp.setStringList(_sentKey, list.length > 500 ? list.sublist(list.length - 500) : list);
    }
  }
}
