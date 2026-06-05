import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/settings/currency_settings.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/features/onboarding/widgets/onboarding_icon_area.dart';
import 'package:pantri/services/notifications/notification_service.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kOnboardingDone      = 'onboarding_done';
const _kNotificationsEnabled = 'notifications_enabled';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final _pageController = PageController();
  int _currentPage = 0;

  late AnimationController _scanCtrl;
  late Animation<double> _scanAnim;

  AppCurrency _selectedCurrency = AppCurrency.try_;
  bool _notifEnabled = true;

  static const _pages = [
    PageData(
      icon: Icons.kitchen_rounded,
      title: 'Know what\'s\nin your\nkitchen.',
      subtitle: 'Track expiry dates and get notified before food goes bad.',
    ),
    PageData(
      icon: Icons.qr_code_scanner_rounded,
      title: 'Scan & add\nin seconds.',
      subtitle: 'Scan barcodes or receipts to add items.\nProduct not found? Just type the name.',
    ),
    PageData(
      icon: Icons.receipt_long_rounded,
      title: 'See where\nyour money\ngoes.',
      subtitle: 'Monthly spending insights with category breakdowns.',
    ),
    PageData(
      icon: Icons.tune_rounded,
      title: 'Quick\nsetup.',
      subtitle: '',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _scanAnim = CurvedAnimation(parent: _scanCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(currencyProvider.notifier).setCurrency(_selectedCurrency);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotificationsEnabled, _notifEnabled);
    await prefs.setBool(_kOnboardingDone, true);
    if (_notifEnabled) await NotificationService.requestPermissions();
    if (mounted) context.go('/pantry');
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _back() => _pageController.previousPage(
    duration: const Duration(milliseconds: 400),
    curve: Curves.easeInOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final page     = _pages[_currentPage];
    final isFirst  = _currentPage == 0;
    final isLast   = _currentPage == _pages.length - 1;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // â”€â”€ Top bar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                height: 64,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(_pages.length, (i) {
                        final active = i == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.only(right: 6),
                          height: 6,
                          width: active ? 24 : 6,
                          decoration: BoxDecoration(
                            color: active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),
                    if (!isLast)
                      GestureDetector(
                        onTap: _finish,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                          child: Text(
                            'Skip',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.65),
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // â”€â”€ Ä°Ã§erik (PageView) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) {
                  if (i == 3) {
                    return _SetupContent(
                      selectedCurrency: _selectedCurrency,
                      notifEnabled: _notifEnabled,
                      onCurrencyChanged: (c) => setState(() => _selectedCurrency = c),
                      onNotifChanged:   (v) => setState(() => _notifEnabled = v),
                    );
                  }
                  return OnboardingIconArea(
                    page: _pages[i],
                    pageIndex: i,
                    scanAnim: _scanAnim,
                  );
                },
              ),
            ),

            // â”€â”€ BaÅŸlÄ±k + butonlar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
            Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 36 + bottomPad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.08),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                        child: child,
                      ),
                    ),
                    child: Text(
                      page.title,
                      key: ValueKey(page.title),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.05,
                        letterSpacing: -1.5,
                      ),
                    ),
                  ),

                  if (page.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Text(
                        page.subtitle,
                        key: ValueKey(page.subtitle),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.65),
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  Row(
                    children: [
                      if (!isFirst) ...[
                        GestureDetector(
                          onTap: _back,
                          child: Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: GestureDetector(
                          onTap: _next,
                          child: Container(
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppTheme.rPill),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                isLast ? 'Get Started' : 'Continue',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// â”€â”€ Sayfa 4: HÄ±zlÄ± kurulum â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _SetupContent extends StatelessWidget {
  final AppCurrency selectedCurrency;
  final bool notifEnabled;
  final ValueChanged<AppCurrency> onCurrencyChanged;
  final ValueChanged<bool> onNotifChanged;

  const _SetupContent({
    required this.selectedCurrency,
    required this.notifEnabled,
    required this.onCurrencyChanged,
    required this.onNotifChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CURRENCY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Colors.white.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: AppCurrency.values.map((c) {
              final selected = c == selectedCurrency;
              final isLast  = c == AppCurrency.values.last;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: isLast ? 0 : 10),
                  child: GestureDetector(
                    onTap: () => onCurrencyChanged(c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: selected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppTheme.rInput),
                      ),
                      child: Column(
                        children: [
                          Text(
                            c.symbol,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: selected ? AppTheme.primary : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            c.code,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selected ? AppTheme.primaryMid : Colors.white.withValues(alpha: 0.7),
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

          const SizedBox(height: 28),

          Text(
            'NOTIFICATIONS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Colors.white.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppTheme.rInput),
            ),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppTheme.rIcon),
                  ),
                  child: Icon(
                    notifEnabled ? Icons.notifications_rounded : Icons.notifications_off_outlined,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Expiry reminders',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                      Text('Get notified before food goes bad',
                          style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.65))),
                    ],
                  ),
                ),
                Switch(
                  value: notifEnabled,
                  activeThumbColor: AppTheme.primary,
                  activeTrackColor: Colors.white,
                  inactiveThumbColor: Colors.white.withValues(alpha: 0.5),
                  inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                  onChanged: onNotifChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
