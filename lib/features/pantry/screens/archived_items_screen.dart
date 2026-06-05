import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/pantry_item.dart';
import 'package:pantri/features/pantry/widgets/archived_item_tile.dart';

final _archivedItemsProvider = StreamProvider<List<PantryItem>>((ref) {
  return ref.watch(pantryRepositoryProvider).watchArchivedItems();
});

class ArchivedItemsScreen extends ConsumerWidget {
  const ArchivedItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(_archivedItemsProvider);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        titleSpacing: 4,
        title: const Text('Used Items',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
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
                    child: const Icon(Icons.check_circle_outline_rounded, size: 40, color: AppTheme.primary),
                  ),
                  const SizedBox(height: 20),
                  const Text('No used items yet',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
                  const SizedBox(height: 6),
                  const Text('Items marked as used will appear here',
                      style: TextStyle(fontSize: 14, color: AppTheme.onSurfaceVar)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            itemCount: items.length,
            itemBuilder: (_, i) => ArchivedItemTile(item: items[i]),
          );
        },
      ),
    );
  }
}
