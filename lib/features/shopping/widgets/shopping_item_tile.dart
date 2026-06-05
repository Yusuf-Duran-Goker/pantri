import 'package:flutter/material.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/shopping_item.dart';

class ShoppingItemTile extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const ShoppingItemTile({super.key, required this.item, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(AppTheme.rCard),
          border: Border.all(color: AppTheme.border, width: 0.5),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          leading: GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24, height: 24,
              decoration: BoxDecoration(
                color: item.isChecked ? AppTheme.primary : Colors.transparent,
                border: Border.all(
                  color: item.isChecked ? AppTheme.primary : AppTheme.border,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(7),
              ),
              child: item.isChecked
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : null,
            ),
          ),
          title: Text(
            item.name,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: item.isChecked ? AppTheme.hint : AppTheme.onSurface,
              decoration: item.isChecked ? TextDecoration.lineThrough : null,
              decorationColor: AppTheme.hint,
            ),
          ),
          subtitle: item.quantity > 1
              ? Text(
                  'Ã—${item.quantity}',
                  style: TextStyle(
                    fontSize: 12,
                    color: item.isChecked ? AppTheme.hint : AppTheme.onSurfaceVar,
                  ),
                )
              : null,
          trailing: IconButton(
            icon: const Icon(Icons.close_rounded, size: 18, color: AppTheme.hint),
            onPressed: onDelete,
          ),
        ),
      );
}

class ShoppingEmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const ShoppingEmptyState({super.key, required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.shopping_cart_outlined, size: 40, color: AppTheme.primary),
            ),
            const SizedBox(height: 20),
            const Text('Your list is empty',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
            const SizedBox(height: 6),
            const Text(
              'Add items manually or import expiring products',
              style: TextStyle(fontSize: 14, color: AppTheme.onSurfaceVar),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(AppTheme.rPill),
                ),
                child: const Text('Add first item',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ),
          ],
        ),
      );
}
