import 'package:drift/drift.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/backup.dart';
import 'package:freezer_app/domain/day.dart';
import 'package:freezer_app/domain/food.dart';
import 'package:freezer_app/domain/models.dart';
import 'package:uuid/uuid.dart';

/// Every read and write of the freezer list. Screens use this, never Drift.
class FreezerRepository {
  FreezerRepository(this._db, {this._now = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _now;

  // Freezers

  Stream<List<Freezer>> watchFreezers() {
    final query = _db.select(_db.freezers)
      ..orderBy([
        (f) => OrderingTerm.asc(f.createdAt),
        (f) => OrderingTerm.asc(f.rowId),
      ]);
    return query.map((row) => Freezer(id: row.id, name: row.name)).watch();
  }

  Future<Freezer> addFreezer(String name) async {
    final freezer = Freezer(id: const Uuid().v4(), name: _clean(name));
    await _db
        .into(_db.freezers)
        .insert(
          FreezersCompanion.insert(
            id: freezer.id,
            name: freezer.name,
            createdAt: _now(),
          ),
        );
    return freezer;
  }

  Future<void> renameFreezer(String id, String name) =>
      (_db.update(_db.freezers)..where((f) => f.id.equals(id))).write(
        FreezersCompanion(name: Value(_clean(name))),
      );

  /// Deletes the freezer and everything in it. The last freezer stays, and
  /// then the answer is false.
  Future<bool> deleteFreezer(String id) => _db.transaction(() async {
    if (await _db.freezers.count().getSingle() < 2) return false;
    final gone = await (_db.delete(
      _db.freezers,
    )..where((f) => f.id.equals(id))).go();
    return gone > 0;
  });

  // Items

  /// What is in the freezer, the food to eat first on top. Without
  /// [freezerId], what is in all of them.
  Stream<List<FrozenItem>> watchItems({String? freezerId}) {
    final query = _db.select(_db.frozenItems)
      ..orderBy([
        (i) => OrderingTerm.asc(i.bestBy),
        (i) => OrderingTerm.asc(i.frozenOn),
        (i) => OrderingTerm.asc(i.rowId),
      ]);
    if (freezerId != null) query.where((i) => i.freezerId.equals(freezerId));
    return query.map(_toItem).watch();
  }

  /// Puts [packs] of a food in the freezer today. The best-by date comes from
  /// the food. Packs of the same name added on the same day become one item.
  Future<FrozenItem> addItem({
    required String freezerId,
    required String name,
    Food? food,
    int packs = 1,
  }) => _db.transaction(() async {
    final cleanName = _clean(name);
    final kind = food ?? Food.fromName(cleanName);
    final today = dayOf(_now());
    final sameDay =
        await (_db.select(_db.frozenItems)..where(
              (i) =>
                  i.freezerId.equals(freezerId) & i.frozenOn.equalsValue(today),
            ))
            .get();
    final match = sameDay
        .where((i) => i.name.toLowerCase() == cleanName.toLowerCase())
        .firstOrNull;
    if (match != null) {
      await editItem(match.id, packs: match.packs + packs);
      return _toItem(match.copyWith(packs: match.packs + packs));
    }
    final item = FrozenItem(
      id: const Uuid().v4(),
      freezerId: freezerId,
      name: cleanName,
      food: kind,
      packs: packs,
      frozenOn: today,
      bestBy: addMonths(today, kind.months),
    );
    await _insert(item);
    return item;
  });

  /// Changes only the given fields.
  Future<void> editItem(
    String id, {
    String? name,
    int? packs,
    DateTime? bestBy,
    String? freezerId,
  }) => (_db.update(_db.frozenItems)..where((i) => i.id.equals(id))).write(
    FrozenItemsCompanion(
      name: Value.absentIfNull(name == null ? null : _clean(name)),
      packs: Value.absentIfNull(packs),
      bestBy: Value.absentIfNull(bestBy),
      freezerId: Value.absentIfNull(freezerId),
    ),
  );

  /// Takes one pack out. Null when the item is already gone, for example
  /// after a quick second tap.
  Future<Removal?> eatOne(String id) => _takeOut(id, (packs) => 1);

  /// Takes every pack out.
  Future<Removal?> removeItem(String id) => _takeOut(id, (packs) => packs);

  /// Puts the packs of [removal] back. Packs added since then are kept.
  Future<void> undo(Removal removal) => _db.transaction(() async {
    final row = await _find(removal.item.id);
    if (row != null) {
      await editItem(row.id, packs: row.packs + removal.packs);
      return;
    }
    await _insert(removal.item, packs: removal.packs);
  });

  // Backup

  Future<Backup> makeBackup() => _db.transaction(
    () async => Backup(
      savedAt: _now(),
      freezers: await (_db.select(
        _db.freezers,
      )..orderBy([(f) => OrderingTerm.asc(f.rowId)])).get(),
      items: await (_db.select(
        _db.frozenItems,
      )..orderBy([(i) => OrderingTerm.asc(i.rowId)])).get(),
    ),
  );

  /// Replaces the whole list. If any of it fails, the old list stays.
  Future<void> restore(Backup backup) => _db.transaction(() async {
    await _db.delete(_db.frozenItems).go();
    await _db.delete(_db.freezers).go();
    await _db.batch((batch) {
      batch
        ..insertAll(_db.freezers, backup.freezers)
        ..insertAll(_db.frozenItems, backup.items);
    });
  });

  Future<Removal?> _takeOut(String id, int Function(int packs) count) =>
      _db.transaction(() async {
        final row = await _find(id);
        if (row == null) return null;
        final taken = count(row.packs);
        if (taken < row.packs) {
          await editItem(id, packs: row.packs - taken);
        } else {
          await (_db.delete(
            _db.frozenItems,
          )..where((i) => i.id.equals(id))).go();
        }
        return Removal(_toItem(row), taken);
      });

  Future<FrozenItemRow?> _find(String id) => (_db.select(
    _db.frozenItems,
  )..where((i) => i.id.equals(id))).getSingleOrNull();

  Future<void> _insert(FrozenItem item, {int? packs}) => _db
      .into(_db.frozenItems)
      .insert(
        FrozenItemsCompanion.insert(
          id: item.id,
          freezerId: item.freezerId,
          name: item.name,
          food: item.food,
          packs: packs ?? item.packs,
          frozenOn: item.frozenOn,
          bestBy: item.bestBy,
        ),
      );

  FrozenItem _toItem(FrozenItemRow row) => FrozenItem(
    id: row.id,
    freezerId: row.freezerId,
    name: row.name,
    food: row.food,
    packs: row.packs,
    frozenOn: row.frozenOn,
    bestBy: row.bestBy,
  );

  String _clean(String name) {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError.value(name, 'name', 'is empty');
    return clean;
  }
}
