import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/progress_indicators/progress_bar.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';

class SubscriptionCard extends ConsumerWidget {
  final SubscriptionModel subscription;
  final bool isDetailHeader;

  const SubscriptionCard({
    super.key,
    required this.subscription,
    this.isDetailHeader = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).languageCode;
    final isArabic = locale == 'ar';
    String t(String a, String e) => isArabic ? a : e;

    final currencyDisplay =
        (subscription.currency == 'IQD' && isArabic) ? 'د.ع' : subscription.currency;

    final Color accentColor;
    if (!subscription.isActive) {
      accentColor = context.secondaryText;
    } else if (subscription.isExpired || subscription.isDueToday) {
      accentColor = AppColors.red;
    } else if (subscription.isExpiringSoon) {
      accentColor = AppColors.tertiary;
    } else {
      accentColor = AppColors.primary;
    }

    return InkWell(
      onTap: isDetailHeader || subscription.id == null
          ? null
          : () => context.push('${Routes.subscriptionDetails}/${subscription.id}'),
      borderRadius: BorderRadius.circular(AppRadius.radius12),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.spacing12),
        decoration: BoxDecoration(
          color: context.secondaryBackground,
          borderRadius: BorderRadius.circular(AppRadius.radius12),
          border: Border.all(
            color: (subscription.isExpired || subscription.isDueToday) &&
                    subscription.isActive
                ? AppColors.red.withValues(alpha: 0.75)
                : subscription.isExpiringSoon
                    ? AppColors.tertiary.withValues(alpha: 0.55)
                    : context.secondaryBorderLighter,
            width:
                (subscription.isExpired || subscription.isExpiringSoon) &&
                        subscription.isActive
                    ? 1.3
                    : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Icon, Title + Cycle/Plan, Amount
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.radius12),
                  ),
                  child: Center(
                    child: HugeIcon(
                      icon: subscription.icon,
                      color: accentColor,
                      size: 20,
                    ),
                  ),
                ),
                const Gap(AppSpacing.spacing12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subscription.title,
                        style: AppTextStyles.body3.bold,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Gap(AppSpacing.spacing2),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.spacing8,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: context.purpleBackground,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radius4),
                            ),
                            child: Text(
                              subscription.cycle.label(isArabic: isArabic),
                              style: AppTextStyles.body5.bold.copyWith(
                                color: context.purpleIcon,
                              ),
                            ),
                          ),
                          if (subscription.providerName != null &&
                              subscription.providerName!.isNotEmpty) ...[
                            const Gap(AppSpacing.spacing4),
                            Expanded(
                              child: Text(
                                '• ${subscription.providerName!}',
                                style: AppTextStyles.body5.copyWith(
                                  color: context.secondaryText,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const Gap(AppSpacing.spacing8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${subscription.amount.toPriceFormat()} $currencyDisplay',
                      style: AppTextStyles.body3.extraBold.copyWith(
                        color: context.colors.onSurface,
                      ),
                    ),
                    Text(
                      '/ ${subscription.cycle.shortPeriod(isArabic: isArabic)}',
                      style: AppTextStyles.body5.copyWith(
                        color: context.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Gap(AppSpacing.spacing12),

            // Start & End Date Row
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing8,
                vertical: AppSpacing.spacing8,
              ),
              decoration: BoxDecoration(
                color: context.colors.surface.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(AppRadius.radius8),
                border: Border.all(
                  color: context.secondaryBorderLighter.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedCalendar01,
                          size: 14,
                          color: context.secondaryText,
                        ),
                        const Gap(AppSpacing.spacing4),
                        Expanded(
                          child: Text(
                            '${t('البدء', 'Start')}: ${subscription.startDate.toDayShortMonthYear(locale)}',
                            style: AppTextStyles.body5.copyWith(
                              color: context.secondaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 14,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing8,
                    ),
                    color: context.secondaryBorderLighter,
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: HugeIcons.strokeRoundedCalendar03,
                          size: 14,
                          color: accentColor,
                        ),
                        const Gap(AppSpacing.spacing4),
                        Expanded(
                          child: Text(
                            '${t('الانتهاء', 'End')}: ${subscription.endDate.toDayShortMonthYear(locale)}',
                            style: AppTextStyles.body5.bold.copyWith(
                              color: subscription.isExpired
                                  ? AppColors.red
                                  : context.colors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Gap(AppSpacing.spacing8),

            // Cycle Progress Bar
            ProgressBar(
              value: subscription.cycleProgress,
              foreground: accentColor,
              height: 7,
            ),

            const Gap(AppSpacing.spacing8),

            // Bottom Row: Countdown Badge + Reminder & Auto-renew tags
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing8,
                    vertical: AppSpacing.spacing2,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.radius4),
                  ),
                  child: Text(
                    subscription.remainingLabel(isArabic: isArabic),
                    style: AppTextStyles.body5.bold.copyWith(
                      color: accentColor,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (subscription.reminderEnabled) ...[
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedNotification01,
                        size: 13,
                        color: context.purpleIcon,
                      ),
                      const Gap(AppSpacing.spacing4),
                      Text(
                        subscription.remindBeforeDays == 0
                            ? t('تنبيه يوم الانتهاء', 'Same-day alert')
                            : t(
                                'قبل ${subscription.remindBeforeDays} ي',
                                '${subscription.remindBeforeDays}d before',
                              ),
                        style: AppTextStyles.body5.copyWith(
                          color: context.secondaryText,
                        ),
                      ),
                    ],
                    if (!isDetailHeader) ...[
                      const Gap(AppSpacing.spacing8),
                      HugeIcon(
                        icon: Directionality.of(context) == TextDirection.rtl
                            ? HugeIcons.strokeRoundedArrowLeft01
                            : HugeIcons.strokeRoundedArrowRight01,
                        color: context.secondaryText,
                        size: 17,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
