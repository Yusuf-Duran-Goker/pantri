import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/settings/currency_settings.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/expense_entry.dart';
import 'package:pantri/features/expenses/widgets/expense_list_tile.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

final _storeExpensesProvider =
    StreamProvider.family<List<ExpenseEntry>, String>((ref, storeName) {
  final repo = ref.watch(expenseRepositoryProvider);
  if (storeName == 'Other') {
    return repo.watchExpenses().map(
          (all) => all.where((e) => e.storeName == null || e.storeName!.trim().isEmpty).toList(),
        );
  }
  return repo.watchExpensesByStore(storeName);
});

class StoreExpensesScreen extends ConsumerWidget {
  final String storeName;
  final double monthTotal;

  const StoreExpensesScreen({super.key, required this.storeName, required this.monthTotal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(_storeExpensesProvider(storeName));
    final currency      = ref.watch(currencyProvider);

    final allExpenses = expensesAsync.valueOrNull ?? [];
    final total       = allExpenses.fold(0.0, (s, e) => s + e.amount);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        titleSpacing: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(storeName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
      body: Column(
        children: [
          // â”€â”€ Ã–zet (header uzantÄ±sÄ±) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Container(
            color: AppTheme.primary,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total spent', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.75))),
                    const SizedBox(height: 4),
                    Text(currency.format(total),
                        style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.5)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${allExpenses.length}',
                        style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
                    Text('visits', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.75))),
                  ],
                ),
              ],
            ),
          ),

          // â”€â”€ Liste â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Expanded(
            child: expensesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (expenses) {
                if (expenses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(Icons.store_outlined, size: 40, color: AppTheme.primary),
                        ),
                        const SizedBox(height: 20),
                        Text('No expenses for $storeName',
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
                      ],
                    ),
                  );
                }

                final grouped = <String, List<ExpenseEntry>>{};
                for (final e in expenses) {
                  grouped.putIfAbsent(DateFormat.yMMMd().format(e.date), () => []).add(e);
                }

                final widgets = <Widget>[];
                for (final entry in grouped.entries) {
                  final dayTotal = entry.value.fold(0.0, (s, e) => s + e.amount);
                  widgets.add(Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.onSurfaceVar)),
                        Text(currency.format(dayTotal), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
                      ],
                    ),
                  ));
                  for (final e in entry.value) {
                    widgets.add(ExpenseListTile(expense: e));
                  }
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: widgets,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
