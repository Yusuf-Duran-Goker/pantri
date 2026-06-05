import 'package:flutter/material.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/pantry_item.dart';

class ReviewItem {
  String name;
  final double? price;
  bool selected = true;
  ItemLocation location;

  ReviewItem({required this.name, this.price, required this.location});
}

class LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const LegendDot({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 3),
          Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.onSurfaceVar)),
        ],
      );
}

class PantryReviewItemRow extends StatelessWidget {
  final ReviewItem item;
  final VoidCallback onToggle;
  final ValueChanged<ItemLocation> onLocationChange;
  final ValueChanged<String> onNameEdit;

  const PantryReviewItemRow({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onLocationChange,
    required this.onNameEdit,
  });

  Color _locColor(ItemLocation loc) => switch (loc) {
    ItemLocation.fridge  => AppTheme.fridgeBlue,
    ItemLocation.freezer => AppTheme.freezerTeal,
    ItemLocation.pantry  => AppTheme.pantryBrown,
  };

  IconData _locIcon(ItemLocation loc) => switch (loc) {
    ItemLocation.fridge  => Icons.kitchen_rounded,
    ItemLocation.freezer => Icons.ac_unit_rounded,
    ItemLocation.pantry  => Icons.shelves,
  };

  @override
  Widget build(BuildContext context) {
    final color = _locColor(item.location);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(AppTheme.rCard),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(
        children: [
          // Checkbox
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 8, 14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22, height: 22,
                decoration: BoxDecoration(
                  color: item.selected ? AppTheme.primary : Colors.transparent,
                  border: Border.all(
                    color: item.selected ? AppTheme.primary : AppTheme.border,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: item.selected ? const Icon(Icons.check_rounded, size: 13, color: Colors.white) : null,
              ),
            ),
          ),

          // Ä°sim + fiyat
          Expanded(
            child: GestureDetector(
              onTap: () => _editName(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: item.selected ? AppTheme.onSurface : AppTheme.hint,
                        decoration: item.selected ? null : TextDecoration.lineThrough,
                        decorationColor: AppTheme.hint,
                      ),
                    ),
                    if (item.price != null)
                      Text(
                        item.price!.toStringAsFixed(2),
                        style: TextStyle(fontSize: 11, color: item.selected ? AppTheme.onSurfaceVar : AppTheme.hint),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Konum dÃ¶ngÃ¼ butonu
          GestureDetector(
            onTap: () {
              final locs = ItemLocation.values;
              onLocationChange(locs[(locs.indexOf(item.location) + 1) % locs.length]);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.rIcon),
                ),
                child: Icon(_locIcon(item.location), size: 16, color: color),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _editName(BuildContext context) {
    final ctrl = TextEditingController(text: item.name);
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rCard)),
        title: const Text('Edit name', style: TextStyle(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.rInput),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primary),
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.isNotEmpty) onNameEdit(v);
              Navigator.pop(c);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
