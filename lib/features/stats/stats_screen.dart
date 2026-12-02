import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/currency_controller.dart';
import '../transactions/logic/transactions_controller.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final formatter = ref.watch(currencyFormatterProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Unable to load statistics')),
        data: (transactions) {
          final expenses = transactions
              .where(
                (transaction) =>
                    transaction.type == 'expense' &&
                    transaction.date.year == month.year &&
                    transaction.date.month == month.month,
              )
              .toList();
          if (expenses.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No expense data for this month'),
              ),
            );
          }

          return categoriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const Center(child: Text('Unable to load categories')),
            data: (categories) {
              final categoryById = {
                for (final category in categories) category.id: category,
              };
              final totals = <int, int>{};
              for (final transaction in expenses) {
                totals.update(
                  transaction.categoryId,
                  (value) => value + transaction.amount,
                  ifAbsent: () => transaction.amount,
                );
              }
              final entries = totals.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));

              final daily = <int, int>{};
              for (final transaction in expenses) {
                daily.update(
                  transaction.date.day,
                  (value) => value + transaction.amount,
                  ifAbsent: () => transaction.amount,
                );
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Expenses by category',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 260,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 54,
                        sections: entries.map((entry) {
                          final category = categoryById[entry.key];
                          return PieChartSectionData(
                            value: entry.value / formatter.factor,
                            title: category?.name ?? 'Other',
                            color: category == null
                                ? Colors.grey
                                : Color(category.color),
                            radius: 66,
                            titleStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Daily spending',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(
                          show: true,
                          drawVerticalLine: false,
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value == value.roundToDouble()) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: const TextStyle(fontSize: 10),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        barGroups: daily.entries
                            .map(
                              (entry) => BarChartGroupData(
                                x: entry.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value / formatter.factor,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final entry in entries)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Color(
                          categoryById[entry.key]?.color ?? 0xFF7F8C8D,
                        ),
                      ),
                      title: Text(categoryById[entry.key]?.name ?? 'Other'),
                      trailing: Text(formatter.format(entry.value)),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
