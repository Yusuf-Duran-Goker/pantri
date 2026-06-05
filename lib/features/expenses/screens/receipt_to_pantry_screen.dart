import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/domain/models/pantry_item.dart';
import 'package:pantri/features/expenses/widgets/pantry_review_widgets.dart';
import 'package:pantri/services/receipt/receipt_parser.dart';
import 'package:google_fonts/google_fonts.dart';

class ReceiptToPantryScreen extends ConsumerStatefulWidget {
  final List<ParsedLineItem> items;
  const ReceiptToPantryScreen({super.key, required this.items});

  @override
  ConsumerState<ReceiptToPantryScreen> createState() => _ReceiptToPantryScreenState();
}

class _ReceiptToPantryScreenState extends ConsumerState<ReceiptToPantryScreen> {
  late List<ReviewItem> _items;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _items = widget.items
        .map((m) => ReviewItem(name: m.name, price: m.price, location: m.location))
        .toList();
  }

  int get _selectedCount => _items.where((i) => i.selected).length;

  Future<void> _save() async {
    final selected = _items.where((i) => i.selected).toList();
    if (selected.isEmpty) return;
    setState(() => _saving = true);
    final repo = ref.read(pantryRepositoryProvider);
    for (final item in selected) {
      await repo.addItem(PantryItem.create(name: item.name, location: item.location));
    }
    if (mounted) Navigator.pop(context, selected.length);
  }

  @override
  Widget build(BuildContext context) {
    final allSelected = _items.every((i) => i.selected);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        titleSpacing: 4,
        title: const Text(
          'Review & Add Items',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.onSurface),
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              for (final i in _items) { i.selected = !allSelected; }
            }),
            child: Text(
              allSelected ? 'Deselect All' : 'Select All',
              style: const TextStyle(fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Detected count banner
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_rounded, size: 18, color: AppTheme.primary),
                  const SizedBox(width: 10),
                  Text(
                    '${_items.length} product${_items.length == 1 ? '' : 's'} detected from receipt',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.primary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Location legend
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: const [
                Text('TAP ICON TO CHANGE LOCATION  ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: AppTheme.hint)),
                LegendDot(color: AppTheme.fridgeBlue, label: 'Fridge'),
                SizedBox(width: 8),
                LegendDot(color: AppTheme.freezerTeal, label: 'Freezer'),
                SizedBox(width: 8),
                LegendDot(color: AppTheme.pantryBrown, label: 'Pantry'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              itemCount: _items.length,
              itemBuilder: (ctx, i) => PantryReviewItemRow(
                item: _items[i],
                onToggle: () => setState(() => _items[i].selected = !_items[i].selected),
                onLocationChange: (loc) => setState(() => _items[i].location = loc),
                onNameEdit: (name) => setState(() => _items[i].name = name),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: AppTheme.surface,
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + MediaQuery.of(context).padding.bottom),
        child: GestureDetector(
          onTap: (_saving || _selectedCount == 0) ? null : _save,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 54,
            decoration: BoxDecoration(
              gradient: (_saving || _selectedCount == 0)
                  ? null
                  : const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryMid]),
              color: (_saving || _selectedCount == 0) ? AppTheme.border : null,
              borderRadius: BorderRadius.circular(16),
              boxShadow: (_saving || _selectedCount == 0)
                  ? []
                  : [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 5))],
            ),
            child: Center(
              child: _saving
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : Text(
                      _selectedCount == 0
                          ? 'Select at least one item'
                          : 'Add $_selectedCount item${_selectedCount == 1 ? '' : 's'} to Kitchen',
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
