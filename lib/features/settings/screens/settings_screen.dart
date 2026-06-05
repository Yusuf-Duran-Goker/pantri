import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/settings/currency_settings.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/core/widgets/section_label.dart';
import 'package:pantri/services/notifications/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kNotificationsEnabled = 'notifications_enabled';

final _notificationsEnabledProvider =
    StateNotifierProvider<_NotifNotifier, bool>((ref) => _NotifNotifier());

class _NotifNotifier extends StateNotifier<bool> {
  _NotifNotifier() : super(true) { _load(); }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_kNotificationsEnabled) ?? true;
  }

  Future<void> toggle(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotificationsEnabled, value);
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency     = ref.watch(currencyProvider);
    final notifEnabled = ref.watch(_notificationsEnabledProvider);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        titleSpacing: 20,
        title: const Text(
          'Settings',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.onSurface, letterSpacing: -0.3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: [
          const SectionLabel(title: 'Currency'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(AppTheme.rCard),
              border: Border.all(color: AppTheme.border, width: 0.5),
            ),
            child: Column(
              children: AppCurrency.values.map((c) {
                final selected = c == currency;
                final isLast   = c == AppCurrency.values.last;
                return Column(
                  children: [
                    InkWell(
                      onTap: () => ref.read(currencyProvider.notifier).setCurrency(c),
                      borderRadius: BorderRadius.vertical(
                        top:    c == AppCurrency.values.first ? const Radius.circular(AppTheme.rCard) : Radius.zero,
                        bottom: isLast ? const Radius.circular(AppTheme.rCard) : Radius.zero,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: selected ? AppTheme.primary.withValues(alpha: 0.1) : AppTheme.surface,
                                borderRadius: BorderRadius.circular(AppTheme.rIcon),
                              ),
                              child: Center(
                                child: Text(
                                  c.symbol,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: selected ? AppTheme.primary : AppTheme.onSurfaceVar,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                        color: AppTheme.onSurface,
                                      )),
                                  Text(c.code, style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVar)),
                                ],
                              ),
                            ),
                            Icon(
                              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                              color: selected ? AppTheme.primary : AppTheme.hint,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!isLast)
                      const Divider(height: 1, indent: 68, endIndent: 16, color: AppTheme.border),
                  ],
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 24),

          const SectionLabel(title: 'Notifications'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(AppTheme.rCard),
              border: Border.all(color: AppTheme.border, width: 0.5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: notifEnabled ? AppTheme.primary.withValues(alpha: 0.1) : AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppTheme.rIcon),
                    ),
                    child: Icon(
                      notifEnabled ? Icons.notifications_rounded : Icons.notifications_off_outlined,
                      size: 20,
                      color: notifEnabled ? AppTheme.primary : AppTheme.onSurfaceVar,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Expiry reminders',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.onSurface)),
                        Text('Get notified before food goes bad',
                            style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVar)),
                      ],
                    ),
                  ),
                  Switch(
                    value: notifEnabled,
                    activeThumbColor: AppTheme.primary,
                    activeTrackColor: AppTheme.primary.withValues(alpha: 0.35),
                    onChanged: (v) async {
                      await ref.read(_notificationsEnabledProvider.notifier).toggle(v);
                      if (v) await NotificationService.requestPermissions();
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          const SectionLabel(title: 'About'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(AppTheme.rCard),
              border: Border.all(color: AppTheme.border, width: 0.5),
            ),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.rIcon),
                  ),
                  child: const Icon(Icons.eco_rounded, size: 20, color: AppTheme.primary),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pantri', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.onSurface)),
                      Text('Version 1.0.0', style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVar)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
