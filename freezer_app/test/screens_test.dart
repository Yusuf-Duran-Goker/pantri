import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/core/providers.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/freezer_repository.dart';
import 'package:freezer_app/main.dart';
import 'package:freezer_app/ui/drawings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    // The default test font is much wider than the real ones.
    for (final font in ['Figtree', 'Grandstander']) {
      final file = rootBundle.load('assets/fonts/$font.ttf');
      await (FontLoader(font)..addFont(file)).load();
    }
  });

  late AppDatabase db;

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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) => db),
          freezerRepositoryProvider.overrideWithValue(repo),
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
      await close(tester);
    });
  }
}
