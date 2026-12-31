import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:freezer_app/domain/day.dart';
import 'package:freezer_app/domain/food.dart';
import 'package:uuid/uuid.dart';

part 'app_database.g.dart';

/// Stores a calendar day as `2027-09-30`, which also sorts by date.
class DayConverter extends TypeConverter<DateTime, String> {
  const DayConverter();

  @override
  DateTime fromSql(String fromDb) => DateTime.parse('${fromDb}T00:00:00Z');

  @override
  String toSql(DateTime value) =>
      dayOf(value).toIso8601String().substring(0, 10);
}

/// Reads a food this version does not know as [Food.other], so that a list
/// from a newer version still opens.
class FoodConverter extends TypeConverter<Food, String> {
  const FoodConverter();

  @override
  Food fromSql(String fromDb) => Food.values.asNameMap()[fromDb] ?? Food.other;

  @override
  String toSql(Food value) => value.name;
}

@DataClassName('FreezerRow')
class Freezers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FrozenItemRow')
@TableIndex(name: 'frozen_items_eat_first', columns: {#freezerId, #bestBy})
class FrozenItems extends Table {
  TextColumn get id => text()();
  TextColumn get freezerId =>
      text().references(Freezers, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get food => text().map(const FoodConverter())();
  // Drift reads this expression, it never runs.
  // ignore: recursive_getters
  IntColumn get packs => integer().check(packs.isBiggerThanValue(0))();
  TextColumn get frozenOn => text().map(const DayConverter())();
  TextColumn get bestBy => text().map(const DayConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

/// The user's list lives only here, on the phone.
///
/// To change a table: raise [schemaVersion], run
/// `dart run drift_dev make-migrations`, and write the step in `onUpgrade`
/// with the generated helper. Never drop a table to upgrade. A version without
/// its step fails to open instead of deleting anything.
@DriftDatabase(tables: [Freezers, FrozenItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'freezer'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // There is always a freezer to add to, so the app needs no setup.
      await into(freezers).insert(
        FreezersCompanion.insert(
          id: const Uuid().v4(),
          name: 'Kitchen freezer',
          createdAt: DateTime.now(),
        ),
      );
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
