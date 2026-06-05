import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/core/widgets/section_label.dart';
import 'package:pantri/domain/models/pantry_item.dart';
import 'package:pantri/features/pantry/widgets/add_item_widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  final PantryItem? editItem;
  final String? prefilledName;
  final String? prefilledBarcode;

  const AddItemScreen({
    super.key,
    this.editItem,
    this.prefilledName,
    this.prefilledBarcode,
  });

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  int _quantity = 1;
  ItemLocation _location = ItemLocation.fridge;
  DateTime? _expiryDate;
  bool _saving = false;
  bool _scanning = false;
  String? _barcode;

  @override
  void initState() {
    super.initState();
    if (widget.editItem != null) {
      final item = widget.editItem!;
      _nameCtrl.text = item.name;
      _quantity = item.quantity;
      _location = item.location;
      _expiryDate = item.expiryDate;
      _barcode = item.barcode;
    } else {
      if (widget.prefilledName != null) _nameCtrl.text = widget.prefilledName!;
      _barcode = widget.prefilledBarcode;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanLabel() async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (photo == null || !mounted) return;

    setState(() => _scanning = true);
    try {
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized = await recognizer.processImage(InputImage.fromFile(File(photo.path)));
      await recognizer.close();

      if (!mounted) return;
      final candidates = _extractNameCandidates(recognized.text);
      setState(() => _scanning = false);
      if (!mounted) return;

      if (candidates.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No text detected. Try a clearer photo.'),
          backgroundColor: AppTheme.onSurfaceVar,
          behavior: SnackBarBehavior.floating,
        ));
        return;
      }

      final name = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => LabelPickerSheet(candidates: candidates),
      );
      if (name != null && mounted) _nameCtrl.text = name;
    } catch (e) {
      if (mounted) {
        setState(() => _scanning = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan error: $e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  List<String> _extractNameCandidates(String rawText) {
    final lines = rawText.split('\n').map((l) => l.trim()).where((l) => l.length >= 3 && l.length <= 60).toList();
    final scored = <MapEntry<String, int>>[];
    for (final line in lines) {
      final s = _scoreLine(line);
      if (s > 0) scored.add(MapEntry(line, s));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.take(5).map((e) => e.key).toList();
  }

  int _scoreLine(String line) {
    if (RegExp(r'^[\$â‚¬Â£â‚º]?\d+[.,]\d{0,2}$').hasMatch(line)) return 0;
    if (RegExp(r'^\d[\d\s]*$').hasMatch(line)) return 0;
    if (RegExp(r'^\d+\s*(g|kg|ml|l|oz|lb)\b', caseSensitive: false).hasMatch(line)) return 0;
    final stripped = line.replaceAll(' ', '');
    final letters = stripped.replaceAll(RegExp(r'[^a-zA-ZÄŸÃ¼ÅŸÃ¶Ã§Ä±ÄÃœÅÃ–Ã‡Ä°]'), '');
    if (stripped.isNotEmpty && letters.length < stripped.length * 0.5) return 0;
    int score = 2;
    final words = line.split(' ').where((w) => w.isNotEmpty).length;
    if (words >= 2 && words <= 6) score += 2;
    if (line.isNotEmpty && line[0] == line[0].toUpperCase()) score += 1;
    final upper = letters.replaceAll(RegExp(r'[^A-ZÄÃœÅÃ–Ã‡I]'), '');
    if (letters.isNotEmpty && upper.length > letters.length * 0.55) score += 2;
    if (line.length > 35) score -= 1;
    return score;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppTheme.primary)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = ref.read(pantryRepositoryProvider);
    final item = widget.editItem != null
        ? widget.editItem!.copyWith(
            name: _nameCtrl.text.trim(),
            quantity: _quantity,
            location: _location,
            expiryDate: _expiryDate,
            barcode: _barcode,
          )
        : PantryItem.create(
            name: _nameCtrl.text.trim(),
            quantity: _quantity,
            location: _location,
            expiryDate: _expiryDate,
            barcode: _barcode,
          );
    if (widget.editItem != null) {
      await repo.updateItem(item);
    } else {
      await repo.addItem(item);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editItem != null;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        titleSpacing: 4,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppTheme.onSurfaceVar),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(isEdit ? 'Edit Item' : 'Add Item',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                // Ä°sim
                const SectionLabel(title: 'Item Name'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppTheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'e.g. Milk, Chicken breast...',
                    filled: true,
                    fillColor: AppTheme.cardBg,
                    prefixIcon: const Icon(Icons.label_outline_rounded, color: AppTheme.hint, size: 20),
                    suffixIcon: GestureDetector(
                      onTap: _scanLabel,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppTheme.rIcon),
                          ),
                          child: const Icon(Icons.camera_alt_rounded, size: 16, color: AppTheme.primary),
                        ),
                      ),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: const BorderSide(color: AppTheme.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: const BorderSide(color: AppTheme.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: const BorderSide(color: AppTheme.primary, width: 1.5)),
                    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: BorderSide(color: Colors.red.shade400)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                ),

                const SizedBox(height: 24),

                // Konum
                const SectionLabel(title: 'Location'),
                const SizedBox(height: 10),
                Row(
                  children: ItemLocation.values.map((loc) {
                    final selected = _location == loc;
                    final locColor = _locationColor(loc);
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: loc != ItemLocation.values.last ? 8 : 0),
                        child: GestureDetector(
                          onTap: () => setState(() => _location = loc),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: selected ? locColor : AppTheme.cardBg,
                              borderRadius: BorderRadius.circular(AppTheme.rInput),
                              border: Border.all(
                                color: selected ? locColor : AppTheme.border,
                                width: selected ? 1.5 : 0.5,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(_locationIcon(loc), size: 24,
                                    color: selected ? Colors.white : AppTheme.onSurfaceVar),
                                const SizedBox(height: 6),
                                Text(_locationLabel(loc),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                      color: selected ? Colors.white : AppTheme.onSurfaceVar,
                                    )),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Miktar
                const SectionLabel(title: 'Quantity'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(AppTheme.rInput),
                    border: Border.all(color: AppTheme.border, width: 0.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StepperButton(icon: Icons.remove_rounded, onTap: _quantity > 1 ? () => setState(() => _quantity--) : null),
                      Column(
                        children: [
                          Text('$_quantity',
                              style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700, color: AppTheme.onSurface, letterSpacing: -0.5)),
                          const Text('pieces', style: TextStyle(fontSize: 12, color: AppTheme.hint)),
                        ],
                      ),
                      StepperButton(icon: Icons.add_rounded, onTap: () => setState(() => _quantity++), active: true),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Son kullanma tarihi
                const SectionLabel(title: 'Expiry Date'),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(AppTheme.rInput),
                      border: Border.all(color: AppTheme.border, width: 0.5),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: _expiryDate != null ? AppTheme.primary.withValues(alpha: 0.1) : AppTheme.surface,
                            borderRadius: BorderRadius.circular(AppTheme.rIcon),
                          ),
                          child: Icon(Icons.calendar_today_rounded, size: 18,
                              color: _expiryDate != null ? AppTheme.primary : AppTheme.hint),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _expiryDate == null ? 'No expiry date' : DateFormat.yMMMd().format(_expiryDate!),
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500,
                                    color: _expiryDate != null ? AppTheme.onSurface : AppTheme.hint),
                              ),
                              Text(_expiryDate == null ? 'Tap to set a date' : 'Tap to change',
                                  style: const TextStyle(fontSize: 11, color: AppTheme.hint)),
                            ],
                          ),
                        ),
                        if (_expiryDate != null)
                          GestureDetector(
                            onTap: () => setState(() => _expiryDate = null),
                            child: const Icon(Icons.close_rounded, size: 18, color: AppTheme.hint),
                          ),
                      ],
                    ),
                  ),
                ),

                // Barkod chip
                if (_barcode != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(AppTheme.rInput),
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.qr_code_rounded, size: 16, color: AppTheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('Barcode: $_barcode',
                              style: const TextStyle(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _barcode = null),
                          child: const Icon(Icons.close_rounded, size: 16, color: AppTheme.primary),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                // Kaydet butonu
                GestureDetector(
                  onTap: _saving ? null : _save,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 54,
                    decoration: BoxDecoration(
                      color: _saving ? AppTheme.border : AppTheme.primary,
                      borderRadius: BorderRadius.circular(AppTheme.rPill),
                      boxShadow: _saving ? [] : [
                        BoxShadow(color: AppTheme.primary.withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 5)),
                      ],
                    ),
                    child: Center(
                      child: _saving
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : Text(isEdit ? 'Update Item' : 'Save Item',
                              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_scanning)
            Container(
              color: AppTheme.surface.withValues(alpha: 0.92),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 3),
                    SizedBox(height: 16),
                    Text('Reading label...', style: TextStyle(fontSize: 15, color: AppTheme.onSurfaceVar)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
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
