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
import 'package:pockaw/features/subscriptions/presentation/components/renew_subscription_bottom_sheet.dart';
import 'package:pockaw/features/subscriptions/presentation/components/subscription_card.dart';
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
          title: sub.title,
          showBackButton: true,
          showBalance: false,
          actions: [
            CustomIconButton(
              context,
              onPressed: () =>
                  context.push('${Routes.subscriptionForm}/edit/$subscriptionId'),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.spacing16,
                  children: [
                    // Hero summary card
                    SubscriptionCard(
                      subscription: sub,
                      isDetailHeader: true,
                    ),

                    // Dates & Billing Cycle Section
                    _SectionContainer(
                      title: t('تفاصيل المدة والدورة', 'Cycle & Dates Details'),
                      rows: [
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedRepeat,
                          label: t('نوع ودورة الاشتراك', 'Billing Cycle'),
                          value: sub.cycle.label(isArabic: isArabic),
                        ),
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedCalendar01,
                          label: t('تاريخ بدء الاشتراك', 'Start Date'),
                          value: sub.startDate.toDayMonthYear(locale),
                        ),
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedCalendar03,
                          label: t('تاريخ الانتهاء / التجديد', 'End / Renewal Date'),
                          value: sub.endDate.toDayMonthYear(locale),
                          valueColor: sub.isExpired ? AppColors.red : null,
                        ),
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedCheckmarkCircle02,
                          label: t('حالة الاشتراك', 'Status'),
                          value: sub.isExpired
                              ? t('منتهي (بانتظار التجديد)', 'Expired (Needs renewal)')
                              : sub.status.label(isArabic: isArabic),
                          valueColor: sub.isExpired
                              ? AppColors.red
                              : sub.isActive
                                  ? AppColors.green200
                                  : context.secondaryText,
                        ),
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedDatabaseSync01,
                          label: t('التجديد التلقائي', 'Auto-Renewal'),
                          value: sub.autoRenew
                              ? t('يتجدد تلقائياً', 'Auto-renews')
                              : t('ينتهي بتاريخ الانتهاء', 'Fixed end date'),
                        ),
                      ],
                    ),

                    // Financial & Notification Details Section
                    _SectionContainer(
                      title: t('التكلفة والتنبيهات', 'Cost & Reminders'),
                      rows: [
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedCoins01,
                          label: t('التكلفة الشهرية المكافئة', 'Monthly Equivalent'),
                          value:
                              '${sub.monthlyEquivalent.toPriceFormat()} $currencyDisplay',
                        ),
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedAnalytics01,
                          label: t('التكلفة السنوية التقديرية', 'Yearly Equivalent'),
                          value:
                              '${sub.yearlyEquivalent.toPriceFormat()} $currencyDisplay',
                        ),
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedNotification01,
                          label: t('التنبيه قبل الانتهاء', 'Expiry Reminder'),
                          value: !sub.reminderEnabled
                              ? t('غير مفعّل', 'Disabled')
                              : sub.remindBeforeDays == 0
                                  ? t('في نفس يوم الانتهاء', 'On expiry day')
                                  : t(
                                      'قبل ${sub.remindBeforeDays} أيام + يوم الانتهاء',
                                      '${sub.remindBeforeDays} days before & on due day',
                                    ),
                        ),
                        if (sub.wallet != null)
                          _DetailRow(
                            icon: HugeIcons.strokeRoundedWallet02,
                            label: t('المحفظة المرتبطة', 'Linked Account'),
                            value: sub.wallet!.name,
                          ),
                        if (sub.category != null)
                          _DetailRow(
                            icon: HugeIcons.strokeRoundedStructure01,
                            label: t('الفئة المالية', 'Category'),
                            value: sub.category!.getLocalizedTitle(context),
                          ),
                        _DetailRow(
                          icon: HugeIcons.strokeRoundedReceiptDollar,
                          label: t('مرات الدفع المسجلة', 'Recorded Payments'),
                          value: '${sub.totalPaidCount}',
                        ),
                        if (sub.lastPaidAt != null)
                          _DetailRow(
                            icon: HugeIcons.strokeRoundedClock01,
                            label: t('آخر دفعة مسجلة', 'Last Paid Date'),
                            value: sub.lastPaidAt!.toDayShortMonthYear(locale),
                          ),
                      ],
                    ),

                    if (sub.notes != null && sub.notes!.trim().isNotEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.spacing16),
                        decoration: BoxDecoration(
                          color: context.secondaryBackground,
                          borderRadius:
                              BorderRadius.circular(AppRadius.radius12),
                          border:
                              Border.all(color: context.secondaryBorderLighter),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('ملاحظات', 'Notes'),
                              style: AppTextStyles.body3.bold,
                            ),
                            const Gap(AppSpacing.spacing8),
                            Text(
                              sub.notes!,
                              style: AppTextStyles.body4.copyWith(
                                color: context.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Quick Status Actions (Pause/Resume & Cancel)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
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
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.spacing12,
                              ),
                              side: BorderSide(
                                color: context.secondaryBorderLighter,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radius12),
                              ),
                            ),
                            icon: HugeIcon(
                              icon: sub.isActive
                                  ? HugeIcons.strokeRoundedClock01
                                  : HugeIcons.strokeRoundedCheckmarkCircle02,
                              size: 17,
                              color: context.colors.onSurface,
                            ),
                            label: Text(
                              sub.isActive
                                  ? t('إيقاف مؤقت', 'Pause')
                                  : t('تفعيل مجدداً', 'Resume'),
                              style: AppTextStyles.body4.bold.copyWith(
                                color: context.colors.onSurface,
                              ),
                            ),
                          ),
                        ),
                        if (!sub.isCancelled) ...[
                          const Gap(AppSpacing.spacing12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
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
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.spacing12,
                                ),
                                side: BorderSide(
                                  color: AppColors.red.withValues(alpha: 0.4),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.radius12),
                                ),
                              ),
                              icon: const HugeIcon(
                                icon: HugeIcons.strokeRoundedCancel01,
                                size: 17,
                                color: AppColors.red,
                              ),
                              label: Text(
                                t('إلغاء الاشتراك', 'Cancel'),
                                style: AppTextStyles.body4.bold.copyWith(
                                  color: AppColors.red,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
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

class _SectionContainer extends StatelessWidget {
  final String title;
  final List<_DetailRow> rows;

  const _SectionContainer({
    required this.title,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(title, style: AppTextStyles.body3.bold),
          const Gap(AppSpacing.spacing12),
          for (int i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i != rows.length - 1) ...[
              const Gap(AppSpacing.spacing12),
              Divider(
                height: 1,
                color: context.secondaryBorderLighter.withValues(alpha: 0.7),
              ),
              const Gap(AppSpacing.spacing12),
            ],
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final List<List<dynamic>> icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        HugeIcon(icon: icon, size: 17, color: context.purpleIcon),
        const Gap(AppSpacing.spacing8),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body4.copyWith(color: context.secondaryText),
          ),
        ),
        const Gap(AppSpacing.spacing8),
        Flexible(
          child: Text(
            value,
            style: AppTextStyles.body4.bold.copyWith(
              color: valueColor ?? context.colors.onSurface,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
