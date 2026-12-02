import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/currency_controller.dart';
import 'budget_controller.dart';

class BudgetCard extends ConsumerStatefulWidget {
  const BudgetCard({
    super.key,
    required this.month,
    required this.expenseMinor,
  });

  final DateTime month;
  final int expenseMinor;

  @override
  ConsumerState<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends ConsumerState<BudgetCard> {
  Future<void> _setBudget() async {
    final controller = TextEditingController();
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly budget'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: '₱ ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = ref
                  .read(currencyFormatterProvider)
                  .parse(controller.text);
              Navigator.pop(context, parsed.minorUnits);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      await ref.read(budgetControllerProvider).setBudget(widget.month, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgetAsync = ref.watch(monthlyBudgetProvider(widget.month));
    final formatter = ref.watch(currencyFormatterProvider);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: budgetAsync.when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => const Text('Unable to load budget'),
          data: (budget) {
            if (budget == null) {
              return Row(
                children: [
                  const Expanded(child: Text('No monthly budget set')),
                  FilledButton.tonal(
                    onPressed: _setBudget,
                    child: const Text('Set budget'),
                  ),
                ],
              );
            }

            final limit = budget.limitAmount;
            final ratio = limit == 0 ? 0.0 : widget.expenseMinor / limit;
            final clamped = ratio.clamp(0.0, 1.0);
            final color = ratio >= 1
                ? Colors.red
                : ratio >= 0.8
                ? Colors.amber
                : Theme.of(context).colorScheme.primary;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Monthly budget',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: _setBudget,
                      child: const Text('Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: clamped,
                    minHeight: 10,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.16),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${formatter.format(widget.expenseMinor)} of ${formatter.format(limit)}',
                ),
                if (ratio >= 0.8) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    label: ratio >= 1
                        ? 'Budget exceeded'
                        : 'Budget usage reached eighty percent',
                    child: Text(
                      ratio >= 1
                          ? 'Budget limit reached'
                          : 'Warning: 80% of budget used',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
