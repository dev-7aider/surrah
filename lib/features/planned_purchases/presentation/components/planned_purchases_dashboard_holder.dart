import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/progress_indicators/progress_bar.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/category/data/model/category_model.dart';
import 'package:pockaw/features/category_picker/presentation/components/category_icon.dart';
import 'package:pockaw/features/planned_purchases/data/enum/purchase_priority.dart';
import 'package:pockaw/features/planned_purchases/data/model/planned_purchase_model.dart';
import 'package:pockaw/features/planned_purchases/presentation/components/add_planned_item_bottom_sheet.dart';
import 'package:pockaw/features/planned_purchases/presentation/components/confirm_purchase_bottom_sheet.dart';
import 'package:pockaw/features/planned_purchases/presentation/riverpod/planned_purchases_providers.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:pockaw/l10n/app_localizations.dart';

class PlannedPurchasesDashboardHolder extends ConsumerWidget {
  const PlannedPurchasesDashboardHolder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final summary = ref.watch(plannedPurchasesBudgetSummaryProvider);
    final activeItemsAsync = ref.watch(activePlannedPurchasesProvider);
    final activeWallet = ref.watch(activeWalletProvider).asData?.value;
    final rawCurrency = activeWallet?.currencyByIsoCode(ref).symbol ?? 'IQD';
    final currencySymbol = (rawCurrency == 'IQD' && isArabic)
        ? 'د.ع'
        : rawCurrency;

    final double progress = summary.totalCount > 0
        ? (summary.completedCount / summary.totalCount).clamp(0.0, 1.0)
        : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Calm Section Header matching Pinned Goals / Debts / Recent Transactions
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.plannedPurchases, style: AppTextStyles.heading6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Subtle quiet '+' icon chip instead of a loud bottom bar
                    InkWell(
                      onTap: () {
                        context.openBottomSheet(
                          child: const AddPlannedItemBottomSheet(),
                        );
                      },
                      borderRadius: BorderRadius.circular(AppRadius.radius8),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: context.purpleBackground,
                          borderRadius: BorderRadius.circular(
                            AppRadius.radius8,
                          ),
                          border: Border.all(
                            color: context.purpleBorderLighter,
                          ),
                        ),
                        child: Center(
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedPlusSign,
                            size: 15,
                            color: context.purpleIcon,
                          ),
                        ),
                      ),
                    ),
                    const Gap(AppSpacing.spacing8),
                    InkWell(
                      onTap: () => context.push(Routes.plannedPurchases),
                      borderRadius: BorderRadius.circular(AppRadius.radius8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.spacing4,
                          vertical: AppSpacing.spacing4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.seeAll,
                              style: AppTextStyles.body4.copyWith(
                                color: context.secondaryText,
                              ),
                            ),
                            const Gap(AppSpacing.spacing4),
                            HugeIcon(
                              icon:
                                  Directionality.of(context) ==
                                      TextDirection.rtl
                                  ? HugeIcons.strokeRoundedArrowLeft01
                                  : HugeIcons.strokeRoundedArrowRight01,
                              color: context.secondaryText,
                              size: 15,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Gap(AppSpacing.spacing12),

          // 2. Unified Serene Card (Summary + Progress + Clean Checklist Items)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.spacing16),
              decoration: BoxDecoration(
                color: context.secondaryBackground,
                borderRadius: BorderRadius.circular(AppRadius.radius12),
                border: Border.all(color: context.secondaryBorderLighter),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Quiet Summary Row
                  InkWell(
                    onTap: () => context.push(Routes.plannedPurchases),
                    borderRadius: BorderRadius.circular(AppRadius.radius8),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: context.purpleBackground,
                            borderRadius: BorderRadius.circular(
                              AppRadius.radius12,
                            ),
                            border: Border.all(
                              color: context.purpleBorderLighter,
                            ),
                          ),
                          child: Center(
                            child: HugeIcon(
                              icon: HugeIcons.strokeRoundedShoppingBag01,
                              color: context.purpleIcon,
                              size: 19,
                            ),
                          ),
                        ),
                        const Gap(AppSpacing.spacing12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.totalPlannedBudget,
                                style: AppTextStyles.body5.copyWith(
                                  color: context.secondaryText,
                                ),
                              ),
                              const Gap(AppSpacing.spacing2),
                              Text(
                                '${summary.remainingPlannedBudget.toPriceFormat()} $currencySymbol',
                                style: AppTextStyles.numericMedium.copyWith(
                                  height: 1.15,
                                  color: context.colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacing12,
                            vertical: AppSpacing.spacing4,
                          ),
                          decoration: BoxDecoration(
                            color: context.purpleBackground,
                            borderRadius: BorderRadius.circular(
                              AppRadius.radiusFull,
                            ),
                            border: Border.all(
                              color: context.purpleBorderLighter,
                            ),
                          ),
                          child: Text(
                            '${summary.completedCount}/${summary.totalCount}',
                            style: AppTextStyles.body5.bold.copyWith(
                              color: context.purpleIcon,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Gap(AppSpacing.spacing12),

                  // Native Pockaw ProgressBar (harmonious with Goals & Debts)
                  ProgressBar(
                    value: progress,
                    height: 6,
                  ),

                  // Clean integrated items list
                  activeItemsAsync.when(
                    data: (items) {
                      if (items.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.spacing12,
                          ),
                          child: Text(
                            l10n.noActivePurchases,
                            style: AppTextStyles.body4.copyWith(
                              color: context.secondaryText,
                            ),
                          ),
                        );
                      }

                      final sortedItems = List<PlannedPurchaseModel>.from(items)
                        ..sort(
                          (a, b) =>
                              a.priority.index.compareTo(b.priority.index),
                        );
                      final topItems = sortedItems.take(3).toList();
                      final extraCount = sortedItems.length - topItems.length;

                      return Column(
                        children: [
                          const Gap(AppSpacing.spacing12),
                          Divider(
                            height: 1,
                            thickness: 0.6,
                            color: context.breakLineColor,
                          ),
                          for (int i = 0; i < topItems.length; i++) ...[
                            _CalmPlannedItemRow(
                              item: topItems[i],
                              isArabic: isArabic,
                              onTogglePurchased: () {
                                context.openBottomSheet(
                                  child: ConfirmPurchaseBottomSheet(
                                    item: topItems[i],
                                  ),
                                );
                              },
                              onTapRow: () {
                                context.openBottomSheet(
                                  child: AddPlannedItemBottomSheet(
                                    existingItem: topItems[i],
                                  ),
                                );
                              },
                            ),
                            if (i < topItems.length - 1)
                              Divider(
                                height: 1,
                                thickness: 0.6,
                                color: context.breakLineColor,
                              ),
                          ],
                          if (extraCount > 0) ...[
                            const Gap(AppSpacing.spacing8),
                            InkWell(
                              onTap: () =>
                                  context.push(Routes.plannedPurchases),
                              borderRadius: BorderRadius.circular(
                                AppRadius.radius8,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.spacing4,
                                  horizontal: AppSpacing.spacing8,
                                ),
                                child: Text(
                                  isArabic
                                      ? '+ $extraCount عناصر أخرى في القائمة'
                                      : '+ $extraCount more planned items',
                                  style: AppTextStyles.body5.bold.copyWith(
                                    color: context.purpleIcon,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.only(top: AppSpacing.spacing16),
                      child: AppShimmer(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                ShimmerBone.circle(size: 22),
                                Gap(AppSpacing.spacing12),
                                Expanded(
                                  child: ShimmerBone(
                                    height: 13,
                                    radius: AppRadius.radius4,
                                  ),
                                ),
                                Gap(AppSpacing.spacing12),
                                ShimmerBone(
                                  width: 64,
                                  height: 13,
                                  radius: AppRadius.radius4,
                                ),
                              ],
                            ),
                            Gap(AppSpacing.spacing12),
                            Row(
                              children: [
                                ShimmerBone.circle(size: 22),
                                Gap(AppSpacing.spacing12),
                                Expanded(
                                  child: ShimmerBone(
                                    height: 13,
                                    radius: AppRadius.radius4,
                                  ),
                                ),
                                Gap(AppSpacing.spacing12),
                                ShimmerBone(
                                  width: 56,
                                  height: 13,
                                  radius: AppRadius.radius4,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    error: (_, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalmPlannedItemRow extends StatelessWidget {
  final PlannedPurchaseModel item;
  final bool isArabic;
  final VoidCallback onTogglePurchased;
  final VoidCallback onTapRow;

  const _CalmPlannedItemRow({
    required this.item,
    required this.isArabic,
    required this.onTogglePurchased,
    required this.onTapRow,
  });

  @override
  Widget build(BuildContext context) {
    final currencyDisplay = (item.currency == 'IQD' && isArabic)
        ? 'د.ع'
        : item.currency;
    final categoryTitle = item.category?.getLocalizedTitle(context);

    return InkWell(
      onTap: onTapRow,
      borderRadius: BorderRadius.circular(AppRadius.radius8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing12),
        child: Row(
          children: [
            // Soft minimal circular check trigger
            InkWell(
              onTap: onTogglePurchased,
              customBorder: const CircleBorder(),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.isPurchased
                      ? AppColors.primary
                      : Colors.transparent,
                  border: Border.all(
                    color: item.isPurchased
                        ? AppColors.primary
                        : context.secondaryText.withValues(alpha: 0.35),
                    width: 1.5,
                  ),
                ),
                child: item.isPurchased
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
            const Gap(AppSpacing.spacing12),

            // Prominent, clear category / shopping icon badge
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: context.purpleBackground,
                borderRadius: BorderRadius.circular(AppRadius.radius12),
                border: Border.all(
                  color: context.purpleBorderLighter,
                  width: 0.8,
                ),
              ),
              child: item.category != null
                  ? CategoryIcon(
                      iconType: item.category!.iconType,
                      icon: item.category!.icon,
                      iconBackground: item.category!.iconBackground,
                      padding: EdgeInsets.zero,
                    )
                  : Center(
                      child: HugeIcon(
                        icon: HugeIcons.strokeRoundedShoppingBag01,
                        color: context.purpleIcon,
                        size: 21,
                      ),
                    ),
            ),
            const Gap(AppSpacing.spacing12),

            // Title & quiet subtitle with soft priority dot
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: AppTextStyles.body3.semibold.copyWith(
                      color: context.colors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(AppSpacing.spacing2),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: item.priority.color.withValues(alpha: 0.72),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const Gap(AppSpacing.spacing4),
                      Expanded(
                        child: Text(
                          categoryTitle != null && categoryTitle.isNotEmpty
                              ? categoryTitle
                              : item.priority.getLabel(context, isArabic),
                          style: AppTextStyles.body5.copyWith(
                            color: context.secondaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Gap(AppSpacing.spacing12),

            // Calm, unified single-tone price
            Text(
              '${item.estimatedPrice.toPriceFormat()} $currencyDisplay',
              style: AppTextStyles.body3.bold.copyWith(
                color: context.colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
