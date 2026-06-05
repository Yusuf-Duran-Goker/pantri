import 'package:flutter/material.dart';
import 'package:pantri/core/settings/currency_settings.dart';
import 'package:pantri/core/theme/app_theme.dart';

class StoreCard extends StatelessWidget {
  final String name;
  final double total;
  final AppCurrency currency;
  final bool selected;
  final VoidCallback onTap;

  const StoreCard({
    super.key,
    required this.name,
    required this.total,
    required this.currency,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(AppTheme.rInput),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppTheme.primary : Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                currency.format(total),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppTheme.primaryMid : Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      );
}
