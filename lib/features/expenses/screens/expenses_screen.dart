import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/settings/currency_settings.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/expense_entry.dart';
import 'package:pantri/features/expenses/screens/add_expense_screen.dart';
import 'package:pantri/features/expenses/screens/receipt_scanner_screen.dart';
import 'package:pantri/features/expenses/screens/store_expenses_screen.dart';
import 'package:pantri/features/expenses/widgets/expense_list_tile.dart';
import 'package:pantri/features/expenses/widgets/store_card.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

final expensesProvider = StreamProvider<List<ExpenseEntry>>((ref) {
  return ref.watch(expenseRepositoryProvider).watchExpenses();
});

final _selectedStoreProvider = StateProvider<String?>((ref) => null);

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync  = ref.watch(expensesProvider);
    final currency       = ref.watch(currencyProvider);
    final selectedStore  = ref.watch(_selectedStoreProvider);
    final now            = DateTime.now();

    final allExpenses    = expensesAsync.valueOrNull ?? [];
    final monthExpenses  = allExpenses.where((e) => e.date.year == now.year && e.date.month == now.month).toList();
    final monthTotal     = monthExpenses.fold(0.0, (s, e) => s + e.amount);

    final storeMap = <String, double>{};
    for (final e in monthExpenses) {
      final key = (e.storeName?.trim().isNotEmpty == true) ? e.storeName! : 'Other';
      storeMap[key] = (storeMap[key] ?? 0) + e.amount;
    }
    final stores = storeMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    final filtered = selectedStore == null
        ? allExpenses
        : allExpenses.where((e) {
            final name = (e.storeName?.trim().isNotEmpty == true) ? e.storeName! : 'Other';
            return name == selectedStore;
          }).toList();

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        titleSpacing: 20,
        title: const Text(
          'Expenses',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.3),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.document_scanner_outlined, color: Colors.white),
            tooltip: 'Scan Receipt',
            onPressed: () async {
              final result = await Navigator.push<Map<String, dynamic>>(
                context,
                MaterialPageRoute(builder: (_) => const ReceiptScannerScreen()),
              );
              if (!context.mounted || result == null) return;
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => AddExpenseScreen(prefillAmount: result['amount'] as double?),
              ));
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: allExpenses.isEmpty
          ? _emptyState(context)
          : Column(
        children: [
          // â”€â”€ Renkli header uzantÄ±sÄ± (toplam + store chips) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Container(
            color: AppTheme.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // AylÄ±k toplam
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Â· ${DateFormat('MMMM yyyy').format(now)}',
                        style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.75)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currency.format(monthTotal),
                        style: GoogleFonts.inter(
                          fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                // Store chips
                if (stores.isNotEmpty)
                  SizedBox(
                    height: 80,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      children: [
                        StoreCard(
                          name: 'All',
                          total: monthTotal,
                          currency: currency,
                          selected: selectedStore == null,
                          onTap: () => ref.read(_selectedStoreProvider.notifier).state = null,
                        ),
                        ...stores.map((e) => StoreCard(
                          name: e.key,
                          total: e.value,
                          currency: currency,
                          selected: selectedStore == e.key,
                          onTap: () {
                            final notifier = ref.read(_selectedStoreProvider.notifier);
                            if (selectedStore == e.key) {
                              notifier.state = null;
                            } else {
                              notifier.state = e.key;
                              Navigator.push(context, MaterialPageRoute(
                                builder: (_) => StoreExpensesScreen(storeName: e.key, monthTotal: e.value),
                              ));
                            }
                          },
                        )),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // â”€â”€ Expense listesi â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Expanded(
            child: expensesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (_) {
                if (filtered.isEmpty) {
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
                          child: Icon(Icons.receipt_long_rounded, size: 40, color: AppTheme.primary),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          selectedStore != null ? 'No expenses for $selectedStore' : 'No expenses yet',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.onSurface),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Scan a receipt or tap + to add one',
                          style: TextStyle(fontSize: 14, color: AppTheme.onSurfaceVar),
                        ),
                      ],
                    ),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                  children: _buildGroupedList(filtered, currency),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddExpenseScreen())),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _emptyState(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.receipt_long_rounded, size: 40, color: AppTheme.primary),
            ),
            const SizedBox(height: 20),
            const Text('No expenses yet',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
            const SizedBox(height: 6),
            const Text('Scan a receipt or tap + to add one',
                style: TextStyle(fontSize: 14, color: AppTheme.onSurfaceVar)),
          ],
        ),
      );

  List<Widget> _buildGroupedList(List<ExpenseEntry> expenses, AppCurrency currency) {
    final grouped = <String, List<ExpenseEntry>>{};
    for (final e in expenses) {
      grouped.putIfAbsent(DateFormat.yMMMd().format(e.date), () => []).add(e);
    }
    final widgets = <Widget>[];
    for (final entry in grouped.entries) {
      final dayTotal = entry.value.fold(0.0, (s, e) => s + e.amount);
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(entry.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.onSurfaceVar, letterSpacing: 0.2)),
              Text(currency.format(dayTotal), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
            ],
          ),
        ),
      );
      for (final e in entry.value) {
        widgets.add(ExpenseListTile(expense: e));
      }
    }
    return widgets;
  }
}
