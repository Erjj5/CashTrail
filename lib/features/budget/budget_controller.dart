import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../transactions/data/transaction_repository.dart';
import '../transactions/logic/transactions_controller.dart';

final monthlyBudgetProvider = StreamProvider.family<Budget?, DateTime>((
  ref,
  month,
) {
  final key = '${month.year}-${month.month.toString().padLeft(2, '0')}';
  return ref.watch(transactionRepositoryProvider).watchBudget(key);
});

final budgetControllerProvider = Provider<BudgetController>((ref) {
  return BudgetController(ref.watch(transactionRepositoryProvider));
});

class BudgetController {
  BudgetController(this._repository);

  final TransactionRepository _repository;

  Future<void> setBudget(DateTime month, int limitAmountMinor) {
    final key = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    return _repository.setBudget(key, limitAmountMinor);
  }
}
