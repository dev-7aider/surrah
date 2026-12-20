import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/empty_states/app_empty_state.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/transaction/presentation/components/transaction_grouped_card.dart';
import 'package:pockaw/features/transaction/presentation/components/transaction_summary_card.dart';
import 'package:pockaw/features/transaction/presentation/components/transaction_tab_bar.dart';
import 'package:pockaw/features/transaction/presentation/riverpod/transaction_providers.dart';
import 'package:pockaw/features/transaction/presentation/screens/transaction_filter_form_dialog.dart';

import 'package:pockaw/l10n/app_localizations.dart';

class TransactionScreen extends ConsumerWidget {
  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allTransactionsAsyncValue = ref.watch(transactionListProvider);
    final isFilterActive = ref.watch(transactionFilterProvider);
    final l10n = AppLocalizations.of(context);

    return CustomScaffold(
      showBackButton: false,
      showBalance: true,
      title: l10n.recentTransactions,
      actions: [
        CustomIconButton(
          context,
          tooltip: l10n.filterTransactions,
          onPressed: () {
            final currentFilter = ref.read(transactionFilterProvider);
            context.openBottomSheet(
              child: TransactionFilterFormDialog(initialFilter: currentFilter),
            );
          },
          icon: HugeIcons.strokeRoundedFilter,
          showBadge: isFilterActive != null,
          themeMode: context.themeMode,
        ),
      ],
      body: allTransactionsAsyncValue.when(
        data: (allTransactions) {
          if (allTransactions.isEmpty) {
            final isAr = Localizations.localeOf(context).languageCode == 'ar';
            final hasFilter = isFilterActive != null;
            return AppEmptyState(
              scene: EmptyVectorScene.transactions,
              badgeText: l10n.recentTransactions,
              badgeIcon: HugeIcons.strokeRoundedReceiptDollar,
              title: hasFilter ? l10n.noTransactionsFound : l10n.noTransactionsYet,
              subtitle: hasFilter
                  ? (isAr
                        ? 'لم يتم العثور على معاملات مطابقة للفلاتر المحددة. جرّب تعديل أو إزالة الفلتر.'
                        : 'No transactions match your current filter. Try adjusting or clearing the filter.')
                  : (isAr
                        ? 'سجّل مصروفاتك وإيراداتك اليومية لتتابع تدفقاتك المالية وتقاريرك بدقة.'
                        : 'Record your daily income and expenses to track your cash flow and insights.'),
              actionLabel: hasFilter
                  ? (isAr ? 'تعديل الفلتر' : 'Adjust Filter')
                  : (isAr ? 'إضافة معاملة جديدة' : 'Add Transaction'),
              actionIcon: hasFilter
                  ? HugeIcons.strokeRoundedFilter
                  : HugeIcons.strokeRoundedPlusSign,
              onAction: () {
                if (hasFilter) {
                  final currentFilter = ref.read(transactionFilterProvider);
                  context.openBottomSheet(
                    child: TransactionFilterFormDialog(
                      initialFilter: currentFilter,
                    ),
                  );
                } else {
                  context.push(Routes.transactionForm);
                }
              },
            );
          }

          // 1. Extract unique months from transactions
          final uniqueMonthYears = allTransactions
              .map((t) => DateTime(t.date.year, t.date.month, 1))
              .toSet()
              .toList();

          // 2. Sort months in descending order (most recent first)
          uniqueMonthYears.sort((a, b) => a.compareTo(b));

          if (uniqueMonthYears.isEmpty) {
            return AppEmptyState(
              scene: EmptyVectorScene.transactions,
              title: l10n.noTransactionsFound,
            );
          }

          // Determine initial index - try to set to current month if available, else most recent
          final now = DateTime.now();
          final currentMonthDate = DateTime(now.year, now.month, 1);
          int initialTabIndex = uniqueMonthYears.indexOf(currentMonthDate);
          if (initialTabIndex == -1) {
            initialTabIndex =
                0; // Default to the most recent month if current is not in the list
          }

          return DefaultTabController(
            length: uniqueMonthYears.length,
            initialIndex: initialTabIndex,
            child: Column(
              children: [
                TransactionTabBar(
                  // TabController is now implicitly handled by DefaultTabController
                  monthsForTabs: uniqueMonthYears,
                ),
                const Gap(AppSpacing.spacing20),
                Expanded(
                  child: TabBarView(
                    children: uniqueMonthYears.map((tabMonthDate) {
                      // Filter transactions for the current tab's month
                      final transactionsForMonth = allTransactions.where((t) {
                        return t.date.year == tabMonthDate.year &&
                            t.date.month == tabMonthDate.month;
                      }).toList();

                      if (transactionsForMonth.isEmpty) {
                        return AppEmptyState(
                          scene: EmptyVectorScene.transactions,
                          compact: true,
                          title: l10n.noTransactionsFound,
                        );
                      }

                      return ListView(
                        padding: const EdgeInsets.only(bottom: 120),
                        children: [
                          TransactionSummaryCard(
                            transactions: transactionsForMonth,
                          ),
                          const Gap(AppSpacing.spacing20),
                          TransactionGroupedCard(
                            transactions: transactionsForMonth,
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const AppShimmerTileList(
          itemCount: 6,
          shrinkWrap: false,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.spacing16,
            AppSpacing.spacing12,
            AppSpacing.spacing16,
            100,
          ),
        ),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
