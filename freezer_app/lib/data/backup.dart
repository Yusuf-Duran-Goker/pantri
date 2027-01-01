import 'dart:convert';

import 'package:freezer_app/data/app_database.dart';

/// The whole list as one file.
class Backup {
  const Backup({
    required this.savedAt,
    required this.freezers,
    required this.items,
  });

  /// Reads a backup file. Everything is checked here, before the list on the
  /// phone is touched: anything wrong throws a [FormatException].
  factory Backup.parse(String text) {
    final json = _as<Map<String, dynamic>>(jsonDecode(text));
    if (json['type'] != _type) throw const FormatException('Not a backup');
    if (_as<int>(json['version']) > _version) throw const NewerBackup();

    final freezers = [
      for (final row in _as<List<dynamic>>(json['freezers']))
        FreezerRow(
          id: _text(row, 'id'),
          name: _text(row, 'name'),
          createdAt: DateTime.parse(_text(row, 'createdAt')).toLocal(),
        ),
    ];
    final items = [
      for (final row in _as<List<dynamic>>(json['items']))
        FrozenItemRow(
          id: _text(row, 'id'),
          freezerId: _text(row, 'freezerId'),
          name: _text(row, 'name'),
          food: const FoodConverter().fromSql(_text(row, 'food')),
          packs: _as<int>(_as<Map<String, dynamic>>(row)['packs']),
          frozenOn: _day(row, 'frozenOn'),
          bestBy: _day(row, 'bestBy'),
        ),
    ];

    final freezerIds = {for (final freezer in freezers) freezer.id};
    final itemIds = {for (final item in items) item.id};
    if (freezers.isEmpty ||
        freezerIds.length < freezers.length ||
        itemIds.length < items.length ||
        items.any((i) => i.packs < 1 || !freezerIds.contains(i.freezerId))) {
      throw const FormatException('The list in the backup is broken');
    }
    return Backup(
      savedAt: DateTime.parse(_text(json, 'savedAt')).toLocal(),
      freezers: freezers,
      items: items,
    );
  }

  static const _type = 'freezer-list';

  /// Raise it when an older app could not read the file correctly.
  static const _version = 1;

  final DateTime savedAt;
  final List<FreezerRow> freezers;
  final List<FrozenItemRow> items;

  int get packs => items.fold(0, (sum, item) => sum + item.packs);

  String encode() => const JsonEncoder.withIndent('  ').convert({
    'type': _type,
    'version': _version,
    'savedAt': savedAt.toUtc().toIso8601String(),
    'freezers': [
      for (final freezer in freezers)
        {
          'id': freezer.id,
          'name': freezer.name,
          'createdAt': freezer.createdAt.toUtc().toIso8601String(),
        },
    ],
    'items': [
      for (final item in items)
        {
          'id': item.id,
          'freezerId': item.freezerId,
          'name': item.name,
          'food': const FoodConverter().toSql(item.food),
          'packs': item.packs,
          'frozenOn': const DayConverter().toSql(item.frozenOn),
          'bestBy': const DayConverter().toSql(item.bestBy),
        },
    ],
  });

  static T _as<T>(Object? value) =>
      value is T ? value : throw FormatException('Expected $T, got $value');

  static String _text(Object? row, String key) {
    final text = _as<String>(_as<Map<String, dynamic>>(row)[key]);
    return text.trim().isEmpty ? throw FormatException('Empty $key') : text;
  }

  static DateTime _day(Object? row, String key) {
    final text = _text(row, key);
    final day = const DayConverter().fromSql(text);
    // Dart reads February 31 as March 3.
    return const DayConverter().toSql(day) == text
        ? day
        : throw FormatException('Not a day: $text');
  }
}

/// The file was saved by a newer version of the app.
class NewerBackup extends FormatException {
  const NewerBackup() : super('From a newer version');
}
