// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FreezersTable extends Freezers
    with TableInfo<$FreezersTable, FreezerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FreezersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'freezers';
  @override
  VerificationContext validateIntegrity(
    Insertable<FreezerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FreezerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FreezerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FreezersTable createAlias(String alias) {
    return $FreezersTable(attachedDatabase, alias);
  }
}

class FreezerRow extends DataClass implements Insertable<FreezerRow> {
  final String id;
  final String name;
  final DateTime createdAt;
  const FreezerRow({
    required this.id,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FreezersCompanion toCompanion(bool nullToAbsent) {
    return FreezersCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory FreezerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FreezerRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FreezerRow copyWith({String? id, String? name, DateTime? createdAt}) =>
      FreezerRow(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
  FreezerRow copyWithCompanion(FreezersCompanion data) {
    return FreezerRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FreezerRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FreezerRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class FreezersCompanion extends UpdateCompanion<FreezerRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FreezersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FreezersCompanion.insert({
    required String id,
    required String name,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<FreezerRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FreezersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FreezersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FreezersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FrozenItemsTable extends FrozenItems
    with TableInfo<$FrozenItemsTable, FrozenItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FrozenItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _freezerIdMeta = const VerificationMeta(
    'freezerId',
  );
  @override
  late final GeneratedColumn<String> freezerId = GeneratedColumn<String>(
    'freezer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES freezers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Food, String> food =
      GeneratedColumn<String>(
        'food',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Food>($FrozenItemsTable.$converterfood);
  static const VerificationMeta _packsMeta = const VerificationMeta('packs');
  @override
  late final GeneratedColumn<int> packs = GeneratedColumn<int>(
    'packs',
    aliasedName,
    false,
    check: () => ComparableExpr(packs).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> frozenOn =
      GeneratedColumn<String>(
        'frozen_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FrozenItemsTable.$converterfrozenOn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> bestBy =
      GeneratedColumn<String>(
        'best_by',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($FrozenItemsTable.$converterbestBy);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    freezerId,
    name,
    food,
    packs,
    frozenOn,
    bestBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'frozen_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<FrozenItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('freezer_id')) {
      context.handle(
        _freezerIdMeta,
        freezerId.isAcceptableOrUnknown(data['freezer_id']!, _freezerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_freezerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('packs')) {
      context.handle(
        _packsMeta,
        packs.isAcceptableOrUnknown(data['packs']!, _packsMeta),
      );
    } else if (isInserting) {
      context.missing(_packsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FrozenItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FrozenItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      freezerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}freezer_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      food: $FrozenItemsTable.$converterfood.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}food'],
        )!,
      ),
      packs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}packs'],
      )!,
      frozenOn: $FrozenItemsTable.$converterfrozenOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}frozen_on'],
        )!,
      ),
      bestBy: $FrozenItemsTable.$converterbestBy.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}best_by'],
        )!,
      ),
    );
  }

  @override
  $FrozenItemsTable createAlias(String alias) {
    return $FrozenItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<Food, String> $converterfood = const FoodConverter();
  static TypeConverter<DateTime, String> $converterfrozenOn =
      const DayConverter();
  static TypeConverter<DateTime, String> $converterbestBy =
      const DayConverter();
}

class FrozenItemRow extends DataClass implements Insertable<FrozenItemRow> {
  final String id;
  final String freezerId;
  final String name;
  final Food food;
  final int packs;
  final DateTime frozenOn;
  final DateTime bestBy;
  const FrozenItemRow({
    required this.id,
    required this.freezerId,
    required this.name,
    required this.food,
    required this.packs,
    required this.frozenOn,
    required this.bestBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['freezer_id'] = Variable<String>(freezerId);
    map['name'] = Variable<String>(name);
    {
      map['food'] = Variable<String>(
        $FrozenItemsTable.$converterfood.toSql(food),
      );
    }
    map['packs'] = Variable<int>(packs);
    {
      map['frozen_on'] = Variable<String>(
        $FrozenItemsTable.$converterfrozenOn.toSql(frozenOn),
      );
    }
    {
      map['best_by'] = Variable<String>(
        $FrozenItemsTable.$converterbestBy.toSql(bestBy),
      );
    }
    return map;
  }

  FrozenItemsCompanion toCompanion(bool nullToAbsent) {
    return FrozenItemsCompanion(
      id: Value(id),
      freezerId: Value(freezerId),
      name: Value(name),
      food: Value(food),
      packs: Value(packs),
      frozenOn: Value(frozenOn),
      bestBy: Value(bestBy),
    );
  }

  factory FrozenItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FrozenItemRow(
      id: serializer.fromJson<String>(json['id']),
      freezerId: serializer.fromJson<String>(json['freezerId']),
      name: serializer.fromJson<String>(json['name']),
      food: serializer.fromJson<Food>(json['food']),
      packs: serializer.fromJson<int>(json['packs']),
      frozenOn: serializer.fromJson<DateTime>(json['frozenOn']),
      bestBy: serializer.fromJson<DateTime>(json['bestBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'freezerId': serializer.toJson<String>(freezerId),
      'name': serializer.toJson<String>(name),
      'food': serializer.toJson<Food>(food),
      'packs': serializer.toJson<int>(packs),
      'frozenOn': serializer.toJson<DateTime>(frozenOn),
      'bestBy': serializer.toJson<DateTime>(bestBy),
    };
  }

  FrozenItemRow copyWith({
    String? id,
    String? freezerId,
    String? name,
    Food? food,
    int? packs,
    DateTime? frozenOn,
    DateTime? bestBy,
  }) => FrozenItemRow(
    id: id ?? this.id,
    freezerId: freezerId ?? this.freezerId,
    name: name ?? this.name,
    food: food ?? this.food,
    packs: packs ?? this.packs,
    frozenOn: frozenOn ?? this.frozenOn,
    bestBy: bestBy ?? this.bestBy,
  );
  FrozenItemRow copyWithCompanion(FrozenItemsCompanion data) {
    return FrozenItemRow(
      id: data.id.present ? data.id.value : this.id,
      freezerId: data.freezerId.present ? data.freezerId.value : this.freezerId,
      name: data.name.present ? data.name.value : this.name,
      food: data.food.present ? data.food.value : this.food,
      packs: data.packs.present ? data.packs.value : this.packs,
      frozenOn: data.frozenOn.present ? data.frozenOn.value : this.frozenOn,
      bestBy: data.bestBy.present ? data.bestBy.value : this.bestBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FrozenItemRow(')
          ..write('id: $id, ')
          ..write('freezerId: $freezerId, ')
          ..write('name: $name, ')
          ..write('food: $food, ')
          ..write('packs: $packs, ')
          ..write('frozenOn: $frozenOn, ')
          ..write('bestBy: $bestBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, freezerId, name, food, packs, frozenOn, bestBy);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FrozenItemRow &&
          other.id == this.id &&
          other.freezerId == this.freezerId &&
          other.name == this.name &&
          other.food == this.food &&
          other.packs == this.packs &&
          other.frozenOn == this.frozenOn &&
          other.bestBy == this.bestBy);
}

class FrozenItemsCompanion extends UpdateCompanion<FrozenItemRow> {
  final Value<String> id;
  final Value<String> freezerId;
  final Value<String> name;
  final Value<Food> food;
  final Value<int> packs;
  final Value<DateTime> frozenOn;
  final Value<DateTime> bestBy;
  final Value<int> rowid;
  const FrozenItemsCompanion({
    this.id = const Value.absent(),
    this.freezerId = const Value.absent(),
    this.name = const Value.absent(),
    this.food = const Value.absent(),
    this.packs = const Value.absent(),
    this.frozenOn = const Value.absent(),
    this.bestBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FrozenItemsCompanion.insert({
    required String id,
    required String freezerId,
    required String name,
    required Food food,
    required int packs,
    required DateTime frozenOn,
    required DateTime bestBy,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       freezerId = Value(freezerId),
       name = Value(name),
       food = Value(food),
       packs = Value(packs),
       frozenOn = Value(frozenOn),
       bestBy = Value(bestBy);
  static Insertable<FrozenItemRow> custom({
    Expression<String>? id,
    Expression<String>? freezerId,
    Expression<String>? name,
    Expression<String>? food,
    Expression<int>? packs,
    Expression<String>? frozenOn,
    Expression<String>? bestBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (freezerId != null) 'freezer_id': freezerId,
      if (name != null) 'name': name,
      if (food != null) 'food': food,
      if (packs != null) 'packs': packs,
      if (frozenOn != null) 'frozen_on': frozenOn,
      if (bestBy != null) 'best_by': bestBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FrozenItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? freezerId,
    Value<String>? name,
    Value<Food>? food,
    Value<int>? packs,
    Value<DateTime>? frozenOn,
    Value<DateTime>? bestBy,
    Value<int>? rowid,
  }) {
    return FrozenItemsCompanion(
      id: id ?? this.id,
      freezerId: freezerId ?? this.freezerId,
      name: name ?? this.name,
      food: food ?? this.food,
      packs: packs ?? this.packs,
      frozenOn: frozenOn ?? this.frozenOn,
      bestBy: bestBy ?? this.bestBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (freezerId.present) {
      map['freezer_id'] = Variable<String>(freezerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (food.present) {
      map['food'] = Variable<String>(
        $FrozenItemsTable.$converterfood.toSql(food.value),
      );
    }
    if (packs.present) {
      map['packs'] = Variable<int>(packs.value);
    }
    if (frozenOn.present) {
      map['frozen_on'] = Variable<String>(
        $FrozenItemsTable.$converterfrozenOn.toSql(frozenOn.value),
      );
    }
    if (bestBy.present) {
      map['best_by'] = Variable<String>(
        $FrozenItemsTable.$converterbestBy.toSql(bestBy.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FrozenItemsCompanion(')
          ..write('id: $id, ')
          ..write('freezerId: $freezerId, ')
          ..write('name: $name, ')
          ..write('food: $food, ')
          ..write('packs: $packs, ')
          ..write('frozenOn: $frozenOn, ')
          ..write('bestBy: $bestBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FreezersTable freezers = $FreezersTable(this);
  late final $FrozenItemsTable frozenItems = $FrozenItemsTable(this);
  late final Index frozenItemsEatFirst = Index(
    'frozen_items_eat_first',
    'CREATE INDEX frozen_items_eat_first ON frozen_items (freezer_id, best_by)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    freezers,
    frozenItems,
    frozenItemsEatFirst,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'freezers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('frozen_items', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$FreezersTableCreateCompanionBuilder = FreezersCompanion Function({
  required String id,
  required String name,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$FreezersTableUpdateCompanionBuilder = FreezersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$FreezersTableReferences
    extends BaseReferences<_$AppDatabase, $FreezersTable, FreezerRow> {
  $$FreezersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FrozenItemsTable, List<FrozenItemRow>>
  _frozenItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.frozenItems,
    aliasName: 'freezers__id__frozen_items__freezer_id',
  );

  $$FrozenItemsTableProcessedTableManager get frozenItemsRefs {
    final manager = $$FrozenItemsTableTableManager(
      $_db,
      $_db.frozenItems,
    ).filter((f) => f.freezerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_frozenItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FreezersTableFilterComposer
    extends Composer<_$AppDatabase, $FreezersTable> {
  $$FreezersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> frozenItemsRefs(
    Expression<bool> Function($$FrozenItemsTableFilterComposer f) f,
  ) {
    final $$FrozenItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frozenItems,
      getReferencedColumn: (t) => t.freezerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrozenItemsTableFilterComposer(
            $db: $db,
            $table: $db.frozenItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FreezersTableOrderingComposer
    extends Composer<_$AppDatabase, $FreezersTable> {
  $$FreezersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FreezersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FreezersTable> {
  $$FreezersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> frozenItemsRefs<T extends Object>(
    Expression<T> Function($$FrozenItemsTableAnnotationComposer a) f,
  ) {
    final $$FrozenItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.frozenItems,
      getReferencedColumn: (t) => t.freezerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FrozenItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.frozenItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FreezersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FreezersTable,
          FreezerRow,
          $$FreezersTableFilterComposer,
          $$FreezersTableOrderingComposer,
          $$FreezersTableAnnotationComposer,
          $$FreezersTableCreateCompanionBuilder,
          $$FreezersTableUpdateCompanionBuilder,
          (FreezerRow, $$FreezersTableReferences),
          FreezerRow,
          PrefetchHooks Function({bool frozenItemsRefs})
        > {
  $$FreezersTableTableManager(_$AppDatabase db, $FreezersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FreezersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FreezersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FreezersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FreezersCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FreezersCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FreezersTable, FreezerRow>(table),
                  $$FreezersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({frozenItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (frozenItemsRefs) db.frozenItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (frozenItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      FreezerRow,
                      $FreezersTable,
                      FrozenItemRow,
                      $FrozenItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FreezersTableReferences
                          ._frozenItemsRefsTable(db),
                      managerFromTypedResult: (p0) => $$FreezersTableReferences(
                        db,
                        table,
                        p0,
                      ).frozenItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'freezer_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FreezersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FreezersTable,
      FreezerRow,
      $$FreezersTableFilterComposer,
      $$FreezersTableOrderingComposer,
      $$FreezersTableAnnotationComposer,
      $$FreezersTableCreateCompanionBuilder,
      $$FreezersTableUpdateCompanionBuilder,
      (FreezerRow, $$FreezersTableReferences),
      FreezerRow,
      PrefetchHooks Function({bool frozenItemsRefs})
    >;
typedef $$FrozenItemsTableCreateCompanionBuilder =
    FrozenItemsCompanion Function({
      required String id,
      required String freezerId,
      required String name,
      required Food food,
      required int packs,
      required DateTime frozenOn,
      required DateTime bestBy,
      Value<int> rowid,
    });
typedef $$FrozenItemsTableUpdateCompanionBuilder =
    FrozenItemsCompanion Function({
      Value<String> id,
      Value<String> freezerId,
      Value<String> name,
      Value<Food> food,
      Value<int> packs,
      Value<DateTime> frozenOn,
      Value<DateTime> bestBy,
      Value<int> rowid,
    });

final class $$FrozenItemsTableReferences
    extends BaseReferences<_$AppDatabase, $FrozenItemsTable, FrozenItemRow> {
  $$FrozenItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FreezersTable _freezerIdTable(_$AppDatabase db) =>
      db.freezers.createAlias('frozen_items__freezer_id__freezers__id');

  $$FreezersTableProcessedTableManager get freezerId {
    final $_column = $_itemColumn<String>('freezer_id')!;

    final manager = $$FreezersTableTableManager(
      $_db,
      $_db.freezers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_freezerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FrozenItemsTableFilterComposer
    extends Composer<_$AppDatabase, $FrozenItemsTable> {
  $$FrozenItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Food, Food, String> get food =>
      $composableBuilder(
        column: $table.food,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get packs => $composableBuilder(
    column: $table.packs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get frozenOn =>
      $composableBuilder(
        column: $table.frozenOn,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get bestBy =>
      $composableBuilder(
        column: $table.bestBy,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$FreezersTableFilterComposer get freezerId {
    final $$FreezersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.freezerId,
      referencedTable: $db.freezers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FreezersTableFilterComposer(
            $db: $db,
            $table: $db.freezers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FrozenItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $FrozenItemsTable> {
  $$FrozenItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get food => $composableBuilder(
    column: $table.food,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packs => $composableBuilder(
    column: $table.packs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frozenOn => $composableBuilder(
    column: $table.frozenOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bestBy => $composableBuilder(
    column: $table.bestBy,
    builder: (column) => ColumnOrderings(column),
  );

  $$FreezersTableOrderingComposer get freezerId {
    final $$FreezersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.freezerId,
      referencedTable: $db.freezers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FreezersTableOrderingComposer(
            $db: $db,
            $table: $db.freezers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FrozenItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FrozenItemsTable> {
  $$FrozenItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Food, String> get food =>
      $composableBuilder(column: $table.food, builder: (column) => column);

  GeneratedColumn<int> get packs =>
      $composableBuilder(column: $table.packs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get frozenOn =>
      $composableBuilder(column: $table.frozenOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get bestBy =>
      $composableBuilder(column: $table.bestBy, builder: (column) => column);

  $$FreezersTableAnnotationComposer get freezerId {
    final $$FreezersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.freezerId,
      referencedTable: $db.freezers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FreezersTableAnnotationComposer(
            $db: $db,
            $table: $db.freezers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FrozenItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FrozenItemsTable,
          FrozenItemRow,
          $$FrozenItemsTableFilterComposer,
          $$FrozenItemsTableOrderingComposer,
          $$FrozenItemsTableAnnotationComposer,
          $$FrozenItemsTableCreateCompanionBuilder,
          $$FrozenItemsTableUpdateCompanionBuilder,
          (FrozenItemRow, $$FrozenItemsTableReferences),
          FrozenItemRow,
          PrefetchHooks Function({bool freezerId})
        > {
  $$FrozenItemsTableTableManager(_$AppDatabase db, $FrozenItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FrozenItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FrozenItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FrozenItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> freezerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Food> food = const Value.absent(),
                Value<int> packs = const Value.absent(),
                Value<DateTime> frozenOn = const Value.absent(),
                Value<DateTime> bestBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FrozenItemsCompanion(
                id: id,
                freezerId: freezerId,
                name: name,
                food: food,
                packs: packs,
                frozenOn: frozenOn,
                bestBy: bestBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String freezerId,
                required String name,
                required Food food,
                required int packs,
                required DateTime frozenOn,
                required DateTime bestBy,
                Value<int> rowid = const Value.absent(),
              }) => FrozenItemsCompanion.insert(
                id: id,
                freezerId: freezerId,
                name: name,
                food: food,
                packs: packs,
                frozenOn: frozenOn,
                bestBy: bestBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FrozenItemsTable, FrozenItemRow>(table),
                  $$FrozenItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({freezerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (freezerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.freezerId,
                        referencedTable: $$FrozenItemsTableReferences
                            ._freezerIdTable(db),
                        referencedColumn: $$FrozenItemsTableReferences
                            ._freezerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FrozenItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FrozenItemsTable,
      FrozenItemRow,
      $$FrozenItemsTableFilterComposer,
      $$FrozenItemsTableOrderingComposer,
      $$FrozenItemsTableAnnotationComposer,
      $$FrozenItemsTableCreateCompanionBuilder,
      $$FrozenItemsTableUpdateCompanionBuilder,
      (FrozenItemRow, $$FrozenItemsTableReferences),
      FrozenItemRow,
      PrefetchHooks Function({bool freezerId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FreezersTableTableManager get freezers =>
      $$FreezersTableTableManager(_db, _db.freezers);
  $$FrozenItemsTableTableManager get frozenItems =>
      $$FrozenItemsTableTableManager(_db, _db.frozenItems);
}
