import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/freezer_repository.dart';
import 'package:freezer_app/domain/food.dart';
import 'package:freezer_app/domain/models.dart';

void main() {
  late AppDatabase db;
  late FreezerRepository repo;
  late DateTime now;
  late String kitchen;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 12, 31, 18);
    repo = FreezerRepository(db, now: () => now);
    kitchen = (await repo.watchFreezers().first).single.id;
  });
  tearDown(() => db.close());

  Future<List<FrozenItem>> items() => repo.watchItems().first;
  Future<FrozenItem> add(String name, {int packs = 1}) =>
      repo.addItem(freezerId: kitchen, name: name, packs: packs);

  group('adding', () {
    test('a new list starts with one freezer and no food', () async {
      expect((await repo.watchFreezers().first).single.name, 'Kitchen freezer');
      expect(await items(), isEmpty);
    });

    test('fills in the dates and the food by itself', () async {
      await add('  Chicken thighs ', packs: 3);
      final item = (await items()).single;
      expect(item.name, 'Chicken thighs');
      expect(item.food, Food.chicken);
      expect(item.packs, 3);
      expect(item.frozenOn, DateTime.utc(2026, 12, 31));
      expect(item.bestBy, DateTime.utc(2027, 9, 30));
      expect(item.daysLeft(now), 273);
    });

    test('a chosen food wins over the name', () async {
      await repo.addItem(
        freezerId: kitchen,
        name: 'Chicken',
        food: Food.leftovers,
      );
      expect((await items()).single.food, Food.leftovers);
    });

    test('the same name on the same day becomes one item', () async {
      await add('Chicken');
      final second = await add('chicken', packs: 2);
      expect(second.packs, 3);
      expect((await items()).single.packs, 3);
    });

    test('the same name on another day stays apart', () async {
      await add('Chicken');
      now = now.add(const Duration(days: 1));
      await add('Chicken');
      expect(await items(), hasLength(2));
    });

    test('the same name in another freezer stays apart', () async {
      final garage = await repo.addFreezer('Garage chest');
      await add('Chicken');
      await repo.addItem(freezerId: garage.id, name: 'Chicken');
      expect(await items(), hasLength(2));
      expect(await repo.watchItems(freezerId: garage.id).first, hasLength(1));
    });

    test('refuses an empty name and zero packs', () async {
      await expectLater(add('   '), throwsArgumentError);
      await expectLater(add('Chicken', packs: 0), throwsA(anything));
      expect(await items(), isEmpty);
    });
  });

  test('the food to eat first is on top, across freezers', () async {
    final garage = await repo.addFreezer('Garage chest');
    await add('Steak');
    await add('Soup');
    await repo.addItem(freezerId: garage.id, name: 'Pizza');
    await add('Chicken');
    expect((await items()).map((i) => i.name), [
      'Pizza',
      'Soup',
      'Chicken',
      'Steak',
    ]);
  });

  test('the list updates by itself after a change', () async {
    final counts = repo.watchItems().map((list) => list.length);
    final seen = expectLater(counts, emitsInOrder([0, 1, 0]));
    await pumpEventQueue();
    final item = await add('Soup');
    await pumpEventQueue();
    await repo.removeItem(item.id);
    await seen;
  });

  group('editing', () {
    test('changes only what is given', () async {
      final garage = await repo.addFreezer('Garage chest');
      final item = await add('Soup');
      await repo.editItem(item.id, bestBy: DateTime.utc(2027, 5, 1));
      await repo.editItem(item.id, freezerId: garage.id);
      final edited = (await items()).single;
      expect(edited.bestBy, DateTime.utc(2027, 5, 1));
      expect(edited.freezerId, garage.id);
      expect(edited.name, 'Soup');
      expect(edited.packs, 1);
    });
  });

  group('eating', () {
    test('takes one pack, and undo puts it back', () async {
      final item = await add('Chicken', packs: 3);
      final eaten = await repo.eatOne(item.id);
      expect((await items()).single.packs, 2);
      await repo.undo(eaten!);
      expect((await items()).single.packs, 3);
    });

    test('the last pack ends the item, and undo restores it whole', () async {
      final item = await add('Chicken');
      await repo.editItem(item.id, bestBy: DateTime.utc(2027, 5, 1));
      final eaten = await repo.eatOne(item.id);
      expect(await items(), isEmpty);
      await repo.undo(eaten!);
      final back = (await items()).single;
      expect(back.id, item.id);
      expect(back.packs, 1);
      expect(back.bestBy, DateTime.utc(2027, 5, 1));
    });

    test('undo keeps packs added in the meantime', () async {
      final item = await add('Chicken', packs: 2);
      final eaten = await repo.eatOne(item.id);
      await add('Chicken');
      await repo.undo(eaten!);
      expect((await items()).single.packs, 3);
    });

    test('a second tap on a finished item does nothing', () async {
      final item = await add('Chicken');
      await repo.eatOne(item.id);
      expect(await repo.eatOne(item.id), isNull);
    });

    test('removing takes all packs, and undo puts them back', () async {
      final item = await add('Chicken', packs: 4);
      final removed = await repo.removeItem(item.id);
      expect(await items(), isEmpty);
      await repo.undo(removed!);
      expect((await items()).single.packs, 4);
    });
  });

  group('freezers', () {
    test('deleting one deletes only its own food', () async {
      final garage = await repo.addFreezer('Garage chest');
      await add('Soup');
      await repo.addItem(freezerId: garage.id, name: 'Pizza');
      expect(await repo.deleteFreezer(garage.id), isTrue);
      expect((await items()).single.name, 'Soup');
    });

    test('the last one cannot be deleted', () async {
      await add('Soup');
      expect(await repo.deleteFreezer(kitchen), isFalse);
      expect(await items(), hasLength(1));
    });

    test('can be renamed', () async {
      await repo.renameFreezer(kitchen, 'Basement');
      expect((await repo.watchFreezers().first).single.name, 'Basement');
    });
  });
}
