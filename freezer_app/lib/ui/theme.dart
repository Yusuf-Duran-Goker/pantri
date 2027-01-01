import 'package:material_ui/material_ui.dart';

/// The app's colors. Night is the only text color; it is readable on all of
/// the others.
abstract final class Palette {
  /// The penguin's stage, and whatever is selected.
  static const sun = Color(0xFFFFC21A);
  static const night = Color(0xFF22124F);

  /// The one main button of a screen, the beak and the feet.
  static const coral = Color(0xFFF0512D);
  static const white = Color(0xFFFFFFFF);

  /// Quick-add tiles.
  static const lemon = Color(0xFFFFF0C2);

  /// Secondary buttons and food that can wait.
  static const lilac = Color(0xFFE7E0FB);
  static const thisWeek = Color(0xFFFF9A7E);
  static const thisMonth = Color(0xFFFFD55E);

  /// How soon a food should be eaten.
  static Color urgency(int daysLeft) => switch (daysLeft) {
    < 8 => thisWeek,
    < 32 => thisMonth,
    _ => lilac,
  };
}

abstract final class TextStyles {
  static const title = TextStyle(
    fontFamily: 'Grandstander',
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation.weight(800)],
    fontSize: 34,
    height: 1.06,
    letterSpacing: -0.34,
  );
  static final sheetTitle = title.copyWith(fontSize: 28, letterSpacing: 0);
  static final listTitle = title.copyWith(
    fontSize: 21,
    height: 1.2,
    letterSpacing: 0,
  );

  static const body = TextStyle(
    fontFamily: 'Figtree',
    fontVariations: [FontVariation.weight(400)],
    fontSize: 16,
    height: 1.35,
  );
  static final note = body.copyWith(fontSize: 15);
  static final small = body.copyWith(fontSize: 13);
  static final button = bold(body);
  static final itemName = bold(body.copyWith(fontSize: 17, height: 1.25));

  static TextStyle bold(TextStyle style) => style.copyWith(
    fontWeight: FontWeight.w700,
    fontVariations: const [FontVariation.weight(700)],
  );
}

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Palette.sun,
    primary: Palette.night,
    onPrimary: Palette.white,
    surface: Palette.white,
    onSurface: Palette.night,
  ),
  scaffoldBackgroundColor: Palette.white,
  textTheme: TextTheme(bodyMedium: TextStyles.body)
      .apply(bodyColor: Palette.night, displayColor: Palette.night),
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: Palette.night,
    selectionColor: Palette.sun,
    selectionHandleColor: Palette.night,
  ),
  inputDecorationTheme: InputDecorationThemeData(
    hintStyle: TextStyles.body.copyWith(
      color: Palette.night.withValues(alpha: 0.72),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    enabledBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: Palette.night, width: 2),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: Palette.night, width: 3),
    ),
  ),
);

/// The rounded top of a white panel over a colored background.
const panelShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
);

const quick = Duration(milliseconds: 240);
const easeOut = Cubic(.2, .8, .2, 1);
