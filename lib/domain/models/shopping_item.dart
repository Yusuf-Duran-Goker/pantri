import 'package:uuid/uuid.dart';

class ShoppingItem {
  final String id;
  final String name;
  final int quantity;
  final bool isChecked;
  final DateTime addedAt;
  final String? note;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.isChecked,
    required this.addedAt,
    this.note,
  });

  factory ShoppingItem.create({
    required String name,
    int quantity = 1,
    String? note,
  }) {
    return ShoppingItem(
      id: const Uuid().v4(),
      name: name,
      quantity: quantity,
      isChecked: false,
      addedAt: DateTime.now(),
      note: note,
    );
  }

  ShoppingItem copyWith({
    String? name,
    int? quantity,
    bool? isChecked,
    String? note,
  }) {
    return ShoppingItem(
      id: id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      isChecked: isChecked ?? this.isChecked,
      addedAt: addedAt,
      note: note ?? this.note,
    );
  }
}
