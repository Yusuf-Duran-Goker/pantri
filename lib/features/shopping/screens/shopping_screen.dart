import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/core/widgets/section_label.dart';
import 'package:pantri/domain/models/shopping_item.dart';
import 'package:pantri/features/pantry/screens/pantry_screen.dart';
import 'package:pantri/features/shopping/widgets/shopping_item_tile.dart';

final _shoppingItemsProvider = StreamProvider<List<ShoppingItem>>((ref) {
  return ref.watch(shoppingRepositoryProvider).watchItems();
});

class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync    = ref.watch(_shoppingItemsProvider);
    final pantryAsync   = ref.watch(pantryItemsProvider);

    final items         = itemsAsync.valueOrNull ?? [];
    final unchecked     = items.where((i) => !i.isChecked).toList();
    final checked       = items.where((i) => i.isChecked).toList();
    final expiringCount = pantryAsync.valueOrNull?.where((p) => p.expiresSoon || p.isExpired).length ?? 0;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Shopping List',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.onSurface, letterSpacing: -0.3)),
            if (unchecked.isNotEmpty)
              Text('${unchecked.length} item${unchecked.length == 1 ? '' : 's'} to buy',
                  style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVar)),
          ],
        ),
        actions: [
          if (checked.isNotEmpty)
            TextButton(
              onPressed: () => _clearChecked(context, ref),
              child: const Text('Clear done',
                  style: TextStyle(fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w600)),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (expiringCount > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: GestureDetector(
                onTap: () => _addExpiring(context, ref),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.warningBg,
                    borderRadius: BorderRadius.circular(AppTheme.rInput),
                    border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.schedule_rounded, size: 18, color: AppTheme.warning),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$expiringCount item${expiringCount == 1 ? '' : 's'} expiring soon â€” add to list',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.warning),
                        ),
                      ),
                      Icon(Icons.add_rounded, size: 18, color: AppTheme.warning),
                    ],
                  ),
                ),
              ),
            ),

          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (_) {
                if (items.isEmpty) {
                  return ShoppingEmptyState(onAdd: () => _showAddDialog(context, ref));
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                  children: [
                    if (unchecked.isNotEmpty) ...[
                      SectionLabel(title: 'To buy (${unchecked.length})'),
                      const SizedBox(height: 8),
                      ...unchecked.map((item) => ShoppingItemTile(
                            item: item,
                            onToggle: () => ref.read(shoppingRepositoryProvider).toggle(item.id, true),
                            onDelete: () => ref.read(shoppingRepositoryProvider).deleteItem(item.id),
                          )),
                    ],
                    if (checked.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SectionLabel(title: 'Done (${checked.length})'),
                      const SizedBox(height: 8),
                      ...checked.map((item) => ShoppingItemTile(
                            item: item,
                            onToggle: () => ref.read(shoppingRepositoryProvider).toggle(item.id, false),
                            onDelete: () => ref.read(shoppingRepositoryProvider).deleteItem(item.id),
                          )),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, ref),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Future<void> _addExpiring(BuildContext context, WidgetRef ref) async {
    final pantryItems = ref.read(pantryItemsProvider).valueOrNull ?? [];
    final count = await ref.read(shoppingRepositoryProvider).addExpiringItems(pantryItems);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(count == 0 ? 'All expiring items already in list' : '$count item${count == 1 ? '' : 's'} added'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  Future<void> _clearChecked(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rCard)),
        title: const Text('Clear completed?'),
        content: const Text('Remove all checked items from the list?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Clear', style: TextStyle(color: AppTheme.primary)),
          ),
        ],
      ),
    );
    if (confirm == true) await ref.read(shoppingRepositoryProvider).deleteChecked();
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rCard + 2)),
        title: const Text('Add item', style: TextStyle(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppTheme.onSurface),
          decoration: InputDecoration(
            hintText: 'e.g. Milk, Eggs...',
            hintStyle: const TextStyle(color: AppTheme.hint),
            filled: true,
            fillColor: AppTheme.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.rInput),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
            ),
          ),
          onSubmitted: (_) => _submitAdd(c, ctrl, ref),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.onSurfaceVar)),
          ),
          GestureDetector(
            onTap: () => _submitAdd(c, ctrl, ref),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(AppTheme.rInput)),
              child: const Text('Add', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  void _submitAdd(BuildContext dialogCtx, TextEditingController ctrl, WidgetRef ref) {
    final name = ctrl.text.trim();
    if (name.isEmpty) return;
    ref.read(shoppingRepositoryProvider).addItem(ShoppingItem.create(name: name));
    Navigator.pop(dialogCtx);
  }
}
