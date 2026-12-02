enum TransactionType { income, expense }

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.categoryId,
    required this.date,
    required this.createdAt,
    this.note,
  });

  final int id;
  final TransactionType type;
  final int amountMinor;
  final int categoryId;
  final DateTime date;
  final DateTime createdAt;
  final String? note;
}

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.isDefault,
  });

  final int id;
  final String name;
  final String icon;
  final int color;
  final bool isDefault;
}

class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.month,
    required this.limitAmountMinor,
  });

  final int id;
  final String month;
  final int limitAmountMinor;
}
