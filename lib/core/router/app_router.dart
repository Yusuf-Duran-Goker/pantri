import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pantri/core/widgets/floating_nav_bar.dart';
import 'package:pantri/features/pantry/screens/pantry_screen.dart';
import 'package:pantri/features/pantry/screens/archived_items_screen.dart';
import 'package:pantri/features/expenses/screens/expenses_screen.dart';
import 'package:pantri/features/insights/screens/insights_screen.dart';
import 'package:pantri/features/shopping/screens/shopping_screen.dart';
import 'package:pantri/features/scanner/screens/scanner_screen.dart';
import 'package:pantri/features/onboarding/onboarding_screen.dart';
import 'package:pantri/features/settings/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<bool> isOnboardingDone() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('onboarding_done') ?? false;
}

const _navItems = [
  NavItem(icon: Icons.kitchen_outlined,       activeIcon: Icons.kitchen_rounded,        label: 'Pantry'),
  NavItem(icon: Icons.shopping_cart_outlined, activeIcon: Icons.shopping_cart_rounded,  label: 'List'),
  NavItem(icon: Icons.receipt_long_outlined,  activeIcon: Icons.receipt_long_rounded,   label: 'Expenses'),
  NavItem(icon: Icons.bar_chart_outlined,     activeIcon: Icons.bar_chart_rounded,      label: 'Insights'),
  NavItem(icon: Icons.settings_outlined,      activeIcon: Icons.settings_rounded,       label: 'Settings'),
];

Future<GoRouter> buildRouter() async {
  final onboardingDone = await isOnboardingDone();
  return GoRouter(
    initialLocation: onboardingDone ? '/pantry' : '/onboarding',
    routes: [
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/pantry',   builder: (_, __) => const PantryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/shopping', builder: (_, __) => const ShoppingScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/expenses', builder: (_, __) => const ExpensesScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/insights', builder: (_, __) => const InsightsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen())]),
        ],
      ),
      GoRoute(path: '/scanner',  builder: (_, __) => const ScannerScreen()),
      GoRoute(path: '/archived', builder: (_, __) => const ArchivedItemsScreen()),
    ],
  );
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const AppShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF8FAF8),
        body: shell,
        bottomNavigationBar: FloatingNavBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: shell.goBranch,
          items: _navItems,
        ),
      );
}
