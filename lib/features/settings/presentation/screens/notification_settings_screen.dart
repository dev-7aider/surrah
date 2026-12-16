import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/date_picker/custom_date_picker.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/services/notification_service/notification_preferences.dart';
import 'package:pockaw/core/services/notification_service/notification_service.dart';
import 'package:pockaw/features/settings/presentation/components/settings_group_holder.dart';
import 'package:pockaw/l10n/app_localizations.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Ask for OS permission when the user opens this screen (contextual).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(notificationPreferencesProvider).masterEnabled) {
        NotificationService.requestPermission();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(notificationPreferencesProvider);
    final notifier = ref.read(notificationPreferencesProvider.notifier);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => ar ? a : e;
    final on = p.masterEnabled;

    Widget tile({
      required List<List<dynamic>> icon,
      required String title,
      String? subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
      bool enabled = true,
    }) {
      final theme = Theme.of(context);
      return Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(16),
          ),
          child: SwitchListTile.adaptive(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
              vertical: 2,
            ),
            secondary: HugeIcon(icon: icon, color: theme.colorScheme.primary),
            title: Text(title, style: AppTextStyles.body3.semibold),
            subtitle: subtitle == null
                ? null
                : Text(subtitle, style: AppTextStyles.body5),
            value: value,
            onChanged: enabled ? onChanged : null,
          ),
        ),
      );
    }

    return CustomScaffold(
      title: AppLocalizations.of(context).notifications,
      showBalance: false,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
        children: [
          tile(
            icon: HugeIcons.strokeRoundedNotification01,
            title: t('تفعيل الإشعارات', 'Enable notifications'),
            subtitle: t('لا نرسل أي إشعار بين 10 مساءً و 8:30 صباحاً',
                'Nothing is sent between 10 PM and 8:30 AM'),
            value: on,
            onChanged: (v) async {
              if (v) await NotificationService.requestPermission();
              notifier.update((s) => s.copyWith(masterEnabled: v));
            },
          ),
          SettingsGroupHolder(
            title: t('التذكيرات اليومية', 'Daily reminders'),
            settingTiles: [
              tile(
                enabled: on,
                icon: HugeIcons.strokeRoundedEdit02,
                title: t('تذكير تسجيل المصاريف', 'Expense logging reminder'),
                subtitle: t('يُلغى تلقائياً إذا سجّلت معاملة اليوم',
                    'Skipped automatically if you logged today'),
                value: p.dailyReminder,
                onChanged: (v) => notifier.update((s) => s.copyWith(dailyReminder: v)),
              ),
              Opacity(
                opacity: on && p.dailyReminder ? 1 : 0.45,
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  tileColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: 0.35),
                  leading: HugeIcon(
                    icon: HugeIcons.strokeRoundedClock01,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(t('وقت التذكير', 'Reminder time'),
                      style: AppTextStyles.body3.semibold),
                  trailing: Text(p.dailyTime.format(context),
                      style: AppTextStyles.body3.bold),
                  onTap: on && p.dailyReminder
                      ? () async {
                          final picked = await CustomDatePicker.selectTime(
                            context,
                            title: t('وقت التذكير', 'Reminder time'),
                            initialTime: p.dailyTime,
                          );
                          if (picked != null) {
                            notifier.update((s) => s.copyWith(
                                  dailyHour: picked.hour,
                                  dailyMinute: picked.minute,
                                ));
                          }
                        }
                      : null,
                ),
              ),
            ],
          ),
          SettingsGroupHolder(
            title: t('الرقابة المالية', 'Financial control'),
            settingTiles: [
              tile(
                enabled: on,
                icon: HugeIcons.strokeRoundedChartBreakoutCircle,
                title: t('تنبيهات الميزانية', 'Budget alerts'),
                subtitle: t('عند الوصول إلى 80% وعند التجاوز',
                    'At 80% and when exceeded'),
                value: p.budgetAlerts,
                onChanged: (v) => notifier.update((s) => s.copyWith(budgetAlerts: v)),
              ),
              tile(
                enabled: on,
                icon: HugeIcons.strokeRoundedMoneyExchange03,
                title: t('مواعيد الديون', 'Debt due dates'),
                subtitle: t('قبل الموعد بيومين ويوم الاستحقاق',
                    '2 days before and on the due date'),
                value: p.debtReminders,
                onChanged: (v) => notifier.update((s) => s.copyWith(debtReminders: v)),
              ),
              tile(
                enabled: on,
                icon: HugeIcons.strokeRoundedRepeat,
                title: t('تنبيهات الاشتراكات', 'Subscription reminders'),
                subtitle: t(
                  'قبل انتهاء أو تجديد الاشتراك ويوم الاستحقاق',
                  'Before subscription expiry/renewal and on due day',
                ),
                value: p.subscriptionReminders,
                onChanged: (v) =>
                    notifier.update((s) => s.copyWith(subscriptionReminders: v)),
              ),
              tile(
                enabled: on,
                icon: HugeIcons.strokeRoundedMosque01,
                title: t('رأس السنة الخمسية والأقساط', 'Khums date & installments'),
                value: p.khumsReminders,
                onChanged: (v) => notifier.update((s) => s.copyWith(khumsReminders: v)),
              ),
            ],
          ),
          SettingsGroupHolder(
            title: t('الأهداف والتقارير', 'Goals & reports'),
            settingTiles: [
              tile(
                enabled: on,
                icon: HugeIcons.strokeRoundedTarget02,
                title: t('الأهداف والمشتريات المخططة', 'Goals & planned purchases'),
                subtitle: t('إنجازات الأهداف وفترة التفكير قبل الشراء',
                    'Goal milestones and purchase cool-down'),
                value: p.goalsAndPurchases,
                onChanged: (v) => notifier.update((s) => s.copyWith(goalsAndPurchases: v)),
              ),
              tile(
                enabled: on,
                icon: HugeIcons.strokeRoundedAnalytics01,
                title: t('ملخص الشهر', 'Monthly summary'),
                value: p.monthlyReport,
                onChanged: (v) => notifier.update((s) => s.copyWith(monthlyReport: v)),
              ),
              tile(
                enabled: on,
                icon: HugeIcons.strokeRoundedCloudUpload,
                title: t('تذكير النسخ الاحتياطي', 'Backup reminder'),
                subtitle: t('إذا مضى أسبوع بدون نسخة احتياطية',
                    'If a week passes without a backup'),
                value: p.backupReminder,
                onChanged: (v) => notifier.update((s) => s.copyWith(backupReminder: v)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing32),
        ],
      ),
    );
  }
}
