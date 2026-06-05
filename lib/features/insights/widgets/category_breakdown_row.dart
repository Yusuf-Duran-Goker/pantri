import 'package:flutter/material.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/expense_entry.dart';

class CategoryBreakdownRow extends StatelessWidget {
  final ExpenseCategory category;
  final double value;
  final double total;
  final String currencySymbol;

  const CategoryBreakdownRow({
    super.key,
    required this.category,
    required this.value,
    required this.total,
    required this.currencySymbol,
  });

  Color get _color => switch (category) {
    ExpenseCategory.groceries => AppTheme.primary,
    ExpenseCategory.household => AppTheme.fridgeBlue,
    ExpenseCategory.other     => AppTheme.onSurfaceVar,
  };

  IconData get _icon => switch (category) {
    ExpenseCategory.groceries => Icons.shopping_cart_outlined,
    ExpenseCategory.household => Icons.home_outlined,
    ExpenseCategory.other     => Icons.more_horiz_rounded,
  };

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(AppTheme.rCard),
          border: Border.all(color: AppTheme.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: _color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.rIcon),
              ),
              child: Icon(_icon, color: _color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name[0].toUpperCase() + category.name.substring(1),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.onSurface),
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: value / total,
                      minHeight: 4,
                      backgroundColor: AppTheme.border,
                      valueColor: AlwaysStoppedAnimation<Color>(_color),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$currencySymbol${value.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
            ),
          ],
        ),
      );
}
