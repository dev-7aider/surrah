import 'package:drift/drift.dart';
import 'package:pockaw/core/database/pockaw_database.dart';
import 'package:pockaw/core/database/tables/category_table.dart';
import 'package:pockaw/core/database/tables/subscriptions_table.dart';
import 'package:pockaw/core/database/tables/wallet_table.dart';
import 'package:pockaw/features/subscriptions/data/enum/subscription_cycle.dart';
import 'package:pockaw/features/subscriptions/data/enum/subscription_status.dart';
import 'package:pockaw/features/subscriptions/data/model/subscription_model.dart';

part 'subscription_dao.g.dart';

@DriftAccessor(tables: [Subscriptions, Categories, Wallets])
class SubscriptionDao extends DatabaseAccessor<AppDatabase>
    with _$SubscriptionDaoMixin {
  SubscriptionDao(super.db);

  SubscriptionModel _mapToModel(
    SubscriptionEntry entry, {
    Category? categoryEntry,
    Wallet? walletEntry,
  }) {
    return SubscriptionModel(
      id: entry.id,
      title: entry.title,
      providerName: entry.providerName,
      amount: entry.amount,
      currency: walletEntry?.currency ?? entry.currency,
      cycle: SubscriptionCycle.fromDbValue(entry.cycle),
      startDate: entry.startDate,
      endDate: entry.endDate,
      remindBeforeDays: entry.remindBeforeDays,
      reminderEnabled: entry.reminderEnabled,
      autoRenew: entry.autoRenew,
      status: SubscriptionStatus.fromDbValue(entry.status),
      walletId: entry.walletId,
      categoryId: entry.categoryId,
      iconKey: entry.iconKey,
      notes: entry.notes,
      totalPaidCount: entry.totalPaidCount,
      lastPaidAt: entry.lastPaidAt,
      createdAt: entry.createdAt,
      category: categoryEntry?.toModel(),
      wallet: walletEntry?.toModel(),
    );
  }

  Stream<List<SubscriptionModel>> watchAllSubscriptions() {
    final query = select(subscriptions).join([
      leftOuterJoin(
        categories,
        categories.id.equalsExp(subscriptions.categoryId),
      ),
      leftOuterJoin(
        db.wallets,
        db.wallets.id.equalsExp(subscriptions.walletId),
      ),
    ])
      ..orderBy([
        OrderingTerm.asc(subscriptions.status),
        OrderingTerm.asc(subscriptions.endDate),
      ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final entry = row.readTable(subscriptions);
        final cat = row.readTableOrNull(categories);
        final wal = row.readTableOrNull(db.wallets);
        return _mapToModel(entry, categoryEntry: cat, walletEntry: wal);
      }).toList();
    });
  }

  Stream<SubscriptionModel?> watchSubscriptionById(int id) {
    final query = select(subscriptions).join([
      leftOuterJoin(
        categories,
        categories.id.equalsExp(subscriptions.categoryId),
      ),
      leftOuterJoin(
        db.wallets,
        db.wallets.id.equalsExp(subscriptions.walletId),
      ),
    ])..where(subscriptions.id.equals(id));

    return query.watchSingleOrNull().map((row) {
      if (row == null) return null;
      final entry = row.readTable(subscriptions);
      final cat = row.readTableOrNull(categories);
      final wal = row.readTableOrNull(db.wallets);
      return _mapToModel(entry, categoryEntry: cat, walletEntry: wal);
    });
  }

  Future<int> insertSubscription(SubscriptionsCompanion companion) {
    return into(subscriptions).insert(companion);
  }

  Future<bool> updateSubscription(SubscriptionsCompanion companion) {
    return update(subscriptions).replace(companion);
  }

  Future<int> updateStatus(int id, SubscriptionStatus status) {
    return (update(subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(status: Value(status.dbValue)),
    );
  }

  Future<int> renewSubscription({
    required int id,
    required DateTime newEndDate,
    required int newPaidCount,
    required DateTime paidAt,
  }) {
    return (update(subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(
        endDate: Value(newEndDate),
        totalPaidCount: Value(newPaidCount),
        lastPaidAt: Value(paidAt),
        status: Value(SubscriptionStatus.active.dbValue),
      ),
    );
  }

  Future<int> deleteSubscription(int id) {
    return (delete(subscriptions)..where((t) => t.id.equals(id))).go();
  }
}
