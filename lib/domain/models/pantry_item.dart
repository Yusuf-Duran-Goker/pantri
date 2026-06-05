import 'package:uuid/uuid.dart';

enum ItemLocation { fridge, freezer, pantry }

class PantryItem {
  final String id;
  final String name;
  final DateTime? expiryDate;
  final ItemLocation location;
  final int quantity;
  final DateTime createdAt;
  final bool isArchived;
  final String? barcode;

  const PantryItem({
    required this.id,
    required this.name,
    this.expiryDate,
    required this.location,
    required this.quantity,
    required this.createdAt,
    this.isArchived = false,
    this.barcode,
  });

  factory PantryItem.create({
    required String name,
    DateTime? expiryDate,
    ItemLocation location = ItemLocation.fridge,
    int quantity = 1,
    String? barcode,
  }) {
    return PantryItem(
      id: const Uuid().v4(),
      name: name,
      expiryDate: expiryDate,
      location: location,
      quantity: quantity,
      createdAt: DateTime.now(),
      barcode: barcode,
    );
  }

  /// KaÃ§ gÃ¼n sonra bitiyor (negatif = geÃ§miÅŸ)
  int? get daysUntilExpiry {
    if (expiryDate == null) return null;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  bool get isExpired => daysUntilExpiry != null && daysUntilExpiry! < 0;
  bool get expiresSoon =>
      daysUntilExpiry != null && daysUntilExpiry! >= 0 && daysUntilExpiry! <= 3;

  PantryItem copyWith({
    String? name,
    DateTime? expiryDate,
    ItemLocation? location,
    int? quantity,
    bool? isArchived,
    String? barcode,
  }) {
    return PantryItem(
      id: id,
      name: name ?? this.name,
      expiryDate: expiryDate ?? this.expiryDate,
      location: location ?? this.location,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt,
      isArchived: isArchived ?? this.isArchived,
      barcode: barcode ?? this.barcode,
    );
  }
}
