import 'package:drift/drift.dart';

@DataClassName('SubscriptionEntry')
class Subscriptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get providerName => text().nullable()();
  RealColumn get amount => real()();
  TextColumn get currency => text().withDefault(const Constant('IQD'))();
  /// 0: daily, 1: weekly, 2: monthly, 3: quarterly, 4: semiAnnual, 5: yearly
  IntColumn get cycle => integer().withDefault(const Constant(2))();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  IntColumn get remindBeforeDays => integer().withDefault(const Constant(3))();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get autoRenew => boolean().withDefault(const Constant(true))();
  /// 0: active, 1: paused, 2: cancelled
  IntColumn get status => integer().withDefault(const Constant(0))();
  IntColumn get walletId => integer().nullable()();
  IntColumn get categoryId => integer().nullable()();
  TextColumn get iconKey => text().withDefault(const Constant('repeat'))();
  TextColumn get notes => text().nullable()();
  IntColumn get totalPaidCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastPaidAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
