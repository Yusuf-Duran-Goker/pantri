# Freezer app

Android app that keeps track of a home freezer and says what to eat first.
The name is not final (working name: Thawly). Pantri, in the folder above, is
a separate app; nothing here depends on it.

Needs Flutter 3.50.4 or newer (`flutter upgrade`).

```bash
cd freezer_app
flutter pub get
flutter test
flutter run
```

## Layout

- `lib/domain`: plain Dart. Days, foods and their best-by times, models.
- `lib/data`: the Drift database and `FreezerRepository`, the only way in.
- `lib/core/providers.dart`: Riverpod providers for the screens.

The list is stored only on the phone.

## Changing a table

1. Raise `schemaVersion` in `lib/data/app_database.dart`.
2. Run `dart run build_runner build`, then `dart run drift_dev make-migrations`.
3. Write the upgrade step with the generated helper. Never drop a table.

`test/upgrade_test.dart` fails when a table changes without these steps.

Best-by times come from the
[FoodSafety.gov chart](https://www.foodsafety.gov/food-safety-charts/cold-food-storage-charts).
To check the clock changes too, run the tests with a US time zone:
`TZ=America/New_York flutter test` (macOS, Linux).
