import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pantri/domain/models/pantry_item.dart';

/// Yerel bildirim servisi.
/// Son kullanma tarihi yaklaÅŸan veya geÃ§miÅŸ Ã¼rÃ¼nler iÃ§in bildirim gÃ¶sterir.
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  // Android bildirim kanalÄ±
  static const _expiryChannelId = 'expiry_alerts';
  static const _expiryChannelName = 'Expiry Alerts';
  static const _expiryChannelDesc =
      'Alerts for items that are expiring soon or have expired';

  // â”€â”€ BaÅŸlatma â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false, // Ä°zin ayrÄ±ca isteniyor
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    _initialized = true;
  }

  // â”€â”€ Ä°zin isteme â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static Future<void> requestPermissions() async {
    // Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    // iOS
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  // â”€â”€ Son kullanma bildirimleri â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  /// Pantry listesinden sÃ¼resi geÃ§miÅŸ veya yaklaÅŸan Ã¼rÃ¼nleri bildirir.
  /// Her uygulama aÃ§Ä±lÄ±ÅŸÄ±nda Ã§aÄŸrÄ±lÄ±r.
  static Future<void> notifyExpiringItems(List<PantryItem> items) async {
    if (!_initialized) await initialize();

    // Ã–nceki tÃ¼m expiry bildirimlerini temizle (0â€“99 arasÄ± id'ler)
    for (int i = 0; i < 50; i++) {
      await _plugin.cancel(i);
    }

    final problematic = items
        .where((item) => item.isExpired || item.expiresSoon)
        .toList();

    if (problematic.isEmpty) return;

    for (int i = 0; i < problematic.length; i++) {
      final item = problematic[i];
      final String title;
      final String body;

      if (item.isExpired) {
        title = 'âš ï¸ Expired: ${item.name}';
        body =
            '${item.name} has expired. Consider removing it from your pantry.';
      } else {
        final days = item.daysUntilExpiry!;
        title = 'â° Expiring Soon: ${item.name}';
        body = days == 0
            ? '${item.name} expires TODAY!'
            : '${item.name} expires in $days day${days == 1 ? '' : 's'}.';
      }

      await _plugin.show(
        i,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _expiryChannelId,
            _expiryChannelName,
            channelDescription: _expiryChannelDesc,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    }
  }

  /// TÃ¼m bildirimleri iptal eder.
  static Future<void> cancelAll() => _plugin.cancelAll();
}
