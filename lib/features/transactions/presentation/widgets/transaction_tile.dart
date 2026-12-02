import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/db/app_database.dart';
import '../../../settings/currency_controller.dart';

class TransactionTile extends ConsumerWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.category,
    required this.onTap,
  });

  final Transaction transaction;
  final Category category;
  final VoidCallback onTap;

  static IconData iconFor(String name) {
    return switch (name) {
      'restaurant' => Icons.restaurant,
      'directions_bus' => Icons.directions_bus,
      'receipt_long' => Icons.receipt_long,
      'shopping_bag' => Icons.shopping_bag,
      'health_and_safety' => Icons.health_and_safety,
      'sports_esports' => Icons.sports_esports,
      'payments' => Icons.payments,
      _ => Icons.category,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = transaction.type == 'income';
    final color = isIncome ? Colors.green : Colors.red;
    final formatter = ref.watch(currencyFormatterProvider);

    return Semantics(
      label:
          '${isIncome ? 'Income' : 'Expense'}, ${category.name}, ${formatter.semanticsLabel(transaction.amount)}',
      button: true,
      child: ListTile(
        minVerticalPadding: 12,
        leading: CircleAvatar(
          backgroundColor: Color(category.color).withValues(alpha: 0.16),
          foregroundColor: Color(category.color),
          child: Icon(iconFor(category.icon)),
        ),
        title: Text(category.name),
        subtitle: transaction.note?.isNotEmpty == true
            ? Text(transaction.note!)
            : null,
        trailing: Text(
          '${isIncome ? '+' : '-'}${formatter.format(transaction.amount)}',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: color, fontWeight: FontWeight.w700),
        ),
        onTap: onTap,
      ),
    );
  }
}
