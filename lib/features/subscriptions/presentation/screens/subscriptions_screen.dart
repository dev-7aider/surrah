import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:pockaw/core/components/buttons/custom_icon_button.dart';
import 'package:pockaw/core/components/empty_states/app_empty_state.dart';
import 'package:pockaw/core/components/loading_indicators/app_shimmer.dart';
import 'package:pockaw/core/components/scaffolds/custom_scaffold.dart';
import 'package:pockaw/core/constants/app_colors.dart';
import 'package:pockaw/core/constants/app_spacing.dart';
import 'package:pockaw/core/constants/app_text_styles.dart';
import 'package:pockaw/core/router/routes.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';
import 'package:pockaw/features/subscriptions/presentation/components/subscription_card.dart';
import 'package:pockaw/features/subscriptions/presentation/components/subscription_summary_card.dart';
import 'package:pockaw/features/subscriptions/presentation/components/subscription_tab_bar.dart';
import 'package:pockaw/features/subscriptions/presentation/riverpod/subscription_providers.dart';

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => isArabic ? a : e;

    return CustomScaffold(
      title: t('الاشتراكات', 'Subscriptions'),
      showBackButton: true,
      showBalance: false,
      actions: [
        CustomIconButton(
          context,
          onPressed: () => context.push(Routes.subscriptionForm),
          icon: HugeIcons.strokeRoundedPlusSign,
          themeMode: context.themeMode,
        ),
      ],
      body: DefaultTabController(
        length: 4,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing16,
                vertical: AppSpacing.spacing12,
              ),
              child: SubscriptionSummaryCard(),
            ),
            const SubscriptionTabBar(),
            const Gap(AppSpacing.spacing12),
            const Expanded(
              child: TabBarView(
                children: [
                  _SubscriptionTabList(tabIndex: 0),
                  _SubscriptionTabList(tabIndex: 1),
                  _SubscriptionTabList(tabIndex: 2),
                  _SubscriptionTabList(tabIndex: 3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionTabList extends ConsumerStatefulWidget {
  final int tabIndex;
  const _SubscriptionTabList({required this.tabIndex});

  @override
  ConsumerState<_SubscriptionTabList> createState() =>
      _SubscriptionTabListState();
}

class _SubscriptionTabListState extends ConsumerState<_SubscriptionTabList>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<SubscriptionModel> _filter(List<SubscriptionModel> all) {
    switch (widget.tabIndex) {
      case 1:
        return all.where((s) => s.isActive).toList();
      case 2:
        return all
            .where((s) => s.isActive && s.daysRemaining <= 7)
            .toList();
      case 3:
        return all.where((s) => !s.isActive).toList();
      case 0:
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final subsAsync = ref.watch(subscriptionsListProvider);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    String t(String a, String e) => isArabic ? a : e;

    return subsAsync.when(
      data: (allSubs) {
        final filtered = _filter(allSubs);
        if (filtered.isEmpty) {
          return AppEmptyState(
            scene: EmptyVectorScene.subscriptions,
            compact: true,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.spacing24,
              AppSpacing.spacing16,
              AppSpacing.spacing24,
              90,
            ),
            title: allSubs.isEmpty
                ? t('لا توجد اشتراكات مسجلة بعد', 'No subscriptions yet')
                : t(
                    'لا توجد اشتراكات في هذا التصنيف',
                    'No subscriptions in this tab',
                  ),
            subtitle: allSubs.isEmpty
                ? t(
                    'أضف اشتراكاتك الشهرية، السنوية، الأسبوعية أو اليومية لمتابعة مواعيد انتهائها وتلقي تنبيه قبل موعد التجديد.',
                    'Track your monthly, yearly, weekly, or daily subscriptions and get notified before they expire.',
                  )
                : t(
                    'يمكنك التبديل إلى تبويب آخر أو إضافة اشتراك جديد.',
                    'Switch to another tab or add a new subscription.',
                  ),
            actionLabel: allSubs.isEmpty
                ? t('إضافة اشتراك جديد', 'Add Subscription')
                : null,
            onAction: allSubs.isEmpty
                ? () => context.push(Routes.subscriptionForm)
                : null,
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.spacing16,
            AppSpacing.spacing4,
            AppSpacing.spacing16,
            100,
          ),
          itemCount: filtered.length,
          itemBuilder: (context, index) =>
              SubscriptionCard(subscription: filtered[index]),
          separatorBuilder: (context, index) =>
              const Gap(AppSpacing.spacing12),
        );
      },
      loading: () => const AppShimmerCardList(
        itemCount: 3,
        shrinkWrap: false,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.spacing16,
          AppSpacing.spacing4,
          AppSpacing.spacing16,
          100,
        ),
      ),
      error: (e, _) => Center(
        child: Text('Error: $e', style: AppTextStyles.body3),
      ),
    );
  }
}
