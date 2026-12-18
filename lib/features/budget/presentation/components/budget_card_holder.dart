import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pockaw/core/components/empty_states/app_empty_state.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/features/budget/presentation/components/budget_card.dart';
import 'package:pockaw/features/budget/presentation/riverpod/budget_providers.dart';

import 'package:pockaw/l10n/app_localizations.dart';

class BudgetCardHolder extends ConsumerWidget {
  const BudgetCardHolder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final budgetsAsync = ref.watch(budgetListProvider);

    return budgetsAsync.when(
      data: (budgets) {
        if (budgets.isEmpty) {
          return AppEmptyState(
            scene: EmptyVectorScene.budgets,
            compact: true,
            title: l10n.noBudgetsFoundCreateOne,
          );
        }
        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing16,
          ), // Padding moved from BudgetScreen
          shrinkWrap: true,
          itemBuilder: (context, index) => BudgetCard(budget: budgets[index]),
          separatorBuilder: (context, index) => const Gap(AppSpacing.spacing12),
          itemCount: budgets.length,
        );
      },
      loading: () => const AppShimmerCardList(itemCount: 3),
      error: (err, stack) => Center(child: Text(l10n.budgetDetailsCouldNotBeLoaded)),
    );
  }
}
