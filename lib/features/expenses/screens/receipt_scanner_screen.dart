import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/core/widgets/section_label.dart';
import 'package:pantri/features/expenses/screens/receipt_to_pantry_screen.dart';
import 'package:pantri/features/expenses/widgets/receipt_scanner_widgets.dart';
import 'package:pantri/services/receipt/receipt_parser.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class ReceiptScannerScreen extends StatefulWidget {
  const ReceiptScannerScreen({super.key});

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> {
  static const _parser = ReceiptParser();

  File? _image;
  bool _processing = false;
  List<ParsedAmount> _amounts = [];
  List<ParsedLineItem> _lineItems = [];
  String _rawText = '';
  String? _error;
  bool _showRaw = false;
  double? _selectedAmount;

  final _manualCtrl = TextEditingController();

  @override
  void dispose() {
    _manualCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasResult = !_processing && _image != null;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      bottomNavigationBar: _selectedAmount != null ? _confirmBar(context) : null,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        titleSpacing: 4,
        title: const Text('Scan Receipt',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // â”€â”€ Kaynak seÃ§imi â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          Row(
            children: [
              Expanded(child: SourceBtn(icon: Icons.camera_alt_rounded,    label: 'Camera',  onTap: () => _pick(ImageSource.camera))),
              const SizedBox(width: 12),
              Expanded(child: SourceBtn(icon: Icons.photo_library_rounded, label: 'Gallery', onTap: () => _pick(ImageSource.gallery))),
            ],
          ),

          // â”€â”€ GÃ¶rsel Ã¶nizleme / ipucu â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          if (_image != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.rCard),
              child: Image.file(_image!, height: 200, width: double.infinity, fit: BoxFit.cover),
            ),
          ] else ...[
            const SizedBox(height: 12),
            InfoBox(
              color: AppTheme.primary.withValues(alpha: 0.06),
              icon: Icons.straighten_rounded,
              iconColor: AppTheme.primary,
              text: 'Tip: Hold the receipt upright (portrait) for best results.',
              textColor: AppTheme.onSurfaceVar,
            ),
          ],

          // â”€â”€ Ä°ÅŸleniyor â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          if (_processing) ...[
            const SizedBox(height: 32),
            const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
            const SizedBox(height: 12),
            Center(child: Text('Reading receipt...', style: GoogleFonts.inter(fontSize: 14, color: AppTheme.onSurfaceVar))),
          ],

          // â”€â”€ Hata â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          if (_error != null) ...[
            const SizedBox(height: 16),
            InfoBox(color: AppTheme.errorBg, icon: Icons.error_outline_rounded, iconColor: AppTheme.error, text: _error!, textColor: AppTheme.error),
          ],

          // â”€â”€ SonuÃ§lar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          if (hasResult) ...[
            const SizedBox(height: 24),

            if (_amounts.isNotEmpty) ...[
              const SectionLabel(title: 'Detected amounts â€” tap to use'),
              const SizedBox(height: 8),
              ..._amounts.map((item) => AmountTile(
                    item: item,
                    selected: _selectedAmount == item.value,
                    onTap: () => _selectAmount(item.value),
                  )),
            ] else ...[
              InfoBox(
                color: AppTheme.warningBg,
                icon: Icons.info_outline_rounded,
                iconColor: AppTheme.warning,
                text: 'No amount detected automatically. Please enter it below.',
                textColor: AppTheme.warning,
              ),
            ],

            // â”€â”€ Manuel giriÅŸ (detected amounts'Ä±n hemen altÄ±nda) â”€â”€â”€â”€â”€â”€â”€
            const SizedBox(height: 16),
            const SectionLabel(title: 'Not the right amount? Enter manually'),
            const SizedBox(height: 8),
            _ManualEntryRow(ctrl: _manualCtrl, onConfirm: _confirmManual),

            // â”€â”€ Ham OCR metni â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            if (_rawText.isNotEmpty) ...[
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => setState(() => _showRaw = !_showRaw),
                child: Row(
                  children: [
                    Icon(_showRaw ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 18, color: AppTheme.hint),
                    const SizedBox(width: 4),
                    Text('Show raw OCR text', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.hint)),
                  ],
                ),
              ),
              if (_showRaw) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(AppTheme.rInput),
                    border: Border.all(color: AppTheme.border, width: 0.5),
                  ),
                  child: SelectableText(_rawText,
                      style: TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppTheme.onSurfaceVar, height: 1.6)),
                ),
              ],
            ],

            // â”€â”€ MutfaÄŸa ekle â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            if (_lineItems.isNotEmpty) ...[
              const SizedBox(height: 24),
              const SectionLabel(title: 'Add products to pantry'),
              const SizedBox(height: 4),
              Text('${_lineItems.length} product${_lineItems.length == 1 ? '' : 's'} detected',
                  style: GoogleFonts.inter(fontSize: 12, color: AppTheme.hint)),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _openPantryReview,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(AppTheme.rPill),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.kitchen_rounded, color: Colors.white, size: 20),
                      const SizedBox(width: 10),
                      Text('Review & Add to Pantry',
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _confirmBar(BuildContext context) => Container(
        color: AppTheme.surface,
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + MediaQuery.of(context).padding.bottom),
        child: GestureDetector(
          onTap: _confirmAmount,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              borderRadius: BorderRadius.circular(AppTheme.rPill),
              boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 5))],
            ),
            child: Center(
              child: Text(
                'Use ${_selectedAmount!.toStringAsFixed(2)} as expense total â†’',
                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      );

  Future<void> _pick(ImageSource source) async {
    final xFile = await ImagePicker().pickImage(source: source, imageQuality: 95);
    if (xFile == null) return;
    setState(() {
      _image = File(xFile.path);
      _processing = true;
      _amounts = [];
      _lineItems = [];
      _rawText = '';
      _error = null;
      _showRaw = false;
    });
    await _runOcr(xFile.path);
  }

  Future<void> _runOcr(String path) async {
    try {
      final recognizer = TextRecognizer();
      final result = await recognizer.processImage(InputImage.fromFilePath(path));
      await recognizer.close();
      final raw = result.text;
      setState(() {
        _rawText = raw;
        _amounts = _parser.extractAmounts(raw);
        _lineItems = _parser.extractLineItems(raw);
        _processing = false;
      });
    } catch (e) {
      setState(() { _error = 'OCR error: $e'; _processing = false; });
    }
  }

  void _selectAmount(double val) =>
      setState(() => _selectedAmount = _selectedAmount == val ? null : val);

  void _confirmAmount() {
    if (_selectedAmount == null) return;
    Navigator.pop(context, {'amount': _selectedAmount, 'imagePath': _image?.path});
  }

  void _confirmManual() {
    final val = double.tryParse(_manualCtrl.text.trim().replaceAll(',', '.'));
    if (val == null || val <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }
    Navigator.pop(context, {'amount': val, 'imagePath': _image?.path});
  }

  Future<void> _openPantryReview() async {
    final count = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => ReceiptToPantryScreen(items: _lineItems)),
    );
    if (count != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('$count item${count == 1 ? '' : 's'} added to pantry'),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }
}

class _ManualEntryRow extends StatelessWidget {
  final TextEditingController ctrl;
  final VoidCallback onConfirm;
  const _ManualEntryRow({required this.ctrl, required this.onConfirm});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(AppTheme.rInput),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: TextField(
                controller: ctrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.onSurface),
                decoration: InputDecoration(
                  hintText: '0.00',
                  hintStyle: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.hint),
                  filled: false,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: BorderSide.none),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.rInput),
                    borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onConfirm,
            child: Container(
              width: 56, height: 52,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(AppTheme.rInput),
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 22),
            ),
          ),
        ],
      );
}
