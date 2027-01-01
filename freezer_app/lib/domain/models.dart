import 'package:freezer_app/domain/day.dart';
import 'package:freezer_app/domain/food.dart';

class Freezer {
  const Freezer({required this.id, required this.name});

  final String id;
  final String name;
}

/// Packs of one food that went into one freezer on one day.
class FrozenItem {
  const FrozenItem({
    required this.id,
    required this.freezerId,
    required this.name,
    required this.food,
    required this.packs,
    required this.frozenOn,
    required this.bestBy,
  });

  final String id;
  final String freezerId;
  final String name;
  final Food food;
  final int packs;

  /// Calendar days, see `day.dart`.
  final DateTime frozenOn;
  final DateTime bestBy;

  /// Days left at its best on [today]: 0 on the last day, negative after it.
  int daysLeft(DateTime today) => daysBetween(today, bestBy);
}

/// Packs that left the freezer, kept so that the change can be undone.
class Removal {
  const Removal(this.item, this.packs);

  /// The item as it was before.
  final FrozenItem item;

  /// How many of its packs left.
  final int packs;
}
