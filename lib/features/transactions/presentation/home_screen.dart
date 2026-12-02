import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/db/app_database.dart';
import '../../budget/budget_card.dart';
import '../logic/transactions_controller.dart';
import '../logic/transaction_filters.dart';
import 'add_transaction_sheet.dart';
import 'widgets/month_selector.dart';
import 'widgets/summary_card.dart';
import 'widgets/transaction_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static List<Transaction> _forMonth(
    List<Transaction> transactions,
    DateTime month,
  ) {
    return transactions.where((transaction) {
      return transaction.date.year == month.year &&
          transaction.date.month == month.month;
    }).toList();
  }

  static Map<DateTime, List<Transaction>> _groupByDay(
    List<Transaction> transactions,
  ) {
    final groups = <DateTime, List<Transaction>>{};
    for (final transaction in transactions) {
      final date = DateTime(
        transaction.date.year,
        transaction.date.month,
        transaction.date.day,
      );
      groups.putIfAbsent(date, () => []).add(transaction);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final filters = ref.watch(transactionFiltersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('CashTrail')),
      body: SafeArea(
        child: Column(
          children: [
            MonthSelector(
              month: month,
              onPrevious: () =>
                  ref.read(selectedMonthProvider.notifier).previousMonth(),
              onNext: () =>
                  ref.read(selectedMonthProvider.notifier).nextMonth(),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: 'Search transactions',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) => ref
                          .read(transactionFiltersProvider.notifier)
                          .setQuery(value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Filter transactions',
                    onPressed: () => _showFilters(context, ref),
                    icon: const Icon(Icons.tune),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: transactionsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) =>
                    const Center(child: Text('Unable to load transactions')),
                data: (transactions) {
                  var monthTransactions = _forMonth(transactions, month);
                  monthTransactions = monthTransactions.where((transaction) {
                    final query = filters.query.trim().toLowerCase();
                    final matchesQuery =
                        query.isEmpty ||
                        (transaction.note?.toLowerCase().contains(query) ??
                            false);
                    final matchesType =
                        filters.type == null ||
                        transaction.type == filters.type;
                    final matchesCategory =
                        filters.categoryId == null ||
                        transaction.categoryId == filters.categoryId;
                    final range = filters.dateRange;
                    final matchesRange =
                        range == null ||
                        (!transaction.date.isBefore(range.start) &&
                            !transaction.date.isAfter(
                              DateTime(
                                range.end.year,
                                range.end.month,
                                range.end.day,
                                23,
                                59,
                                59,
                              ),
                            ));
                    return matchesQuery &&
                        matchesType &&
                        matchesCategory &&
                        matchesRange;
                  }).toList();
                  final summary = ref.watch(
                    monthlySummaryProvider(monthTransactions),
                  );
                  if (monthTransactions.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.only(bottom: 96),
                      children: [
                        SummaryCard(summary: summary),
                        BudgetCard(month: month, expenseMinor: 0),
                        const SizedBox(height: 24),
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.receipt_long_outlined, size: 64),
                                SizedBox(height: 16),
                                Text(
                                  'No transactions for this month',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final expenseMinor = monthTransactions
                      .where((transaction) => transaction.type == 'expense')
                      .fold<int>(
                        0,
                        (total, transaction) => total + transaction.amount,
                      );

                  return categoriesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) =>
                        const Center(child: Text('Unable to load categories')),
                    data: (categories) {
                      final categoryById = {
                        for (final category in categories)
                          category.id: category,
                      };
                      final groups = _groupByDay(monthTransactions);
                      final dates = groups.keys.toList()
                        ..sort((a, b) => b.compareTo(a));

                      return Column(
                        children: [
                          SummaryCard(summary: summary),
                          BudgetCard(month: month, expenseMinor: expenseMinor),
                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.only(bottom: 96),
                              itemCount: dates.length,
                              itemBuilder: (context, index) {
                                final date = dates[index];
                                final items = groups[date]!;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        16,
                                        16,
                                        4,
                                      ),
                                      child: Text(
                                        '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge,
                                      ),
                                    ),
                                    for (final transaction in items)
                                      Dismissible(
                                        key: ValueKey(transaction.id),
                                        direction: DismissDirection.endToStart,
                                        background: Container(
                                          alignment: Alignment.centerRight,
                                          padding: const EdgeInsets.only(
                                            right: 20,
                                          ),
                                          color: Colors.red,
                                          child: const Icon(
                                            Icons.delete,
                                            color: Colors.white,
                                          ),
                                        ),
                                        onDismissed: (_) async {
                                          await ref
                                              .read(
                                                transactionsControllerProvider,
                                              )
                                              .delete(transaction.id);
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: const Text(
                                                'Transaction deleted',
                                              ),
                                              action: SnackBarAction(
                                                label: 'Undo',
                                                onPressed: () {
                                                  ref
                                                      .read(
                                                        transactionsControllerProvider,
                                                      )
                                                      .restore(transaction);
                                                },
                                              ),
                                            ),
                                          );
                                        },
                                        child: TransactionTile(
                                          transaction: transaction,
                                          category:
                                              categoryById[transaction
                                                  .categoryId] ??
                                              const Category(
                                                id: 0,
                                                name: 'Other',
                                                icon: 'category',
                                                color: 0xFF7F8C8D,
                                                isDefault: true,
                                              ),
                                          onTap: () => AddTransactionSheet.show(
                                            context,
                                            transaction: transaction,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddTransactionSheet.show(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  Future<void> _showFilters(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final filters = ref.watch(transactionFiltersProvider);
        final categoriesAsync = ref.watch(categoriesProvider);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Filters', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                SegmentedButton<String?>(
                  segments: const [
                    ButtonSegment(value: null, label: Text('All')),
                    ButtonSegment(value: 'expense', label: Text('Expense')),
                    ButtonSegment(value: 'income', label: Text('Income')),
                  ],
                  selected: {filters.type},
                  onSelectionChanged: (value) => ref
                      .read(transactionFiltersProvider.notifier)
                      .setType(value.first),
                  emptySelectionAllowed: true,
                ),
                const SizedBox(height: 16),
                categoriesAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => const Text('Unable to load categories'),
                  data: (categories) => DropdownButtonFormField<int>(
                    initialValue: filters.categoryId,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<int>(
                        value: null,
                        child: Text('All categories'),
                      ),
                      ...categories.map(
                        (category) => DropdownMenuItem<int>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      ),
                    ],
                    onChanged: (value) => ref
                        .read(transactionFiltersProvider.notifier)
                        .setCategory(value),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final range = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                      initialDateRange: filters.dateRange,
                    );
                    if (range != null) {
                      ref
                          .read(transactionFiltersProvider.notifier)
                          .setDateRange(range);
                    }
                  },
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    filters.dateRange == null
                        ? 'Choose date range'
                        : '${filters.dateRange!.start.month}/${filters.dateRange!.start.day} – ${filters.dateRange!.end.month}/${filters.dateRange!.end.day}',
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => ref
                            .read(transactionFiltersProvider.notifier)
                            .clear(),
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
