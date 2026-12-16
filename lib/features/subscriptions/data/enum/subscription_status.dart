enum SubscriptionStatus {
  active(0),
  paused(1),
  cancelled(2);

  final int dbValue;
  const SubscriptionStatus(this.dbValue);

  static SubscriptionStatus fromDbValue(int value) {
    for (final s in SubscriptionStatus.values) {
      if (s.dbValue == value) return s;
    }
    return SubscriptionStatus.active;
  }

  String label({required bool isArabic}) {
    switch (this) {
      case SubscriptionStatus.active:
        return isArabic ? 'نشط' : 'Active';
      case SubscriptionStatus.paused:
        return isArabic ? 'متوقف مؤقتاً' : 'Paused';
      case SubscriptionStatus.cancelled:
        return isArabic ? 'ملغي' : 'Cancelled';
    }
  }
}
