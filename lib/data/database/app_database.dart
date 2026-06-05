import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// â”€â”€â”€ Tables â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class PantryItems extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  TextColumn get location => text()(); // fridge | freezer | pantry
  IntColumn get quantity => integer()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  TextColumn get barcode => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ExpenseEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  RealColumn get amount => real()();
  TextColumn get category => text()(); // groceries | household | other
  TextColumn get note => text().nullable()();
  TextColumn get receiptImagePath => text().nullable()();
  TextColumn get storeName => text().nullable()(); // Migros, BÄ°M, vb.

  @override
  Set<Column> get primaryKey => {id};
}

class ShoppingItems extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  BoolColumn get isChecked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get addedAt => dateTime()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// â”€â”€â”€ Database â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

@DriftDatabase(tables: [PantryItems, ExpenseEntries, ShoppingItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // v1 â†’ v2: barcode sÃ¼tunu pantry_items'a eklendi
      if (from < 2) {
        await m.addColumn(pantryItems, pantryItems.barcode);
      }
      // v2 â†’ v3: store_name sÃ¼tunu expense_entries'e eklendi
      if (from < 3) {
        await customStatement(
          'ALTER TABLE expense_entries ADD COLUMN store_name TEXT',
        );
      }
      // v3 â†’ v4: shopping_items tablosu eklendi
      if (from < 4) {
        await customStatement('''
          CREATE TABLE IF NOT EXISTS shopping_items (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL,
            quantity INTEGER NOT NULL DEFAULT 1,
            is_checked INTEGER NOT NULL DEFAULT 0,
            added_at INTEGER NOT NULL,
            note TEXT
          )
        ''');
      }
    },
    beforeOpen: (details) async {
      // WAL modu: eÅŸ zamanlÄ± okuma/yazma performansÄ±nÄ± artÄ±rÄ±r
      await customStatement('PRAGMA journal_mode=WAL');
      await customStatement('PRAGMA foreign_keys=ON');
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'fridge_pilot_db');
  }

  // â”€â”€ PantryItem queries â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Stream<List<PantryItem>> watchActiveItems() {
    return (select(pantryItems)
          ..where((t) => t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.expiryDate)]))
        .watch();
  }

  Future<List<PantryItem>> getExpiringItems({int withinDays = 3}) {
    final cutoff = DateTime.now().add(Duration(days: withinDays));
    return (select(pantryItems)..where(
          (t) =>
              t.isArchived.equals(false) &
              t.expiryDate.isSmallerOrEqualValue(cutoff),
        ))
        .get();
  }

  Future<void> saveItem(PantryItemsCompanion item) =>
      into(pantryItems).insertOnConflictUpdate(item);

  Future<void> archiveItem(String id) =>
      (update(pantryItems)..where((t) => t.id.equals(id))).write(
        const PantryItemsCompanion(isArchived: Value(true)),
      );

  Future<void> unarchiveItem(String id) =>
      (update(pantryItems)..where((t) => t.id.equals(id))).write(
        const PantryItemsCompanion(isArchived: Value(false)),
      );

  Stream<List<PantryItem>> watchArchivedItems() {
    return (select(pantryItems)
          ..where((t) => t.isArchived.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<void> deleteItem(String id) =>
      (delete(pantryItems)..where((t) => t.id.equals(id))).go();

  // â”€â”€ ExpenseEntry queries â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Stream<List<ExpenseEntry>> watchExpenses() {
    return (select(
      expenseEntries,
    )..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();
  }

  Future<List<ExpenseEntry>> getExpensesForMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    return (select(expenseEntries)
          ..where(
            (t) =>
                t.date.isBiggerOrEqualValue(start) &
                t.date.isSmallerThanValue(end),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  Future<void> saveExpense(ExpenseEntriesCompanion expense) =>
      into(expenseEntries).insertOnConflictUpdate(expense);

  Future<void> deleteExpense(String id) =>
      (delete(expenseEntries)..where((t) => t.id.equals(id))).go();

  // â”€â”€ Store queries â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// KullanÄ±lmÄ±ÅŸ tÃ¼m market adlarÄ±nÄ± dÃ¶ndÃ¼rÃ¼r (null olmayanlar, sÄ±ralÄ±)
  Future<List<String>> getDistinctStores() async {
    final query = selectOnly(expenseEntries, distinct: true)
      ..addColumns([expenseEntries.storeName])
      ..where(expenseEntries.storeName.isNotNull());
    final rows = await query.get();
    final names = rows
        .map((r) => r.read(expenseEntries.storeName))
        .whereType<String>()
        .toList()
      ..sort();
    return names;
  }

  /// Belirli bir markete ait harcamalarÄ± dÃ¶ndÃ¼rÃ¼r
  Stream<List<ExpenseEntry>> watchExpensesByStore(String storeName) {
    return (select(expenseEntries)
          ..where((t) => t.storeName.equals(storeName))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  // â”€â”€ ShoppingItem queries â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Stream<List<ShoppingItem>> watchShoppingItems() {
    return (select(shoppingItems)
          ..orderBy([
            (t) => OrderingTerm.asc(t.isChecked),
            (t) => OrderingTerm.desc(t.addedAt),
          ]))
        .watch();
  }

  Future<void> saveShoppingItem(ShoppingItemsCompanion item) =>
      into(shoppingItems).insertOnConflictUpdate(item);

  Future<void> deleteShoppingItem(String id) =>
      (delete(shoppingItems)..where((t) => t.id.equals(id))).go();

  Future<void> deleteCheckedShoppingItems() =>
      (delete(shoppingItems)..where((t) => t.isChecked.equals(true))).go();

  Future<void> toggleShoppingItem(String id, bool checked) =>
      (update(shoppingItems)..where((t) => t.id.equals(id))).write(
        ShoppingItemsCompanion(isChecked: Value(checked)),
      );
}
