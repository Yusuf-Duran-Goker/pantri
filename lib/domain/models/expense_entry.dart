import 'package:uuid/uuid.dart';

enum ExpenseCategory { groceries, household, other }

class ExpenseEntry {
  final String id;
  final DateTime date;
  final double amount;
  final ExpenseCategory category;
  final String? note;
  final String? receiptImagePath;
  final String? storeName;

  const ExpenseEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.category,
    this.note,
    this.receiptImagePath,
    this.storeName,
  });

  factory ExpenseEntry.create({
    required double amount,
    required ExpenseCategory category,
    DateTime? date,
    String? note,
    String? receiptImagePath,
    String? storeName,
  }) {
    return ExpenseEntry(
      id: const Uuid().v4(),
      date: date ?? DateTime.now(),
      amount: amount,
      category: category,
      note: note,
      receiptImagePath: receiptImagePath,
      storeName: storeName,
    );
  }

  String get categoryLabel {
    switch (category) {
      case ExpenseCategory.groceries:
        return 'Groceries';
      case ExpenseCategory.household:
        return 'Household';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  ExpenseEntry copyWith({
    DateTime? date,
    double? amount,
    ExpenseCategory? category,
    String? note,
    String? receiptImagePath,
    String? storeName,
  }) {
    return ExpenseEntry(
      id: id,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      receiptImagePath: receiptImagePath ?? this.receiptImagePath,
      storeName: storeName ?? this.storeName,
    );
  }
}
