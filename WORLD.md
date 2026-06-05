# Pantri — Project World Document
> Canonical reference for Claude Code and developers. Last updated: May 2026.

---

## What Is This App?

**Pantri** is a Flutter mobile app that helps users:
1. Track food in their fridge / freezer / pantry with expiry dates and barcode scanning
2. Maintain a shopping list
3. Log grocery/household expenses and scan receipts with OCR
4. View monthly spending insights with category breakdowns

Previously named **FridgePilot**. Rebranded to **Pantri** in May 2026.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart 3.x), Material 3 |
| State management | Riverpod (flutter_riverpod + riverpod_annotation) |
| Navigation | GoRouter |
| Local DB | Drift (SQLite ORM) — `drift`, `drift_flutter` |
| Barcode scanning | mobile_scanner |
| OCR (receipts + labels) | google_mlkit_text_recognition + image_picker |
| Notifications | flutter_local_notifications |
| Charts | fl_chart |
| Fonts | google_fonts (Inter body, Plus Jakarta Sans onboarding titles) |
| Food API | Open Food Facts (free, no API key) |
| Preferences | shared_preferences |
| HTTP | http package |
| Cloud sync (reserved) | supabase_flutter (installed, not yet wired up) |

---

## Project Structure

```
lib/
├── main.dart                              # App entry, NotificationService init, ProviderScope
├── core/
│   ├── providers.dart                     # AppDatabase, PantryRepository, ExpenseRepository, ShoppingRepository
│   ├── router/
│   │   └── app_router.dart               # GoRouter, AppShell (5-tab nav), NavItem, FloatingNavBar
│   ├── theme/
│   │   └── app_theme.dart                # Material 3 ThemeData + all color constants + border-radius constants
│   ├── settings/
│   │   └── currency_settings.dart        # AppCurrency enum, CurrencyNotifier, currencyProvider
│   └── widgets/
│       ├── section_label.dart            # SectionLabel — shared 11px uppercase label (all screens)
│       └── floating_nav_bar.dart         # FloatingNavBar + NavItem
│
├── data/
│   ├── database/
│   │   ├── app_database.dart             # Drift DB — schema v4, 3 tables + proper migrations
│   │   └── app_database.g.dart           # Generated — do NOT edit manually
│   └── repositories/
│       ├── pantry_repository.dart        # CRUD + archive/restore/watchArchived
│       ├── expense_repository.dart       # CRUD + getMonthlySummary + getMonthlyStoreSummary
│       └── shopping_repository.dart      # CRUD + toggle + deleteChecked + addExpiringItems
│
├── domain/
│   └── models/
│       ├── pantry_item.dart              # PantryItem, ItemLocation, isExpired/expiresSoon/daysUntilExpiry
│       ├── expense_entry.dart            # ExpenseEntry, ExpenseCategory
│       └── shopping_item.dart            # ShoppingItem
│
├── features/
│   ├── onboarding/
│   │   ├── onboarding_screen.dart        # 4-page carousel — page 4 has currency + notification setup
│   │   └── widgets/
│   │       └── onboarding_icon_area.dart # OnboardingIconArea (page 0/2/3: circle; page 1: scanner anim)
│   │                                     # PageData {icon, title, subtitle}
│   │
│   ├── pantry/
│   │   ├── screens/
│   │   │   ├── pantry_screen.dart        # Green header, search+filter in header, stream-driven list
│   │   │   ├── add_item_screen.dart      # Add/Edit — name, qty, location, expiry, barcode, label OCR
│   │   │   └── archived_items_screen.dart
│   │   └── widgets/
│   │       ├── pantry_item_card.dart     # Card — location icon, expiry badge, popup menu
│   │       ├── stat_chip.dart            # StatChip {label, color, bg}
│   │       ├── add_item_widgets.dart     # StepperButton, LabelPickerSheet
│   │       └── archived_item_tile.dart   # ConsumerWidget — restore/delete menu
│   │
│   ├── scanner/
│   │   ├── screens/
│   │   │   └── scanner_screen.dart       # Full-screen barcode scanner, Open Food Facts lookup
│   │   └── widgets/
│   │       └── scan_result_sheet.dart    # ScanResultSheet + SheetButton (bottom sheet, pill buttons)
│   │
│   ├── shopping/
│   │   ├── screens/
│   │   │   └── shopping_screen.dart      # Shopping list — add, check off, clear done, expiring banner
│   │   └── widgets/
│   │       └── shopping_item_tile.dart   # ShoppingItemTile + ShoppingEmptyState
│   │
│   ├── expenses/
│   │   ├── screens/
│   │   │   ├── expenses_screen.dart           # Green header + monthly total + store chips + expense list
│   │   │   ├── add_expense_screen.dart        # Add/Edit — amount, category, date, store, note, OCR scan
│   │   │   ├── receipt_scanner_screen.dart    # OCR flow — camera/gallery → ML Kit → amount + line items
│   │   │   ├── receipt_to_pantry_screen.dart  # Parsed receipt items → pantry bulk add (review + edit)
│   │   │   └── store_expenses_screen.dart     # Per-store expense history — green header with total
│   │   └── widgets/
│   │       ├── expense_list_tile.dart         # Expense card — category icon, store, amount, menu
│   │       ├── store_card.dart                # StoreCard — white/transparent on green header
│   │       ├── receipt_scanner_widgets.dart   # SourceBtn, AmountTile, InfoBox
│   │       └── pantry_review_widgets.dart     # ReviewItem, LegendDot, PantryReviewItemRow
│   │
│   ├── insights/
│   │   ├── screens/
│   │   │   └── insights_screen.dart           # Month picker, total card (gradient), PieChart, breakdown
│   │   └── widgets/
│   │       └── category_breakdown_row.dart    # CategoryBreakdownRow — icon, name, progress bar, amount
│   │
│   └── settings/
│       └── screens/
│           └── settings_screen.dart           # Currency picker (radio), notification toggle, about
│
└── services/
    ├── notifications/
    │   └── notification_service.dart     # flutter_local_notifications — init, request, notifyExpiring
    ├── food_api/
    │   └── open_food_facts_service.dart  # HTTP singleton — v2 API, TR-first name priority
    ├── receipt/
    │   └── receipt_parser.dart          # ReceiptParser — ParsedAmount, ParsedLineItem, extractAmounts/LineItems
    └── auth/                            # (reserved — Supabase not yet implemented)
```

---

## Navigation

5-tab `NavigationBar` inside `AppShell` (GoRouter `StatefulShellRoute`):

| Tab | Route | Screen |
|---|---|---|
| 1 | `/pantry` | Pantry |
| 2 | `/shopping` | Shopping List |
| 3 | `/expenses` | Expenses |
| 4 | `/insights` | Insights |
| 5 | `/settings` | Settings |

Push routes (no bottom nav):
- `/onboarding` — first launch only
- `/scanner` — barcode scanner
- `/archived` — used/archived items

`AddItemScreen`, `AddExpenseScreen`, `ReceiptScannerScreen`, `StoreExpensesScreen` pushed via `Navigator.push` (not GoRouter).

---

## Database Schema (Drift, SQLite — v4)

### `pantry_items`
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | UUID v4 |
| name | TEXT | |
| expiryDate | DATETIME | Nullable |
| location | TEXT | `fridge` / `freezer` / `pantry` |
| quantity | INT | ≥ 1 |
| createdAt | DATETIME | |
| isArchived | BOOL | Default false — "mark as used" |
| barcode | TEXT | Nullable |

### `expense_entries`
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | UUID v4 |
| date | DATETIME | |
| amount | REAL | |
| category | TEXT | `groceries` / `household` / `other` |
| note | TEXT | Nullable |
| receiptImagePath | TEXT | Nullable |
| storeName | TEXT | Nullable |

### `shopping_items`
| Column | Type | Notes |
|---|---|---|
| id | TEXT PK | UUID v4 |
| name | TEXT | |
| quantity | INT | Default 1 |
| isChecked | BOOL | Default false |
| addedAt | DATETIME | |
| note | TEXT | Nullable |

### Migration history (proper ALTER TABLE — no data loss)
| Version | Change |
|---|---|
| v1 → v2 | `barcode` column added to `pantry_items` |
| v2 → v3 | `store_name` column added to `expense_entries` |
| v3 → v4 | `shopping_items` table created |

---

## Key Providers (Riverpod)

| Provider | Type | Location |
|---|---|---|
| `databaseProvider` | `Provider<AppDatabase>` | `core/providers.dart` |
| `pantryRepositoryProvider` | `Provider<PantryRepository>` | `core/providers.dart` |
| `expenseRepositoryProvider` | `Provider<ExpenseRepository>` | `core/providers.dart` |
| `shoppingRepositoryProvider` | `Provider<ShoppingRepository>` | `core/providers.dart` |
| `currencyProvider` | `NotifierProvider<CurrencyNotifier, AppCurrency>` | `core/settings/currency_settings.dart` |
| `pantryItemsProvider` | `StreamProvider<List<PantryItem>>` | `pantry/screens/pantry_screen.dart` |
| `expensesProvider` | `StreamProvider<List<ExpenseEntry>>` | `expenses/screens/expenses_screen.dart` |
| `_selectedMonthProvider` | `StateProvider<DateTime>` | `insights/screens/insights_screen.dart` |
| `_monthlySummaryProvider` | `FutureProvider.family` | `insights/screens/insights_screen.dart` |

---

## Design System — AppTheme

### Colors (`lib/core/theme/app_theme.dart`)

| Constant | Hex | Usage |
|---|---|---|
| `primary` | `#386641` | Buttons, colored headers, icons, active states |
| `primaryMid` | `#4A7C59` | Gradient end, secondary green |
| `primaryDark` | `#2C5934` | Dark variant |
| `surface` | `#F7F4EF` | Scaffold/AppBar background (warm beige) |
| `cardBg` | `#FFFCF7` | Card background (warm white) |
| `onSurface` | `#2C2218` | Primary text |
| `onSurfaceVar` | `#6B5D50` | Secondary text, section labels |
| `hint` | `#A89B8C` | Placeholder text, muted icons |
| `border` | `#E8DDD0` | Card border (0.5px), dividers |
| `warning` | `#BC6C25` | Expiry warning color |
| `warningLight` | `#DDA15E` | Warning light variant |
| `warningBg` | `#FFF3E0` | Warning background |
| `error` | `#B71C1C` | Error text |
| `errorBg` | `#FFEBEE` | Error background |
| `fridgeBlue` | `#1565C0` | Fridge location color |
| `freezerTeal` | `#0097A7` | Freezer location color |
| `pantryBrown` | `#795548` | Pantry location color |

### Border Radius

| Constant | px | Usage |
|---|---|---|
| `rBadge` | 4 | Expiry badge |
| `rIcon` | 10 | Icon container box |
| `rInput` | 14 | Input fields, small cards |
| `rCard` | 18 | Main content cards |
| `rSheet` | 24 | Bottom sheets |
| `rPill` | 100 | Primary buttons (pill shape) |

### Card Rule
All cards: `bg=cardBg`, `border=0.5px border`, `radius=rCard(18)`, no shadow.

### Primary Button Rule
Height 54px, `bg=primary`, `radius=rPill(100)`, white text, optional shadow.

### Header Rule
- **Colored header (`#386641`)**: Pantry, Expenses, StoreExpenses
- **Plain AppBar (`#F7F4EF`)**: AddItem, AddExpense, ReceiptScanner, Settings, Insights, Shopping, ArchivedItems
- **No AppBar**: Onboarding, ScanResultSheet (bottom sheet)

### Section Label
11px, w700, `letterSpacing=0.5`, `color=onSurfaceVar (#6B5D50)`.

---

## Widget Architecture (OOP / Single Responsibility)

Screens contain **only state + navigation**. All reusable UI is in `widgets/` folders.

| Widget | File | Role |
|---|---|---|
| `SectionLabel` | `core/widgets/section_label.dart` | Shared uppercase section header |
| `FloatingNavBar` + `NavItem` | `core/widgets/floating_nav_bar.dart` | Bottom nav |
| `StatChip` | `pantry/widgets/stat_chip.dart` | Colored pill badge |
| `StepperButton` | `pantry/widgets/add_item_widgets.dart` | Quantity +/- button |
| `LabelPickerSheet` | `pantry/widgets/add_item_widgets.dart` | OCR label picker bottom sheet |
| `ArchivedItemTile` | `pantry/widgets/archived_item_tile.dart` | ConsumerWidget — restore/delete |
| `ScanResultSheet` + `SheetButton` | `scanner/widgets/scan_result_sheet.dart` | Post-scan bottom sheet |
| `ShoppingItemTile` + `ShoppingEmptyState` | `shopping/widgets/shopping_item_tile.dart` | Shopping list items |
| `StoreCard` | `expenses/widgets/store_card.dart` | Store filter chip (designed for green header) |
| `SourceBtn`, `AmountTile`, `InfoBox` | `expenses/widgets/receipt_scanner_widgets.dart` | OCR scanner UI |
| `ReviewItem`, `PantryReviewItemRow`, `LegendDot` | `expenses/widgets/pantry_review_widgets.dart` | Receipt→Pantry review |
| `CategoryBreakdownRow` | `insights/widgets/category_breakdown_row.dart` | Insights category row |
| `OnboardingIconArea` + `PageData` | `onboarding/widgets/onboarding_icon_area.dart` | Per-page icon area |

---

## Onboarding (4 pages)

| Page | Title | Content |
|---|---|---|
| 1 | "Know what's in your kitchen." | Expiry tracking — circle icon |
| 2 | "Scan & add in seconds." | Barcode + receipt — scanner animation |
| 3 | "See where your money goes." | Spending insights — circle icon |
| 4 | "Quick setup." | Currency picker (4 cards) + Notification toggle |

Page 4 saves `currencyProvider` and `notifications_enabled` to SharedPreferences before navigating to `/pantry`. Skip button available on pages 1–3, saves with defaults (TRY, notifications on).

---

## Receipt Pipeline

```
Camera / Gallery (ImagePicker)
       ↓
ML Kit OCR (google_mlkit_text_recognition)
       ↓
ReceiptParser  (services/receipt/receipt_parser.dart)
  ├── extractAmounts()   → List<ParsedAmount>   {value, isKeyword}
  └── extractLineItems() → List<ParsedLineItem>  {name, price?, location}
       ↓
receipt_scanner_screen.dart   ← user taps amount to select total
  └── "Review & Add to Pantry" button
       ↓
receipt_to_pantry_screen.dart  ← review, edit names, toggle location
       ↓
PantryRepository.addItem() × N
```

**OCR total keywords**: TOTAL, TOPLAM, SUMA, RAZEM, DO ZAPŁATY, GRAND TOTAL. Add new locales in `receipt_parser.dart`.

---

## Open Food Facts API

- Endpoint: `https://world.openfoodfacts.org/api/v2/product/{barcode}?fields=...`
- No API key required
- Name priority: `product_name_tr` → `product_name` → `product_name_en` → `generic_name` → `brands`
- TR is first — primary user base is Turkish. Do NOT reorder without considering this.
- Timeout: 10 seconds

---

## Notifications

- `notifyExpiringItems(items)` cancels IDs 0–49, fires one notification per expired/expiring item
- Called on every pantry stream tick in `PantryScreen`
- Toggle persisted: SharedPreferences key `notifications_enabled`
- Set during onboarding (page 4) AND in Settings screen
- Android 13+: `POST_NOTIFICATIONS` permission requested at app startup in `main.dart`

---

## Currency

`AppCurrency`: `usd ($)` · `eur (€)` · `pln (zł)` · `try_ (₺)`

- Persisted: SharedPreferences key `selected_currency` (by `.code` string)
- Set during onboarding (page 4) AND in Settings screen
- Read in: ExpensesScreen, ExpenseListTile, InsightsScreen, AddExpenseScreen, StoreExpensesScreen
- Default in onboarding: `AppCurrency.try_`

---

## App Identity

| Field | Value |
|---|---|
| App name | Pantri |
| Package | com.example.fridge_pilot |
| Version | 1.0.0+1 |
| Android label | Pantri (AndroidManifest.xml) |
| Splash color | #386641 |
| Adaptive icon bg | #386641 |

---

## Pending / TODO

### Before Play Store
- [ ] Android signing config (`android/app/build.gradle.kts` + `key.jks`)
- [ ] iOS `Info.plist` camera + notification permission description strings
- [ ] Privacy Policy URL (required by Google Play — camera + notifications)
- [ ] Package name change: `com.example.fridge_pilot` → `com.pantri.app` (or similar)
- [ ] Supabase cloud sync (`services/auth/` — reserved, not yet implemented)

### Nice to Have
- [ ] Recurring expense templates
- [ ] Export expenses to CSV
- [ ] Barcode → auto-add without confirmation step
- [ ] Onboarding tip for barcode not found already added in page 2 subtitle

---

## Running the App

```bash
# Dependencies
flutter pub get

# Code generation (Drift + Riverpod)
dart run build_runner build --delete-conflicting-outputs

# App icon + splash regeneration (after color/asset changes)
dart run flutter_launcher_icons
dart run flutter_native_splash:create

# Run on device
flutter run

# Release APK
flutter build apk --release
```

> **Critical:** After editing `app_database.dart`, always re-run `build_runner build`.
> After editing `flutter_launcher_icons.yaml` or `flutter_native_splash.yaml`, re-run the respective generate command AND rebuild APK.

---

## Architecture Rules (do NOT break)

- **Single AppDatabase instance** — created once in `core/providers.dart`, shared via Riverpod. Never `AppDatabase()` directly in features.
- **Stream-based UI** — Drift `.watch()` auto-refreshes UI on mutation. Do NOT add `ref.invalidate` calls for CRUD.
- **Dependency direction**: `features/*` → `core/providers` → `data/repositories` → `data/database`
- **No Drift in features** — screens import domain models only, never Drift row classes.
- **No hardcoded colors** — use `AppTheme.*` constants everywhere. Never `Color(0xFFxxx)` in feature code.
- **Migrations are non-destructive** — use `ALTER TABLE` per version step. Never `onUpgrade: destructiveFallback`.

---

## Gotchas

- **Navigation**: `/scanner` and `/archived` are pushed outside `StatefulShellRoute` — they don't show the bottom nav bar.
- **Notifications fire on every stream tick** — not just on changes. `PantryScreen` cancels IDs 0–49 then re-fires. This is intentional.
- **TR name priority** in Open Food Facts: `product_name_tr` is checked first. Preserve this ordering.
- **Receipt OCR keywords**: adding a new locale requires adding keywords to `receipt_parser.dart` `_keywordPatterns`.
- **Onboarding currency persistence**: calls `currencyProvider.notifier.setCurrency()` — this both updates Riverpod state AND saves to SharedPreferences. Do NOT also call `loadFromPrefs()` after this.
- **StoreCard design**: designed for use on `AppTheme.primary` green header backgrounds. Selected = white bg + primary text. Unselected = white/18% bg + white text. Do NOT use on surface backgrounds without adjusting colors.
