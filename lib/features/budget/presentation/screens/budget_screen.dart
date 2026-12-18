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
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/budget/presentation/components/budget_card_holder.dart';
import 'package:pockaw/features/budget/presentation/components/budget_summary_card.dart';
import 'package:pockaw/features/budget/presentation/components/budget_tab_bar.dart';
import 'package:pockaw/features/budget/presentation/riverpod/budget_providers.dart';

import 'package:pockaw/l10n/app_localizations.dart';

class BudgetScreen extends HookConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final allBudgetsAsyncValue = ref.watch(budgetListProvider);
    final l10n = AppLocalizations.of(context);

    return CustomScaffold(
      title: l10n.myBudgets,
      showBackButton: false,
      actions: [
        CustomIconButton(
          context,
          onPressed: () {
            context.push(Routes.budgetForm);
          },
          icon: HugeIcons.strokeRoundedPlusSign,
          themeMode: context.themeMode,
        ),
      ],
      body: allBudgetsAsyncValue.when(
        data: (allBudgets) {
          if (allBudgets.isEmpty) {
            final isAr = Localizations.localeOf(context).languageCode == 'ar';
            return AppEmptyState(
              scene: EmptyVectorScene.budgets,
              badgeText: l10n.myBudgets,
              badgeIcon: HugeIcons.strokeRoundedPieChart,
              title: l10n.noBudgetsRecordedYet,
              subtitle: isAr
                  ? 'أنشئ ميزانية شهرية أو مخصصة لفئات إنفاقك حتى تراقب مصاريفك وتتجنب تجاوز الحد.'
                  : 'Create monthly or custom category budgets to stay in control of your spending.',
              actionLabel: isAr ? 'إنشاء ميزانية جديدة' : l10n.createBudget,
              onAction: () => context.push(Routes.budgetForm),
            );
          }

          // 1. Extract unique months from transactions
          final uniqueMonthYears = allBudgets
              .map((t) => DateTime(t.startDate.year, t.startDate.month, 1))
              .toSet()
              .toList();

          // 2. Sort months in descending order (most recent first)
          uniqueMonthYears.sort((a, b) => a.compareTo(b));

          if (uniqueMonthYears.isEmpty) {
            // This case should ideally be covered by allTransactions.isEmpty,
            // but as a fallback.
            return Center(
              child: Text(l10n.noTransactionsValidDates),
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
                BudgetTabBar(budgetPeriods: uniqueMonthYears),
                const Gap(AppSpacing.spacing20),
                Expanded(
                  child: TabBarView(
                    children: uniqueMonthYears.map((tabMonthDate) {
                      final budgetsForMonth = allBudgets.where((t) {
                        return t.startDate.year == tabMonthDate.year &&
                            t.startDate.month == tabMonthDate.month;
                      }).toList();

                      if (budgetsForMonth.isEmpty) {
                        return AppEmptyState(
                          scene: EmptyVectorScene.budgets,
                          compact: true,
                          title: l10n.noTransactionsForPeriod(
                            '${tabMonthDate.month}/${tabMonthDate.year}',
                          ),
                        );
                      }

                      return ListView(
                        children: const [
                          BudgetSummaryCard(),
                          Gap(20),
                          BudgetCardHolder(),
                          Gap(100),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.spacing16,
            AppSpacing.spacing12,
            AppSpacing.spacing16,
            100,
          ),
          physics: const NeverScrollableScrollPhysics(),
          children: const [
            AppShimmerBalanceCard(),
            Gap(AppSpacing.spacing20),
            AppShimmerCardList(
              itemCount: 3,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
        error: (error, stackTrace) => Center(
          child: Text(l10n.budgetDetailsCouldNotBeLoaded),
        ),
      ),
    );
  }
}
