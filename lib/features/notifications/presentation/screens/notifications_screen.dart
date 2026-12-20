import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/dialogs/toast.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/notifications/data/model/notification_item.dart';
import 'package:pockaw/features/notifications/presentation/components/notification_card.dart';
import 'package:pockaw/features/notifications/presentation/components/notification_empty_state.dart';
import 'package:pockaw/features/notifications/presentation/riverpod/notifications_provider.dart';
import 'package:pockaw/l10n/app_localizations.dart';
import 'package:toastification/toastification.dart';

enum _NotificationFilter { all, unread, budget, debt, subscription, reminder }

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotificationFilter _selectedFilter = _NotificationFilter.all;

  void _confirmClearAll(BuildContext context, bool isAr) {
    String t(String a, String e) => isAr ? a : e;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.secondaryBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius16),
        ),
        title: Text(
          t('مسح كل الإشعارات', 'Clear All Notifications'),
          style: AppTextStyles.heading6,
        ),
        content: Text(
          t(
            'هل أنت متأكد من رغبتك في حذف جميع الإشعارات؟ لا يمكن التراجع عن هذا الإجراء.',
            'Are you sure you want to clear all notifications? This action cannot be undone.',
          ),
          style: AppTextStyles.body3.copyWith(color: context.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              t('إلغاء', 'Cancel'),
              style: AppTextStyles.body3.copyWith(
                fontWeight: FontWeight.bold,
                color: context.secondaryText,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(notificationsNotifierProvider.notifier).clearAll();
              Toast.show(
                t('تم مسح جميع الإشعارات', 'All notifications cleared'),
                type: ToastificationType.info,
              );
            },
            child: Text(
              t('مسح الكل', 'Clear All'),
              style: AppTextStyles.body3.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => isAr ? a : e;

    final allNotifications = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsNotifierProvider.notifier);
    final unreadCount = allNotifications.where((n) => !n.isRead).length;

    // Filter list
    final filteredList = allNotifications.where((item) {
      switch (_selectedFilter) {
        case _NotificationFilter.all:
          return true;
        case _NotificationFilter.unread:
          return !item.isRead;
        case _NotificationFilter.budget:
          return item.type == NotificationType.budget;
        case _NotificationFilter.debt:
          return item.type == NotificationType.debt;
        case _NotificationFilter.subscription:
          return item.type == NotificationType.subscription;
        case _NotificationFilter.reminder:
          return item.type == NotificationType.reminder ||
              item.type == NotificationType.system;
      }
    }).toList();

    return CustomScaffold(
      title: l10n.notifications,
      showBalance: false,
      actions: [
        if (unreadCount > 0)
          CustomIconButton(
            context,
            tooltip: t('تحديد الكل كمقروء', 'Mark all as read'),
            onPressed: () {
              notifier.markAllAsRead();
              Toast.show(
                t(
                  'تم تحديد كل الإشعارات كمقروءة',
                  'All notifications marked as read',
                ),
                type: ToastificationType.success,
              );
            },
            icon: HugeIcons.strokeRoundedCheckmarkBadge01,
            themeMode: context.themeMode,
          ),
        if (allNotifications.isNotEmpty)
          CustomIconButton(
            context,
            tooltip: t('مسح الكل', 'Clear all'),
            onPressed: () => _confirmClearAll(context, isAr),
            icon: HugeIcons.strokeRoundedDelete02,
            themeMode: context.themeMode,
          ),
        CustomIconButton(
          context,
          tooltip: t('إعدادات الإشعارات', 'Notification settings'),
          onPressed: () => context.push(Routes.notificationSettings),
          icon: HugeIcons.strokeRoundedSettings01,
          themeMode: context.themeMode,
        ),
      ],
      body: Column(
        children: [
          // Filter chips header
          if (allNotifications.isNotEmpty)
            Container(
              height: 48,
              margin: const EdgeInsets.only(
                top: AppSpacing.spacing8,
                bottom: AppSpacing.spacing8,
              ),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacing16,
                ),
                children: [
                  _filterChip(
                    label: t(
                      'الكل (${allNotifications.length})',
                      'All (${allNotifications.length})',
                    ),
                    filter: _NotificationFilter.all,
                  ),
                  const Gap(AppSpacing.spacing8),
                  _filterChip(
                    label: t(
                      'غير مقروءة ($unreadCount)',
                      'Unread ($unreadCount)',
                    ),
                    filter: _NotificationFilter.unread,
                  ),
                  const Gap(AppSpacing.spacing8),
                  _filterChip(
                    label: t('الميزانيات', 'Budgets'),
                    filter: _NotificationFilter.budget,
                  ),
                  const Gap(AppSpacing.spacing8),
                  _filterChip(
                    label: t('الديون', 'Debts'),
                    filter: _NotificationFilter.debt,
                  ),
                  const Gap(AppSpacing.spacing8),
                  _filterChip(
                    label: t('الاشتراكات', 'Subscriptions'),
                    filter: _NotificationFilter.subscription,
                  ),
                  const Gap(AppSpacing.spacing8),
                  _filterChip(
                    label: t('التذكيرات', 'Reminders'),
                    filter: _NotificationFilter.reminder,
                  ),
                ],
              ),
            ),

          // Notification Cards List or Empty State
          Expanded(
            child: filteredList.isEmpty
                ? NotificationEmptyState(
                    isFiltered: _selectedFilter != _NotificationFilter.all,
                    onResetFilter: () {
                      setState(() {
                        _selectedFilter = _NotificationFilter.all;
                      });
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.spacing16,
                      AppSpacing.spacing8,
                      AppSpacing.spacing16,
                      AppSpacing.spacing32,
                    ),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
                      return NotificationCard(
                        key: ValueKey(item.id),
                        item: item,
                        onTap: () => notifier.markAsRead(item.id),
                        onDelete: () => notifier.deleteNotification(item.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required _NotificationFilter filter,
  }) {
    final isSelected = _selectedFilter == filter;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return ChoiceChip(
      label: Text(
        label,
        style: AppTextStyles.body4.copyWith(
          fontWeight: FontWeight.bold,
          color: isSelected
              ? Colors.white
              : Theme.of(context).colorScheme.onSurface,
        ),
      ),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedFilter = filter;
        });
      },
      selectedColor: primaryColor,
      backgroundColor: context.secondaryBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.radius20),
        side: BorderSide(
          color: isSelected
              ? primaryColor
              : context.secondaryBorderLighter,
          width: 0.8,
        ),
      ),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    );
  }
}
