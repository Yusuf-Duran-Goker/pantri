# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Companion document

[WORLD.md](WORLD.md) is the canonical, long-form project reference: full file map, every Riverpod provider, DB schema, OCR keyword list, color palette, TODOs. Read it first when you need detail beyond what's here.

## Commands

```bash
flutter pub get                                                # install deps
dart run build_runner build --delete-conflicting-outputs       # regen Drift + Riverpod codegen
dart run build_runner watch --delete-conflicting-outputs       # codegen in watch mode
flutter analyze                                                # lint (flutter_lints)
flutter test                                                   # run all tests
flutter test test/widget_test.dart                             # run a single test file
flutter run                                                    # run on attached device/emulator
flutter build apk --release                                    # release APK
```

**Codegen is mandatory** after editing [lib/data/database/app_database.dart](lib/data/database/app_database.dart) or any file with `riverpod_annotation`. The generated `*.g.dart` files (e.g. [lib/data/database/app_database.g.dart](lib/data/database/app_database.g.dart)) are checked in but become stale silently — re-run `build_runner` before assuming a build failure is logic.

## Architecture

Layered Flutter app, Riverpod-driven, single local SQLite database via Drift. The dependency direction is strict:

```
features/*  ──▶  core/providers  ──▶  data/repositories  ──▶  data/database (Drift)
                                                            └▶ domain/models  (pure value objects)
services/*  (notifications, food_api, auth)  are called directly from features/* screens.
```

- **Single AppDatabase instance** is created once in [lib/core/providers.dart](lib/core/providers.dart) (`appDatabaseProvider`) and disposed with the ProviderScope. Repositories wrap it and map Drift row classes → `domain/models/*` value objects so feature screens never import `drift`.
- **Stream-based UI**: pantry and expense lists are `StreamProvider`s backed by Drift `.watch()` queries — mutations through the repo automatically refresh the UI. Don't add manual `ref.invalidate` calls for CRUD; the stream handles it.
- **Navigation** is a single `GoRouter` built async in [lib/core/router/app_router.dart](lib/core/router/app_router.dart) so `isOnboardingDone()` (reads SharedPreferences) can pick the initial route before first frame. The 4 main tabs live inside a `StatefulShellRoute.indexedStack` (`AppShell`); `/scanner`, `/archived`, `/onboarding` are pushed *outside* the shell.
- **Notifications side-effect**: [features/pantry/screens/pantry_screen.dart](lib/features/pantry/screens/pantry_screen.dart) calls `NotificationService.notifyExpiringItems` on every pantry stream tick, cancelling IDs 0–49 first. If you change pantry list behavior, expect this to fire.

## Non-obvious gotchas

- **Migrations are destructive.** [lib/data/database/app_database.dart](lib/data/database/app_database.dart) `onUpgrade` drops every table and recreates. Bumping `schemaVersion` wipes user data — this is intentional for dev. Switch to real `ALTER TABLE` migrations before shipping.
- **Currency is a SharedPreferences-backed Notifier**, loaded from [lib/core/settings/currency_settings.dart](lib/core/settings/currency_settings.dart). Anywhere money is formatted, read from `currencyProvider` — don't hardcode symbols.
- **Open Food Facts name priority** in [lib/services/food_api/open_food_facts_service.dart](lib/services/food_api/open_food_facts_service.dart): `product_name_tr` → `product_name` → `product_name_en` → `generic_name` → `brands`. TR is first because the app's primary user base is Turkish; preserve this order unless intentionally changing target market.
- **Receipt OCR total extraction** ([lib/features/expenses/screens/receipt_scanner_screen.dart](lib/features/expenses/screens/receipt_scanner_screen.dart)) is keyword-driven (TOTAL/RAZEM/SUMA/TOPLAM/DO ZAPŁATY/GRAND TOTAL...) with a "largest number in last 10 lines" fallback. New locales need keywords added to that list.
- **Android 13+ notifications** require runtime `POST_NOTIFICATIONS` permission — already requested in [lib/main.dart](lib/main.dart) via `NotificationService.requestPermissions()` before `runApp`.
- **Code comments in the codebase are mixed Turkish/English.** Match the surrounding file when adding comments rather than rewriting existing ones.
