import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/core/providers.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/freezer_repository.dart';
import 'package:freezer_app/domain/reminder.dart';
import 'package:freezer_app/features/dates_screen.dart';
import 'package:freezer_app/main.dart';
import 'package:freezer_app/services/backup_files.dart';
import 'package:freezer_app/services/reminders.dart';
import 'package:freezer_app/ui/drawings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Stands in for the phone's notifications.
class FakeReminders implements Reminders {
  bool permission = true;

  /// What the phone would show on Sunday.
  ReminderText? set;

  @override
  Future<bool> allow() async => permission;

  @override
  Future<bool> allowed() async => permission;

  @override
  Future<void> schedule(ReminderText text) async => set = text;

  @override
  Future<void> cancel() async => set = null;
}

/// Stands in for the phone's file screen. Null means the user closed it.
class FakeFiles implements BackupFiles {
  String? file;

  @override
  Future<bool> save(String name, String text) async {
    file = text;
    return true;
  }

  @override
  Future<String?> open() async => file;
}

void main() {
  setUpAll(() async {
    // The default test font is much wider than the real ones.
    for (final font in ['Figtree', 'Grandstander']) {
      final file = rootBundle.load('assets/fonts/$font.ttf');
      await (FontLoader(font)..addFont(file)).load();
    }
  });

  late AppDatabase db;
  late FakeReminders reminders;
  late FakeFiles files;

  /// What the database holds, in the order it was added.
  Future<List<FrozenItemRow>> stored() => db.select(db.frozenItems).get();

  /// Opens the app on a phone with [foods], name to days since freezing.
  Future<void> open(
    WidgetTester tester, {
    Map<String, int> foods = const {},
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    db = AppDatabase(NativeDatabase.memory());
    var now = DateTime.now();
    final repo = FreezerRepository(db, now: () => now);
    final freezer = await db.select(db.freezers).getSingle();
    for (final MapEntry(:key, :value) in foods.entries) {
      now = DateTime.now().subtract(Duration(days: value));
      await repo.addItem(freezerId: freezer.id, name: key);
    }
    now = DateTime.now();

    reminders = FakeReminders();
    files = FakeFiles();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: SettingsNotifier.keys,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) => db),
          freezerRepositoryProvider.overrideWithValue(repo),
          preferencesProvider.overrideWithValue(preferences),
          remindersProvider.overrideWithValue(reminders),
          backupFilesProvider.overrideWithValue(files),
        ],
        child: const FreezerApp(),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(db.close);
  }

  /// Lets the database finish its timers, as the test framework demands.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('food goes from the empty freezer to eaten and back', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('I’m hungry'), findsOne);

    await tap(tester, find.text('Feed me'));
    await tap(tester, find.text('Chicken'));
    await tap(tester, find.text('Chicken'));
    expect(find.text('2 added'), findsOne);
    expect(find.textContaining('Chicken is in. Best by'), findsOne);
    await tester.enterText(find.byType(TextField), 'Lentil soup');
    await tap(tester, find.text('Done'));

    // Soup keeps for less time than chicken, so it comes first.
    expect(find.text('Eat the lentil soup first'), findsOne);
    expect(find.text('Chicken'), findsOne);

    await tap(tester, find.text('Ate one'));
    expect(find.text('Eat the chicken first'), findsOne);
    expect(find.text('Ate one lentil soup'), findsOne);
    await tap(tester, find.text('Undo'));
    expect(find.text('Eat the lentil soup first'), findsOne);
    await close(tester);
  });

  testWidgets('the undo offer goes away by itself', (tester) async {
    await open(tester, foods: {'Pizza': 0, 'Soup': 0});
    await tap(tester, find.bySemanticsLabel('Ate one soup'));
    expect(find.text('Undo'), findsOne);
    await tester.pump(Undo.shownFor);
    await tester.pump();
    expect(find.text('Undo'), findsNothing);
    await close(tester);
  });

  testWidgets('packs and date change on the item, and it can be removed', (
    tester,
  ) async {
    await open(tester, foods: {'Pizza': 0, 'Soup': 0});
    await tap(tester, find.text('Soup'));
    final before = (await stored()).last.bestBy;
    await tap(tester, find.bySemanticsLabel('One pack more'));
    await tap(tester, find.bySemanticsLabel('One month later'));
    final soup = (await stored()).last;
    expect(soup.packs, 2);
    expect(soup.bestBy.isAfter(before), isTrue);

    await tap(tester, find.text('Remove'));
    expect(find.text('Removed soup'), findsOne);
    expect(await stored(), hasLength(1));
    await tap(tester, find.text('Undo'));
    expect((await stored()).last.packs, 2);
    await close(tester);
  });

  testWidgets('eating the last pack on the item goes back home', (
    tester,
  ) async {
    await open(tester, foods: {'Pizza': 0, 'Soup': 0});
    await tap(tester, find.text('Soup'));
    await tap(tester, find.text('Ate one'));
    expect(find.text('Eat the pizza first'), findsOne);
    await close(tester);
  });

  testWidgets('a past date asks to use the food, never says it is bad', (
    tester,
  ) async {
    await open(tester, foods: {'Pizza': 200, 'Soup': 200});
    expect(find.text('1 pack, best used now'), findsExactly(2));
    await close(tester);
  });

  testWidgets('a second freezer can be added, filled and deleted', (
    tester,
  ) async {
    await open(tester, foods: {'Pizza': 0});
    await tap(tester, find.text('Kitchen freezer'));
    await tap(tester, find.text('Add a freezer'));
    await tester.enterText(find.byType(TextField), 'Garage chest');
    await tap(tester, find.text('Add'));
    await tap(tester, find.text('Garage chest'));
    expect(find.text('I’m hungry'), findsOne);
    await tap(tester, find.text('Feed me'));
    await tap(tester, find.text('Steak'));
    await tap(tester, find.text('Done'));
    expect(find.text('Eat the steak first'), findsOne);

    await tap(tester, find.text('Garage chest'));
    await tap(tester, find.bySemanticsLabel('Edit Garage chest'));
    await tap(tester, find.text('Delete freezer'));
    expect(find.textContaining('The 1 pack listed in it'), findsOne);
    await tap(tester, find.text('Delete'));
    expect(find.text('Garage chest'), findsNothing);
    await tap(tester, find.text('Kitchen freezer'));
    expect(find.text('Eat the pizza first'), findsOne);
    await close(tester);
  });

  testWidgets('the reminder follows the switch and the list', (tester) async {
    await open(tester, foods: {'Pizza': 0, 'Soup': 0, 'Steak': 0});
    expect(reminders.set, isNull);
    await tap(tester, find.bySemanticsLabel('Settings'));
    await tap(tester, find.text('Weekly reminder'));
    expect(reminders.set?.body, 'Pizza and soup are next.');

    await tap(tester, find.bySemanticsLabel('Back'));
    await tap(tester, find.text('Ate one'));
    expect(reminders.set?.body, 'Soup and steak are next.');

    await tap(tester, find.bySemanticsLabel('Settings'));
    await tap(tester, find.text('Weekly reminder'));
    expect(reminders.set, isNull);
    await close(tester);
  });

  testWidgets('a refused permission leaves the reminder off and says why', (
    tester,
  ) async {
    await open(tester, foods: {'Pizza': 0});
    reminders.permission = false;
    await tap(tester, find.bySemanticsLabel('Settings'));
    await tap(tester, find.text('Weekly reminder'));
    expect(find.text('Notifications are off'), findsOne);
    expect(reminders.set, isNull);

    // Allowed in the phone's settings, then back in the app.
    reminders.permission = true;
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Notifications are off'), findsNothing);
    await tap(tester, find.text('Weekly reminder'));
    expect(reminders.set?.body, 'Next up: pizza.');
    await close(tester);
  });

  testWidgets('with reactions off the penguin stays calm', (tester) async {
    await open(tester, foods: {'Pizza': 0});
    await tap(tester, find.bySemanticsLabel('Settings'));
    await tap(tester, find.text('Penguin reactions'));
    await tap(tester, find.bySemanticsLabel('Back'));
    await tap(tester, find.text('Feed me'));
    await tap(tester, find.text('Chicken'));
    final penguin = tester.widget<Penguin>(find.byType(Penguin));
    expect(penguin.mood, PenguinMood.calm);
    await close(tester);
  });

  testWidgets('a backup brings the list back, and only after asking', (
    tester,
  ) async {
    await open(tester, foods: {'Pizza': 0, 'Soup': 0});
    final before = await stored();
    await tap(tester, find.bySemanticsLabel('Settings'));
    await tap(tester, find.text('Save a backup'));
    expect(find.text('Backup saved'), findsOne);

    await tap(tester, find.bySemanticsLabel('Back'));
    await tap(tester, find.text('Ate one'));
    await tap(tester, find.bySemanticsLabel('Settings'));
    await tap(tester, find.text('Bring back a backup'));
    expect(find.textContaining('You have 1 pack listed now'), findsOne);
    await tap(tester, find.text('Keep mine'));
    expect(await stored(), hasLength(1));

    await tap(tester, find.text('Bring back a backup'));
    await tap(tester, find.text('Replace'));
    expect(find.text('Your list is back'), findsOne);
    expect(await stored(), before);
    await tap(tester, find.bySemanticsLabel('Back'));
    expect(find.text('Eat the pizza first'), findsOne);
    expect(find.text('Undo'), findsNothing);
    await close(tester);
  });

  testWidgets('a wrong file changes nothing', (tester) async {
    await open(tester, foods: {'Pizza': 0});
    files.file = '{"hello": 1}';
    await tap(tester, find.bySemanticsLabel('Settings'));
    await tap(tester, find.text('Bring back a backup'));
    expect(find.textContaining('That file is not a backup'), findsOne);
    expect(await stored(), hasLength(1));
    await close(tester);
  });

  // An overflow fails the test by itself.
  for (final (size, textScale) in [
    (const Size(320, 568), 1.0),
    (const Size(360, 640), 1.5),
    (const Size(844, 390), 1.0),
  ]) {
    testWidgets('every screen fits $size with text at $textScale', (
      tester,
    ) async {
      await open(
        tester,
        foods: {
          'Pizza': 0,
          'Grandmother’s chicken noodle soup with dumplings': 0,
          for (var i = 0; i < 12; i++) 'Steak $i': i,
        },
        size: size,
        textScale: textScale,
      );
      await tap(tester, find.text('Feed me'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tap(tester, find.textContaining('Grandmother').first);
      expect(find.byType(Penguin), findsOne);
      await tap(tester, find.bySemanticsLabel('Back'));
      await tap(tester, find.text('Kitchen freezer'));
      expect(find.text('Your freezers'), findsOne);
      await tap(tester, find.bySemanticsLabel('Back'));
      await tap(tester, find.bySemanticsLabel('Settings'));
      expect(find.text('Weekly reminder'), findsOne);
      final source = find.text('Where the dates come from');
      await tester.scrollUntilVisible(
        source,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tap(tester, source);
      expect(find.byType(DatesScreen), findsOne);
      await close(tester);
    });
  }
}
