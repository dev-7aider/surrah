import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/charts/chart_container.dart';
import 'package:pockaw/core/components/empty_states/app_empty_state.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/extensions/date_time_extension.dart';
import 'package:pockaw/core/extensions/double_extension.dart';
import 'package:pockaw/features/reports/data/models/category_chart_model.dart';
import 'package:pockaw/features/reports/presentation/components/weekly_income_vs_expense_chart.dart';
import 'package:pockaw/features/reports/presentation/riverpod/filtered_transactions_provider.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/features/reports/presentation/riverpod/pie_chart_touch_index.dart';
import 'package:pockaw/l10n/app_localizations.dart';
import 'package:pockaw/features/transaction/data/model/transaction_model.dart';

part '../components/spending_pie_chart.dart';

class BasicMonthlyReportScreen extends HookConsumerWidget {
  const BasicMonthlyReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = GoRouterState.of(context).extra as DateTime;
    final selectedDate = useState(date);
    final transactionsAsync = ref.watch(
      monthlyTransactionsProvider(selectedDate.value),
    );

    return CustomScaffold(
      title: '${selectedDate.value.toMonthYear()} Report',
      actions: [
        CustomIconButton(
          context,
          onPressed: () {
            selectedDate.value = selectedDate.value.subtract(
              const Duration(days: 30),
            );
          },
          icon: Directionality.of(context) == TextDirection.rtl
              ? HugeIcons.strokeRoundedArrowRight02
              : HugeIcons.strokeRoundedArrowLeft02,
        ),
        Gap(AppSpacing.spacing4),
        CustomIconButton(
          context,
          onPressed: () {
            selectedDate.value = selectedDate.value.add(
              const Duration(days: 30),
            );
          },
          icon: Directionality.of(context) == TextDirection.rtl
              ? HugeIcons.strokeRoundedArrowLeft02
              : HugeIcons.strokeRoundedArrowRight02,
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing20),
        children: [
          SpendingPieChart(
            expenseData:
                transactionsAsync.value?.getChartDataList(context) ?? [],
            totalExpenses: transactionsAsync.value?.totalExpenses ?? 0,
            isLoading: transactionsAsync.isLoading,
          ),
          Gap(AppSpacing.spacing20),
          if (transactionsAsync.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacing16),
              child: AppShimmerChart(height: 300),
            )
          else
            WeeklyIncomeExpenseChart(
              transactions: transactionsAsync.value ?? [],
            ),
        ],
      ),
    );
  }
}
