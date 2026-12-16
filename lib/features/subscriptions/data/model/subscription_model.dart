import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/features/category/data/model/category_model.dart';
import 'package:pockaw/features/subscriptions/data/enum/subscription_cycle.dart';
import 'package:pockaw/features/subscriptions/data/enum/subscription_status.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_preset.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';

class SubscriptionModel {
  final int? id;
  final String title;
  final String? providerName;
  final double amount;
  final String currency;
  final SubscriptionCycle cycle;
  final DateTime startDate;
  final DateTime endDate;
  final int remindBeforeDays;
  final bool reminderEnabled;
  final bool autoRenew;
  final SubscriptionStatus status;
  final int? walletId;
  final int? categoryId;
  final String iconKey;
  final String? notes;
  final int totalPaidCount;
  final DateTime? lastPaidAt;
  final DateTime createdAt;

  // Joined optional models
  final WalletModel? wallet;
  final CategoryModel? category;

  const SubscriptionModel({
    this.id,
    required this.title,
    this.providerName,
    required this.amount,
    this.currency = 'IQD',
    this.cycle = SubscriptionCycle.monthly,
    required this.startDate,
    required this.endDate,
    this.remindBeforeDays = 3,
    this.reminderEnabled = true,
    this.autoRenew = true,
    this.status = SubscriptionStatus.active,
    this.walletId,
    this.categoryId,
    this.iconKey = 'repeat',
    this.notes,
    this.totalPaidCount = 0,
    this.lastPaidAt,
    required this.createdAt,
    this.wallet,
    this.category,
  });

  List<List<dynamic>> get icon =>
      iconKey.isEmpty ? HugeIcons.strokeRoundedRepeat : SubscriptionPreset.iconForKey(iconKey);

  bool get isActive => status == SubscriptionStatus.active;
  bool get isPaused => status == SubscriptionStatus.paused;
  bool get isCancelled => status == SubscriptionStatus.cancelled;

  /// Calendar-day difference between today and [endDate].
  /// `0` = ends today, `< 0` = expired, `> 0` = days remaining.
  int get daysRemaining {
    final now = DateTime.now();
    final todayOnly = DateTime(now.year, now.month, now.day);
    final endOnly = DateTime(endDate.year, endDate.month, endDate.day);
    return endOnly.difference(todayOnly).inDays;
  }

  bool get isExpired => isActive && daysRemaining < 0;

  bool get isDueToday => isActive && daysRemaining == 0;

  /// Expiring within the user's reminder window (or within 7 days).
  bool get isExpiringSoon {
    if (!isActive) return false;
    final threshold = remindBeforeDays > 3 ? remindBeforeDays : 5;
    return daysRemaining >= 0 && daysRemaining <= threshold;
  }

  /// Progress of the current billing period (`0.0` at cycle start -> `1.0` at endDate).
  double get cycleProgress {
    final now = DateTime.now();
    final todayOnly = DateTime(now.year, now.month, now.day);
    final endOnly = DateTime(endDate.year, endDate.month, endDate.day);
    final inferredCycleStart = cycle.subtractCycle(endOnly);
    final startOnly = DateTime(startDate.year, startDate.month, startDate.day);
    final periodStart =
        inferredCycleStart.isAfter(startOnly) ? inferredCycleStart : startOnly;

    final totalDays = endOnly.difference(periodStart).inDays;
    if (totalDays <= 0) return todayOnly.isBefore(endOnly) ? 0.0 : 1.0;

    final elapsedDays = todayOnly.difference(periodStart).inDays;
    return (elapsedDays / totalDays).clamp(0.0, 1.0);
  }

  double get monthlyEquivalent => cycle.toMonthlyEquivalent(amount);

  double get yearlyEquivalent => cycle.toYearlyEquivalent(amount);

  String remainingLabel({required bool isArabic}) {
    if (isCancelled) {
      return isArabic ? 'ملغي' : 'Cancelled';
    }
    if (isPaused) {
      return isArabic ? 'متوقف مؤقتاً' : 'Paused';
    }
    final days = daysRemaining;
    if (days < 0) {
      final overdue = days.abs();
      if (overdue == 1) {
        return isArabic ? 'منتهي منذ يوم' : 'Expired 1 day ago';
      }
      return isArabic ? 'منتهي منذ $overdue يوم' : 'Expired $overdue days ago';
    }
    if (days == 0) {
      return isArabic ? 'ينتهي اليوم' : 'Ends today';
    }
    if (days == 1) {
      return isArabic ? 'ينتهي غداً' : 'Ends tomorrow';
    }
    if (days == 2) {
      return isArabic ? 'باقي يومين' : '2 days left';
    }
    if (days <= 10) {
      return isArabic ? 'باقي $days أيام' : '$days days left';
    }
    return isArabic ? 'باقي $days يوم' : '$days days left';
  }

  SubscriptionModel copyWith({
    int? id,
    String? title,
    String? providerName,
    double? amount,
    String? currency,
    SubscriptionCycle? cycle,
    DateTime? startDate,
    DateTime? endDate,
    int? remindBeforeDays,
    bool? reminderEnabled,
    bool? autoRenew,
    SubscriptionStatus? status,
    int? walletId,
    int? categoryId,
    String? iconKey,
    String? notes,
    int? totalPaidCount,
    DateTime? lastPaidAt,
    DateTime? createdAt,
    WalletModel? wallet,
    CategoryModel? category,
  }) {
    return SubscriptionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      providerName: providerName ?? this.providerName,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      cycle: cycle ?? this.cycle,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      remindBeforeDays: remindBeforeDays ?? this.remindBeforeDays,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      autoRenew: autoRenew ?? this.autoRenew,
      status: status ?? this.status,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      iconKey: iconKey ?? this.iconKey,
      notes: notes ?? this.notes,
      totalPaidCount: totalPaidCount ?? this.totalPaidCount,
      lastPaidAt: lastPaidAt ?? this.lastPaidAt,
      createdAt: createdAt ?? this.createdAt,
      wallet: wallet ?? this.wallet,
      category: category ?? this.category,
    );
  }
}
