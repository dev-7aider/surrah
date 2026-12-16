import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pockaw/core/database/daos/budget_dao.dart';
import 'package:pockaw/core/database/daos/category_dao.dart';
import 'package:pockaw/core/database/daos/debt_dao.dart';
import 'package:pockaw/core/database/daos/khums_dao.dart';
import 'package:pockaw/core/database/daos/planned_purchase_dao.dart';
import 'package:pockaw/core/database/daos/subscription_dao.dart';
import 'package:pockaw/core/database/daos/transaction_dao.dart';
import 'package:pockaw/core/database/daos/checklist_item_dao.dart';
import 'package:pockaw/core/database/daos/goal_dao.dart';
import 'package:pockaw/core/database/daos/user_dao.dart';
import 'package:pockaw/core/database/daos/wallet_dao.dart'; // Import new DAO
import 'package:pockaw/core/database/daos/user_activity_dao.dart';
import 'package:pockaw/core/database/tables/budgets_table.dart';
import 'package:pockaw/core/database/tables/category_table.dart';
import 'package:pockaw/core/database/tables/debt_payment_table.dart';
import 'package:pockaw/core/database/tables/debt_table.dart';
import 'package:pockaw/core/database/tables/khums_installments_table.dart';
import 'package:pockaw/core/database/tables/khums_money_sources_table.dart';
import 'package:pockaw/core/database/tables/khums_years_table.dart';
import 'package:pockaw/core/database/tables/planned_purchases_table.dart';
import 'package:pockaw/core/database/tables/subscriptions_table.dart';
import 'package:pockaw/core/database/tables/transaction_table.dart';
import 'package:pockaw/core/database/tables/checklist_item_table.dart';
import 'package:pockaw/core/database/tables/goal_table.dart';
import 'package:pockaw/core/database/tables/users.dart';
import 'package:pockaw/core/database/tables/wallet_table.dart'; // Import new table
import 'package:pockaw/core/database/tables/user_activities_table.dart';
import 'package:pockaw/core/services/data_population_service/category_population_service.dart';
import 'package:pockaw/core/services/data_population_service/wallet_population_service.dart'; // Import new population service
import 'package:pockaw/core/utils/logger.dart';

part 'pockaw_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Categories,
    Goals,
    ChecklistItems,
    Transactions,
    Wallets,
    Budgets,
    UserActivities,
    Debts,
    DebtPayments,
    KhumsYears,
    KhumsMoneySources,
    KhumsInstallments,
    PlannedPurchases,
    Subscriptions,
  ],
  daos: [
    UserDao,
    CategoryDao,
    GoalDao,
    ChecklistItemDao,
    TransactionDao,
    WalletDao,
    BudgetDao,
    UserActivityDao,
    DebtDao,
    KhumsDao,
    PlannedPurchaseDao,
    SubscriptionDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 17; // Increment schema version to 17 for Subscriptions feature

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        Log.i(
          'Creating new database and populating tables...',
          label: 'database',
        );
        await m.createAll();
        await populateData();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        Log.i('Running migration from $from to $to', label: 'database');

        if (from < 8) {
          resetCategories();
          return;
        }

        // Add user_id on wallets table in version 9
        if (from < 9) {
          Log.i('Adding user_id column to wallets table...', label: 'database');
          await m.addColumn(wallets, wallets.userId);
        }

        // Create user_activities table in version 10
        if (from < 10) {
          Log.i(
            'Creating user_activities table...',
            label: 'database',
          );
          await m.createTable(userActivities);
        }

        // Create debts and debt_payments tables in version 12
        if (from < 12) {
          Log.i(
            'Creating debts and debt_payments tables for schema v12...',
            label: 'database',
          );
          try {
            await m.createTable(debts);
          } catch (e) {
            Log.d('Table debts creation check: $e', label: 'database');
          }
          try {
            await m.createTable(debtPayments);
          } catch (e) {
            Log.d('Table debtPayments creation check: $e', label: 'database');
          }
        }

        // Populate/upsert new default categories in version 13 (Debts category)
        if (from < 13) {
          Log.i('Updating default categories for schema v13...', label: 'database');
          await CategoryPopulationService.populate(this);
        }

        if (from < 14) {
          Log.i('Adding title_ar and title_en columns to categories table...', label: 'database');
          try {
            await m.addColumn(categories, categories.titleAr);
            await m.addColumn(categories, categories.titleEn);
          } catch (e) {
            Log.d('Columns titleAr/titleEn migration check: $e', label: 'database');
          }
        }

        if (from < 15) {
          Log.i('Creating Khums tables for schema v15...', label: 'database');
          try {
            await m.createTable(khumsYears);
            await m.createTable(khumsMoneySources);
            await m.createTable(khumsInstallments);
          } catch (e) {
            Log.d('Khums tables migration check: $e', label: 'database');
          }
        }

        if (from < 16) {
          Log.i('Creating PlannedPurchases table for schema v16...', label: 'database');
          try {
            await m.createTable(plannedPurchases);
          } catch (e) {
            Log.d('PlannedPurchases table migration check: $e', label: 'database');
          }
        }

        if (from < 17) {
          Log.i('Creating Subscriptions table for schema v17...', label: 'database');
          try {
            await m.createTable(subscriptions);
          } catch (e) {
            Log.d('Subscriptions table migration check: $e', label: 'database');
          }
        }
      },
    );
  }

  /* static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'pockaw',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
      // If you need web support, see https://drift.simonbinder.eu/platforms/web/
    );
  } */

  /// Clears all data from all tables, recreates them, and populates initial data.
  /// This is useful for a full reset of the application's data.
  Future<void> clearAllDataAndReset() async {
    Log.i(
      'Starting database reset: clearing all data and re-initializing tables.',
      label: 'database',
    );
    final migrator = createMigrator();

    // Delete all tables
    for (final table in allTables) {
      try {
        await migrator.deleteTable(table.actualTableName);
        Log.i(
          'Successfully deleted table: ${table.actualTableName} during reset.',
          label: 'database',
        );
      } catch (e) {
        Log.d(
          'Could not delete table ${table.actualTableName} during reset (it might not exist): $e',
          label: 'database',
        );
      }
    }

    // Recreate all tables
    await migrator.createAll();
    // Log.i('All tables have been recreated during reset.');

    // Repopulate initial data (delegating to the same logic as onCreate)
    // await migration.onCreate(
    //   migrator,
    // ); // This will call m.createAll() again, then populate.

    Log.i('Database reset and data population complete.', label: 'database');
  }

  Future<void> populateData() async {
    // More direct would be to call populate services directly.
    // Let's call population services directly to avoid redundant createAll.
    Log.i('Populating default categories during reset...', label: 'database');
    await CategoryPopulationService.populate(this);
    Log.i('Populating default wallets during reset...', label: 'database');
    await WalletPopulationService.populate(this);
  }

  // --- Data Management Methods ---

  Future<void> _deleteAllChecklistItems() => delete(checklistItems).go();
  Future<void> _deleteAllBudgets() => delete(budgets).go();
  Future<void> _deleteAllTransactions() => delete(transactions).go();
  Future<void> _deleteAllGoals() => delete(goals).go();
  Future<void> _deleteAllUsers() => delete(users).go();
  Future<void> _deleteAllWallets() => delete(wallets).go();
  Future<void> _deleteAllCategories() => delete(categories).go();
  Future<void> _deleteAllUserActivities() => delete(userActivities).go();
  Future<void> _deleteAllDebtPayments() => delete(debtPayments).go();
  Future<void> _deleteAllDebts() => delete(debts).go();
  Future<void> _deleteAllKhumsInstallments() => delete(khumsInstallments).go();
  Future<void> _deleteAllKhumsMoneySources() => delete(khumsMoneySources).go();
  Future<void> _deleteAllKhumsYears() => delete(khumsYears).go();
  Future<void> _deleteAllPlannedPurchases() => delete(plannedPurchases).go();
  Future<void> _deleteAllSubscriptions() => delete(subscriptions).go();

  /// Clears all data from all tables in the correct order to respect foreign key constraints.
  Future<void> clearAllTables() async {
    Log.i('Clearing all database tables...', label: 'database');
    await transaction(() async {
      // Delete in reverse dependency order
      await _deleteAllDebtPayments();
      await _deleteAllDebts();
      await _deleteAllKhumsInstallments();
      await _deleteAllKhumsMoneySources();
      await _deleteAllKhumsYears();
      await _deleteAllPlannedPurchases();
      await _deleteAllSubscriptions();
      await _deleteAllChecklistItems();
      await _deleteAllBudgets();
      await _deleteAllTransactions();
      await _deleteAllGoals();
      await _deleteAllUserActivities();
      await _deleteAllWallets();
      await _deleteAllCategories();
      await _deleteAllUsers();
    });
    Log.i('All database tables cleared.', label: 'database');
  }

  /// Inserts data into tables in the correct order to respect foreign key constraints.
  /// This method is designed to be used during a restore operation.
  Future<void> insertAllData({
    required List<Map<String, dynamic>> usersData,
    required List<Map<String, dynamic>> categoriesData,
    required List<Map<String, dynamic>> walletsData,
    required List<Map<String, dynamic>> budgetsData,
    required List<Map<String, dynamic>> goalsData,
    required List<Map<String, dynamic>> checklistItemsData,
    required List<Map<String, dynamic>> transactionsData,
    List<Map<String, dynamic>> debtsData = const [],
    List<Map<String, dynamic>> debtPaymentsData = const [],
    List<Map<String, dynamic>> khumsYearsData = const [],
    List<Map<String, dynamic>> khumsMoneySourcesData = const [],
    List<Map<String, dynamic>> khumsInstallmentsData = const [],
    List<Map<String, dynamic>> plannedPurchasesData = const [],
    List<Map<String, dynamic>> subscriptionsData = const [],
    List<Map<String, dynamic>> userActivitiesData = const [],
  }) async {
    Log.i('Inserting all data into database...', label: 'database');
    await transaction(() async {
      // Insert in dependency order
      await batch(
        (b) =>
            b.insertAll(users, usersData.map((e) => User.fromJson(e)).toList()),
      );
      await batch(
        (b) => b.insertAll(
          categories,
          categoriesData.map((e) => Category.fromJson(e)).toList(),
        ),
      );
      await batch(
        (b) => b.insertAll(
          wallets,
          walletsData.map((e) => Wallet.fromJson(e)).toList(),
        ),
      );
      await batch(
        (b) =>
            b.insertAll(goals, goalsData.map((e) => Goal.fromJson(e)).toList()),
      );
      await batch(
        (b) => b.insertAll(
          budgets,
          budgetsData.map((e) => Budget.fromJson(e)).toList(),
        ),
      );
      await batch(
        (b) => b.insertAll(
          transactions,
          transactionsData.map((e) => Transaction.fromJson(e)).toList(),
        ),
      );
      await batch(
        (b) => b.insertAll(
          checklistItems,
          checklistItemsData.map((e) => ChecklistItem.fromJson(e)).toList(),
        ),
      );
      if (debtsData.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            debts,
            debtsData.map((e) => Debt.fromJson(e)).toList(),
          ),
        );
      }
      if (debtPaymentsData.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            debtPayments,
            debtPaymentsData.map((e) => DebtPayment.fromJson(e)).toList(),
          ),
        );
      }
      if (khumsYearsData.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            khumsYears,
            khumsYearsData.map((e) => KhumsYearEntry.fromJson(e)).toList(),
          ),
        );
      }
      if (khumsMoneySourcesData.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            khumsMoneySources,
            khumsMoneySourcesData
                .map((e) => KhumsMoneySourceEntry.fromJson(e))
                .toList(),
          ),
        );
      }
      if (khumsInstallmentsData.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            khumsInstallments,
            khumsInstallmentsData
                .map((e) => KhumsInstallmentEntry.fromJson(e))
                .toList(),
          ),
        );
      }
      if (plannedPurchasesData.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            plannedPurchases,
            plannedPurchasesData
                .map((e) => PlannedPurchase.fromJson(e))
                .toList(),
          ),
        );
      }
      if (subscriptionsData.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            subscriptions,
            subscriptionsData
                .map((e) => SubscriptionEntry.fromJson(e))
                .toList(),
          ),
        );
      }
      if (userActivitiesData.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            userActivities,
            userActivitiesData.map((e) => UserActivity.fromJson(e)).toList(),
          ),
        );
      }
    });
    Log.i('All data inserted successfully.', label: 'database');
  }

  Future<void> resetCategories() async {
    Log.i('Deleting and recreating category table...', label: 'database');
    final migrator = createMigrator();
    await migrator.drop(categories);
    await migrator.createTable(categories);

    await populateCategories();
  }

  /// Populate categories
  Future<void> populateCategories() async {
    Log.i('Populating default categories...', label: 'database');
    await CategoryPopulationService.populate(this);
  }

  Future<void> resetWallets() async {
    Log.i('Deleting and recreating wallet table...', label: 'database');
    final migrator = createMigrator();
    await migrator.drop(wallets);
    await migrator.createTable(wallets);

    Log.i('Populating default wallets...', label: 'database');
    await WalletPopulationService.populate(this);
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'my_database',
      native: const DriftNativeOptions(
        // By default, `driftDatabase` from `package:drift_flutter` stores the
        // database files in `getApplicationDocumentsDirectory()`.
        databaseDirectory: getApplicationSupportDirectory,
      ),
      // If you need web support, see https://drift.simonbinder.eu/platforms/web/
    );
  }
}
