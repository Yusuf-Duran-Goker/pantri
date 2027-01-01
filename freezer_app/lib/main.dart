import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/features/home_screen.dart';
import 'package:freezer_app/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Figtree', 'Grandstander']) {
      final text = await rootBundle.loadString('assets/fonts/$font-OFL.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
  runApp(const ProviderScope(child: FreezerApp()));
}

class FreezerApp extends StatelessWidget {
  const FreezerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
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
