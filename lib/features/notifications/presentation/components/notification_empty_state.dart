import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/empty_states/app_empty_state.dart';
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
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => isAr ? a : e;

    return AppEmptyState(
      scene: EmptyVectorScene.notifications,
      badgeText: t('مركز التنبيهات', 'Notifications'),
      badgeIcon: HugeIcons.strokeRoundedNotification01,
      title: isFiltered
          ? t('لا توجد إشعارات في هذا التصنيف', 'No notifications in this tab')
          : t('لا توجد إشعارات حالياً', 'All caught up!'),
      subtitle: isFiltered
          ? t(
              'جرّب اختيار تصنيف آخر أو العودة لعرض كل الإشعارات.',
              'Try selecting another category or view all notifications.',
            )
          : t(
              'أنت على اطلاع دائم بكل تفاصيلك المالية! ستظهر التنبيهات والتذكيرات المهمة هنا.',
              'You are up to date with all your finances. Important reminders and alerts will appear here.',
            ),
      actionLabel: (isFiltered && onResetFilter != null)
          ? t('عرض كل الإشعارات', 'Show All Notifications')
          : t('إعدادات وتخصيص الإشعارات', 'Notification Settings'),
      actionIcon: (isFiltered && onResetFilter != null)
          ? HugeIcons.strokeRoundedNotification01
          : HugeIcons.strokeRoundedSettings01,
      onAction: (isFiltered && onResetFilter != null)
          ? onResetFilter
          : () => context.push(Routes.notificationSettings),
    );
  }
}
