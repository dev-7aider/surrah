import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/empty_states/app_empty_state.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/extensions/popup_extension.dart';
import 'package:pockaw/features/goal/presentation/components/goal_card.dart';
import 'package:pockaw/features/goal/presentation/riverpod/goals_list_provider.dart';
import 'package:pockaw/features/goal/presentation/screens/goal_form_dialog.dart';

import 'package:pockaw/l10n/app_localizations.dart';

class GoalScreen extends ConsumerWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGoals = ref.watch(goalsListProvider);
    final l10n = AppLocalizations.of(context);

    return CustomScaffold(
      showBackButton: false,
      title: l10n.savingsGoals,
      actions: [
        CustomIconButton(
          context,
          onPressed: () {
            context.openBottomSheet(child: GoalFormDialog());
          },
          icon: HugeIcons.strokeRoundedPlusSign,
          themeMode: context.themeMode,
        ),
      ],
      body: asyncGoals.when(
        data: (goals) {
          if (goals.isEmpty) {
            final isAr = Localizations.localeOf(context).languageCode == 'ar';
            return AppEmptyState(
              scene: EmptyVectorScene.goals,
              badgeText: isAr ? 'الأهداف الادخارية' : 'Savings Goals',
              badgeIcon: HugeIcons.strokeRoundedTarget02,
              title: l10n.noSavingsGoalsSetUp,
              subtitle: isAr
                  ? 'حدّد أهدافك المالية وقسّمها إلى خطوات واضحة لتتابع تقدّمك نحو تحقيقها خطوة بخطوة.'
                  : 'Set your financial goals and break them into clear milestones to track your progress.',
              actionLabel: isAr ? 'إضافة هدف جديد' : 'Create First Goal',
              onAction: () => context.openBottomSheet(child: GoalFormDialog()),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
            ),
            itemCount: goals.length,
            itemBuilder: (_, i) => GoalCard(goal: goals[i]),
            separatorBuilder: (_, _) => const Gap(AppSpacing.spacing12),
          );
        },
        loading: () => const AppShimmerCardList(
          itemCount: 3,
          shrinkWrap: false,
        ),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
