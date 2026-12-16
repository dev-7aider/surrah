import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pockaw/features/dashboard/presentation/riverpod/dashboard_preferences_provider.dart';
import 'package:pockaw/features/debt/presentation/riverpod/debt_providers.dart';
import 'package:pockaw/features/goal/presentation/riverpod/goals_list_provider.dart';
import 'package:pockaw/features/khums/presentation/riverpod/khums_providers.dart';
import 'package:pockaw/features/planned_purchases/presentation/riverpod/planned_purchases_providers.dart';
import 'package:pockaw/features/subscriptions/presentation/riverpod/subscription_providers.dart';
import 'package:pockaw/features/transaction/data/model/transaction_model.dart';
import 'package:pockaw/features/transaction/presentation/riverpod/transaction_providers.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';

@immutable
class DashboardDisplayState {
  /// Sections that are BOTH enabled in user preferences AND non-empty.
  final List<DashboardSection> sectionsToShow;

  /// True while initial database streams are still resolving their first value.
  final bool isLoading;

  /// True if at least one section in the database has actual user data.
  final bool hasAnyPopulatedSection;

  /// True if the user manually disabled all sections in Home Screen Customization.
  final bool allHiddenByPreferences;

  const DashboardDisplayState({
    required this.sectionsToShow,
    required this.isLoading,
    required this.hasAnyPopulatedSection,
    required this.allHiddenByPreferences,
  });
}

/// Evaluates live database streams so empty sections never appear on the Home Screen.
final dashboardDisplayStateProvider = Provider<DashboardDisplayState>((ref) {
  final prefs = ref.watch(dashboardPreferencesProvider);

  final activeWalletAsync = ref.watch(activeWalletProvider);
  final allWalletsAsync = ref.watch(allWalletsStreamProvider);
  final transactionsAsync = ref.watch(transactionListProvider);
  final pinnedGoalsAsync = ref.watch(pinnedGoalsProvider);
  final debtsAsync = ref.watch(debtListProvider);
  final subscriptionsAsync = ref.watch(subscriptionsListProvider);
  final khumsAsync = ref.watch(activeKhumsYearProvider);
  final plannedPurchasesAsync = ref.watch(activePlannedPurchasesProvider);

  final isInitialLoading =
      transactionsAsync.isLoading &&
      !transactionsAsync.hasValue &&
      debtsAsync.isLoading &&
      !debtsAsync.hasValue;

  final populated = <DashboardSection>{};

  final activeWallet = activeWalletAsync.asData?.value;
  final allWallets = allWalletsAsync.asData?.value ?? const [];
  final transactions = transactionsAsync.asData?.value ?? const [];
  final pinnedGoals = pinnedGoalsAsync.asData?.value ?? const [];
  final debts = debtsAsync.asData?.value ?? const [];
  final subscriptions = subscriptionsAsync.asData?.value ?? const [];
  final activeKhumsYear = khumsAsync.asData?.value;
  final activePurchases = plannedPurchasesAsync.asData?.value ?? const [];

  final now = DateTime.now();
  final lastMonthDate = DateTime(now.year, now.month - 1);

  // 1. Balance Card: show if user has non-zero balance, multiple wallets, or any transaction
  final hasNonZeroWallet =
      (activeWallet != null && activeWallet.balance != 0) ||
      allWallets.any((w) => w.balance != 0);
  if (hasNonZeroWallet || allWallets.length > 1 || transactions.isNotEmpty) {
    populated.add(DashboardSection.balanceCard);
  }

  // 2. Cash Flow Cards: show only if current or previous month has income/expense activity
  final hasCashFlowData = transactions.any((t) {
    final isIncomeOrExpense =
        t.transactionType == TransactionType.income ||
        t.transactionType == TransactionType.expense;
    if (!isIncomeOrExpense) return false;
    final inCurrentMonth = t.date.year == now.year && t.date.month == now.month;
    final inLastMonth =
        t.date.year == lastMonthDate.year &&
        t.date.month == lastMonthDate.month;
    return inCurrentMonth || inLastMonth;
  });
  if (hasCashFlowData) {
    populated.add(DashboardSection.cashFlow);
  }

  // 3. Monthly Spending Progress: show only if current month has at least one expense
  final hasCurrentMonthExpenses = transactions.any(
    (t) =>
        t.date.year == now.year &&
        t.date.month == now.month &&
        t.transactionType == TransactionType.expense,
  );
  if (hasCurrentMonthExpenses) {
    populated.add(DashboardSection.spendingProgress);
  }

  // 4. Pinned Goals: show only if user has pinned at least one goal
  if (pinnedGoals.isNotEmpty) {
    populated.add(DashboardSection.pinnedGoals);
  }

  // 5. Active Debts: show only if there is at least one incomplete debt
  if (debts.any((d) => !d.isCompleted)) {
    populated.add(DashboardSection.debts);
  }

  // 6. Active Subscriptions: show only if there is at least one active subscription
  if (subscriptions.any((s) => s.isActive)) {
    populated.add(DashboardSection.subscriptions);
  }

  // 7. Khums: show only if user has configured an active Khums year
  if (activeKhumsYear != null) {
    populated.add(DashboardSection.khums);
  }

  // 8. Planned Purchases: show only if there is at least one active planned item
  if (activePurchases.isNotEmpty) {
    populated.add(DashboardSection.plannedPurchases);
  }

  // 9 & 10. Recent Transactions & Analytic Reports: show only if transactions exist
  if (transactions.isNotEmpty) {
    populated.add(DashboardSection.recentTransactions);
    populated.add(DashboardSection.analyticReports);
  }

  final visibleByPrefs = prefs.visibleSections;
  final sectionsToShow = visibleByPrefs
      .where(populated.contains)
      .toList(growable: false);

  return DashboardDisplayState(
    sectionsToShow: sectionsToShow,
    isLoading: isInitialLoading,
    hasAnyPopulatedSection: populated.isNotEmpty,
    allHiddenByPreferences: visibleByPrefs.isEmpty,
  );
});
