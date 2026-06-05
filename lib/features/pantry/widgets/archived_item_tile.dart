import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/pantry_item.dart';
import 'package:intl/intl.dart';

class ArchivedItemTile extends ConsumerWidget {
  final PantryItem item;
  const ArchivedItemTile({super.key, required this.item});

  String _locationLabel(ItemLocation l) => switch (l) {
    ItemLocation.fridge  => 'Fridge',
    ItemLocation.freezer => 'Freezer',
    ItemLocation.pantry  => 'Pantry',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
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
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppTheme.rIcon + 2),
                ),
                child: const Icon(Icons.check_circle_outline_rounded, color: AppTheme.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.onSurface, letterSpacing: -0.1)),
                    const SizedBox(height: 3),
                    Text('${_locationLabel(item.location)} Â· ${item.quantity} pcs',
                        style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVar)),
                    if (item.expiryDate != null)
                      Text('Exp: ${DateFormat.yMMMd().format(item.expiryDate!)}',
                          style: const TextStyle(fontSize: 11, color: AppTheme.hint)),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppTheme.hint),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (v) => _onMenuSelect(context, ref, v),
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'restore',
                    child: Row(children: [Icon(Icons.restore_rounded, size: 18), SizedBox(width: 8), Text('Restore to pantry')]),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red.shade600),
                      const SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red.shade600)),
                    ]),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Future<void> _onMenuSelect(BuildContext context, WidgetRef ref, String v) async {
    final repo = ref.read(pantryRepositoryProvider);
    if (v == 'restore') {
      await repo.restoreItem(item.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Item restored to pantry'),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      }
    } else if (v == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rCard)),
          title: const Text('Delete permanently?'),
          content: Text('Delete "${item.name}"?'),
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
}
