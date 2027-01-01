import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezer_app/data/app_database.dart';
import 'package:freezer_app/data/freezer_repository.dart';
import 'package:freezer_app/domain/models.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final freezerRepositoryProvider = Provider<FreezerRepository>(
  (ref) => FreezerRepository(ref.watch(appDatabaseProvider)),
);

final freezersProvider = StreamProvider<List<Freezer>>(
  (ref) => ref.watch(freezerRepositoryProvider).watchFreezers(),
);

/// One freezer's items by its id, the food to eat first on top.
final freezerItemsProvider = StreamProvider.family<List<FrozenItem>, String>(
  (ref, freezerId) =>
      ref.watch(freezerRepositoryProvider).watchItems(freezerId: freezerId),
);
