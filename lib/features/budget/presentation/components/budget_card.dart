import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/progress_indicators/progress_bar.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/router_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/core/utils/logger.dart';
import 'package:pockaw/features/budget/data/model/budget_model.dart';
import 'package:pockaw/features/budget/presentation/riverpod/budget_providers.dart';
import 'package:pockaw/features/category_picker/presentation/components/category_tile.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';

import 'package:pockaw/l10n/app_localizations.dart';

class BudgetCard extends ConsumerWidget {
  final BudgetModel budget;
  final bool editing;
  const BudgetCard({super.key, required this.budget, this.editing = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final wallet = ref.read(activeWalletProvider);
    final currency = wallet.value?.currencyByIsoCode(ref).symbol;

    Log.d(budget.toJson(), label: 'budget');
    final spentAmountAsync = ref.watch(budgetSpentAmountProvider(budget));

    final double spentAmount = spentAmountAsync.maybeWhen(
      data: (amount) => amount,
      orElse: () => 0.0, // Default to 0 if loading or error
    );
    final double remainingAmount = budget.amount - spentAmount;
    final double progress = budget.amount > 0
        ? (spentAmount / budget.amount).clamp(0.0, 1.0)
        : 0.0;

    return InkWell(
      onTap: () {
        Log.d(context.currentRoute, label: 'route');
        if (context.currentRoute != '${Routes.budgetDetails}/:budgetId') {
          context.push('${Routes.budgetDetails}/${budget.id}');
        }
      },
      borderRadius: BorderRadius.circular(AppRadius.radius8),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.spacing12),
        decoration: BoxDecoration(
          color: context.secondaryBackground,
          borderRadius: BorderRadius.circular(AppRadius.radius12),
          border: Border.all(color: context.secondaryBorderLighter),
        ),
        child: Column(
          children: [
            AbsorbPointer(
              child: CategoryTile(
                category: budget.category,
                suffixIcon: editing
                    ? null
                    : (Directionality.of(context) == TextDirection.rtl
                        ? HugeIcons.strokeRoundedArrowLeft01
                        : HugeIcons.strokeRoundedArrowRight01),
              ),
            ),
            const Gap(AppSpacing.spacing8),
            if (spentAmountAsync is AsyncLoading)
              const AppShimmer(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShimmerBone(
                          width: 84,
                          height: 12,
                          radius: AppRadius.radius4,
                        ),
                        ShimmerBone(
                          width: 110,
                          height: 12,
                          radius: AppRadius.radius4,
                        ),
                      ],
                    ),
                    Gap(AppSpacing.spacing8),
                    ShimmerBone(
                      width: double.infinity,
                      height: 8,
                      radius: AppRadius.radiusFull,
                    ),
                  ],
                ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$currency ${remainingAmount.toPriceFormat()} ${l10n.left}',
                    style: AppTextStyles.body4.bold.copyWith(
                      color: remainingAmount < 0
                          ? AppColors.red
                          : AppColors.green200,
                    ),
                  ),
                  Text(
                    '$currency ${spentAmount.toPriceFormat()} ${l10n.ofTotal} ${budget.amount.toPriceFormat()}',
                    textAlign: TextAlign.right,
                    style: AppTextStyles.body4.bold,
                  ),
                ],
              ),
              const Gap(AppSpacing.spacing8),
              ProgressBar(value: progress),
            ],
          ],
        ),
      ),
    );
  }
}
