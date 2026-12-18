import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/features/subscriptions/presentation/riverpod/subscription_providers.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';

class SubscriptionSummaryCard extends ConsumerWidget {
  const SubscriptionSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subsAsync = ref.watch(subscriptionsListProvider);
    if (subsAsync.isLoading && !subsAsync.hasValue) {
      return const AppShimmerBalanceCard();
    }
    final summary = ref.watch(subscriptionSummaryProvider);
    final wallet = ref.watch(activeWalletProvider).asData?.value;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => isArabic ? a : e;
    final rawSymbol = wallet?.currencyByIsoCode(ref).symbol ?? 'IQD';
    final currency = (rawSymbol == 'IQD' && isArabic) ? 'د.ع' : rawSymbol;

    final hasUrgent = summary.expiringSoonCount > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spacing16),
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        border: Border.all(color: context.secondaryBorderLighter),
        borderRadius: BorderRadius.circular(AppRadius.radius12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.spacing12,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('إجمالي الالتزام الشهري', 'Monthly Commitment'),
                      style: AppTextStyles.body4.copyWith(
                        color: context.secondaryText,
                        height: 1,
                      ),
                    ),
                    const Gap(AppSpacing.spacing4),
                    Text(
                      '${summary.totalMonthlyCost.toPriceFormat()} $currency',
                      style: AppTextStyles.numericHeading.copyWith(
                        height: 1.15,
                        color: AppColors.primary,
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
                  borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                  border: Border.all(color: context.purpleBorderLighter),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedRepeat,
                      size: 14,
                      color: context.purpleIcon,
                    ),
                    const Gap(AppSpacing.spacing4),
                    Text(
                      t(
                        '${summary.activeCount} نشط',
                        '${summary.activeCount} active',
                      ),
                      style: AppTextStyles.body5.bold.copyWith(
                        color: context.purpleIcon,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.spacing8),
                  decoration: BoxDecoration(
                    color: context.purpleBackground,
                    border: Border.all(color: context.purpleBorderLighter),
                    borderRadius: BorderRadius.circular(AppRadius.radius8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('التكلفة السنوية التقديرية', 'Yearly Estimate'),
                        style: AppTextStyles.body5.copyWith(
                          color: context.secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Gap(AppSpacing.spacing2),
                      Text(
                        '${summary.totalYearlyCost.toPriceFormat()} $currency',
                        style: AppTextStyles.numericMedium.copyWith(
                          fontSize: 15,
                          color: context.colors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const Gap(AppSpacing.spacing12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.spacing8),
                  decoration: BoxDecoration(
                    color: hasUrgent
                        ? context.expenseBackground
                        : context.incomeBackground,
                    border: Border.all(
                      color: hasUrgent
                          ? context.expenseLine
                          : context.incomeLine,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.radius8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('تستحق خلال 7 أيام', 'Due within 7 days'),
                        style: AppTextStyles.body5.copyWith(
                          color: hasUrgent
                              ? context.expenseText
                              : context.incomeText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Gap(AppSpacing.spacing2),
                      Text(
                        hasUrgent
                            ? t(
                                '${summary.expiringSoonCount} اشتراك يحتاج انتباهك',
                                '${summary.expiringSoonCount} due soon',
                              )
                            : t('لا توجد اشتراكات قريبة', 'None due soon'),
                        style: AppTextStyles.body4.bold.copyWith(
                          color: hasUrgent
                              ? context.expenseText
                              : context.incomeText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
