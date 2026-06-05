import 'package:drift/drift.dart';
import 'package:pantri/data/database/app_database.dart';
import 'package:pantri/domain/models/pantry_item.dart' as pantry_domain;
import 'package:pantri/domain/models/shopping_item.dart' as domain;

class ShoppingRepository {
  final AppDatabase _db;
  ShoppingRepository(this._db);

  Stream<List<domain.ShoppingItem>> watchItems() =>
      _db.watchShoppingItems().map((rows) => rows.map(_toDomain).toList());

  Future<void> addItem(domain.ShoppingItem item) =>
      _db.saveShoppingItem(_toCompanion(item));

  Future<void> updateItem(domain.ShoppingItem item) =>
      _db.saveShoppingItem(_toCompanion(item));

  Future<void> deleteItem(String id) => _db.deleteShoppingItem(id);

  Future<void> deleteChecked() => _db.deleteCheckedShoppingItems();

  Future<void> toggle(String id, bool checked) =>
      _db.toggleShoppingItem(id, checked);

  /// Sona yaklaÅŸan ve sÃ¼resi dolmuÅŸ pantry itemlerini listeye ekler.
  Future<int> addExpiringItems(
    List<pantry_domain.PantryItem> pantryItems,
  ) async {
    final current = await watchItems().first;
    final existingNames = current.map((i) => i.name.toLowerCase()).toSet();

    final toAdd = pantryItems
        .where((p) => p.expiresSoon || p.isExpired)
        .where((p) => !existingNames.contains(p.name.toLowerCase()))
        .toList();

    for (final p in toAdd) {
      await addItem(domain.ShoppingItem.create(name: p.name));
    }
    return toAdd.length;
  }

  // â”€â”€ Mappers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  domain.ShoppingItem _toDomain(ShoppingItem row) => domain.ShoppingItem(
        id: row.id,
        name: row.name,
        quantity: row.quantity,
        isChecked: row.isChecked,
        addedAt: row.addedAt,
        note: row.note,
      );

  ShoppingItemsCompanion _toCompanion(domain.ShoppingItem item) =>
      ShoppingItemsCompanion(
        id: Value(item.id),
        name: Value(item.name),
        quantity: Value(item.quantity),
        isChecked: Value(item.isChecked),
        addedAt: Value(item.addedAt),
        note: Value(item.note),
      );
}
