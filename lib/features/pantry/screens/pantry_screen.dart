import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/pantry_item.dart';
import 'package:pantri/features/pantry/widgets/pantry_item_card.dart';
import 'package:pantri/features/pantry/widgets/stat_chip.dart';
import 'package:pantri/features/pantry/screens/add_item_screen.dart';
import 'package:pantri/services/notifications/notification_service.dart';
import 'package:go_router/go_router.dart';

final pantryItemsProvider = StreamProvider<List<PantryItem>>((ref) {
  return ref.watch(pantryRepositoryProvider).watchItems();
});

enum _PantryFilter { all, fridge, freezer, pantry }

final _pantryFilterProvider = StateProvider<_PantryFilter>((_) => _PantryFilter.all);
final _pantrySearchProvider  = StateProvider<String>((_) => '');

class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  Future<void> _onScanBarcode(BuildContext context) async {
    bool keepScanning = true;
    while (keepScanning && context.mounted) {
      // ignore: use_build_context_synchronously
      final result = await context.push<Map<String, String>>('/scanner');
      if (result == null || !context.mounted) return;

      final barcode = result['barcode'] ?? '';
      final name    = result['name']    ?? '';

      // ignore: use_build_context_synchronously
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddItemScreen(
            prefilledName:    name.isNotEmpty    ? name    : null,
            prefilledBarcode: barcode.isNotEmpty ? barcode : null,
          ),
        ),
      );

      if (!context.mounted) return;

      // ignore: use_build_context_synchronously
      final scanAnother = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rCard)),
          title: const Text('Item added!', style: TextStyle(fontWeight: FontWeight.w700)),
          content: const Text('Would you like to scan another item?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Done', style: TextStyle(color: AppTheme.onSurfaceVar)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rInput)),
              ),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Scan Another'),
            ),
          ],
        ),
      );

      keepScanning = scanAnother == true;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync        = ref.watch(pantryItemsProvider);
    final filter            = ref.watch(_pantryFilterProvider);
    final search            = ref.watch(_pantrySearchProvider);

    ref.listen<AsyncValue<List<PantryItem>>>(pantryItemsProvider, (_, next) {
      next.whenData((items) => NotificationService.notifyExpiringItems(items));
    });

    final allItems          = itemsAsync.valueOrNull ?? [];
    final expiringSoonCount = allItems.where((i) => i.expiresSoon || i.isExpired).length;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        titleSpacing: 20,
        title: const Text(
          'Pantri',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined, color: Colors.white),
            tooltip: 'Used Items',
            onPressed: () => context.push('/archived'),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
            tooltip: 'Scan Barcode',
            onPressed: () => _onScanBarcode(context),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // â”€â”€ Renkli header uzantÄ±sÄ± (arama + filtreler) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Container(
            color: AppTheme.primary,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: TextField(
                    onChanged: (v) => ref.read(_pantrySearchProvider.notifier).state = v,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search items...',
                      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Colors.white.withValues(alpha: 0.7),
                        size: 20,
                      ),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.15),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.rInput),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.rInput),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTheme.rInput),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    children: _PantryFilter.values.map((f) {
                      final selected = filter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => ref.read(_pantryFilterProvider.notifier).state = f,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(AppTheme.rPill),
                            ),
                            child: Text(
                              _filterLabel(f),
                              style: TextStyle(
                                color: selected ? AppTheme.primary : Colors.white,
                                fontSize: 13,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),

          // â”€â”€ Stat chips â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          if (allItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  StatChip(
                    label: '${allItems.length} items',
                    color: AppTheme.primary,
                    bg: AppTheme.primary.withValues(alpha: 0.1),
                  ),
                  if (expiringSoonCount > 0) ...[
                    const SizedBox(width: 8),
                    StatChip(
                      label: '$expiringSoonCount expiring',
                      color: AppTheme.warning,
                      bg: AppTheme.warning.withValues(alpha: 0.1),
                    ),
                  ],
                ],
              ),
            ),

          const SizedBox(height: 8),

          // â”€â”€ ÃœrÃ¼n listesi â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (allItemsData) {
                final items = allItemsData.where((item) {
                  if (filter != _PantryFilter.all && item.location.name != filter.name) return false;
                  if (search.isNotEmpty && !item.name.toLowerCase().contains(search.toLowerCase())) return false;
                  return true;
                }).toList();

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
                          child: Icon(Icons.kitchen_rounded, size: 40, color: AppTheme.primary),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          search.isNotEmpty ? 'No results for "$search"' : 'Your pantry is empty',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          search.isNotEmpty
                              ? 'Try a different search term'
                              : 'Tap + to add your first item',
                          style: const TextStyle(fontSize: 14, color: AppTheme.onSurfaceVar),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  itemCount: items.length,
                  itemBuilder: (ctx, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PantryItemCard(item: items[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddItemScreen()),
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  String _filterLabel(_PantryFilter f) => switch (f) {
    _PantryFilter.all     => 'All',
    _PantryFilter.fridge  => 'ğŸ§Š Fridge',
    _PantryFilter.freezer => 'â„ï¸ Freezer',
    _PantryFilter.pantry  => 'ğŸ—„ Pantry',
  };
}
