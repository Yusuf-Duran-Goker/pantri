import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/providers.dart';
import 'package:pantri/core/settings/currency_settings.dart';
import 'package:pantri/domain/models/expense_entry.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/core/widgets/section_label.dart';
import 'package:pantri/features/expenses/screens/receipt_scanner_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final double? prefillAmount;
  final ExpenseEntry? editExpense;

  const AddExpenseScreen({super.key, this.prefillAmount, this.editExpense});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _storeCtrl = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.groceries;
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _receiptImagePath;
  List<String> _storeSuggestions = [];

  bool get _isEdit => widget.editExpense != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final e = widget.editExpense!;
      _amountCtrl.text = e.amount.toStringAsFixed(2);
      _noteCtrl.text = e.note ?? '';
      _storeCtrl.text = e.storeName ?? '';
      _category = e.category;
      _date = e.date;
      _receiptImagePath = e.receiptImagePath;
    } else if (widget.prefillAmount != null) {
      _amountCtrl.text = widget.prefillAmount!.toStringAsFixed(2);
    }
    _loadStoreSuggestions();
  }

  Future<void> _loadStoreSuggestions() async {
    final repo = ref.read(expenseRepositoryProvider);
    final saved = await repo.getDistinctStores();
    if (mounted) setState(() => _storeSuggestions = saved);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _storeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF096447)),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _scanReceipt() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const ReceiptScannerScreen()),
    );
    if (result != null) {
      setState(() {
        if (result['amount'] != null) {
          _amountCtrl.text =
              (result['amount'] as double).toStringAsFixed(2);
        }
        if (result['imagePath'] != null) {
          _receiptImagePath = result['imagePath'] as String;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final amount = double.parse(_amountCtrl.text.replaceAll(',', '.'));
    final repo = ref.read(expenseRepositoryProvider);

    final storeName = _storeCtrl.text.trim().isEmpty
        ? null
        : _storeCtrl.text.trim();

    if (_isEdit) {
      final updated = widget.editExpense!.copyWith(
        amount: amount,
        category: _category,
        date: _date,
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        receiptImagePath: _receiptImagePath,
        storeName: storeName,
      );
      await repo.updateExpense(updated);
    } else {
      final expense = ExpenseEntry.create(
        amount: amount,
        category: _category,
        date: _date,
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        receiptImagePath: _receiptImagePath,
        storeName: storeName,
      );
      await repo.addExpense(expense);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        titleSpacing: 4,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Color(0xFF3F4943)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit ? 'Edit Expense' : 'Add Expense',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF191C1B),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Scan Receipt button
            GestureDetector(
              onTap: _scanReceipt,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.primary,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.document_scanner_outlined,
                      size: 18,
                      color: Color(0xFF096447),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Scan Receipt (OCR)',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Divider
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Divider(color: Color(0xFFE8EBE9), thickness: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'or enter manually',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppTheme.hint,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(color: Color(0xFFE8EBE9), thickness: 1),
                  ),
                ],
              ),
            ),

            // Amount field (large, prominent)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel(title: 'Amount'),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        currency.symbol,
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: TextFormField(
                          controller: _amountCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.onSurface,
                            letterSpacing: -0.5,
                          ),
                          decoration: InputDecoration(
                            hintText: '0.00',
                            hintStyle: GoogleFonts.inter(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.hint,
                              letterSpacing: -0.5,
                            ),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                          ),
                          validator: (v) {
                            final n = double.tryParse(
                              v?.replaceAll(',', '.') ?? '',
                            );
                            if (n == null || n <= 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Category
            SectionLabel(title: 'Category'),
            const SizedBox(height: 10),
            Row(
              children: ExpenseCategory.values.map((cat) {
                final selected = _category == cat;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: cat != ExpenseCategory.values.last ? 8 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _category = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: selected
                              ? _categoryColor(cat)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: _categoryColor(
                                      cat,
                                    ).withValues(alpha: 0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Column(
                          children: [
                            Icon(
                              _categoryIcon(cat),
                              size: 22,
                              color: selected
                                  ? Colors.white
                                  : AppTheme.onSurfaceVar,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _categoryLabel(cat),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: selected
                                    ? Colors.white
                                    : AppTheme.onSurfaceVar,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Date picker
            SectionLabel(title: 'Date'),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.calendar_today_rounded,
                        size: 18,
                        color: Color(0xFF096447),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat.yMMMd().format(_date),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF191C1B),
                            ),
                          ),
                          const Text(
                            'Tap to change',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9AA49E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFFBEC9C1),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Store / Market
            SectionLabel(title: 'Store'),
            const SizedBox(height: 10),
            Autocomplete<String>(
              initialValue: TextEditingValue(text: _storeCtrl.text),
              optionsBuilder: (textEditingValue) {
                final q = textEditingValue.text.toLowerCase();
                if (q.isEmpty) return _kDefaultStores;
                final fromSaved = _storeSuggestions.where(
                  (s) => s.toLowerCase().contains(q),
                );
                final fromDefaults = _kDefaultStores.where(
                  (s) => s.toLowerCase().contains(q),
                );
                return {...fromSaved, ...fromDefaults};
              },
              onSelected: (value) => _storeCtrl.text = value,
              fieldViewBuilder: (ctx, ctrl, focusNode, onSubmitted) {
                // Sync dÄ±ÅŸ controller ile Autocomplete'in iÃ§ controller'Ä±nÄ±
                ctrl.text = _storeCtrl.text;
                ctrl.addListener(() => _storeCtrl.text = ctrl.text);
                return TextFormField(
                  controller: ctrl,
                  focusNode: focusNode,
                  textCapitalization: TextCapitalization.words,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF191C1B),
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g. Migros, BÄ°M, Åok...',
                    prefixIcon: const Icon(
                      Icons.store_outlined,
                      color: Color(0xFF9AA49E),
                      size: 20,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xFF096447),
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                );
              },
              optionsViewBuilder: (ctx, onSelected, options) => Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: options.length,
                      itemBuilder: (_, i) {
                        final option = options.elementAt(i);
                        return ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.store_outlined,
                            size: 18,
                            color: Color(0xFF096447),
                          ),
                          title: Text(
                            option,
                            style: const TextStyle(fontSize: 14),
                          ),
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Note
            SectionLabel(title: 'Note'),
            const SizedBox(height: 10),
            TextFormField(
              controller: _noteCtrl,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF191C1B),
              ),
              decoration: InputDecoration(
                hintText: 'e.g. Weekly grocery run...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFF096447),
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Save button
            GestureDetector(
              onTap: _saving ? null : _save,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 54,
                decoration: BoxDecoration(
                  gradient: _saving
                      ? null
                      : const LinearGradient(
                          colors: [Color(0xFF096447), Color(0xFF0A8A60)],
                        ),
                  color: _saving ? AppTheme.hint : null,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: _saving
                      ? []
                      : [
                          BoxShadow(
                            color: const Color(
                              0xFF096447,
                            ).withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                ),
                child: Center(
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEdit ? 'Update Expense' : 'Save Expense',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryColor(ExpenseCategory c) {
    switch (c) {
      case ExpenseCategory.groceries:
        return AppTheme.primary;
      case ExpenseCategory.household:
        return const Color(0xFF1565C0);
      case ExpenseCategory.other:
        return AppTheme.onSurfaceVar;
    }
  }

  IconData _categoryIcon(ExpenseCategory c) {
    switch (c) {
      case ExpenseCategory.groceries:
        return Icons.shopping_cart_outlined;
      case ExpenseCategory.household:
        return Icons.home_outlined;
      case ExpenseCategory.other:
        return Icons.more_horiz_rounded;
    }
  }

  String _categoryLabel(ExpenseCategory c) {
    switch (c) {
      case ExpenseCategory.groceries:
        return 'Groceries';
      case ExpenseCategory.household:
        return 'Household';
      case ExpenseCategory.other:
        return 'Other';
    }
  }
}

// YaygÄ±n TÃ¼rk marketleri â€” autocomplete Ã¶nerisi
const _kDefaultStores = [
  'Migros', 'BÄ°M', 'Åok', 'A101', 'CarrefourSA', 'Metro',
  'Teknosa', 'MediaMarkt', 'Ä°kea', 'Getir', 'Trendyol', 'Hepsiburada',
  'Gratis', 'Watsons', 'KoÃ§taÅŸ', 'Bauhaus',
];

