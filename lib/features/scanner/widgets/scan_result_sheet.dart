import 'package:flutter/material.dart';
import 'package:pantri/core/theme/app_theme.dart';

class ScanResultSheet extends StatelessWidget {
  final String barcode;
  final String? productName;
  const ScanResultSheet({super.key, required this.barcode, this.productName});

  @override
  Widget build(BuildContext context) {
    final found = productName != null && productName!.isNotEmpty;

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.rSheet)),
      ),
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: AppTheme.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Ä°kon
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: found
                  ? AppTheme.primary.withValues(alpha: 0.1)
                  : AppTheme.warning.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              found ? Icons.check_circle_outline_rounded : Icons.help_outline_rounded,
              size: 34,
              color: found ? AppTheme.primary : AppTheme.warning,
            ),
          ),
          const SizedBox(height: 14),

          // BaÅŸlÄ±k
          Text(
            found ? 'Product Found' : 'Product Not Found',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.onSurface),
          ),
          const SizedBox(height: 6),

          // ÃœrÃ¼n adÄ± veya barkod
          if (found)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(AppTheme.rInput),
                border: Border.all(color: AppTheme.border, width: 0.5),
              ),
              child: Text(
                productName!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primary),
              ),
            )
          else
            Text(
              'Barcode: $barcode',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.onSurfaceVar, fontSize: 13),
            ),

          const SizedBox(height: 24),

          // Butonlar
          if (found) ...[
            SheetButton(
              label: 'Add to Pantry',
              icon: Icons.add_circle_outline_rounded,
              primary: true,
              onTap: () => Navigator.pop(context, {'barcode': barcode, 'name': productName!}),
            ),
            const SizedBox(height: 10),
            SheetButton(
              label: 'Edit Details First',
              icon: Icons.edit_outlined,
              primary: false,
              onTap: () => Navigator.pop(context, {'barcode': barcode, 'name': productName!, 'edit': 'true'}),
            ),
          ] else ...[
            SheetButton(
              label: 'Add Manually',
              icon: Icons.add_circle_outline_rounded,
              primary: true,
              onTap: () => Navigator.pop(context, {'barcode': barcode, 'name': ''}),
            ),
          ],

          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Scan Again', style: TextStyle(color: AppTheme.onSurfaceVar, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

class SheetButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  const SheetButton({
    super.key,
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (primary) {
      return FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          minimumSize: const Size(double.infinity, 54),
          backgroundColor: AppTheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rPill)),
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 54),
        foregroundColor: AppTheme.primary,
        side: const BorderSide(color: AppTheme.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.rPill)),
      ),
    );
  }
}
