import 'package:flutter/material.dart';
import 'package:pantri/core/theme/app_theme.dart';

class StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool active;

  const StepperButton({super.key, required this.icon, this.onTap, this.active = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48, height: 48,
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: enabled
              ? (active ? AppTheme.primary : AppTheme.surface)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: enabled ? (active ? AppTheme.primary : AppTheme.border) : AppTheme.border,
            width: 0.5,
          ),
        ),
        child: Icon(
          icon,
          size: 22,
          color: enabled
              ? (active ? Colors.white : AppTheme.onSurface)
              : AppTheme.hint,
        ),
      ),
    );
  }
}

class LabelPickerSheet extends StatefulWidget {
  final List<String> candidates;
  const LabelPickerSheet({super.key, required this.candidates});

  @override
  State<LabelPickerSheet> createState() => _LabelPickerSheetState();
}

class _LabelPickerSheetState extends State<LabelPickerSheet> {
  late final TextEditingController _ctrl;
  late String _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.candidates.first;
    _ctrl = TextEditingController(text: _selected);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.rSheet)),
        ),
        padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Product Name Detected',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.onSurface)),
            const SizedBox(height: 4),
            const Text('Select or edit the product name',
                style: TextStyle(fontSize: 13, color: AppTheme.onSurfaceVar)),
            const SizedBox(height: 16),
            ...widget.candidates.map(
              (c) => GestureDetector(
                onTap: () => setState(() { _selected = c; _ctrl.text = c; }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: _selected == c ? AppTheme.primary.withValues(alpha: 0.08) : AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppTheme.rInput),
                    border: Border.all(
                      color: _selected == c ? AppTheme.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          c,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: _selected == c ? FontWeight.w600 : FontWeight.w400,
                            color: _selected == c ? AppTheme.primary : AppTheme.onSurface,
                          ),
                        ),
                      ),
                      if (_selected == c) const Icon(Icons.check_rounded, size: 18, color: AppTheme.primary),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _ctrl,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 14, color: AppTheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Or type a custom name...',
                filled: true,
                fillColor: AppTheme.surface,
                prefixIcon: const Icon(Icons.edit_rounded, size: 18, color: AppTheme.hint),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.rInput), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.rInput),
                  borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              onChanged: (v) => setState(() => _selected = v),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final name = _ctrl.text.trim();
                if (name.isNotEmpty) Navigator.pop(context, name);
              },
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 54),
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rPill)),
              ),
              child: const Text('Use This Name', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}
