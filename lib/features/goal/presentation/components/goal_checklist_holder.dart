part of '../screens/goal_details_screen.dart';

class GoalChecklistHolder extends ConsumerWidget {
  final int goalId;
  const GoalChecklistHolder({super.key, required this.goalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(checklistItemsProvider(goalId));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacing16),
      child: itemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            final isAr = Localizations.localeOf(context).languageCode == 'ar';
            return AppEmptyState(
              scene: EmptyVectorScene.goals,
              compact: true,
              title: isAr
                  ? 'لا توجد عناصر في قائمة الهدف بعد'
                  : 'No checklist items yet',
              subtitle: isAr
                  ? 'أضف عناصر فرعية بالضغط على الزر بالأسفل لتقسيم هدفك وتتبعه بسهولة.'
                  : 'Add sub-items using the button below to break down and track your goal.',
            );
          }
          return Column(
            children: [
              // your title component
              const GoalChecklistTitle(),
              const Gap(AppSpacing.spacing12),
              // render each item
              ...items.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.spacing8),
                  child: GoalChecklistItem(
                    item: entry.value,
                    isOdd: entry.key.isOdd,
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const AppShimmerTileList(
          itemCount: 3,
          compact: true,
          padding: EdgeInsets.zero,
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
