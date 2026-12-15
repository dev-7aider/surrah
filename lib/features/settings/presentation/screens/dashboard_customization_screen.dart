import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/dialogs/toast.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/features/dashboard/presentation/riverpod/dashboard_preferences_provider.dart';
import 'package:toastification/toastification.dart';

class DashboardCustomizationScreen extends ConsumerWidget {
  const DashboardCustomizationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(dashboardPreferencesProvider);
    final notifier = ref.read(dashboardPreferencesProvider.notifier);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => ar ? a : e;
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return CustomScaffold(
      title: t('تخصيص الشاشة الرئيسية', 'Customize Home Screen'),
      showBalance: false,
      actions: [
        if (!prefs.isDefault)
          CustomIconButton(
            context,
            onPressed: () async {
              await notifier.resetToDefault();
              Toast.show(
                t(
                  'تمت استعادة عرض وترتيب الشاشة الرئيسية الافتراضي',
                  'Restored default home screen layout',
                ),
                type: ToastificationType.info,
              );
            },
            icon: HugeIcons.strokeRoundedRepeat,
            themeMode: context.themeMode,
          ),
      ],
      body: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.spacing16,
          AppSpacing.spacing8,
          AppSpacing.spacing16,
          AppSpacing.spacing32,
        ),
        proxyDecorator: (child, index, animation) {
          return AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              return Material(
                color: Colors.transparent,
                elevation: 6,
                shadowColor: Colors.black26,
                borderRadius: BorderRadius.circular(AppRadius.radius16),
                child: child,
              );
            },
            child: child,
          );
        },
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.spacing16),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.spacing16),
            decoration: BoxDecoration(
              color: context.purpleBackground,
              borderRadius: BorderRadius.circular(AppRadius.radius16),
              border: Border.all(color: context.purpleBorderLighter),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppRadius.radius12),
                      ),
                      child: Center(
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedHome01,
                          color: primaryColor,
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
                            t(
                              'الأقسام المعروضة: ${prefs.visibleCount} من ${prefs.totalCount}',
                              'Visible sections: ${prefs.visibleCount} of ${prefs.totalCount}',
                            ),
                            style: AppTextStyles.body3.bold,
                          ),
                          const Gap(AppSpacing.spacing2),
                          Text(
                            t(
                              'اختر المحتوى الذي يظهر في الرئيسية واسحب المقبض لتغيير الترتيب.',
                              'Choose what appears on your Home Screen and drag to reorder.',
                            ),
                            style: AppTextStyles.body5.copyWith(
                              color: context.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!prefs.isAllVisible || !prefs.isDefaultOrder) ...[
                  const Gap(AppSpacing.spacing12),
                  Wrap(
                    spacing: AppSpacing.spacing8,
                    runSpacing: AppSpacing.spacing8,
                    children: [
                      if (!prefs.isAllVisible)
                        _QuickActionChip(
                          label: t('إظهار الكل', 'Show all'),
                          icon: HugeIcons.strokeRoundedView,
                          onTap: () => notifier.showAll(),
                        ),
                      if (!prefs.isDefault)
                        _QuickActionChip(
                          label: t('استعادة الافتراضي', 'Reset default'),
                          icon: HugeIcons.strokeRoundedRepeat,
                          onTap: () async {
                            await notifier.resetToDefault();
                            Toast.show(
                              t(
                                'تمت استعادة الإعدادات الافتراضية',
                                'Restored default settings',
                              ),
                              type: ToastificationType.info,
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        itemCount: prefs.order.length,
        onReorder: notifier.reorder,
        itemBuilder: (context, index) {
          final section = prefs.order[index];
          final isVisible = prefs.isVisible(section);

          return Padding(
            key: ValueKey(section.name),
            padding: const EdgeInsets.only(bottom: AppSpacing.spacing8),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: isVisible ? 1.0 : 0.58,
              child: Container(
                decoration: BoxDecoration(
                  color: context.secondaryBackground,
                  borderRadius: BorderRadius.circular(AppRadius.radius16),
                  border: Border.all(
                    color: isVisible
                        ? primaryColor.withValues(alpha: 0.28)
                        : context.secondaryBorderLighter,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.radius16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.radius16),
                    onTap: () => notifier.toggleSection(section),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.spacing12,
                        vertical: AppSpacing.spacing12,
                      ),
                      child: Row(
                        children: [
                          ReorderableDragStartListener(
                            index: index,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.spacing4,
                                vertical: AppSpacing.spacing4,
                              ),
                              child: Icon(
                                Icons.drag_indicator_rounded,
                                size: 20,
                                color: context.secondaryText,
                              ),
                            ),
                          ),
                          const Gap(AppSpacing.spacing8),
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: isVisible
                                  ? primaryColor.withValues(alpha: 0.12)
                                  : context.secondaryBorderLighter.withValues(
                                      alpha: 0.5,
                                    ),
                              borderRadius: BorderRadius.circular(
                                AppRadius.radius12,
                              ),
                            ),
                            child: Center(
                              child: HugeIcon(
                                icon: section.icon,
                                color: isVisible
                                    ? primaryColor
                                    : context.secondaryText,
                                size: 19,
                              ),
                            ),
                          ),
                          const Gap(AppSpacing.spacing12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  section.title(isArabic: ar),
                                  style: AppTextStyles.body3.semibold,
                                ),
                                const Gap(AppSpacing.spacing2),
                                Text(
                                  section.subtitle(isArabic: ar),
                                  style: AppTextStyles.body5.copyWith(
                                    color: context.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Gap(AppSpacing.spacing8),
                          Switch.adaptive(
                            value: isVisible,
                            onChanged: (v) =>
                                notifier.setSectionVisibility(section, v),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final String label;
  final List<List<dynamic>> icon;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Material(
      color: context.secondaryBackground,
      borderRadius: BorderRadius.circular(AppRadius.radiusFull),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing12,
            vertical: AppSpacing.spacing4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.radiusFull),
            border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HugeIcon(icon: icon, color: primaryColor, size: 14),
              const Gap(AppSpacing.spacing4),
              Text(
                label,
                style: AppTextStyles.body5.copyWith(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
