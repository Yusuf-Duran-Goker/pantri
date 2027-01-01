import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/backup.dart';
import 'package:freezer_app/data/freezer_repository.dart';

void main() {
  late AppDatabase db;
  late FreezerRepository repo;
  late String saved;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = FreezerRepository(db, now: () => DateTime(2027, 1, 1, 20));
    final kitchen = (await repo.watchFreezers().first).single;
    final garage = await repo.addFreezer('Garaj: "büyük"');
    await repo.addItem(freezerId: kitchen.id, name: 'Jalapeño soup', packs: 2);
    await repo.addItem(freezerId: garage.id, name: 'Pizza');
    saved = (await repo.makeBackup()).encode();
  });
  tearDown(() => db.close());

  test('comes back the same on another phone', () async {
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await FreezerRepository(other).restore(Backup.parse(saved));
    for (final (here, there) in [
      (
        await db.select(db.freezers).get(),
        await other.select(other.freezers).get(),
      ),
      (
        await db.select(db.frozenItems).get(),
        await other.select(other.frozenItems).get(),
      ),
    ]) {
      expect(there, here);
    }
    expect(Backup.parse(saved).packs, 3);
  });

  Map<String, dynamic> json() => jsonDecode(saved) as Map<String, dynamic>;
  Map<String, dynamic> firstItem(Map<String, dynamic> file) =>
      (file['items'] as List).first as Map<String, dynamic>;

  for (final (name, damage) in <(String, void Function(Map<String, dynamic>))>[
    ('another app’s file', (file) => file['type'] = 'notes'),
    ('no freezer', (file) => file['freezers'] = <dynamic>[]),
    ('a missing list', (file) => file.remove('items')),
    ('food in no freezer', (file) => firstItem(file)['freezerId'] = 'x'),
    ('no packs', (file) => firstItem(file)['packs'] = 0),
    ('packs as text', (file) => firstItem(file)['packs'] = '2'),
    ('a day that does not exist', (f) => firstItem(f)['bestBy'] = '2027-02-31'),
    ('the same food twice', (f) => (f['items'] as List).add(firstItem(f))),
  ]) {
    test('refuses $name', () {
      final file = json();
      damage(file);
      expect(() => Backup.parse(jsonEncode(file)), throwsFormatException);
    });
  }

  test('refuses a cut-off file and one from a newer app', () {
    expect(
      () => Backup.parse(saved.substring(0, saved.length ~/ 2)),
      throwsFormatException,
    );
    final file = json()..['version'] = 2;
    expect(() => Backup.parse(jsonEncode(file)), throwsA(isA<NewerBackup>()));
  });

  test('a restore that fails keeps the old list', () async {
    final good = Backup.parse(saved);
    final broken = Backup(
      savedAt: good.savedAt,
      freezers: good.freezers,
      items: [good.items.first, good.items.first],
    );
    await expectLater(repo.restore(broken), throwsA(anything));
    expect(await db.select(db.frozenItems).get(), hasLength(2));
  });
}
