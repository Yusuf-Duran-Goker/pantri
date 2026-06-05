import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pantri/core/router/app_router.dart';
import 'package:pantri/core/theme/app_theme.dart';
import 'package:pantri/services/notifications/notification_service.dart';
import 'package:go_router/go_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bildirim servisini baÅŸlat ve izin iste
  await NotificationService.initialize();
  await NotificationService.requestPermissions();

  // Router'Ä± async olarak oluÅŸtur (onboarding kontrolÃ¼)
  final router = await buildRouter();

  runApp(ProviderScope(child: PantriApp(router: router)));
}

class PantriApp extends StatelessWidget {
  final GoRouter router;
  const PantriApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pantri',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
