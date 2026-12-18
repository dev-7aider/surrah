import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/bottom_sheets/alert_bottom_sheet.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/buttons/primary_button.dart';
import 'package:pockaw/core/components/dialogs/toast.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/category/data/model/category_model.dart';
import 'package:pockaw/features/subscriptions/data/enum/subscription_status.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';
import 'package:pockaw/features/subscriptions/presentation/components/renew_subscription_bottom_sheet.dart';
import 'package:pockaw/features/subscriptions/presentation/riverpod/subscription_providers.dart';
import 'package:toastification/toastification.dart';

class SubscriptionDetailsScreen extends ConsumerWidget {
  final int subscriptionId;

  const SubscriptionDetailsScreen({
    super.key,
    required this.subscriptionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).languageCode;
    final isArabic = locale == 'ar';
    String t(String a, String e) => isArabic ? a : e;

    final subAsync = ref.watch(subscriptionDetailsProvider(subscriptionId));

    return subAsync.when(
      data: (sub) {
        if (sub == null) {
          return CustomScaffold(
            title: t('تفاصيل الاشتراك', 'Subscription Details'),
            showBackButton: true,
            showBalance: false,
            body: Center(
              child: Text(
                t('لم يتم العثور على الاشتراك', 'Subscription not found'),
                style: AppTextStyles.body3,
              ),
            ),
          );
        }

        final currencyDisplay =
            (sub.currency == 'IQD' && isArabic) ? 'د.ع' : sub.currency;

        return CustomScaffold(
          title: t('تفاصيل الاشتراك', 'Subscription Details'),
          showBackButton: true,
          showBalance: false,
          actions: [
            CustomIconButton(
              context,
              onPressed: () => context.push(
                '${Routes.subscriptionForm}/edit/$subscriptionId',
              ),
              icon: HugeIcons.strokeRoundedEdit02,
              themeMode: context.themeMode,
            ),
            const Gap(AppSpacing.spacing8),
            CustomIconButton(
              context,
              onPressed: () {
                context.openBottomSheet(
                  child: AlertBottomSheet(
                    title: t('حذف الاشتراك', 'Delete Subscription'),
                    content: Text(
                      t(
                        'هل أنت متأكد من حذف اشتراك "${sub.title}"؟ سيتم إلغاء جميع التنبيهات المرتبطة به.',
                        'Are you sure you want to delete "${sub.title}"? All scheduled reminders for it will be cancelled.',
                      ),
                      style: AppTextStyles.body3,
                    ),
                    onConfirm: () async {
                      context.pop();
                      context.pop();
                      await ref
                          .read(subscriptionDaoProvider)
                          .deleteSubscription(subscriptionId);
                      Toast.show(
                        t('تم حذف الاشتراك', 'Subscription deleted'),
                        type: ToastificationType.info,
                      );
                    },
                  ),
                );
              },
              icon: HugeIcons.strokeRoundedDelete02,
              themeMode: context.themeMode,
            ),
          ],
          body: Stack(
            fit: StackFit.expand,
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.spacing16,
                  AppSpacing.spacing12,
                  AppSpacing.spacing16,
                  120,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.spacing12,
                  children: [
                    // 1. Executive Spotlight Hero + Unified Billing Timeline
                    _SubscriptionHeroSpotlight(
                      subscription: sub,
                      currencyDisplay: currencyDisplay,
                      locale: locale,
                      isArabic: isArabic,
                    ),

                    // 2. Side-by-Side Financial Equivalents Bento Pair
                    _EquivalentCostsBentoRow(
                      subscription: sub,
                      currencyDisplay: currencyDisplay,
                      isArabic: isArabic,
                    ),

                    // 3. Swiss 2x2 Quadrant Metadata Grid
                    _SubscriptionSpecsQuadCard(
                      subscription: sub,
                      locale: locale,
                      isArabic: isArabic,
                    ),

                    // 4. Optional Calm Notes Callout
                    if (sub.notes != null && sub.notes!.trim().isNotEmpty)
                      _SubscriptionNotesCard(
                        notes: sub.notes!.trim(),
                        isArabic: isArabic,
                      ),

                    // 5. Tactile Quick Status Controls (Pause/Resume & Cancel)
                    _SubscriptionQuickActionsBar(
                      subscription: sub,
                      isArabic: isArabic,
                      onTogglePauseResume: () async {
                        final nextStatus = sub.isActive
                            ? SubscriptionStatus.paused
                            : SubscriptionStatus.active;
                        await ref
                            .read(subscriptionDaoProvider)
                            .updateStatus(subscriptionId, nextStatus);
                        Toast.show(
                          sub.isActive
                              ? t(
                                  'تم إيقاف الاشتراك مؤقتاً',
                                  'Subscription paused',
                                )
                              : t(
                                  'تم استئناف الاشتراك',
                                  'Subscription resumed',
                                ),
                          type: ToastificationType.info,
                        );
                      },
                      onCancelSubscription: () async {
                        await ref
                            .read(subscriptionDaoProvider)
                            .updateStatus(
                              subscriptionId,
                              SubscriptionStatus.cancelled,
                            );
                        Toast.show(
                          t('تم إلغاء الاشتراك', 'Subscription cancelled'),
                          type: ToastificationType.info,
                        );
                      },
                    ),
                  ],
                ),
              ),
              PrimaryButton(
                label: t(
                  'تجديد الاشتراك للفترة القادمة',
                  'Renew for Next Period',
                ),
                onPressed: () {
                  context.openBottomSheet(
                    child: RenewSubscriptionBottomSheet(subscription: sub),
                  );
                },
              ).floatingBottomContained,
            ],
          ),
        );
      },
      loading: () => CustomScaffold(
        title: t('تفاصيل الاشتراك', 'Subscription Details'),
        showBackButton: true,
        showBalance: false,
        body: const AppShimmerDetailScreen(),
      ),
      error: (e, _) => CustomScaffold(
        title: t('تفاصيل الاشتراك', 'Subscription Details'),
        showBackButton: true,
        showBalance: false,
        body: Center(child: Text('Error: $e')),
      ),
    );
  }
}

/// Centerpiece hero spotlight combining brand identity, status chips,
/// recurring price, and a single connected Start -> Progress -> End timeline.
class _SubscriptionHeroSpotlight extends StatelessWidget {
  final SubscriptionModel subscription;
  final String currencyDisplay;
  final String locale;
  final bool isArabic;

  const _SubscriptionHeroSpotlight({
    required this.subscription,
    required this.currencyDisplay,
    required this.locale,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    String t(String a, String e) => isArabic ? a : e;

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

    final Color statusColor = subscription.isExpired
        ? AppColors.red
        : subscription.isActive
            ? AppColors.green200
            : subscription.isPaused
                ? AppColors.tertiary
                : context.secondaryText;

    final String statusText = subscription.isExpired
        ? t('منتهي', 'Expired')
        : subscription.status.label(isArabic: isArabic);

    final String cycleBadgeText = subscription.autoRenew
        ? '${subscription.cycle.label(isArabic: isArabic)} • ${t('تلقائي', 'Auto')}'
        : '${subscription.cycle.label(isArabic: isArabic)} • ${t('يدوي', 'Manual')}';

    return Container(
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius16),
        border: Border.all(
          color: context.secondaryBorderLighter,
          width: 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Subtle ambient top wash matching the subscription's state
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 115,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      accentColor.withValues(
                        alpha: context.isDarkMode ? 0.11 : 0.06,
                      ),
                      accentColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.spacing16),
            child: Column(
              children: [
                // Top Strip: Live Status Pill + Billing Cycle / Auto-Renew Pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.spacing8,
                        vertical: AppSpacing.spacing4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.11),
                        borderRadius:
                            BorderRadius.circular(AppRadius.radiusFull),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.22),
                          width: 0.7,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Gap(AppSpacing.spacing4),
                          Text(
                            statusText,
                            style: AppTextStyles.body5.bold.copyWith(
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.spacing8,
                          vertical: AppSpacing.spacing4,
                        ),
                        decoration: BoxDecoration(
                          color: context.purpleBackground,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radiusFull),
                          border: Border.all(
                            color: context.purpleBorderLighter,
                            width: 0.7,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            HugeIcon(
                              icon: subscription.autoRenew
                                  ? HugeIcons.strokeRoundedRepeat
                                  : HugeIcons.strokeRoundedCalendarCheckIn01,
                              size: 12,
                              color: context.purpleIcon,
                            ),
                            const Gap(AppSpacing.spacing4),
                            Flexible(
                              child: Text(
                                cycleBadgeText,
                                style: AppTextStyles.body5.bold.copyWith(
                                  color: context.purpleIcon,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const Gap(AppSpacing.spacing16),

                // Centered Squircle Icon Emblem
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.radius16),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.22),
                      width: 0.8,
                    ),
                  ),
                  child: Center(
                    child: HugeIcon(
                      icon: subscription.icon,
                      color: accentColor,
                      size: 25,
                    ),
                  ),
                ),

                const Gap(AppSpacing.spacing12),

                // Subscription Title & Optional Provider Subtitle
                Text(
                  subscription.title,
                  style: AppTextStyles.body1.bold.copyWith(
                    color: context.colors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subscription.providerName != null &&
                    subscription.providerName!.trim().isNotEmpty) ...[
                  const Gap(AppSpacing.spacing2),
                  Text(
                    subscription.providerName!.trim(),
                    style: AppTextStyles.body4.copyWith(
                      color: context.secondaryText,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                const Gap(AppSpacing.spacing12),

                // Focal Recurring Price + Currency & Period Baseline
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      subscription.amount.toPriceFormat(),
                      style: AppTextStyles.numericTitle.copyWith(
                        color: context.colors.onSurface,
                        fontSize: 26,
                        height: 1.05,
                      ),
                    ),
                    const Gap(AppSpacing.spacing4),
                    Text(
                      currencyDisplay,
                      style: AppTextStyles.body3.bold.copyWith(
                        color: context.colors.onSurface,
                      ),
                    ),
                    const Gap(AppSpacing.spacing4),
                    Text(
                      '/ ${subscription.cycle.shortPeriod(isArabic: isArabic)}',
                      style: AppTextStyles.body4.copyWith(
                        color: context.secondaryText,
                      ),
                    ),
                  ],
                ),

                const Gap(AppSpacing.spacing16),

                // Unified Billing Journey Timeline Capsule (Start -> Countdown -> End)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.spacing12),
                  decoration: BoxDecoration(
                    color: context.colors.surface.withValues(
                      alpha: context.isDarkMode ? 0.42 : 0.72,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.radius12),
                    border: Border.all(
                      color: context.breakLineColor,
                      width: 0.7,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Start Date Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t('تاريخ البدء', 'Started'),
                                  style: AppTextStyles.body5.copyWith(
                                    color: context.secondaryText,
                                  ),
                                ),
                                const Gap(AppSpacing.spacing2),
                                Text(
                                  subscription.startDate
                                      .toDayShortMonthYear(locale),
                                  style: AppTextStyles.body4.bold.copyWith(
                                    color: context.colors.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          // Center Remaining Days Badge
                          Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.spacing8,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.spacing8,
                              vertical: AppSpacing.spacing4,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.radiusFull),
                            ),
                            child: Text(
                              subscription.remainingLabel(isArabic: isArabic),
                              style: AppTextStyles.body5.bold.copyWith(
                                color: accentColor,
                              ),
                            ),
                          ),

                          // Renewal / End Date Column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  subscription.autoRenew
                                      ? t('التجديد القادم', 'Next Renewal')
                                      : t('تاريخ الانتهاء', 'Expires'),
                                  style: AppTextStyles.body5.copyWith(
                                    color: context.secondaryText,
                                  ),
                                ),
                                const Gap(AppSpacing.spacing2),
                                Text(
                                  subscription.endDate
                                      .toDayShortMonthYear(locale),
                                  style: AppTextStyles.body4.bold.copyWith(
                                    color: subscription.isExpired
                                        ? AppColors.red
                                        : context.colors.onSurface,
                                  ),
                                  textAlign: TextAlign.end,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const Gap(AppSpacing.spacing12),

                      // Smooth Animated Directional Timeline Progress Bar
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: subscription.cycleProgress.clamp(0.04, 1.0),
                        ),
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.easeOutCubic,
                        builder: (context, animatedValue, _) {
                          return Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: accentColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 5,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.spacing4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.breakLineColor,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.radiusFull,
                                    ),
                                  ),
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: FractionallySizedBox(
                                      widthFactor: animatedValue,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: accentColor,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.radiusFull,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: subscription.cycleProgress >= 0.99
                                      ? accentColor
                                      : context.breakLineColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: accentColor.withValues(alpha: 0.45),
                                    width: 1,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Side-by-side tinted bento cards showing monthly & yearly cost equivalents.
class _EquivalentCostsBentoRow extends StatelessWidget {
  final SubscriptionModel subscription;
  final String currencyDisplay;
  final bool isArabic;

  const _EquivalentCostsBentoRow({
    required this.subscription,
    required this.currencyDisplay,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    String t(String a, String e) => isArabic ? a : e;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _CostBentoTile(
              icon: HugeIcons.strokeRoundedCoins01,
              badgeLabel: t('شهرياً', 'Monthly'),
              title: t('التكلفة الشهرية المكافئة', 'Monthly Equivalent'),
              amountText:
                  '${subscription.monthlyEquivalent.toPriceFormat()} $currencyDisplay',
              backgroundColor: context.purpleBackground,
              borderColor: context.purpleBorderLighter,
              accentColor: context.purpleIcon,
            ),
          ),
          const Gap(AppSpacing.spacing12),
          Expanded(
            child: _CostBentoTile(
              icon: HugeIcons.strokeRoundedAnalytics01,
              badgeLabel: t('سنوياً', 'Yearly'),
              title: t('التكلفة السنوية التقديرية', 'Yearly Estimate'),
              amountText:
                  '${subscription.yearlyEquivalent.toPriceFormat()} $currencyDisplay',
              backgroundColor: context.incomeBackground,
              borderColor: AppColors.primary.withValues(alpha: 0.14),
              accentColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CostBentoTile extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String badgeLabel;
  final String title;
  final String amountText;
  final Color backgroundColor;
  final Color borderColor;
  final Color accentColor;

  const _CostBentoTile({
    required this.icon,
    required this.badgeLabel,
    required this.title,
    required this.amountText,
    required this.backgroundColor,
    required this.borderColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: context.colors.surface.withValues(
                    alpha: context.isDarkMode ? 0.35 : 0.78,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.radius8),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: icon,
                    size: 16,
                    color: accentColor,
                  ),
                ),
              ),
              Text(
                badgeLabel,
                style: AppTextStyles.body5.bold.copyWith(
                  color: accentColor,
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.spacing12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.body5.copyWith(
                  color: context.secondaryText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Gap(AppSpacing.spacing2),
              Text(
                amountText,
                style: AppTextStyles.numericMedium.bold.copyWith(
                  color: context.colors.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Swiss 2x2 Quadrant Grid displaying Wallet, Category, Smart Reminder,
/// and Payment Record with ultra-thin 0.6dp crosshair lines.
class _SubscriptionSpecsQuadCard extends StatelessWidget {
  final SubscriptionModel subscription;
  final String locale;
  final bool isArabic;

  const _SubscriptionSpecsQuadCard({
    required this.subscription,
    required this.locale,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    String t(String a, String e) => isArabic ? a : e;

    final String reminderText = !subscription.reminderEnabled
        ? t('غير مفعّل', 'Disabled')
        : subscription.remindBeforeDays == 0
            ? t('في يوم الانتهاء', 'On due day')
            : t(
                'قبل ${subscription.remindBeforeDays} أيام + يوم الانتهاء',
                '${subscription.remindBeforeDays}d before & due day',
              );

    final String paymentsValue = subscription.totalPaidCount == 0
        ? t('لا توجد دفعات بعد', 'No payments yet')
        : t(
            '${subscription.totalPaidCount} مرات دفع',
            '${subscription.totalPaidCount} payments',
          );

    final String? paymentsCaption = subscription.lastPaidAt != null
        ? '${t('آخرها', 'Last')}: ${subscription.lastPaidAt!.toDayShortMonthYear(locale)}'
        : null;

    return Container(
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(
          color: context.secondaryBorderLighter,
          width: 0.8,
        ),
      ),
      child: Column(
        children: [
          // Top Pair: Linked Wallet | Financial Category
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _QuadSpecCell(
                    icon: HugeIcons.strokeRoundedWallet02,
                    iconTint: AppColors.primary,
                    iconBg: AppColors.primaryAlpha10,
                    label: t('المحفظة المرتبطة', 'Linked Wallet'),
                    value: subscription.wallet?.name ??
                        t('غير محددة', 'Not linked'),
                    isMuted: subscription.wallet == null,
                  ),
                ),
                Container(
                  width: 0.6,
                  color: context.breakLineColor,
                ),
                Expanded(
                  child: _QuadSpecCell(
                    icon: HugeIcons.strokeRoundedStructure01,
                    iconTint: context.purpleIcon,
                    iconBg: context.purpleBackground,
                    label: t('الفئة المالية', 'Category'),
                    value:
                        subscription.category?.getLocalizedTitle(context) ??
                            t('بدون فئة', 'Uncategorized'),
                    isMuted: subscription.category == null,
                  ),
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            thickness: 0.6,
            color: context.breakLineColor,
          ),

          // Bottom Pair: Expiry Reminder | Recorded Payments
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _QuadSpecCell(
                    icon: HugeIcons.strokeRoundedNotification01,
                    iconTint: subscription.reminderEnabled
                        ? AppColors.tertiary
                        : context.secondaryText,
                    iconBg: subscription.reminderEnabled
                        ? AppColors.tertiary.withValues(alpha: 0.12)
                        : context.breakLineColor,
                    label: t('التنبيه قبل الانتهاء', 'Expiry Reminder'),
                    value: reminderText,
                    isMuted: !subscription.reminderEnabled,
                  ),
                ),
                Container(
                  width: 0.6,
                  color: context.breakLineColor,
                ),
                Expanded(
                  child: _QuadSpecCell(
                    icon: HugeIcons.strokeRoundedReceiptDollar,
                    iconTint: AppColors.green200,
                    iconBg: context.incomeBackground,
                    label: t('مرات الدفع المسجلة', 'Recorded Payments'),
                    value: paymentsValue,
                    caption: paymentsCaption,
                    isMuted: subscription.totalPaidCount == 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuadSpecCell extends StatelessWidget {
  final List<List<dynamic>> icon;
  final Color iconTint;
  final Color iconBg;
  final String label;
  final String value;
  final String? caption;
  final bool isMuted;

  const _QuadSpecCell({
    required this.icon,
    required this.iconTint,
    required this.iconBg,
    required this.label,
    required this.value,
    this.caption,
    this.isMuted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.spacing12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppRadius.radius8),
                ),
                child: Center(
                  child: HugeIcon(
                    icon: icon,
                    size: 15,
                    color: iconTint,
                  ),
                ),
              ),
              const Gap(AppSpacing.spacing8),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body5.copyWith(
                    color: context.secondaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.spacing8),
          Text(
            value,
            style: AppTextStyles.body4.bold.copyWith(
              color: isMuted
                  ? context.secondaryText
                  : context.colors.onSurface,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (caption != null) ...[
            const Gap(AppSpacing.spacing2),
            Text(
              caption!,
              style: AppTextStyles.body5.copyWith(
                color: context.secondaryText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _SubscriptionNotesCard extends StatelessWidget {
  final String notes;
  final bool isArabic;

  const _SubscriptionNotesCard({
    required this.notes,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spacing12),
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(
          color: context.secondaryBorderLighter,
          width: 0.8,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: context.purpleBackground,
              borderRadius: BorderRadius.circular(AppRadius.radius8),
            ),
            child: Center(
              child: HugeIcon(
                icon: HugeIcons.strokeRoundedNote01,
                size: 15,
                color: context.purpleIcon,
              ),
            ),
          ),
          const Gap(AppSpacing.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'ملاحظات' : 'Notes',
                  style: AppTextStyles.body4.bold,
                ),
                const Gap(AppSpacing.spacing2),
                Text(
                  notes,
                  style: AppTextStyles.body4.copyWith(
                    color: context.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionQuickActionsBar extends StatelessWidget {
  final SubscriptionModel subscription;
  final bool isArabic;
  final VoidCallback onTogglePauseResume;
  final VoidCallback onCancelSubscription;

  const _SubscriptionQuickActionsBar({
    required this.subscription,
    required this.isArabic,
    required this.onTogglePauseResume,
    required this.onCancelSubscription,
  });

  @override
  Widget build(BuildContext context) {
    String t(String a, String e) => isArabic ? a : e;

    return Row(
      children: [
        Expanded(
          child: _TactileActionTile(
            onTap: onTogglePauseResume,
            backgroundColor: context.secondaryBackground,
            borderColor: context.secondaryBorderLighter,
            icon: subscription.isActive
                ? HugeIcons.strokeRoundedClock01
                : HugeIcons.strokeRoundedCheckmarkCircle02,
            iconColor: subscription.isActive
                ? context.purpleIcon
                : AppColors.green200,
            label: subscription.isActive
                ? t('إيقاف مؤقت', 'Pause')
                : t('تفعيل مجدداً', 'Resume'),
            textColor: context.colors.onSurface,
          ),
        ),
        if (!subscription.isCancelled) ...[
          const Gap(AppSpacing.spacing12),
          Expanded(
            child: _TactileActionTile(
              onTap: onCancelSubscription,
              backgroundColor: context.expenseBackground.withValues(
                alpha: context.isDarkMode ? 0.55 : 0.7,
              ),
              borderColor: AppColors.red.withValues(alpha: 0.13),
              icon: HugeIcons.strokeRoundedCancel01,
              iconColor: AppColors.red,
              label: t('إلغاء الاشتراك', 'Cancel'),
              textColor: AppColors.red,
            ),
          ),
        ],
      ],
    );
  }
}

class _TactileActionTile extends StatelessWidget {
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final List<List<dynamic>> icon;
  final Color iconColor;
  final String label;
  final Color textColor;

  const _TactileActionTile({
    required this.onTap,
    required this.backgroundColor,
    required this.borderColor,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        side: BorderSide(color: borderColor, width: 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.spacing12,
            horizontal: AppSpacing.spacing12,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              HugeIcon(
                icon: icon,
                size: 16,
                color: iconColor,
              ),
              const Gap(AppSpacing.spacing8),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.body4.bold.copyWith(
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
