import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/settings/currency_settings.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/expense_entry.dart';
import 'package:pantri/features/expenses/screens/add_expense_screen.dart';
import 'package:intl/intl.dart';

class ExpenseListTile extends ConsumerWidget {
  final ExpenseEntry expense;
  const ExpenseListTile({super.key, required this.expense});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyProvider);
    final catColor = _categoryColor(expense.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(AppTheme.rCard),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.rIcon + 2),
              ),
              child: Icon(_categoryIcon(expense.category), color: catColor, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.categoryLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppTheme.onSurface,
                      letterSpacing: -0.1,
                    ),
                  ),
                  if (expense.storeName?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      expense.storeName!,
                      style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVar),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ] else if (expense.note?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      expense.note!,
                      style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVar),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currency.format(expense.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.onSurface,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat.Hm().format(expense.date),
                  style: const TextStyle(fontSize: 11, color: AppTheme.hint),
                ),
              ],
            ),
            const SizedBox(width: 2),
            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppTheme.hint),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (v) {
                if (v == 'edit') {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => AddExpenseScreen(editExpense: expense),
                  ));
                } else if (v == 'delete') {
                  _confirmDelete(context, ref);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: Colors.red.shade600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext ctx, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rCard)),
        title: const Text('Delete expense?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text('Delete', style: TextStyle(color: Colors.red.shade600)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(expenseRepositoryProvider).deleteExpense(expense.id);
    }
  }

  Color _categoryColor(ExpenseCategory c) => switch (c) {
    ExpenseCategory.groceries => AppTheme.primary,
    ExpenseCategory.household => AppTheme.fridgeBlue,
    ExpenseCategory.other     => AppTheme.onSurfaceVar,
  };

  IconData _categoryIcon(ExpenseCategory c) => switch (c) {
    ExpenseCategory.groceries => Icons.shopping_cart_outlined,
    ExpenseCategory.household => Icons.home_outlined,
    ExpenseCategory.other     => Icons.more_horiz_rounded,
  };
}
