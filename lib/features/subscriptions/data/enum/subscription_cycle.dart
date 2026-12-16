enum SubscriptionCycle {
  daily(0),
  weekly(1),
  monthly(2),
  quarterly(3),
  semiAnnual(4),
  yearly(5);

  final int dbValue;
  const SubscriptionCycle(this.dbValue);

  static SubscriptionCycle fromDbValue(int value) {
    for (final c in SubscriptionCycle.values) {
      if (c.dbValue == value) return c;
    }
    return SubscriptionCycle.monthly;
  }

  String label({required bool isArabic}) {
    switch (this) {
      case SubscriptionCycle.daily:
        return isArabic ? 'يومي' : 'Daily';
      case SubscriptionCycle.weekly:
        return isArabic ? 'أسبوعي' : 'Weekly';
      case SubscriptionCycle.monthly:
        return isArabic ? 'شهري' : 'Monthly';
      case SubscriptionCycle.quarterly:
        return isArabic ? 'ربع سنوي (3 أشهر)' : 'Quarterly (3 mo)';
      case SubscriptionCycle.semiAnnual:
        return isArabic ? 'نصف سنوي (6 أشهر)' : 'Semi-Annual (6 mo)';
      case SubscriptionCycle.yearly:
        return isArabic ? 'سنوي' : 'Yearly';
    }
  }

  String shortPeriod({required bool isArabic}) {
    switch (this) {
      case SubscriptionCycle.daily:
        return isArabic ? 'يوم' : 'day';
      case SubscriptionCycle.weekly:
        return isArabic ? 'أسبوع' : 'wk';
      case SubscriptionCycle.monthly:
        return isArabic ? 'شهر' : 'mo';
      case SubscriptionCycle.quarterly:
        return isArabic ? '3 أشهر' : '3 mo';
      case SubscriptionCycle.semiAnnual:
        return isArabic ? '6 أشهر' : '6 mo';
      case SubscriptionCycle.yearly:
        return isArabic ? 'سنة' : 'yr';
    }
  }

  /// Calculates the next cycle end/renewal date from [base], clamping end-of-month safely.
  DateTime addCycle(DateTime base) {
    switch (this) {
      case SubscriptionCycle.daily:
        return DateTime(base.year, base.month, base.day + 1, base.hour, base.minute);
      case SubscriptionCycle.weekly:
        return DateTime(base.year, base.month, base.day + 7, base.hour, base.minute);
      case SubscriptionCycle.monthly:
        return _addMonths(base, 1);
      case SubscriptionCycle.quarterly:
        return _addMonths(base, 3);
      case SubscriptionCycle.semiAnnual:
        return _addMonths(base, 6);
      case SubscriptionCycle.yearly:
        return _addMonths(base, 12);
    }
  }

  /// Subtracts one billing cycle from [endDate] to determine the current cycle start.
  DateTime subtractCycle(DateTime endDate) {
    switch (this) {
      case SubscriptionCycle.daily:
        return DateTime(endDate.year, endDate.month, endDate.day - 1);
      case SubscriptionCycle.weekly:
        return DateTime(endDate.year, endDate.month, endDate.day - 7);
      case SubscriptionCycle.monthly:
        return _addMonths(endDate, -1);
      case SubscriptionCycle.quarterly:
        return _addMonths(endDate, -3);
      case SubscriptionCycle.semiAnnual:
        return _addMonths(endDate, -6);
      case SubscriptionCycle.yearly:
        return _addMonths(endDate, -12);
    }
  }

  double toMonthlyEquivalent(double amount) {
    switch (this) {
      case SubscriptionCycle.daily:
        return amount * 30.0;
      case SubscriptionCycle.weekly:
        return amount * (52.0 / 12.0);
      case SubscriptionCycle.monthly:
        return amount;
      case SubscriptionCycle.quarterly:
        return amount / 3.0;
      case SubscriptionCycle.semiAnnual:
        return amount / 6.0;
      case SubscriptionCycle.yearly:
        return amount / 12.0;
    }
  }

  double toYearlyEquivalent(double amount) {
    switch (this) {
      case SubscriptionCycle.daily:
        return amount * 365.0;
      case SubscriptionCycle.weekly:
        return amount * 52.0;
      case SubscriptionCycle.monthly:
        return amount * 12.0;
      case SubscriptionCycle.quarterly:
        return amount * 4.0;
      case SubscriptionCycle.semiAnnual:
        return amount * 2.0;
      case SubscriptionCycle.yearly:
        return amount;
    }
  }

  static DateTime _addMonths(DateTime date, int monthsToAdd) {
    final totalMonths = date.year * 12 + (date.month - 1) + monthsToAdd;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final clampedDay =
        date.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : date.day;
    return DateTime(
      targetYear,
      targetMonth,
      clampedDay,
      date.hour,
      date.minute,
    );
  }
}
