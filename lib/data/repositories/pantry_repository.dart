import 'package:drift/drift.dart';
import 'package:pantri/data/database/app_database.dart';
import 'package:pantri/domain/models/pantry_item.dart' as domain;

class PantryRepository {
  final AppDatabase _db;

  PantryRepository(this._db);

  Stream<List<domain.PantryItem>> watchItems() =>
      _db.watchActiveItems().map((rows) => rows.map(_toDomain).toList());

  Future<List<domain.PantryItem>> getExpiringItems({int withinDays = 3}) => _db
      .getExpiringItems(withinDays: withinDays)
      .then((rows) => rows.map(_toDomain).toList());

  Future<void> addItem(domain.PantryItem item) =>
      _db.saveItem(_toCompanion(item));

  Future<void> updateItem(domain.PantryItem item) =>
      _db.saveItem(_toCompanion(item));

  Future<void> archiveItem(String id) => _db.archiveItem(id);

  Future<void> restoreItem(String id) => _db.unarchiveItem(id);

  Stream<List<domain.PantryItem>> watchArchivedItems() =>
      _db.watchArchivedItems().map((rows) => rows.map(_toDomain).toList());

  Future<void> deleteItem(String id) => _db.deleteItem(id);

  // â”€â”€ Mappers â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  domain.PantryItem _toDomain(PantryItem row) {
    return domain.PantryItem(
      id: row.id,
      name: row.name,
      expiryDate: row.expiryDate,
      location: domain.ItemLocation.values.firstWhere(
        (l) => l.name == row.location,
        orElse: () => domain.ItemLocation.fridge,
      ),
      quantity: row.quantity,
      createdAt: row.createdAt,
      isArchived: row.isArchived,
      barcode: row.barcode,
    );
  }

  PantryItemsCompanion _toCompanion(domain.PantryItem item) {
    return PantryItemsCompanion(
      id: Value(item.id),
      name: Value(item.name),
      expiryDate: Value(item.expiryDate),
      location: Value(item.location.name),
      quantity: Value(item.quantity),
      createdAt: Value(item.createdAt),
      isArchived: Value(item.isArchived),
      barcode: Value(item.barcode),
    );
  }
}
