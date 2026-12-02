import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/providers.dart';
import '../data/transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(appDatabaseProvider));
});

final categoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchCategories();
});

final transactionsProvider = StreamProvider<List<Transaction>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchTransactions();
});

final selectedMonthProvider = NotifierProvider<SelectedMonthNotifier, DateTime>(
  SelectedMonthNotifier.new,
);

class SelectedMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1);
  }

  void select(DateTime month) {
    state = DateTime(month.year, month.month);
  }
}

final transactionsControllerProvider = Provider<TransactionsController>((ref) {
  return TransactionsController(ref.watch(transactionRepositoryProvider));
});

class TransactionsController {
  TransactionsController(this._repository);

  final TransactionRepository _repository;

  Future<int> add({
    required String type,
    required int amountMinor,
    required int categoryId,
    required DateTime date,
    String? note,
  }) {
    return _repository.insertTransaction(
      TransactionsCompanion.insert(
        type: type,
        amount: amountMinor,
        categoryId: categoryId,
        date: date,
        note: Value(note?.trim().isEmpty ?? true ? null : note!.trim()),
      ),
    );
  }

  Future<bool> update({
    required int id,
    required String type,
    required int amountMinor,
    required int categoryId,
    required DateTime date,
    String? note,
  }) {
    return _repository.updateTransaction(
      TransactionsCompanion(
        id: Value(id),
        type: Value(type),
        amount: Value(amountMinor),
        categoryId: Value(categoryId),
        date: Value(date),
        note: Value(note?.trim().isEmpty ?? true ? null : note!.trim()),
      ),
    );
  }

  Future<int> delete(int id) => _repository.deleteTransaction(id);

  Future<void> restore(Transaction transaction) {
    return _repository.restoreTransaction(transaction);
  }
}

class MonthlySummary {
  const MonthlySummary({required this.incomeMinor, required this.expenseMinor});

  final int incomeMinor;
  final int expenseMinor;
  int get balanceMinor => incomeMinor - expenseMinor;
}

final monthlySummaryProvider =
    Provider.family<MonthlySummary, List<Transaction>>((ref, transactions) {
      var income = 0;
      var expense = 0;
      for (final transaction in transactions) {
        if (transaction.type == 'income') {
          income += transaction.amount;
        } else {
          expense += transaction.amount;
        }
      }
      return MonthlySummary(incomeMinor: income, expenseMinor: expense);
    });
