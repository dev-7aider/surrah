import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/primary_button.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/router/routes.dart';

class NotificationEmptyState extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback? onResetFilter;

  const NotificationEmptyState({
    super.key,
    this.isFiltered = false,
    this.onResetFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.spacing32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: context.purpleBackground,
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.purpleBorderLighter,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedNotification01,
                  color: context.purpleIcon,
                  size: 42,
                ),
              ),
            ),
            const Gap(AppSpacing.spacing24),
            Text(
              isFiltered
                  ? 'لا توجد إشعارات في هذا التصنيف'
                  : 'لا توجد إشعارات حالياً',
              style: AppTextStyles.heading5,
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.spacing8),
            Text(
              isFiltered
                  ? 'جرّب اختيار تصنيف آخر أو العودة لعرض كل الإشعارات.'
                  : 'أنت على اطلاع دائم بكل تفاصيلك المالية! ستظهر التنبيهات والتذكيرات المهمة هنا.',
              style: AppTextStyles.body3.copyWith(
                color: context.secondaryText,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(AppSpacing.spacing24),
            if (isFiltered && onResetFilter != null)
              PrimaryButton(
                label: 'عرض كل الإشعارات',
                borderRadius: BorderRadius.circular(AppRadius.radius8),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing24,
                  vertical: AppSpacing.spacing12,
                ),
                onPressed: onResetFilter!,
              )
            else
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.radius8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing20,
                    vertical: AppSpacing.spacing12,
                  ),
                ),
                onPressed: () => context.push(Routes.notificationSettings),
                icon: const HugeIcon(
                  icon: HugeIcons.strokeRoundedSettings01,
                  size: 18,
                  color: AppColors.primary,
                ),
                label: Text(
                  'إعدادات وتخصيص الإشعارات',
                  style: AppTextStyles.body3.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
