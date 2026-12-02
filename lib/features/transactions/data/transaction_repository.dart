import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';

class TransactionRepository {
  TransactionRepository(this.database);

  final AppDatabase database;

  Stream<List<Category>> watchCategories() => (database.select(
    database.categories,
  )..orderBy([(c) => OrderingTerm(expression: c.name)])).watch();

  Future<int> addCategory(CategoriesCompanion category) =>
      database.into(database.categories).insert(category);

  Stream<List<Transaction>> watchTransactions() =>
      (database.select(database.transactions)..orderBy([
            (t) => OrderingTerm.desc(t.date),
            (t) => OrderingTerm.desc(t.createdAt),
          ]))
          .watch();

  Future<int> insertTransaction(TransactionsCompanion transaction) =>
      database.into(database.transactions).insert(transaction);

  Future<bool> updateTransaction(TransactionsCompanion transaction) =>
      database.update(database.transactions).replace(transaction);

  Future<int> deleteTransaction(int id) => (database.delete(
    database.transactions,
  )..where((t) => t.id.equals(id))).go();

  Future<void> restoreTransaction(Transaction transaction) async {
    await database
        .into(database.transactions)
        .insert(
          transaction.toCompanion(false),
          mode: InsertMode.insertOrReplace,
        );
  }

  Stream<Budget?> watchBudget(String month) => (database.select(
    database.budgets,
  )..where((b) => b.month.equals(month))).watchSingleOrNull();

  Future<void> setBudget(String month, int limitAmountMinor) async {
    await database
        .into(database.budgets)
        .insertOnConflictUpdate(
          BudgetsCompanion.insert(month: month, limitAmount: limitAmountMinor),
        );
  }
}
