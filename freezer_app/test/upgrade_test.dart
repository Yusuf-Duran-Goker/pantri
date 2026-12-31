import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/freezer_repository.dart';

import 'drift/app_database/generated/schema.dart';

/// A later version whose author forgot to write the upgrade step.
class _ForgottenStep extends AppDatabase {
  _ForgottenStep(super.executor);

  @override
  int get schemaVersion => 1000;
}

void main() {
  // Opening the same file twice on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the tables match the saved schema of this version', () async {
    // Fails when a table changes without a new schemaVersion. Phones that
    // already have the app would then miss the change.
    final db = AppDatabase(NativeDatabase.memory());
    await SchemaVerifier(GeneratedHelper())
        .migrateAndValidate(db, db.schemaVersion);
    await db.close();
  });

  group('on a phone that has a list', () {
    late Directory folder;
    late File file;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('freezer_test');
      file = File('${folder.path}/freezer.sqlite');
      final db = AppDatabase(NativeDatabase(file));
      final repo = FreezerRepository(db);
      final freezer = (await repo.watchFreezers().first).single;
      await repo.addItem(freezerId: freezer.id, name: 'Soup', packs: 2);
      await db.close();
    });
    tearDown(() => folder.delete(recursive: true));

    Future<void> expectListIntact() async {
      final db = AppDatabase(NativeDatabase(file));
      final repo = FreezerRepository(db);
      expect(await repo.watchFreezers().first, hasLength(1));
      expect((await repo.watchItems().first).single.packs, 2);
      await db.close();
    }

    test('the list is there after a restart', expectListIntact);

    test('a forgotten upgrade step fails and deletes nothing', () async {
      final db = _ForgottenStep(NativeDatabase(file));
      await expectLater(db.select(db.frozenItems).get(), throwsA(anything));
      await db.close();
      await expectListIntact();
    });
  });
}
