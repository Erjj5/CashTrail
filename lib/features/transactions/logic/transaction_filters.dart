import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionFilters {
  const TransactionFilters({
    this.query = '',
    this.type,
    this.categoryId,
    this.dateRange,
  });

  final String query;
  final String? type;
  final int? categoryId;
  final DateTimeRange? dateRange;
}

final transactionFiltersProvider =
    NotifierProvider<TransactionFiltersNotifier, TransactionFilters>(
      TransactionFiltersNotifier.new,
    );

class TransactionFiltersNotifier extends Notifier<TransactionFilters> {
  @override
  TransactionFilters build() => const TransactionFilters();

  void setQuery(String value) {
    state = TransactionFilters(
      query: value,
      type: state.type,
      categoryId: state.categoryId,
      dateRange: state.dateRange,
    );
  }

  void setType(String? value) {
    state = TransactionFilters(
      query: state.query,
      type: value,
      categoryId: state.categoryId,
      dateRange: state.dateRange,
    );
  }

  void setCategory(int? value) {
    state = TransactionFilters(
      query: state.query,
      type: state.type,
      categoryId: value,
      dateRange: state.dateRange,
    );
  }

  void setDateRange(DateTimeRange? value) {
    state = TransactionFilters(
      query: state.query,
      type: state.type,
      categoryId: state.categoryId,
      dateRange: value,
    );
  }

  void clear() => state = const TransactionFilters();
}
