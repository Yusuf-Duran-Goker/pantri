import 'package:flutter/material.dart';
import 'package:pantri/services/receipt/receipt_parser.dart';
import 'package:google_fonts/google_fonts.dart';

class SourceBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const SourceBtn({super.key, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: const Color(0xFF096447)),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF191C1B),
                ),
              ),
            ],
          ),
        ),
      );
}

class AmountTile extends StatelessWidget {
  final ParsedAmount item;
  final VoidCallback onTap;
  final bool selected;
  const AmountTile({super.key, required this.item, required this.onTap, required this.selected});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFF096447).withValues(alpha: 0.10)
                : item.isKeyword
                    ? const Color(0xFF096447).withValues(alpha: 0.04)
                    : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? const Color(0xFF096447)
                  : item.isKeyword
                      ? const Color(0xFF096447).withValues(alpha: 0.2)
                      : Colors.transparent,
              width: selected ? 1.5 : 1,
            ),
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
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : item.isKeyword
                        ? Icons.check_circle_outline_rounded
                        : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: selected || item.isKeyword
                    ? const Color(0xFF096447)
                    : const Color(0xFFBEC9C1),
              ),
              const SizedBox(width: 12),
              Text(
                item.value.toStringAsFixed(2),
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF191C1B),
                  letterSpacing: -0.3,
                ),
              ),
              const Spacer(),
              if (item.isKeyword && !selected)
                _Badge(label: 'TOTAL', filled: false),
              if (selected)
                _Badge(label: 'SELECTED', filled: true),
              const SizedBox(width: 8),
              Icon(
                selected ? Icons.check_rounded : Icons.chevron_right_rounded,
                color: selected
                    ? const Color(0xFF096447)
                    : const Color(0xFFBEC9C1),
              ),
            ],
          ),
        ),
      );
}

class _Badge extends StatelessWidget {
  final String label;
  final bool filled;
  const _Badge({required this.label, required this.filled});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: filled
              ? const Color(0xFF096447)
              : const Color(0xFF096447).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: filled ? Colors.white : const Color(0xFF096447),
            letterSpacing: 0.5,
          ),
        ),
      );
}

class InfoBox extends StatelessWidget {
  final Color color;
  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;

  const InfoBox({
    super.key,
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: TextStyle(fontSize: 13, color: textColor)),
            ),
          ],
        ),
      );
}
