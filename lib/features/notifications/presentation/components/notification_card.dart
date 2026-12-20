import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/features/notifications/data/model/notification_item.dart';

class NotificationCard extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const NotificationCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  String _formatTimeAgo(DateTime dt, bool isAr) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) {
      return isAr ? 'الآن' : 'Just now';
    } else if (diff.inMinutes < 60) {
      return isAr ? 'منذ ${diff.inMinutes} د' : '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return isAr ? 'منذ ${diff.inHours} س' : '${diff.inHours}h ago';
    } else if (diff.inDays == 1) {
      return isAr ? 'أمس' : 'Yesterday';
    } else if (diff.inDays < 7) {
      return isAr ? 'منذ ${diff.inDays} أيام' : '${diff.inDays}d ago';
    } else {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final isUnread = !item.isRead;
    final typeColor = item.type.color;
    const cardRadius = AppRadius.radius20;

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.spacing8),
        decoration: BoxDecoration(
          color: AppColors.red.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 22,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.spacing8),
        decoration: BoxDecoration(
          color: context.secondaryBackground,
          borderRadius: BorderRadius.circular(cardRadius),
          border: Border.all(
            color: isUnread
                ? typeColor.withValues(alpha: 0.35)
                : context.secondaryBorderLighter,
            width: isUnread ? 1.1 : 0.8,
          ),
          boxShadow: isUnread
              ? [
                  BoxShadow(
                    color: typeColor.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(cardRadius),
          child: InkWell(
            borderRadius: BorderRadius.circular(cardRadius),
            onTap: () {
              onTap();
              if (item.route != null && item.route!.isNotEmpty) {
                context.push(item.route!);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing12,
                vertical: AppSpacing.spacing12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon badge with softer radius
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: typeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.radius12),
                    ),
                    child: Center(
                      child: HugeIcon(
                        icon: item.type.icon,
                        color: typeColor,
                        size: 18,
                      ),
                    ),
                  ),
                  const Gap(AppSpacing.spacing12),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top row: Type Tag, Timestamp & Unread Dot
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.spacing8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: typeColor.withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.radius8),
                              ),
                              child: Text(
                                isAr ? item.type.labelAr : item.type.labelEn,
                                style: AppTextStyles.body5.copyWith(
                                  color: typeColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _formatTimeAgo(item.createdAt, isAr),
                              style: AppTextStyles.body5.copyWith(
                                color: context.secondaryText,
                              ),
                            ),
                            if (isUnread) ...[
                              const Gap(AppSpacing.spacing8),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: typeColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const Gap(AppSpacing.spacing4),

                        // Title
                        Text(
                          item.title,
                          style: AppTextStyles.body3.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const Gap(AppSpacing.spacing2),

                        // Body description
                        Text(
                          item.body,
                          style: AppTextStyles.body4.copyWith(
                            color: context.secondaryText,
                            height: 1.35,
                          ),
                        ),

                        // Action link button if available
                        if (item.route != null && item.routeLabel != null) ...[
                          const Gap(AppSpacing.spacing8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.routeLabel!,
                                style: AppTextStyles.body4.copyWith(
                                  color: typeColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Gap(AppSpacing.spacing4),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: typeColor,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
