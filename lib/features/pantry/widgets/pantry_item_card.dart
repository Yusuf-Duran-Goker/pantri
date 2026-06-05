import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/pantry_item.dart';
import 'package:pantri/features/pantry/screens/add_item_screen.dart';

class PantryItemCard extends ConsumerWidget {
  final PantryItem item;
  const PantryItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locColor = _locationColor(item.location);

    return Container(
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
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: locColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_locationIcon(item.location), color: locColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: AppTheme.onSurface,
                      letterSpacing: -0.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_locationLabel(item.location)} Â· ${item.quantity} pcs',
                    style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVar),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                _ExpiryBadge(item: item),
                const SizedBox(height: 4),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppTheme.hint),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onSelected: (v) => _handleAction(context, ref, v),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit',    child: Text('Edit')),
                    const PopupMenuItem(value: 'archive', child: Text('Mark as used')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: Colors.red.shade600)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction(BuildContext ctx, WidgetRef ref, String action) async {
    final repo = ref.read(pantryRepositoryProvider);
    switch (action) {
      case 'edit':
        Navigator.push(ctx, MaterialPageRoute(builder: (_) => AddItemScreen(editItem: item)));
      case 'archive':
        await repo.archiveItem(item.id);
      case 'delete':
        final confirm = await showDialog<bool>(
          context: ctx,
          builder: (c) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rCard)),
            title: const Text('Delete item?'),
            content: Text('Remove "${item.name}" from your pantry?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: Text('Delete', style: TextStyle(color: Colors.red.shade600)),
              ),
            ],
          ),
        );
        if (confirm == true) await repo.deleteItem(item.id);
    }
  }

  Color _locationColor(ItemLocation loc) => switch (loc) {
    ItemLocation.fridge  => AppTheme.fridgeBlue,
    ItemLocation.freezer => AppTheme.freezerTeal,
    ItemLocation.pantry  => AppTheme.pantryBrown,
  };

  IconData _locationIcon(ItemLocation loc) => switch (loc) {
    ItemLocation.fridge  => Icons.kitchen_rounded,
    ItemLocation.freezer => Icons.ac_unit_rounded,
    ItemLocation.pantry  => Icons.shelves,
  };

  String _locationLabel(ItemLocation loc) => switch (loc) {
    ItemLocation.fridge  => 'Fridge',
    ItemLocation.freezer => 'Freezer',
    ItemLocation.pantry  => 'Pantry',
  };
}

class _ExpiryBadge extends StatelessWidget {
  final PantryItem item;
  const _ExpiryBadge({required this.item});

  @override
  Widget build(BuildContext context) {
    if (item.expiryDate == null) return const SizedBox.shrink();

    final Color bg;
    final Color fg;
    final String label;
    final IconData icon;

    if (item.isExpired) {
      bg   = AppTheme.errorBg;
      fg   = AppTheme.error;
      label = 'Expired';
      icon  = Icons.warning_amber_rounded;
    } else if (item.expiresSoon) {
      bg   = AppTheme.warningBg;
      fg   = AppTheme.warning;
      final d = item.daysUntilExpiry!;
      label = d == 0 ? 'Today' : '${d}d left';
      icon  = Icons.schedule_rounded;
    } else {
      bg   = AppTheme.primary.withValues(alpha: 0.08);
      fg   = AppTheme.primary;
      label = '${item.daysUntilExpiry}d';
      icon  = Icons.check_circle_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTheme.rBadge + 4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
