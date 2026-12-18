import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/subscriptions/presentation/components/subscription_card.dart';
import 'package:pockaw/features/subscriptions/presentation/riverpod/subscription_providers.dart';
import 'package:pockaw/l10n/app_localizations.dart';

class SubscriptionsDashboardHolder extends ConsumerWidget {
  const SubscriptionsDashboardHolder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => isArabic ? a : e;
    final subsAsync = ref.watch(subscriptionsListProvider);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('الاشتراكات', 'Subscriptions'),
                  style: AppTextStyles.heading6,
                ),
                InkWell(
                  onTap: () => context.push(Routes.subscriptions),
                  borderRadius: BorderRadius.circular(AppRadius.radius4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing8,
                      vertical: AppSpacing.spacing4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.viewAll,
                          style: AppTextStyles.body4.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        const Gap(AppSpacing.spacing4),
                        HugeIcon(
                          icon: Directionality.of(context) == TextDirection.rtl
                              ? HugeIcons.strokeRoundedArrowLeft01
                              : HugeIcons.strokeRoundedArrowRight01,
                          color: AppColors.primary,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(AppSpacing.spacing12),
          subsAsync.when(
            data: (subs) {
              final activeSubs = subs.where((s) => s.isActive).toList();

              if (activeSubs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing16,
                  ),
                  child: InkWell(
                    onTap: () => context.push(Routes.subscriptionForm),
                    borderRadius: BorderRadius.circular(AppRadius.radius12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.spacing16),
                      decoration: BoxDecoration(
                        color: context.secondaryBackground,
                        borderRadius: BorderRadius.circular(AppRadius.radius12),
                        border: Border.all(
                          color: context.secondaryBorderLighter,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: context.purpleBackground,
                            child: const HugeIcon(
                              icon: HugeIcons.strokeRoundedPlusSign,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const Gap(AppSpacing.spacing12),
                          Expanded(
                            child: Text(
                              t(
                                'لا توجد اشتراكات نشطة حالياً، اضغط لإضافة اشتراك جديد',
                                'No active subscriptions yet. Tap to add one',
                              ),
                              style: AppTextStyles.body4.copyWith(
                                color: context.secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              if (activeSubs.length == 1) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing16,
                  ),
                  width: double.infinity,
                  child: SubscriptionCard(subscription: activeSubs.first),
                );
              }

              return SizedBox(
                height: 176,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing16,
                  ),
                  itemCount: activeSubs.take(5).length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: 300,
                      child: SubscriptionCard(subscription: activeSubs[index]),
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const Gap(AppSpacing.spacing12),
                ),
              );
            },
            loading: () => const AppShimmerHorizontalCards(height: 165),
            error: (e, _) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing16,
              ),
              child: Text('Error: $e', style: AppTextStyles.body3),
            ),
          ),
        ],
      ),
    );
  }
}
