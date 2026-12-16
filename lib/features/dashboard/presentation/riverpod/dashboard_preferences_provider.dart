import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Individual content sections that can be shown, hidden, or reordered
/// on the Home / Dashboard screen.
enum DashboardSection {
  balanceCard,
  cashFlow,
  spendingProgress,
  pinnedGoals,
  debts,
  subscriptions,
  khums,
  plannedPurchases,
  recentTransactions,
  analyticReports;

  String title({required bool isArabic}) {
    switch (this) {
      case DashboardSection.balanceCard:
        return isArabic ? 'بطاقة الرصيد والمحفظة' : 'Balance & Wallet Card';
      case DashboardSection.cashFlow:
        return isArabic ? 'ملخص الدخل والمصاريف' : 'Income & Expense Summary';
      case DashboardSection.spendingProgress:
        return isArabic ? 'مؤشر الصرف الشهري' : 'Monthly Spending Progress';
      case DashboardSection.pinnedGoals:
        return isArabic ? 'الأهداف المثبتة' : 'Pinned Goals';
      case DashboardSection.debts:
        return isArabic ? 'الديون النشطة' : 'Active Debts';
      case DashboardSection.subscriptions:
        return isArabic ? 'الاشتراكات الدورية' : 'Recurring Subscriptions';
      case DashboardSection.khums:
        return isArabic ? 'الخمس والأقساط' : 'Khums & Installments';
      case DashboardSection.plannedPurchases:
        return isArabic ? 'المشتريات المخططة' : 'Planned Purchases';
      case DashboardSection.recentTransactions:
        return isArabic ? 'أحدث المعاملات' : 'Recent Transactions';
      case DashboardSection.analyticReports:
        return isArabic ? 'التقارير والرسوم البيانية' : 'Reports & Analytics';
    }
  }

  String subtitle({required bool isArabic}) {
    switch (this) {
      case DashboardSection.balanceCard:
        return isArabic
            ? 'عرض الرصيد الحالي، تبديل المحفظة، وإخفاء المبلغ'
            : 'Current wallet balance, wallet switcher, and quick edit';
      case DashboardSection.cashFlow:
        return isArabic
            ? 'مقارنة دخل ومصاريف هذا الشهر مع الشهر الماضي'
            : 'Compare this month’s income and expenses with last month';
      case DashboardSection.spendingProgress:
        return isArabic
            ? 'شريط توزيع مصاريف الشهر حسب أعلى الفئات'
            : 'Breakdown bar of top spending categories this month';
      case DashboardSection.pinnedGoals:
        return isArabic
            ? 'بطاقات أهداف الادخار التي قمت بتثبيتها'
            : 'Quick view of your pinned savings goals';
      case DashboardSection.debts:
        return isArabic
            ? 'متابعة الديون التي لك أو عليك غير المكتملة'
            : 'Track active debts you owe or are owed';
      case DashboardSection.subscriptions:
        return isArabic
            ? 'متابعة اشتراكاتك الشهرية والسنوية ومواعيد تجديدها'
            : 'Track active subscriptions and upcoming renewal dates';
      case DashboardSection.khums:
        return isArabic
            ? 'ملخص السنة الخمسية النشطة والقسط القادم'
            : 'Active Khums year overview and next installment';
      case DashboardSection.plannedPurchases:
        return isArabic
            ? 'ميزانية قائمة المشتريات وأهم الاحتياجات العاجلة'
            : 'Shopping list budget and top priority items';
      case DashboardSection.recentTransactions:
        return isArabic
            ? 'آخر 5 معاملات مالية مسجلة'
            : 'Last 5 recorded financial transactions';
      case DashboardSection.analyticReports:
        return isArabic
            ? 'مخططات تحليل السيولة ومقارنة آخر 6 أشهر'
            : 'Money insider chart and 6-month income vs expense';
    }
  }

  List<List<dynamic>> get icon {
    switch (this) {
      case DashboardSection.balanceCard:
        return HugeIcons.strokeRoundedWallet02;
      case DashboardSection.cashFlow:
        return HugeIcons.strokeRoundedMoneyExchange03;
      case DashboardSection.spendingProgress:
        return HugeIcons.strokeRoundedPieChart02;
      case DashboardSection.pinnedGoals:
        return HugeIcons.strokeRoundedTarget02;
      case DashboardSection.debts:
        return HugeIcons.strokeRoundedUserGroup;
      case DashboardSection.subscriptions:
        return HugeIcons.strokeRoundedRepeat;
      case DashboardSection.khums:
        return HugeIcons.strokeRoundedMosque01;
      case DashboardSection.plannedPurchases:
        return HugeIcons.strokeRoundedShoppingBag01;
      case DashboardSection.recentTransactions:
        return HugeIcons.strokeRoundedReceiptDollar;
      case DashboardSection.analyticReports:
        return HugeIcons.strokeRoundedAnalytics01;
    }
  }
}

@immutable
class DashboardPreferences {
  final List<DashboardSection> order;
  final Set<DashboardSection> hiddenSections;

  const DashboardPreferences({
    this.order = DashboardSection.values,
    this.hiddenSections = const <DashboardSection>{},
  });

  static const String _orderKey = 'dashboard_pref_order_v1';
  static const String _hiddenKey = 'dashboard_pref_hidden_v1';

  bool isVisible(DashboardSection section) => !hiddenSections.contains(section);

  List<DashboardSection> get visibleSections =>
      order.where(isVisible).toList(growable: false);

  int get visibleCount => DashboardSection.values.where(isVisible).length;

  int get totalCount => DashboardSection.values.length;

  bool get isAllVisible => hiddenSections.isEmpty;

  bool get isDefaultOrder => listEquals(order, DashboardSection.values);

  bool get isDefault => isAllVisible && isDefaultOrder;

  DashboardPreferences copyWith({
    List<DashboardSection>? order,
    Set<DashboardSection>? hiddenSections,
  }) {
    return DashboardPreferences(
      order: order ?? this.order,
      hiddenSections: hiddenSections ?? this.hiddenSections,
    );
  }

  static DashboardSection? _byName(String name) {
    for (final section in DashboardSection.values) {
      if (section.name == name) return section;
    }
    return null;
  }

  static DashboardPreferences fromPrefs(SharedPreferences prefs) {
    final savedOrderRaw = prefs.getStringList(_orderKey);
    final savedHiddenRaw = prefs.getStringList(_hiddenKey);

    final resolvedOrder = <DashboardSection>[];
    if (savedOrderRaw != null) {
      for (final name in savedOrderRaw) {
        final section = _byName(name);
        if (section != null && !resolvedOrder.contains(section)) {
          resolvedOrder.add(section);
        }
      }
    }
    for (final section in DashboardSection.values) {
      if (!resolvedOrder.contains(section)) {
        resolvedOrder.add(section);
      }
    }

    final resolvedHidden = <DashboardSection>{};
    if (savedHiddenRaw != null) {
      for (final name in savedHiddenRaw) {
        final section = _byName(name);
        if (section != null) {
          resolvedHidden.add(section);
        }
      }
    }

    return DashboardPreferences(
      order: List<DashboardSection>.unmodifiable(resolvedOrder),
      hiddenSections: Set<DashboardSection>.unmodifiable(resolvedHidden),
    );
  }

  Future<void> save(SharedPreferences prefs) async {
    await prefs.setStringList(
      _orderKey,
      order.map((s) => s.name).toList(growable: false),
    );
    await prefs.setStringList(
      _hiddenKey,
      hiddenSections.map((s) => s.name).toList(growable: false),
    );
  }
}

class DashboardPreferencesNotifier extends Notifier<DashboardPreferences> {
  @override
  DashboardPreferences build() {
    _load();
    return const DashboardPreferences();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = DashboardPreferences.fromPrefs(prefs);
  }

  Future<void> _persist(DashboardPreferences next) async {
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await next.save(prefs);
  }

  Future<void> setSectionVisibility(
    DashboardSection section,
    bool visible,
  ) async {
    final nextHidden = Set<DashboardSection>.from(state.hiddenSections);
    if (visible) {
      nextHidden.remove(section);
    } else {
      nextHidden.add(section);
    }
    await _persist(
      state.copyWith(
        hiddenSections: Set<DashboardSection>.unmodifiable(nextHidden),
      ),
    );
  }

  Future<void> toggleSection(DashboardSection section) async {
    await setSectionVisibility(section, !state.isVisible(section));
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= state.order.length) return;
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    if (newIndex < 0 || newIndex >= state.order.length || oldIndex == newIndex) {
      return;
    }
    final nextOrder = List<DashboardSection>.from(state.order);
    final moved = nextOrder.removeAt(oldIndex);
    nextOrder.insert(newIndex, moved);
    await _persist(
      state.copyWith(order: List<DashboardSection>.unmodifiable(nextOrder)),
    );
  }

  Future<void> showAll() async {
    if (state.isAllVisible) return;
    await _persist(
      state.copyWith(hiddenSections: const <DashboardSection>{}),
    );
  }

  Future<void> resetToDefault() async {
    await _persist(const DashboardPreferences());
  }
}

final dashboardPreferencesProvider =
    NotifierProvider<DashboardPreferencesNotifier, DashboardPreferences>(
      DashboardPreferencesNotifier.new,
    );
