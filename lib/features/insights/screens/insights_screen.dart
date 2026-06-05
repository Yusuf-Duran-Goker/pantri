import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/settings/currency_settings.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/expense_entry.dart';
import 'package:pantri/features/insights/widgets/category_breakdown_row.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

final _selectedMonthProvider = StateProvider<DateTime>(
  (_) => DateTime(DateTime.now().year, DateTime.now().month),
);

final _monthlySummaryProvider =
    FutureProvider.family<Map<ExpenseCategory, double>, DateTime>(
      (ref, month) => ref
          .watch(expenseRepositoryProvider)
          .getMonthlySummary(month.year, month.month),
    );

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month          = ref.watch(_selectedMonthProvider);
    final summaryAsync   = ref.watch(_monthlySummaryProvider(month));
    final currency       = ref.watch(currencyProvider);
    final now            = DateTime.now();
    final isCurrentMonth = month.month == now.month && month.year == now.year;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        titleSpacing: 20,
        title: const Text(
          'Insights',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.onSurface, letterSpacing: -0.3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
        children: [
          // Ay seÃ§ici
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(AppTheme.rCard),
              border: Border.all(color: AppTheme.border, width: 0.5),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded, color: AppTheme.onSurface),
                  onPressed: () => ref.read(_selectedMonthProvider.notifier).state =
                      DateTime(month.year, month.month - 1),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      DateFormat.yMMMM().format(month),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.onSurface),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: isCurrentMonth ? AppTheme.hint : AppTheme.onSurface,
                  ),
                  onPressed: isCurrentMonth
                      ? null
                      : () => ref.read(_selectedMonthProvider.notifier).state =
                            DateTime(month.year, month.month + 1),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          summaryAsync.when(
            loading: () => const Center(child: Padding(padding: EdgeInsets.all(48), child: CircularProgressIndicator())),
            error: (e, _) => Text('Error: $e'),
            data: (summary) {
              if (summary.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      children: [
                        Container(
                          width: 72, height: 72,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(Icons.bar_chart_rounded, size: 36, color: AppTheme.primary),
                        ),
                        const SizedBox(height: 16),
                        const Text('No expenses this month',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
                        const SizedBox(height: 6),
                        const Text('Add expenses to see your insights',
                            style: TextStyle(fontSize: 13, color: AppTheme.onSurfaceVar)),
                      ],
                    ),
                  ),
                );
              }

              final total = summary.values.fold(0.0, (s, v) => s + v);

              return Column(
                children: [
                  // Toplam kart (gradient)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppTheme.primary, AppTheme.primaryMid],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total spent', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.75))),
                        const SizedBox(height: 6),
                        Text(
                          currency.format(total),
                          style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.5),
                        ),
                        const SizedBox(height: 4),
                        Text(DateFormat('MMMM yyyy').format(month),
                            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.65))),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Pie chart
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(AppTheme.rCard),
                      border: Border.all(color: AppTheme.border, width: 0.5),
                    ),
                    child: SizedBox(
                      height: 220,
                      child: PieChart(PieChartData(
                        sections: summary.entries.map((e) => PieChartSectionData(
                          value: e.value,
                          title: '${(e.value / total * 100).toStringAsFixed(0)}%',
                          color: _categoryColor(e.key),
                          radius: 70,
                          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                        )).toList(),
                        sectionsSpace: 3,
                        centerSpaceRadius: 44,
                      )),
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...summary.entries.map((e) => CategoryBreakdownRow(
                    category: e.key,
                    value: e.value,
                    total: total,
                    currencySymbol: currency.symbol,
                  )),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Color _categoryColor(ExpenseCategory c) => switch (c) {
    ExpenseCategory.groceries => AppTheme.primary,
    ExpenseCategory.household => AppTheme.fridgeBlue,
    ExpenseCategory.other     => AppTheme.onSurfaceVar,
  };
}
