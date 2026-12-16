import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pockaw/core/database/daos/subscription_dao.dart';
import 'package:pockaw/core/database/database_provider.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';

final subscriptionDaoProvider = Provider<SubscriptionDao>((ref) {
  final db = ref.watch(databaseProvider);
  return db.subscriptionDao;
});

final subscriptionsListProvider = StreamProvider<List<SubscriptionModel>>((ref) {
  return ref.watch(subscriptionDaoProvider).watchAllSubscriptions();
});

final subscriptionDetailsProvider =
    StreamProvider.family<SubscriptionModel?, int>((ref, id) {
      return ref.watch(subscriptionDaoProvider).watchSubscriptionById(id);
    });

class SubscriptionSummary {
  final double totalMonthlyCost;
  final double totalYearlyCost;
  final int activeCount;
  final int expiringSoonCount;
  final int pausedOrCancelledCount;

  const SubscriptionSummary({
    this.totalMonthlyCost = 0,
    this.totalYearlyCost = 0,
    this.activeCount = 0,
    this.expiringSoonCount = 0,
    this.pausedOrCancelledCount = 0,
  });
}

final subscriptionSummaryProvider = Provider<SubscriptionSummary>((ref) {
  final listAsync = ref.watch(subscriptionsListProvider);
  return listAsync.maybeWhen(
    data: (subs) {
      double monthly = 0;
      double yearly = 0;
      int active = 0;
      int expiring = 0;
      int inactive = 0;

      for (final s in subs) {
        if (s.isActive) {
          active++;
          monthly += s.monthlyEquivalent;
          yearly += s.yearlyEquivalent;
          if (s.daysRemaining <= 7) {
            expiring++;
          }
        } else {
          inactive++;
        }
      }

      return SubscriptionSummary(
        totalMonthlyCost: monthly,
        totalYearlyCost: yearly,
        activeCount: active,
        expiringSoonCount: expiring,
        pausedOrCancelledCount: inactive,
      );
    },
    orElse: () => const SubscriptionSummary(),
  );
});
