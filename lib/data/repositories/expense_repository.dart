import 'package:drift/drift.dart';
import 'package:pantri/data/database/app_database.dart';
import 'package:pantri/domain/models/expense_entry.dart' as domain;

class ExpenseRepository {
  final AppDatabase _db;

  ExpenseRepository(this._db);

  Stream<List<domain.ExpenseEntry>> watchExpenses() =>
      _db.watchExpenses().map((rows) => rows.map(_toDomain).toList());

  Stream<List<domain.ExpenseEntry>> watchExpensesByStore(String storeName) =>
      _db
          .watchExpensesByStore(storeName)
          .map((rows) => rows.map(_toDomain).toList());

  Future<List<domain.ExpenseEntry>> getExpensesForMonth(
    int year,
    int month,
  ) async {
    final rows = await _db.getExpensesForMonth(year, month);
    return rows.map(_toDomain).toList();
  }

  Future<void> addExpense(domain.ExpenseEntry expense) =>
      _db.saveExpense(_toCompanion(expense));

  Future<void> updateExpense(domain.ExpenseEntry expense) =>
      _db.saveExpense(_toCompanion(expense));

  Future<void> deleteExpense(String id) => _db.deleteExpense(id);

  /// Daha Ã¶nce kullanÄ±lan market adlarÄ± (autocomplete iÃ§in)
  Future<List<String>> getDistinctStores() => _db.getDistinctStores();

  // â”€â”€ Monthly summary â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<Map<domain.ExpenseCategory, double>> getMonthlySummary(
    int year,
    int month,
  ) async {
    final expenses = await getExpensesForMonth(year, month);
    final summary = <domain.ExpenseCategory, double>{};
    for (final e in expenses) {
      summary[e.category] = (summary[e.category] ?? 0) + e.amount;
    }
    return summary;
  }

  // â”€â”€ Store summary â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Bu ayki market bazlÄ± harcama Ã¶zeti: {storeName â†’ toplam}
  Future<Map<String, double>> getMonthlyStoreSummary(
    int year,
    int month,
  ) async {
    final expenses = await getExpensesForMonth(year, month);
    final summary = <String, double>{};
    for (final e in expenses) {
      final key = (e.storeName?.trim().isNotEmpty == true)
          ? e.storeName!
          : 'Other';
      summary[key] = (summary[key] ?? 0) + e.amount;
    }
    return summary;
  }

  // â”€â”€ Mappers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  domain.ExpenseEntry _toDomain(ExpenseEntry row) {
    return domain.ExpenseEntry(
      id: row.id,
      date: row.date,
      amount: row.amount,
      category: domain.ExpenseCategory.values.firstWhere(
        (c) => c.name == row.category,
        orElse: () => domain.ExpenseCategory.other,
      ),
      note: row.note,
      receiptImagePath: row.receiptImagePath,
      storeName: row.storeName,
    );
  }

  ExpenseEntriesCompanion _toCompanion(domain.ExpenseEntry expense) {
    return ExpenseEntriesCompanion(
      id: Value(expense.id),
      date: Value(expense.date),
      amount: Value(expense.amount),
      category: Value(expense.category.name),
      note: Value(expense.note),
      receiptImagePath: Value(expense.receiptImagePath),
      storeName: Value(expense.storeName),
    );
  }
}
