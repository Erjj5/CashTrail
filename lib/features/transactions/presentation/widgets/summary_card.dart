import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatters/currency_formatter.dart';
import '../../../settings/currency_controller.dart';
import '../../logic/transactions_controller.dart';

class SummaryCard extends ConsumerWidget {
  const SummaryCard({super.key, required this.summary});

  final MonthlySummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formatter = ref.watch(currencyFormatterProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _SummaryItem(
                label: 'Income',
                amount: summary.incomeMinor,
                formatter: formatter,
                color: Colors.green,
              ),
            ),
            Expanded(
              child: _SummaryItem(
                label: 'Expenses',
                amount: summary.expenseMinor,
                formatter: formatter,
                color: Colors.red,
              ),
            ),
            Expanded(
              child: _SummaryItem(
                label: 'Balance',
                amount: summary.balanceMinor,
                formatter: formatter,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.formatter,
    required this.color,
  });

  final String label;
  final int amount;
  final CurrencyFormatter formatter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatter.format(amount),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
