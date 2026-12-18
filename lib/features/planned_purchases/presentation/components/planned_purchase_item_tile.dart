import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/features/category/data/model/category_model.dart';
import 'package:pockaw/features/category_picker/presentation/components/category_icon.dart';
import 'package:pockaw/features/planned_purchases/data/enum/purchase_priority.dart';
import 'package:pockaw/features/planned_purchases/data/model/planned_purchase_model.dart';

class PlannedPurchaseItemTile extends ConsumerWidget {
  final PlannedPurchaseModel item;
  final VoidCallback onTogglePurchased;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PlannedPurchaseItemTile({
    super.key,
    required this.item,
    required this.onTogglePurchased,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final currencyDisplay = (item.currency == 'IQD' && isArabic)
        ? 'د.ع'
        : item.currency;
    final categoryTitle = item.category?.getLocalizedTitle(context);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.spacing8),
      decoration: BoxDecoration(
        color: context.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: context.secondaryBorderLighter),
      ),
      child: Dismissible(
        key: ValueKey(item.id),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            color: AppColors.red.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(AppRadius.radius12),
          ),
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedDelete02,
            color: Colors.white,
            size: 20,
          ),
        ),
        onDismissed: (_) => onDelete(),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(AppRadius.radius12),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing12,
              vertical: AppSpacing.spacing12,
            ),
            child: Row(
              children: [
                // Calm circular check button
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

                // Prominent Category or Shopping Icon container
                Container(
                  width: 46,
                  height: 46,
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
                            size: 22,
                          ),
                        ),
                ),
                const Gap(AppSpacing.spacing12),

                // Title & subtle category + priority metadata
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
                              color: item.priority.color.withValues(
                                alpha: 0.72,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Gap(AppSpacing.spacing4),
                          Expanded(
                            child: Text(
                              categoryTitle != null && categoryTitle.isNotEmpty
                                  ? '$categoryTitle • ${item.priority.getLabel(context, isArabic)}'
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
                const Gap(AppSpacing.spacing8),

                // Unified calm price (no red currency label)
                Text(
                  '${item.estimatedPrice.toPriceFormat()} $currencyDisplay',
                  style: AppTextStyles.body3.bold.copyWith(
                    color: context.colors.onSurface,
                  ),
                ),

                // Quiet options menu
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    size: 18,
                    color: context.secondaryText.withValues(alpha: 0.7),
                  ),
                  onSelected: (val) {
                    if (val == 'edit') {
                      onEdit();
                    } else if (val == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedEdit02,
                            size: 16,
                            color: context.purpleIcon,
                          ),
                          const Gap(8),
                          Text(isArabic ? 'تعديل' : 'Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedDelete02,
                            size: 16,
                            color: AppColors.red,
                          ),
                          const Gap(8),
                          Text(isArabic ? 'حذف' : 'Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
