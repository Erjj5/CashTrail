import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get icon => text()();
  IntColumn get color => integer()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
}

@TableIndex(name: 'transactions_date_idx', columns: {#date})
@TableIndex(name: 'transactions_category_idx', columns: {#categoryId})
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type =>
      text().check(const CustomExpression("type IN ('income', 'expense')"))();
  IntColumn get amount => integer()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().withLength(max: 500).nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get month => text().withLength(min: 7, max: 7)();
  IntColumn get limitAmount => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {month},
  ];
}

@DriftDatabase(tables: [Categories, Transactions, Budgets])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'cash_trail'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
        if (details.wasCreated) {
          await seedDefaultCategories();
        }
      },
    );
  }

  Future<void> seedDefaultCategories() async {
    final existing = await categories.count().getSingle();
    if (existing > 0) return;

    await batch((batch) {
      batch.insertAll(categories, [
        CategoriesCompanion.insert(
          name: 'Food',
          icon: 'restaurant',
          color: 0xFFE67E22,
          isDefault: const Value(true),
        ),
        CategoriesCompanion.insert(
          name: 'Transport',
          icon: 'directions_bus',
          color: 0xFF3498DB,
          isDefault: const Value(true),
        ),
        CategoriesCompanion.insert(
          name: 'Bills',
          icon: 'receipt_long',
          color: 0xFF9B59B6,
          isDefault: const Value(true),
        ),
        CategoriesCompanion.insert(
          name: 'Shopping',
          icon: 'shopping_bag',
          color: 0xFFE84393,
          isDefault: const Value(true),
        ),
        CategoriesCompanion.insert(
          name: 'Health',
          icon: 'health_and_safety',
          color: 0xFFE74C3C,
          isDefault: const Value(true),
        ),
        CategoriesCompanion.insert(
          name: 'Entertainment',
          icon: 'sports_esports',
          color: 0xFF1ABC9C,
          isDefault: const Value(true),
        ),
        CategoriesCompanion.insert(
          name: 'Salary',
          icon: 'payments',
          color: 0xFF27AE60,
          isDefault: const Value(true),
        ),
        CategoriesCompanion.insert(
          name: 'Other',
          icon: 'category',
          color: 0xFF7F8C8D,
          isDefault: const Value(true),
        ),
      ]);
    });
  }
}
