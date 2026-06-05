import 'package:flutter/material.dart';

class PageData {
  final IconData icon;
  final String title;
  final String subtitle;
  const PageData({required this.icon, required this.title, required this.subtitle});
}

class OnboardingIconArea extends StatelessWidget {
  final PageData page;
  final int pageIndex;
  final Animation<double> scanAnim;

  const OnboardingIconArea({
    super.key,
    required this.page,
    required this.pageIndex,
    required this.scanAnim,
  });

  @override
  Widget build(BuildContext context) => Center(child: _buildContainer());

  Widget _buildContainer() {
    if (pageIndex == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: SizedBox(
          width: 200,
          height: 200,
          child: ColoredBox(
            color: Colors.white.withValues(alpha: 0.12),
            child: Stack(
              children: [
                const Center(child: Icon(Icons.qr_code_scanner_rounded, size: 80, color: Colors.white)),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white.withValues(alpha: 0.22), width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: scanAnim,
                  builder: (_, __) => Positioned(
                    left: 18,
                    right: 18,
                    top: 18 + 164 * scanAnim.value,
                    height: 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        boxShadow: [BoxShadow(color: Colors.white.withValues(alpha: 0.5), blurRadius: 6, spreadRadius: 1)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: 200,
      height: 200,
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), shape: BoxShape.circle),
      child: Icon(page.icon, size: 80, color: Colors.white),
    );
  }
}
