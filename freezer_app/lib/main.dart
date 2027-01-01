import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/core/providers.dart';
import 'package:freezer_app/features/home_screen.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Figtree', 'Grandstander']) {
      final text = await rootBundle.loadString('assets/fonts/$font-OFL.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
  final preferences = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: SettingsNotifier.keys,
    ),
  );
  runApp(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(preferences)],
      child: const FreezerApp(),
    ),
  );
}

class FreezerApp extends ConsumerWidget {
  const FreezerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderSyncProvider);
    return MaterialApp(
      title: 'Freezer',
      theme: appTheme,
      debugShowCheckedModeBanner: false,
      // Every screen has a light top, so the clock and battery are dark.
      builder: (context, child) => AnnotatedRegion(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: child!,
      ),
      home: const HomeScreen(),
    );
  }
}
