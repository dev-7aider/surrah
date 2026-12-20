import 'dart:math';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/progress_indicators/custom_progress_indicator.dart';
import 'package:pockaw/core/components/progress_indicators/custom_progress_indicator_legend.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_radius.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/core/extensions/screen_utils_extensions.dart';
import 'package:pockaw/core/extensions/text_style_extensions.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/core/utils/color_generator.dart';
import 'package:pockaw/l10n/app_localizations.dart';
import 'package:pockaw/features/authentication/presentation/riverpod/auth_provider.dart';
import 'package:pockaw/features/category/data/model/category_model.dart';
import 'package:pockaw/features/currency_picker/data/sources/currency_local_source.dart';
import 'package:pockaw/features/currency_picker/presentation/riverpod/currency_picker_provider.dart';
import 'package:pockaw/features/dashboard/presentation/components/dashboard_empty_state.dart';
import 'package:pockaw/features/dashboard/presentation/riverpod/dashboard_data_visibility_provider.dart';
import 'package:pockaw/features/dashboard/presentation/riverpod/dashboard_preferences_provider.dart';
import 'package:pockaw/features/debt/presentation/components/debt_dashboard_holder.dart';
import 'package:pockaw/features/khums/presentation/components/khums_dashboard_holder.dart';
import 'package:pockaw/features/notifications/presentation/riverpod/notifications_provider.dart';
import 'package:pockaw/features/planned_purchases/presentation/components/planned_purchases_dashboard_holder.dart';
import 'package:pockaw/features/subscriptions/presentation/components/subscriptions_dashboard_holder.dart';
import 'package:pockaw/features/reports/presentation/components/money_insider_chart.dart';
import 'package:pockaw/features/reports/presentation/components/six_months_income_vs_expense_chart.dart';
import 'package:pockaw/features/goal/presentation/components/goal_pinned_holder.dart';
import 'package:pockaw/features/main/presentation/components/profile_picture.dart';
import 'package:pockaw/features/main/presentation/components/quick_fab_menu_overlay.dart';
import 'package:pockaw/features/transaction/data/model/transaction_model.dart';
import 'package:pockaw/features/transaction/presentation/components/transaction_tile.dart';
import 'package:pockaw/features/transaction/presentation/riverpod/transaction_providers.dart';
import 'package:pockaw/features/wallet/data/model/wallet_model.dart';
import 'package:pockaw/features/wallet/riverpod/wallet_providers.dart';
import 'package:pockaw/features/wallet/screens/wallet_form_bottom_sheet.dart';
import 'package:pockaw/features/wallet_switcher/presentation/screens/wallet_switcher_dropdown.dart';

part '../components/action_button.dart';
part '../components/analytic_chart_reports.dart';
part '../components/balance_card.dart';
part '../components/wallet_amount_visibility_button.dart';
part '../components/wallet_amount_edit_button.dart';
part '../components/cash_flow_cards.dart';
part '../components/greeting_card.dart';
part '../components/header.dart';
part '../components/recent_transaction_list.dart';
part '../components/spending_progress_chart.dart';
part '../components/transaction_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Widget _buildSection(DashboardSection section) {
    switch (section) {
      case DashboardSection.balanceCard:
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
          child: BalanceCard(),
        );
      case DashboardSection.cashFlow:
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
          child: CashFlowCards(),
        );
      case DashboardSection.spendingProgress:
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
          child: SpendingProgressChart(),
        );
      case DashboardSection.pinnedGoals:
        return const GoalPinnedHolder();
      case DashboardSection.debts:
        return const DebtDashboardHolder();
      case DashboardSection.subscriptions:
        return const SubscriptionsDashboardHolder();
      case DashboardSection.khums:
        return const KhumsDashboardHolder();
      case DashboardSection.plannedPurchases:
        return const PlannedPurchasesDashboardHolder();
      case DashboardSection.recentTransactions:
        return const RecentTransactionList();
      case DashboardSection.analyticReports:
        return const AnalyticChartReports();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayState = ref.watch(dashboardDisplayStateProvider);
    final visibleSections = displayState.sectionsToShow;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: context.colors.surface,
        appBar: const PreferredSize(
          preferredSize: Size.fromHeight(85),
          child: Header(),
        ),
        body: displayState.isLoading
            ? const AppShimmerDashboard()
            : visibleSections.isEmpty
                ? (displayState.hasAnyPopulatedSection &&
                          displayState.allHiddenByPreferences
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.spacing32,
                              AppSpacing.spacing16,
                              AppSpacing.spacing32,
                              100,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 76,
                                  height: 76,
                                  decoration: BoxDecoration(
                                    color: context.purpleBackground,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: context.purpleBorderLighter,
                                    ),
                                  ),
                                  child: Center(
                                    child: HugeIcon(
                                      icon: HugeIcons.strokeRoundedHome01,
                                      color: context.purpleIcon,
                                      size: 34,
                                    ),
                                  ),
                                ),
                                const Gap(AppSpacing.spacing16),
                                Text(
                                  isArabic
                                      ? 'تم إخفاء جميع أقسام الرئيسية'
                                      : 'All home sections are hidden',
                                  style: AppTextStyles.heading6,
                                  textAlign: TextAlign.center,
                                ),
                                const Gap(AppSpacing.spacing8),
                                Text(
                                  isArabic
                                      ? 'يمكنك اختيار المحتوى الذي ترغب بإظهاره في الشاشة الرئيسية من إعدادات التخصيص.'
                                      : 'Choose which sections you want to display on your Home Screen from customization settings.',
                                  style: AppTextStyles.body4.copyWith(
                                    color: context.secondaryText,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const Gap(AppSpacing.spacing20),
                                OutlinedButton.icon(
                                  onPressed: () => context.push(
                                    Routes.dashboardCustomization,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    side: BorderSide(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.45),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.radius12,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.spacing16,
                                      vertical: 10,
                                    ),
                                    minimumSize: const Size(0, 42),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: HugeIcon(
                                    icon: HugeIcons.strokeRoundedSettings01,
                                    size: 18,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                  label: Text(
                                    isArabic
                                        ? 'تخصيص الشاشة الرئيسية'
                                        : 'Customize Home Screen',
                                    style: AppTextStyles.body3.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : DashboardEmptyState(
                          onTapAdd: () => ref
                              .read(quickFabMenuOpenProvider.notifier)
                              .open(),
                        ))
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: visibleSections.length,
                    itemBuilder: (context, index) {
                      final section = visibleSections[index];
                      return KeyedSubtree(
                        key: ValueKey(section.name),
                        child: _buildSection(section),
                      );
                    },
                    separatorBuilder: (context, index) =>
                        const Gap(AppSpacing.spacing12),
                  ),
      ),
    );
  }
}
