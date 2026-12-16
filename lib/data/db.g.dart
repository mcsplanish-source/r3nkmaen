// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    value,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String value;
  const AppSetting({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      value: Value(value),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? value,
  }) => AppSetting(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    value: value ?? this.value,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, updatedAt, updatedBy, deleted, createdAt, origin, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String value,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChoicesTable extends Choices with TableInfo<$ChoicesTable, Choice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _listKeyMeta = const VerificationMeta(
    'listKey',
  );
  @override
  late final GeneratedColumn<String> listKey = GeneratedColumn<String>(
    'list_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    listKey,
    label,
    sortOrder,
    hidden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'choices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Choice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('list_key')) {
      context.handle(
        _listKeyMeta,
        listKey.isAcceptableOrUnknown(data['list_key']!, _listKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_listKeyMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Choice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Choice(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      listKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_key'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
    );
  }

  @override
  $ChoicesTable createAlias(String alias) {
    return $ChoicesTable(attachedDatabase, alias);
  }
}

class Choice extends DataClass implements Insertable<Choice> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String listKey;
  final String label;
  final int sortOrder;
  final bool hidden;
  const Choice({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.listKey,
    required this.label,
    required this.sortOrder,
    required this.hidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['list_key'] = Variable<String>(listKey);
    map['label'] = Variable<String>(label);
    map['sort_order'] = Variable<int>(sortOrder);
    map['hidden'] = Variable<bool>(hidden);
    return map;
  }

  ChoicesCompanion toCompanion(bool nullToAbsent) {
    return ChoicesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      listKey: Value(listKey),
      label: Value(label),
      sortOrder: Value(sortOrder),
      hidden: Value(hidden),
    );
  }

  factory Choice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Choice(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      listKey: serializer.fromJson<String>(json['listKey']),
      label: serializer.fromJson<String>(json['label']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      hidden: serializer.fromJson<bool>(json['hidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'listKey': serializer.toJson<String>(listKey),
      'label': serializer.toJson<String>(label),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'hidden': serializer.toJson<bool>(hidden),
    };
  }

  Choice copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? listKey,
    String? label,
    int? sortOrder,
    bool? hidden,
  }) => Choice(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    listKey: listKey ?? this.listKey,
    label: label ?? this.label,
    sortOrder: sortOrder ?? this.sortOrder,
    hidden: hidden ?? this.hidden,
  );
  Choice copyWithCompanion(ChoicesCompanion data) {
    return Choice(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      listKey: data.listKey.present ? data.listKey.value : this.listKey,
      label: data.label.present ? data.label.value : this.label,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Choice(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('listKey: $listKey, ')
          ..write('label: $label, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    listKey,
    label,
    sortOrder,
    hidden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Choice &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.listKey == this.listKey &&
          other.label == this.label &&
          other.sortOrder == this.sortOrder &&
          other.hidden == this.hidden);
}

class ChoicesCompanion extends UpdateCompanion<Choice> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> listKey;
  final Value<String> label;
  final Value<int> sortOrder;
  final Value<bool> hidden;
  final Value<int> rowid;
  const ChoicesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.listKey = const Value.absent(),
    this.label = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChoicesCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String listKey,
    required String label,
    this.sortOrder = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       listKey = Value(listKey),
       label = Value(label);
  static Insertable<Choice> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? listKey,
    Expression<String>? label,
    Expression<int>? sortOrder,
    Expression<bool>? hidden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (listKey != null) 'list_key': listKey,
      if (label != null) 'label': label,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (hidden != null) 'hidden': hidden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChoicesCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? listKey,
    Value<String>? label,
    Value<int>? sortOrder,
    Value<bool>? hidden,
    Value<int>? rowid,
  }) {
    return ChoicesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      listKey: listKey ?? this.listKey,
      label: label ?? this.label,
      sortOrder: sortOrder ?? this.sortOrder,
      hidden: hidden ?? this.hidden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (listKey.present) {
      map['list_key'] = Variable<String>(listKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChoicesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('listKey: $listKey, ')
          ..write('label: $label, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('hidden: $hidden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, Task> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _areaMeta = const VerificationMeta('area');
  @override
  late final GeneratedColumn<String> area = GeneratedColumn<String>(
    'area',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Allgemein'),
  );
  static const VerificationMeta _horseMeta = const VerificationMeta('horse');
  @override
  late final GeneratedColumn<String> horse = GeneratedColumn<String>(
    'horse',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mittel'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('offen'),
  );
  static const VerificationMeta _dueOnMeta = const VerificationMeta('dueOn');
  @override
  late final GeneratedColumn<String> dueOn = GeneratedColumn<String>(
    'due_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doneOnMeta = const VerificationMeta('doneOn');
  @override
  late final GeneratedColumn<String> doneOn = GeneratedColumn<String>(
    'done_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatMeta = const VerificationMeta('repeat');
  @override
  late final GeneratedColumn<String> repeat = GeneratedColumn<String>(
    'repeat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startMonthMeta = const VerificationMeta(
    'startMonth',
  );
  @override
  late final GeneratedColumn<int> startMonth = GeneratedColumn<int>(
    'start_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderMeta = const VerificationMeta(
    'reminder',
  );
  @override
  late final GeneratedColumn<String> reminder = GeneratedColumn<String>(
    'reminder',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    title,
    area,
    horse,
    priority,
    status,
    dueOn,
    doneOn,
    note,
    repeat,
    dueDay,
    startMonth,
    reminder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Task> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('area')) {
      context.handle(
        _areaMeta,
        area.isAcceptableOrUnknown(data['area']!, _areaMeta),
      );
    }
    if (data.containsKey('horse')) {
      context.handle(
        _horseMeta,
        horse.isAcceptableOrUnknown(data['horse']!, _horseMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('due_on')) {
      context.handle(
        _dueOnMeta,
        dueOn.isAcceptableOrUnknown(data['due_on']!, _dueOnMeta),
      );
    }
    if (data.containsKey('done_on')) {
      context.handle(
        _doneOnMeta,
        doneOn.isAcceptableOrUnknown(data['done_on']!, _doneOnMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('repeat')) {
      context.handle(
        _repeatMeta,
        repeat.isAcceptableOrUnknown(data['repeat']!, _repeatMeta),
      );
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    if (data.containsKey('start_month')) {
      context.handle(
        _startMonthMeta,
        startMonth.isAcceptableOrUnknown(data['start_month']!, _startMonthMeta),
      );
    }
    if (data.containsKey('reminder')) {
      context.handle(
        _reminderMeta,
        reminder.isAcceptableOrUnknown(data['reminder']!, _reminderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Task map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Task(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      area: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area'],
      )!,
      horse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}horse'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      dueOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_on'],
      ),
      doneOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}done_on'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      repeat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat'],
      ),
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      ),
      startMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_month'],
      ),
      reminder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder'],
      ),
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class Task extends DataClass implements Insertable<Task> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String title;
  final String area;
  final String? horse;
  final String priority;
  final String status;
  final String? dueOn;
  final String? doneOn;
  final String? note;
  final String? repeat;
  final int? dueDay;
  final int? startMonth;
  final String? reminder;
  const Task({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.title,
    required this.area,
    this.horse,
    required this.priority,
    required this.status,
    this.dueOn,
    this.doneOn,
    this.note,
    this.repeat,
    this.dueDay,
    this.startMonth,
    this.reminder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['title'] = Variable<String>(title);
    map['area'] = Variable<String>(area);
    if (!nullToAbsent || horse != null) {
      map['horse'] = Variable<String>(horse);
    }
    map['priority'] = Variable<String>(priority);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || dueOn != null) {
      map['due_on'] = Variable<String>(dueOn);
    }
    if (!nullToAbsent || doneOn != null) {
      map['done_on'] = Variable<String>(doneOn);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || repeat != null) {
      map['repeat'] = Variable<String>(repeat);
    }
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || startMonth != null) {
      map['start_month'] = Variable<int>(startMonth);
    }
    if (!nullToAbsent || reminder != null) {
      map['reminder'] = Variable<String>(reminder);
    }
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      title: Value(title),
      area: Value(area),
      horse: horse == null && nullToAbsent
          ? const Value.absent()
          : Value(horse),
      priority: Value(priority),
      status: Value(status),
      dueOn: dueOn == null && nullToAbsent
          ? const Value.absent()
          : Value(dueOn),
      doneOn: doneOn == null && nullToAbsent
          ? const Value.absent()
          : Value(doneOn),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      repeat: repeat == null && nullToAbsent
          ? const Value.absent()
          : Value(repeat),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      startMonth: startMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(startMonth),
      reminder: reminder == null && nullToAbsent
          ? const Value.absent()
          : Value(reminder),
    );
  }

  factory Task.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Task(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      title: serializer.fromJson<String>(json['title']),
      area: serializer.fromJson<String>(json['area']),
      horse: serializer.fromJson<String?>(json['horse']),
      priority: serializer.fromJson<String>(json['priority']),
      status: serializer.fromJson<String>(json['status']),
      dueOn: serializer.fromJson<String?>(json['dueOn']),
      doneOn: serializer.fromJson<String?>(json['doneOn']),
      note: serializer.fromJson<String?>(json['note']),
      repeat: serializer.fromJson<String?>(json['repeat']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      startMonth: serializer.fromJson<int?>(json['startMonth']),
      reminder: serializer.fromJson<String?>(json['reminder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'title': serializer.toJson<String>(title),
      'area': serializer.toJson<String>(area),
      'horse': serializer.toJson<String?>(horse),
      'priority': serializer.toJson<String>(priority),
      'status': serializer.toJson<String>(status),
      'dueOn': serializer.toJson<String?>(dueOn),
      'doneOn': serializer.toJson<String?>(doneOn),
      'note': serializer.toJson<String?>(note),
      'repeat': serializer.toJson<String?>(repeat),
      'dueDay': serializer.toJson<int?>(dueDay),
      'startMonth': serializer.toJson<int?>(startMonth),
      'reminder': serializer.toJson<String?>(reminder),
    };
  }

  Task copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? title,
    String? area,
    Value<String?> horse = const Value.absent(),
    String? priority,
    String? status,
    Value<String?> dueOn = const Value.absent(),
    Value<String?> doneOn = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> repeat = const Value.absent(),
    Value<int?> dueDay = const Value.absent(),
    Value<int?> startMonth = const Value.absent(),
    Value<String?> reminder = const Value.absent(),
  }) => Task(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    title: title ?? this.title,
    area: area ?? this.area,
    horse: horse.present ? horse.value : this.horse,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    dueOn: dueOn.present ? dueOn.value : this.dueOn,
    doneOn: doneOn.present ? doneOn.value : this.doneOn,
    note: note.present ? note.value : this.note,
    repeat: repeat.present ? repeat.value : this.repeat,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    startMonth: startMonth.present ? startMonth.value : this.startMonth,
    reminder: reminder.present ? reminder.value : this.reminder,
  );
  Task copyWithCompanion(TasksCompanion data) {
    return Task(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      title: data.title.present ? data.title.value : this.title,
      area: data.area.present ? data.area.value : this.area,
      horse: data.horse.present ? data.horse.value : this.horse,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      dueOn: data.dueOn.present ? data.dueOn.value : this.dueOn,
      doneOn: data.doneOn.present ? data.doneOn.value : this.doneOn,
      note: data.note.present ? data.note.value : this.note,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      startMonth: data.startMonth.present
          ? data.startMonth.value
          : this.startMonth,
      reminder: data.reminder.present ? data.reminder.value : this.reminder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Task(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('title: $title, ')
          ..write('area: $area, ')
          ..write('horse: $horse, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('dueOn: $dueOn, ')
          ..write('doneOn: $doneOn, ')
          ..write('note: $note, ')
          ..write('repeat: $repeat, ')
          ..write('dueDay: $dueDay, ')
          ..write('startMonth: $startMonth, ')
          ..write('reminder: $reminder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    title,
    area,
    horse,
    priority,
    status,
    dueOn,
    doneOn,
    note,
    repeat,
    dueDay,
    startMonth,
    reminder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Task &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.title == this.title &&
          other.area == this.area &&
          other.horse == this.horse &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.dueOn == this.dueOn &&
          other.doneOn == this.doneOn &&
          other.note == this.note &&
          other.repeat == this.repeat &&
          other.dueDay == this.dueDay &&
          other.startMonth == this.startMonth &&
          other.reminder == this.reminder);
}

class TasksCompanion extends UpdateCompanion<Task> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> title;
  final Value<String> area;
  final Value<String?> horse;
  final Value<String> priority;
  final Value<String> status;
  final Value<String?> dueOn;
  final Value<String?> doneOn;
  final Value<String?> note;
  final Value<String?> repeat;
  final Value<int?> dueDay;
  final Value<int?> startMonth;
  final Value<String?> reminder;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.title = const Value.absent(),
    this.area = const Value.absent(),
    this.horse = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.doneOn = const Value.absent(),
    this.note = const Value.absent(),
    this.repeat = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.startMonth = const Value.absent(),
    this.reminder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String title,
    this.area = const Value.absent(),
    this.horse = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.doneOn = const Value.absent(),
    this.note = const Value.absent(),
    this.repeat = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.startMonth = const Value.absent(),
    this.reminder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       title = Value(title);
  static Insertable<Task> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? title,
    Expression<String>? area,
    Expression<String>? horse,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<String>? dueOn,
    Expression<String>? doneOn,
    Expression<String>? note,
    Expression<String>? repeat,
    Expression<int>? dueDay,
    Expression<int>? startMonth,
    Expression<String>? reminder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (title != null) 'title': title,
      if (area != null) 'area': area,
      if (horse != null) 'horse': horse,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (dueOn != null) 'due_on': dueOn,
      if (doneOn != null) 'done_on': doneOn,
      if (note != null) 'note': note,
      if (repeat != null) 'repeat': repeat,
      if (dueDay != null) 'due_day': dueDay,
      if (startMonth != null) 'start_month': startMonth,
      if (reminder != null) 'reminder': reminder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? title,
    Value<String>? area,
    Value<String?>? horse,
    Value<String>? priority,
    Value<String>? status,
    Value<String?>? dueOn,
    Value<String?>? doneOn,
    Value<String?>? note,
    Value<String?>? repeat,
    Value<int?>? dueDay,
    Value<int?>? startMonth,
    Value<String?>? reminder,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      title: title ?? this.title,
      area: area ?? this.area,
      horse: horse ?? this.horse,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueOn: dueOn ?? this.dueOn,
      doneOn: doneOn ?? this.doneOn,
      note: note ?? this.note,
      repeat: repeat ?? this.repeat,
      dueDay: dueDay ?? this.dueDay,
      startMonth: startMonth ?? this.startMonth,
      reminder: reminder ?? this.reminder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (area.present) {
      map['area'] = Variable<String>(area.value);
    }
    if (horse.present) {
      map['horse'] = Variable<String>(horse.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dueOn.present) {
      map['due_on'] = Variable<String>(dueOn.value);
    }
    if (doneOn.present) {
      map['done_on'] = Variable<String>(doneOn.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(repeat.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (startMonth.present) {
      map['start_month'] = Variable<int>(startMonth.value);
    }
    if (reminder.present) {
      map['reminder'] = Variable<String>(reminder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('title: $title, ')
          ..write('area: $area, ')
          ..write('horse: $horse, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('dueOn: $dueOn, ')
          ..write('doneOn: $doneOn, ')
          ..write('note: $note, ')
          ..write('repeat: $repeat, ')
          ..write('dueDay: $dueDay, ')
          ..write('startMonth: $startMonth, ')
          ..write('reminder: $reminder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMetaTable extends LocalMeta
    with TableInfo<$LocalMetaTable, LocalMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  LocalMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $LocalMetaTable createAlias(String alias) {
    return $LocalMetaTable(attachedDatabase, alias);
  }
}

class LocalMetaData extends DataClass implements Insertable<LocalMetaData> {
  final String key;
  final String value;
  const LocalMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalMetaCompanion toCompanion(bool nullToAbsent) {
    return LocalMetaCompanion(key: Value(key), value: Value(value));
  }

  factory LocalMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  LocalMetaData copyWith({String? key, String? value}) =>
      LocalMetaData(key: key ?? this.key, value: value ?? this.value);
  LocalMetaData copyWithCompanion(LocalMetaCompanion data) {
    return LocalMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class LocalMetaCompanion extends UpdateCompanion<LocalMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const LocalMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<LocalMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return LocalMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HorsesTable extends Horses with TableInfo<$HorsesTable, Horse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HorsesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _breedingNameMeta = const VerificationMeta(
    'breedingName',
  );
  @override
  late final GeneratedColumn<String> breedingName = GeneratedColumn<String>(
    'breeding_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<String> since = GeneratedColumn<String>(
    'since',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _breedMeta = const VerificationMeta('breed');
  @override
  late final GeneratedColumn<String> breed = GeneratedColumn<String>(
    'breed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quirksMeta = const VerificationMeta('quirks');
  @override
  late final GeneratedColumn<String> quirks = GeneratedColumn<String>(
    'quirks',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatherMeta = const VerificationMeta('father');
  @override
  late final GeneratedColumn<String> father = GeneratedColumn<String>(
    'father',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _motherMeta = const VerificationMeta('mother');
  @override
  late final GeneratedColumn<String> mother = GeneratedColumn<String>(
    'mother',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chipMeta = const VerificationMeta('chip');
  @override
  late final GeneratedColumn<String> chip = GeneratedColumn<String>(
    'chip',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _passportMeta = const VerificationMeta(
    'passport',
  );
  @override
  late final GeneratedColumn<String> passport = GeneratedColumn<String>(
    'passport',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stableMeta = const VerificationMeta('stable');
  @override
  late final GeneratedColumn<String> stable = GeneratedColumn<String>(
    'stable',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vetMeta = const VerificationMeta('vet');
  @override
  late final GeneratedColumn<String> vet = GeneratedColumn<String>(
    'vet',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _farrierMeta = const VerificationMeta(
    'farrier',
  );
  @override
  late final GeneratedColumn<String> farrier = GeneratedColumn<String>(
    'farrier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _insuranceMeta = const VerificationMeta(
    'insurance',
  );
  @override
  late final GeneratedColumn<String> insurance = GeneratedColumn<String>(
    'insurance',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emergencyMeta = const VerificationMeta(
    'emergency',
  );
  @override
  late final GeneratedColumn<String> emergency = GeneratedColumn<String>(
    'emergency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalsMeta = const VerificationMeta('goals');
  @override
  late final GeneratedColumn<String> goals = GeneratedColumn<String>(
    'goals',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<String> photo = GeneratedColumn<String>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    name,
    breedingName,
    status,
    since,
    place,
    breed,
    sex,
    birthYear,
    owner,
    level,
    quirks,
    father,
    mother,
    chip,
    passport,
    stable,
    vet,
    farrier,
    insurance,
    emergency,
    goals,
    photo,
    favorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'horses';
  @override
  VerificationContext validateIntegrity(
    Insertable<Horse> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('breeding_name')) {
      context.handle(
        _breedingNameMeta,
        breedingName.isAcceptableOrUnknown(
          data['breeding_name']!,
          _breedingNameMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('since')) {
      context.handle(
        _sinceMeta,
        since.isAcceptableOrUnknown(data['since']!, _sinceMeta),
      );
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('breed')) {
      context.handle(
        _breedMeta,
        breed.isAcceptableOrUnknown(data['breed']!, _breedMeta),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    }
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('quirks')) {
      context.handle(
        _quirksMeta,
        quirks.isAcceptableOrUnknown(data['quirks']!, _quirksMeta),
      );
    }
    if (data.containsKey('father')) {
      context.handle(
        _fatherMeta,
        father.isAcceptableOrUnknown(data['father']!, _fatherMeta),
      );
    }
    if (data.containsKey('mother')) {
      context.handle(
        _motherMeta,
        mother.isAcceptableOrUnknown(data['mother']!, _motherMeta),
      );
    }
    if (data.containsKey('chip')) {
      context.handle(
        _chipMeta,
        chip.isAcceptableOrUnknown(data['chip']!, _chipMeta),
      );
    }
    if (data.containsKey('passport')) {
      context.handle(
        _passportMeta,
        passport.isAcceptableOrUnknown(data['passport']!, _passportMeta),
      );
    }
    if (data.containsKey('stable')) {
      context.handle(
        _stableMeta,
        stable.isAcceptableOrUnknown(data['stable']!, _stableMeta),
      );
    }
    if (data.containsKey('vet')) {
      context.handle(
        _vetMeta,
        vet.isAcceptableOrUnknown(data['vet']!, _vetMeta),
      );
    }
    if (data.containsKey('farrier')) {
      context.handle(
        _farrierMeta,
        farrier.isAcceptableOrUnknown(data['farrier']!, _farrierMeta),
      );
    }
    if (data.containsKey('insurance')) {
      context.handle(
        _insuranceMeta,
        insurance.isAcceptableOrUnknown(data['insurance']!, _insuranceMeta),
      );
    }
    if (data.containsKey('emergency')) {
      context.handle(
        _emergencyMeta,
        emergency.isAcceptableOrUnknown(data['emergency']!, _emergencyMeta),
      );
    }
    if (data.containsKey('goals')) {
      context.handle(
        _goalsMeta,
        goals.isAcceptableOrUnknown(data['goals']!, _goalsMeta),
      );
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Horse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Horse(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      breedingName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breeding_name'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      since: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}since'],
      ),
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      breed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed'],
      ),
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      ),
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_year'],
      ),
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      ),
      quirks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quirks'],
      ),
      father: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}father'],
      ),
      mother: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mother'],
      ),
      chip: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chip'],
      ),
      passport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}passport'],
      ),
      stable: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stable'],
      ),
      vet: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vet'],
      ),
      farrier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farrier'],
      ),
      insurance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}insurance'],
      ),
      emergency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emergency'],
      ),
      goals: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goals'],
      ),
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo'],
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
    );
  }

  @override
  $HorsesTable createAlias(String alias) {
    return $HorsesTable(attachedDatabase, alias);
  }
}

class Horse extends DataClass implements Insertable<Horse> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String name;
  final String? breedingName;
  final String? status;
  final String? since;
  final String? place;
  final String? breed;
  final String? sex;
  final int? birthYear;
  final String? owner;
  final String? level;
  final String? quirks;
  final String? father;
  final String? mother;
  final String? chip;
  final String? passport;
  final String? stable;
  final String? vet;
  final String? farrier;
  final String? insurance;
  final String? emergency;
  final String? goals;
  final String? photo;
  final bool favorite;
  const Horse({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.name,
    this.breedingName,
    this.status,
    this.since,
    this.place,
    this.breed,
    this.sex,
    this.birthYear,
    this.owner,
    this.level,
    this.quirks,
    this.father,
    this.mother,
    this.chip,
    this.passport,
    this.stable,
    this.vet,
    this.farrier,
    this.insurance,
    this.emergency,
    this.goals,
    this.photo,
    required this.favorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || breedingName != null) {
      map['breeding_name'] = Variable<String>(breedingName);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || since != null) {
      map['since'] = Variable<String>(since);
    }
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || breed != null) {
      map['breed'] = Variable<String>(breed);
    }
    if (!nullToAbsent || sex != null) {
      map['sex'] = Variable<String>(sex);
    }
    if (!nullToAbsent || birthYear != null) {
      map['birth_year'] = Variable<int>(birthYear);
    }
    if (!nullToAbsent || owner != null) {
      map['owner'] = Variable<String>(owner);
    }
    if (!nullToAbsent || level != null) {
      map['level'] = Variable<String>(level);
    }
    if (!nullToAbsent || quirks != null) {
      map['quirks'] = Variable<String>(quirks);
    }
    if (!nullToAbsent || father != null) {
      map['father'] = Variable<String>(father);
    }
    if (!nullToAbsent || mother != null) {
      map['mother'] = Variable<String>(mother);
    }
    if (!nullToAbsent || chip != null) {
      map['chip'] = Variable<String>(chip);
    }
    if (!nullToAbsent || passport != null) {
      map['passport'] = Variable<String>(passport);
    }
    if (!nullToAbsent || stable != null) {
      map['stable'] = Variable<String>(stable);
    }
    if (!nullToAbsent || vet != null) {
      map['vet'] = Variable<String>(vet);
    }
    if (!nullToAbsent || farrier != null) {
      map['farrier'] = Variable<String>(farrier);
    }
    if (!nullToAbsent || insurance != null) {
      map['insurance'] = Variable<String>(insurance);
    }
    if (!nullToAbsent || emergency != null) {
      map['emergency'] = Variable<String>(emergency);
    }
    if (!nullToAbsent || goals != null) {
      map['goals'] = Variable<String>(goals);
    }
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<String>(photo);
    }
    map['favorite'] = Variable<bool>(favorite);
    return map;
  }

  HorsesCompanion toCompanion(bool nullToAbsent) {
    return HorsesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      name: Value(name),
      breedingName: breedingName == null && nullToAbsent
          ? const Value.absent()
          : Value(breedingName),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      since: since == null && nullToAbsent
          ? const Value.absent()
          : Value(since),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      breed: breed == null && nullToAbsent
          ? const Value.absent()
          : Value(breed),
      sex: sex == null && nullToAbsent ? const Value.absent() : Value(sex),
      birthYear: birthYear == null && nullToAbsent
          ? const Value.absent()
          : Value(birthYear),
      owner: owner == null && nullToAbsent
          ? const Value.absent()
          : Value(owner),
      level: level == null && nullToAbsent
          ? const Value.absent()
          : Value(level),
      quirks: quirks == null && nullToAbsent
          ? const Value.absent()
          : Value(quirks),
      father: father == null && nullToAbsent
          ? const Value.absent()
          : Value(father),
      mother: mother == null && nullToAbsent
          ? const Value.absent()
          : Value(mother),
      chip: chip == null && nullToAbsent ? const Value.absent() : Value(chip),
      passport: passport == null && nullToAbsent
          ? const Value.absent()
          : Value(passport),
      stable: stable == null && nullToAbsent
          ? const Value.absent()
          : Value(stable),
      vet: vet == null && nullToAbsent ? const Value.absent() : Value(vet),
      farrier: farrier == null && nullToAbsent
          ? const Value.absent()
          : Value(farrier),
      insurance: insurance == null && nullToAbsent
          ? const Value.absent()
          : Value(insurance),
      emergency: emergency == null && nullToAbsent
          ? const Value.absent()
          : Value(emergency),
      goals: goals == null && nullToAbsent
          ? const Value.absent()
          : Value(goals),
      photo: photo == null && nullToAbsent
          ? const Value.absent()
          : Value(photo),
      favorite: Value(favorite),
    );
  }

  factory Horse.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Horse(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      name: serializer.fromJson<String>(json['name']),
      breedingName: serializer.fromJson<String?>(json['breedingName']),
      status: serializer.fromJson<String?>(json['status']),
      since: serializer.fromJson<String?>(json['since']),
      place: serializer.fromJson<String?>(json['place']),
      breed: serializer.fromJson<String?>(json['breed']),
      sex: serializer.fromJson<String?>(json['sex']),
      birthYear: serializer.fromJson<int?>(json['birthYear']),
      owner: serializer.fromJson<String?>(json['owner']),
      level: serializer.fromJson<String?>(json['level']),
      quirks: serializer.fromJson<String?>(json['quirks']),
      father: serializer.fromJson<String?>(json['father']),
      mother: serializer.fromJson<String?>(json['mother']),
      chip: serializer.fromJson<String?>(json['chip']),
      passport: serializer.fromJson<String?>(json['passport']),
      stable: serializer.fromJson<String?>(json['stable']),
      vet: serializer.fromJson<String?>(json['vet']),
      farrier: serializer.fromJson<String?>(json['farrier']),
      insurance: serializer.fromJson<String?>(json['insurance']),
      emergency: serializer.fromJson<String?>(json['emergency']),
      goals: serializer.fromJson<String?>(json['goals']),
      photo: serializer.fromJson<String?>(json['photo']),
      favorite: serializer.fromJson<bool>(json['favorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'name': serializer.toJson<String>(name),
      'breedingName': serializer.toJson<String?>(breedingName),
      'status': serializer.toJson<String?>(status),
      'since': serializer.toJson<String?>(since),
      'place': serializer.toJson<String?>(place),
      'breed': serializer.toJson<String?>(breed),
      'sex': serializer.toJson<String?>(sex),
      'birthYear': serializer.toJson<int?>(birthYear),
      'owner': serializer.toJson<String?>(owner),
      'level': serializer.toJson<String?>(level),
      'quirks': serializer.toJson<String?>(quirks),
      'father': serializer.toJson<String?>(father),
      'mother': serializer.toJson<String?>(mother),
      'chip': serializer.toJson<String?>(chip),
      'passport': serializer.toJson<String?>(passport),
      'stable': serializer.toJson<String?>(stable),
      'vet': serializer.toJson<String?>(vet),
      'farrier': serializer.toJson<String?>(farrier),
      'insurance': serializer.toJson<String?>(insurance),
      'emergency': serializer.toJson<String?>(emergency),
      'goals': serializer.toJson<String?>(goals),
      'photo': serializer.toJson<String?>(photo),
      'favorite': serializer.toJson<bool>(favorite),
    };
  }

  Horse copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? name,
    Value<String?> breedingName = const Value.absent(),
    Value<String?> status = const Value.absent(),
    Value<String?> since = const Value.absent(),
    Value<String?> place = const Value.absent(),
    Value<String?> breed = const Value.absent(),
    Value<String?> sex = const Value.absent(),
    Value<int?> birthYear = const Value.absent(),
    Value<String?> owner = const Value.absent(),
    Value<String?> level = const Value.absent(),
    Value<String?> quirks = const Value.absent(),
    Value<String?> father = const Value.absent(),
    Value<String?> mother = const Value.absent(),
    Value<String?> chip = const Value.absent(),
    Value<String?> passport = const Value.absent(),
    Value<String?> stable = const Value.absent(),
    Value<String?> vet = const Value.absent(),
    Value<String?> farrier = const Value.absent(),
    Value<String?> insurance = const Value.absent(),
    Value<String?> emergency = const Value.absent(),
    Value<String?> goals = const Value.absent(),
    Value<String?> photo = const Value.absent(),
    bool? favorite,
  }) => Horse(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    name: name ?? this.name,
    breedingName: breedingName.present ? breedingName.value : this.breedingName,
    status: status.present ? status.value : this.status,
    since: since.present ? since.value : this.since,
    place: place.present ? place.value : this.place,
    breed: breed.present ? breed.value : this.breed,
    sex: sex.present ? sex.value : this.sex,
    birthYear: birthYear.present ? birthYear.value : this.birthYear,
    owner: owner.present ? owner.value : this.owner,
    level: level.present ? level.value : this.level,
    quirks: quirks.present ? quirks.value : this.quirks,
    father: father.present ? father.value : this.father,
    mother: mother.present ? mother.value : this.mother,
    chip: chip.present ? chip.value : this.chip,
    passport: passport.present ? passport.value : this.passport,
    stable: stable.present ? stable.value : this.stable,
    vet: vet.present ? vet.value : this.vet,
    farrier: farrier.present ? farrier.value : this.farrier,
    insurance: insurance.present ? insurance.value : this.insurance,
    emergency: emergency.present ? emergency.value : this.emergency,
    goals: goals.present ? goals.value : this.goals,
    photo: photo.present ? photo.value : this.photo,
    favorite: favorite ?? this.favorite,
  );
  Horse copyWithCompanion(HorsesCompanion data) {
    return Horse(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      name: data.name.present ? data.name.value : this.name,
      breedingName: data.breedingName.present
          ? data.breedingName.value
          : this.breedingName,
      status: data.status.present ? data.status.value : this.status,
      since: data.since.present ? data.since.value : this.since,
      place: data.place.present ? data.place.value : this.place,
      breed: data.breed.present ? data.breed.value : this.breed,
      sex: data.sex.present ? data.sex.value : this.sex,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      owner: data.owner.present ? data.owner.value : this.owner,
      level: data.level.present ? data.level.value : this.level,
      quirks: data.quirks.present ? data.quirks.value : this.quirks,
      father: data.father.present ? data.father.value : this.father,
      mother: data.mother.present ? data.mother.value : this.mother,
      chip: data.chip.present ? data.chip.value : this.chip,
      passport: data.passport.present ? data.passport.value : this.passport,
      stable: data.stable.present ? data.stable.value : this.stable,
      vet: data.vet.present ? data.vet.value : this.vet,
      farrier: data.farrier.present ? data.farrier.value : this.farrier,
      insurance: data.insurance.present ? data.insurance.value : this.insurance,
      emergency: data.emergency.present ? data.emergency.value : this.emergency,
      goals: data.goals.present ? data.goals.value : this.goals,
      photo: data.photo.present ? data.photo.value : this.photo,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Horse(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('name: $name, ')
          ..write('breedingName: $breedingName, ')
          ..write('status: $status, ')
          ..write('since: $since, ')
          ..write('place: $place, ')
          ..write('breed: $breed, ')
          ..write('sex: $sex, ')
          ..write('birthYear: $birthYear, ')
          ..write('owner: $owner, ')
          ..write('level: $level, ')
          ..write('quirks: $quirks, ')
          ..write('father: $father, ')
          ..write('mother: $mother, ')
          ..write('chip: $chip, ')
          ..write('passport: $passport, ')
          ..write('stable: $stable, ')
          ..write('vet: $vet, ')
          ..write('farrier: $farrier, ')
          ..write('insurance: $insurance, ')
          ..write('emergency: $emergency, ')
          ..write('goals: $goals, ')
          ..write('photo: $photo, ')
          ..write('favorite: $favorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    name,
    breedingName,
    status,
    since,
    place,
    breed,
    sex,
    birthYear,
    owner,
    level,
    quirks,
    father,
    mother,
    chip,
    passport,
    stable,
    vet,
    farrier,
    insurance,
    emergency,
    goals,
    photo,
    favorite,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Horse &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.name == this.name &&
          other.breedingName == this.breedingName &&
          other.status == this.status &&
          other.since == this.since &&
          other.place == this.place &&
          other.breed == this.breed &&
          other.sex == this.sex &&
          other.birthYear == this.birthYear &&
          other.owner == this.owner &&
          other.level == this.level &&
          other.quirks == this.quirks &&
          other.father == this.father &&
          other.mother == this.mother &&
          other.chip == this.chip &&
          other.passport == this.passport &&
          other.stable == this.stable &&
          other.vet == this.vet &&
          other.farrier == this.farrier &&
          other.insurance == this.insurance &&
          other.emergency == this.emergency &&
          other.goals == this.goals &&
          other.photo == this.photo &&
          other.favorite == this.favorite);
}

class HorsesCompanion extends UpdateCompanion<Horse> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> name;
  final Value<String?> breedingName;
  final Value<String?> status;
  final Value<String?> since;
  final Value<String?> place;
  final Value<String?> breed;
  final Value<String?> sex;
  final Value<int?> birthYear;
  final Value<String?> owner;
  final Value<String?> level;
  final Value<String?> quirks;
  final Value<String?> father;
  final Value<String?> mother;
  final Value<String?> chip;
  final Value<String?> passport;
  final Value<String?> stable;
  final Value<String?> vet;
  final Value<String?> farrier;
  final Value<String?> insurance;
  final Value<String?> emergency;
  final Value<String?> goals;
  final Value<String?> photo;
  final Value<bool> favorite;
  final Value<int> rowid;
  const HorsesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.name = const Value.absent(),
    this.breedingName = const Value.absent(),
    this.status = const Value.absent(),
    this.since = const Value.absent(),
    this.place = const Value.absent(),
    this.breed = const Value.absent(),
    this.sex = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.owner = const Value.absent(),
    this.level = const Value.absent(),
    this.quirks = const Value.absent(),
    this.father = const Value.absent(),
    this.mother = const Value.absent(),
    this.chip = const Value.absent(),
    this.passport = const Value.absent(),
    this.stable = const Value.absent(),
    this.vet = const Value.absent(),
    this.farrier = const Value.absent(),
    this.insurance = const Value.absent(),
    this.emergency = const Value.absent(),
    this.goals = const Value.absent(),
    this.photo = const Value.absent(),
    this.favorite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HorsesCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String name,
    this.breedingName = const Value.absent(),
    this.status = const Value.absent(),
    this.since = const Value.absent(),
    this.place = const Value.absent(),
    this.breed = const Value.absent(),
    this.sex = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.owner = const Value.absent(),
    this.level = const Value.absent(),
    this.quirks = const Value.absent(),
    this.father = const Value.absent(),
    this.mother = const Value.absent(),
    this.chip = const Value.absent(),
    this.passport = const Value.absent(),
    this.stable = const Value.absent(),
    this.vet = const Value.absent(),
    this.farrier = const Value.absent(),
    this.insurance = const Value.absent(),
    this.emergency = const Value.absent(),
    this.goals = const Value.absent(),
    this.photo = const Value.absent(),
    this.favorite = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       name = Value(name);
  static Insertable<Horse> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? name,
    Expression<String>? breedingName,
    Expression<String>? status,
    Expression<String>? since,
    Expression<String>? place,
    Expression<String>? breed,
    Expression<String>? sex,
    Expression<int>? birthYear,
    Expression<String>? owner,
    Expression<String>? level,
    Expression<String>? quirks,
    Expression<String>? father,
    Expression<String>? mother,
    Expression<String>? chip,
    Expression<String>? passport,
    Expression<String>? stable,
    Expression<String>? vet,
    Expression<String>? farrier,
    Expression<String>? insurance,
    Expression<String>? emergency,
    Expression<String>? goals,
    Expression<String>? photo,
    Expression<bool>? favorite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (name != null) 'name': name,
      if (breedingName != null) 'breeding_name': breedingName,
      if (status != null) 'status': status,
      if (since != null) 'since': since,
      if (place != null) 'place': place,
      if (breed != null) 'breed': breed,
      if (sex != null) 'sex': sex,
      if (birthYear != null) 'birth_year': birthYear,
      if (owner != null) 'owner': owner,
      if (level != null) 'level': level,
      if (quirks != null) 'quirks': quirks,
      if (father != null) 'father': father,
      if (mother != null) 'mother': mother,
      if (chip != null) 'chip': chip,
      if (passport != null) 'passport': passport,
      if (stable != null) 'stable': stable,
      if (vet != null) 'vet': vet,
      if (farrier != null) 'farrier': farrier,
      if (insurance != null) 'insurance': insurance,
      if (emergency != null) 'emergency': emergency,
      if (goals != null) 'goals': goals,
      if (photo != null) 'photo': photo,
      if (favorite != null) 'favorite': favorite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HorsesCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? name,
    Value<String?>? breedingName,
    Value<String?>? status,
    Value<String?>? since,
    Value<String?>? place,
    Value<String?>? breed,
    Value<String?>? sex,
    Value<int?>? birthYear,
    Value<String?>? owner,
    Value<String?>? level,
    Value<String?>? quirks,
    Value<String?>? father,
    Value<String?>? mother,
    Value<String?>? chip,
    Value<String?>? passport,
    Value<String?>? stable,
    Value<String?>? vet,
    Value<String?>? farrier,
    Value<String?>? insurance,
    Value<String?>? emergency,
    Value<String?>? goals,
    Value<String?>? photo,
    Value<bool>? favorite,
    Value<int>? rowid,
  }) {
    return HorsesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      name: name ?? this.name,
      breedingName: breedingName ?? this.breedingName,
      status: status ?? this.status,
      since: since ?? this.since,
      place: place ?? this.place,
      breed: breed ?? this.breed,
      sex: sex ?? this.sex,
      birthYear: birthYear ?? this.birthYear,
      owner: owner ?? this.owner,
      level: level ?? this.level,
      quirks: quirks ?? this.quirks,
      father: father ?? this.father,
      mother: mother ?? this.mother,
      chip: chip ?? this.chip,
      passport: passport ?? this.passport,
      stable: stable ?? this.stable,
      vet: vet ?? this.vet,
      farrier: farrier ?? this.farrier,
      insurance: insurance ?? this.insurance,
      emergency: emergency ?? this.emergency,
      goals: goals ?? this.goals,
      photo: photo ?? this.photo,
      favorite: favorite ?? this.favorite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (breedingName.present) {
      map['breeding_name'] = Variable<String>(breedingName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (since.present) {
      map['since'] = Variable<String>(since.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (breed.present) {
      map['breed'] = Variable<String>(breed.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (quirks.present) {
      map['quirks'] = Variable<String>(quirks.value);
    }
    if (father.present) {
      map['father'] = Variable<String>(father.value);
    }
    if (mother.present) {
      map['mother'] = Variable<String>(mother.value);
    }
    if (chip.present) {
      map['chip'] = Variable<String>(chip.value);
    }
    if (passport.present) {
      map['passport'] = Variable<String>(passport.value);
    }
    if (stable.present) {
      map['stable'] = Variable<String>(stable.value);
    }
    if (vet.present) {
      map['vet'] = Variable<String>(vet.value);
    }
    if (farrier.present) {
      map['farrier'] = Variable<String>(farrier.value);
    }
    if (insurance.present) {
      map['insurance'] = Variable<String>(insurance.value);
    }
    if (emergency.present) {
      map['emergency'] = Variable<String>(emergency.value);
    }
    if (goals.present) {
      map['goals'] = Variable<String>(goals.value);
    }
    if (photo.present) {
      map['photo'] = Variable<String>(photo.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HorsesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('name: $name, ')
          ..write('breedingName: $breedingName, ')
          ..write('status: $status, ')
          ..write('since: $since, ')
          ..write('place: $place, ')
          ..write('breed: $breed, ')
          ..write('sex: $sex, ')
          ..write('birthYear: $birthYear, ')
          ..write('owner: $owner, ')
          ..write('level: $level, ')
          ..write('quirks: $quirks, ')
          ..write('father: $father, ')
          ..write('mother: $mother, ')
          ..write('chip: $chip, ')
          ..write('passport: $passport, ')
          ..write('stable: $stable, ')
          ..write('vet: $vet, ')
          ..write('farrier: $farrier, ')
          ..write('insurance: $insurance, ')
          ..write('emergency: $emergency, ')
          ..write('goals: $goals, ')
          ..write('photo: $photo, ')
          ..write('favorite: $favorite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HorsePhotosTable extends HorsePhotos
    with TableInfo<$HorsePhotosTable, HorsePhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HorsePhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _horseIdMeta = const VerificationMeta(
    'horseId',
  );
  @override
  late final GeneratedColumn<String> horseId = GeneratedColumn<String>(
    'horse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    horseId,
    image,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'horse_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<HorsePhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('horse_id')) {
      context.handle(
        _horseIdMeta,
        horseId.isAcceptableOrUnknown(data['horse_id']!, _horseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_horseIdMeta);
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    } else if (isInserting) {
      context.missing(_imageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HorsePhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HorsePhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      horseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}horse_id'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      )!,
    );
  }

  @override
  $HorsePhotosTable createAlias(String alias) {
    return $HorsePhotosTable(attachedDatabase, alias);
  }
}

class HorsePhoto extends DataClass implements Insertable<HorsePhoto> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String horseId;
  final String image;
  const HorsePhoto({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.horseId,
    required this.image,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['horse_id'] = Variable<String>(horseId);
    map['image'] = Variable<String>(image);
    return map;
  }

  HorsePhotosCompanion toCompanion(bool nullToAbsent) {
    return HorsePhotosCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      horseId: Value(horseId),
      image: Value(image),
    );
  }

  factory HorsePhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HorsePhoto(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      horseId: serializer.fromJson<String>(json['horseId']),
      image: serializer.fromJson<String>(json['image']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'horseId': serializer.toJson<String>(horseId),
      'image': serializer.toJson<String>(image),
    };
  }

  HorsePhoto copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? horseId,
    String? image,
  }) => HorsePhoto(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    horseId: horseId ?? this.horseId,
    image: image ?? this.image,
  );
  HorsePhoto copyWithCompanion(HorsePhotosCompanion data) {
    return HorsePhoto(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      horseId: data.horseId.present ? data.horseId.value : this.horseId,
      image: data.image.present ? data.image.value : this.image,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HorsePhoto(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('horseId: $horseId, ')
          ..write('image: $image')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    horseId,
    image,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HorsePhoto &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.horseId == this.horseId &&
          other.image == this.image);
}

class HorsePhotosCompanion extends UpdateCompanion<HorsePhoto> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> horseId;
  final Value<String> image;
  final Value<int> rowid;
  const HorsePhotosCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.horseId = const Value.absent(),
    this.image = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HorsePhotosCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String horseId,
    required String image,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       horseId = Value(horseId),
       image = Value(image);
  static Insertable<HorsePhoto> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? horseId,
    Expression<String>? image,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (horseId != null) 'horse_id': horseId,
      if (image != null) 'image': image,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HorsePhotosCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? horseId,
    Value<String>? image,
    Value<int>? rowid,
  }) {
    return HorsePhotosCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      horseId: horseId ?? this.horseId,
      image: image ?? this.image,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (horseId.present) {
      map['horse_id'] = Variable<String>(horseId.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HorsePhotosCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('horseId: $horseId, ')
          ..write('image: $image, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HorseHealthTable extends HorseHealth
    with TableInfo<$HorseHealthTable, HorseHealthData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HorseHealthTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _horseIdMeta = const VerificationMeta(
    'horseId',
  );
  @override
  late final GeneratedColumn<String> horseId = GeneratedColumn<String>(
    'horse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastOnMeta = const VerificationMeta('lastOn');
  @override
  late final GeneratedColumn<String> lastOn = GeneratedColumn<String>(
    'last_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intervalWeeksMeta = const VerificationMeta(
    'intervalWeeks',
  );
  @override
  late final GeneratedColumn<int> intervalWeeks = GeneratedColumn<int>(
    'interval_weeks',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    horseId,
    kind,
    lastOn,
    intervalWeeks,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'horse_health';
  @override
  VerificationContext validateIntegrity(
    Insertable<HorseHealthData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('horse_id')) {
      context.handle(
        _horseIdMeta,
        horseId.isAcceptableOrUnknown(data['horse_id']!, _horseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_horseIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('last_on')) {
      context.handle(
        _lastOnMeta,
        lastOn.isAcceptableOrUnknown(data['last_on']!, _lastOnMeta),
      );
    }
    if (data.containsKey('interval_weeks')) {
      context.handle(
        _intervalWeeksMeta,
        intervalWeeks.isAcceptableOrUnknown(
          data['interval_weeks']!,
          _intervalWeeksMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HorseHealthData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HorseHealthData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      horseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}horse_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      lastOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_on'],
      ),
      intervalWeeks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_weeks'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $HorseHealthTable createAlias(String alias) {
    return $HorseHealthTable(attachedDatabase, alias);
  }
}

class HorseHealthData extends DataClass implements Insertable<HorseHealthData> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String horseId;
  final String kind;
  final String? lastOn;
  final int? intervalWeeks;
  final String? note;
  const HorseHealthData({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.horseId,
    required this.kind,
    this.lastOn,
    this.intervalWeeks,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['horse_id'] = Variable<String>(horseId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || lastOn != null) {
      map['last_on'] = Variable<String>(lastOn);
    }
    if (!nullToAbsent || intervalWeeks != null) {
      map['interval_weeks'] = Variable<int>(intervalWeeks);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  HorseHealthCompanion toCompanion(bool nullToAbsent) {
    return HorseHealthCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      horseId: Value(horseId),
      kind: Value(kind),
      lastOn: lastOn == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOn),
      intervalWeeks: intervalWeeks == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalWeeks),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory HorseHealthData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HorseHealthData(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      horseId: serializer.fromJson<String>(json['horseId']),
      kind: serializer.fromJson<String>(json['kind']),
      lastOn: serializer.fromJson<String?>(json['lastOn']),
      intervalWeeks: serializer.fromJson<int?>(json['intervalWeeks']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'horseId': serializer.toJson<String>(horseId),
      'kind': serializer.toJson<String>(kind),
      'lastOn': serializer.toJson<String?>(lastOn),
      'intervalWeeks': serializer.toJson<int?>(intervalWeeks),
      'note': serializer.toJson<String?>(note),
    };
  }

  HorseHealthData copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? horseId,
    String? kind,
    Value<String?> lastOn = const Value.absent(),
    Value<int?> intervalWeeks = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => HorseHealthData(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    horseId: horseId ?? this.horseId,
    kind: kind ?? this.kind,
    lastOn: lastOn.present ? lastOn.value : this.lastOn,
    intervalWeeks: intervalWeeks.present
        ? intervalWeeks.value
        : this.intervalWeeks,
    note: note.present ? note.value : this.note,
  );
  HorseHealthData copyWithCompanion(HorseHealthCompanion data) {
    return HorseHealthData(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      horseId: data.horseId.present ? data.horseId.value : this.horseId,
      kind: data.kind.present ? data.kind.value : this.kind,
      lastOn: data.lastOn.present ? data.lastOn.value : this.lastOn,
      intervalWeeks: data.intervalWeeks.present
          ? data.intervalWeeks.value
          : this.intervalWeeks,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HorseHealthData(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('horseId: $horseId, ')
          ..write('kind: $kind, ')
          ..write('lastOn: $lastOn, ')
          ..write('intervalWeeks: $intervalWeeks, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    horseId,
    kind,
    lastOn,
    intervalWeeks,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HorseHealthData &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.horseId == this.horseId &&
          other.kind == this.kind &&
          other.lastOn == this.lastOn &&
          other.intervalWeeks == this.intervalWeeks &&
          other.note == this.note);
}

class HorseHealthCompanion extends UpdateCompanion<HorseHealthData> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> horseId;
  final Value<String> kind;
  final Value<String?> lastOn;
  final Value<int?> intervalWeeks;
  final Value<String?> note;
  final Value<int> rowid;
  const HorseHealthCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.horseId = const Value.absent(),
    this.kind = const Value.absent(),
    this.lastOn = const Value.absent(),
    this.intervalWeeks = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HorseHealthCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String horseId,
    required String kind,
    this.lastOn = const Value.absent(),
    this.intervalWeeks = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       horseId = Value(horseId),
       kind = Value(kind);
  static Insertable<HorseHealthData> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? horseId,
    Expression<String>? kind,
    Expression<String>? lastOn,
    Expression<int>? intervalWeeks,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (horseId != null) 'horse_id': horseId,
      if (kind != null) 'kind': kind,
      if (lastOn != null) 'last_on': lastOn,
      if (intervalWeeks != null) 'interval_weeks': intervalWeeks,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HorseHealthCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? horseId,
    Value<String>? kind,
    Value<String?>? lastOn,
    Value<int?>? intervalWeeks,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return HorseHealthCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      horseId: horseId ?? this.horseId,
      kind: kind ?? this.kind,
      lastOn: lastOn ?? this.lastOn,
      intervalWeeks: intervalWeeks ?? this.intervalWeeks,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (horseId.present) {
      map['horse_id'] = Variable<String>(horseId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (lastOn.present) {
      map['last_on'] = Variable<String>(lastOn.value);
    }
    if (intervalWeeks.present) {
      map['interval_weeks'] = Variable<int>(intervalWeeks.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HorseHealthCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('horseId: $horseId, ')
          ..write('kind: $kind, ')
          ..write('lastOn: $lastOn, ')
          ..write('intervalWeeks: $intervalWeeks, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HorseWeightsTable extends HorseWeights
    with TableInfo<$HorseWeightsTable, HorseWeight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HorseWeightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _horseIdMeta = const VerificationMeta(
    'horseId',
  );
  @override
  late final GeneratedColumn<String> horseId = GeneratedColumn<String>(
    'horse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onMeta = const VerificationMeta('on');
  @override
  late final GeneratedColumn<String> on = GeneratedColumn<String>(
    'on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kgMeta = const VerificationMeta('kg');
  @override
  late final GeneratedColumn<double> kg = GeneratedColumn<double>(
    'kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    horseId,
    on,
    kg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'horse_weights';
  @override
  VerificationContext validateIntegrity(
    Insertable<HorseWeight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('horse_id')) {
      context.handle(
        _horseIdMeta,
        horseId.isAcceptableOrUnknown(data['horse_id']!, _horseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_horseIdMeta);
    }
    if (data.containsKey('on')) {
      context.handle(_onMeta, on.isAcceptableOrUnknown(data['on']!, _onMeta));
    } else if (isInserting) {
      context.missing(_onMeta);
    }
    if (data.containsKey('kg')) {
      context.handle(_kgMeta, kg.isAcceptableOrUnknown(data['kg']!, _kgMeta));
    } else if (isInserting) {
      context.missing(_kgMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HorseWeight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HorseWeight(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      horseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}horse_id'],
      )!,
      on: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}on'],
      )!,
      kg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kg'],
      )!,
    );
  }

  @override
  $HorseWeightsTable createAlias(String alias) {
    return $HorseWeightsTable(attachedDatabase, alias);
  }
}

class HorseWeight extends DataClass implements Insertable<HorseWeight> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String horseId;
  final String on;
  final double kg;
  const HorseWeight({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.horseId,
    required this.on,
    required this.kg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['horse_id'] = Variable<String>(horseId);
    map['on'] = Variable<String>(on);
    map['kg'] = Variable<double>(kg);
    return map;
  }

  HorseWeightsCompanion toCompanion(bool nullToAbsent) {
    return HorseWeightsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      horseId: Value(horseId),
      on: Value(on),
      kg: Value(kg),
    );
  }

  factory HorseWeight.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HorseWeight(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      horseId: serializer.fromJson<String>(json['horseId']),
      on: serializer.fromJson<String>(json['on']),
      kg: serializer.fromJson<double>(json['kg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'horseId': serializer.toJson<String>(horseId),
      'on': serializer.toJson<String>(on),
      'kg': serializer.toJson<double>(kg),
    };
  }

  HorseWeight copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? horseId,
    String? on,
    double? kg,
  }) => HorseWeight(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    horseId: horseId ?? this.horseId,
    on: on ?? this.on,
    kg: kg ?? this.kg,
  );
  HorseWeight copyWithCompanion(HorseWeightsCompanion data) {
    return HorseWeight(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      horseId: data.horseId.present ? data.horseId.value : this.horseId,
      on: data.on.present ? data.on.value : this.on,
      kg: data.kg.present ? data.kg.value : this.kg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HorseWeight(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('horseId: $horseId, ')
          ..write('on: $on, ')
          ..write('kg: $kg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    horseId,
    on,
    kg,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HorseWeight &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.horseId == this.horseId &&
          other.on == this.on &&
          other.kg == this.kg);
}

class HorseWeightsCompanion extends UpdateCompanion<HorseWeight> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> horseId;
  final Value<String> on;
  final Value<double> kg;
  final Value<int> rowid;
  const HorseWeightsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.horseId = const Value.absent(),
    this.on = const Value.absent(),
    this.kg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HorseWeightsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String horseId,
    required String on,
    required double kg,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       horseId = Value(horseId),
       on = Value(on),
       kg = Value(kg);
  static Insertable<HorseWeight> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? horseId,
    Expression<String>? on,
    Expression<double>? kg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (horseId != null) 'horse_id': horseId,
      if (on != null) 'on': on,
      if (kg != null) 'kg': kg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HorseWeightsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? horseId,
    Value<String>? on,
    Value<double>? kg,
    Value<int>? rowid,
  }) {
    return HorseWeightsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      horseId: horseId ?? this.horseId,
      on: on ?? this.on,
      kg: kg ?? this.kg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (horseId.present) {
      map['horse_id'] = Variable<String>(horseId.value);
    }
    if (on.present) {
      map['on'] = Variable<String>(on.value);
    }
    if (kg.present) {
      map['kg'] = Variable<double>(kg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HorseWeightsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('horseId: $horseId, ')
          ..write('on: $on, ')
          ..write('kg: $kg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RidesTable extends Rides with TableInfo<$RidesTable, Ride> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RidesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horseIdMeta = const VerificationMeta(
    'horseId',
  );
  @override
  late final GeneratedColumn<String> horseId = GeneratedColumn<String>(
    'horse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _riderMeta = const VerificationMeta('rider');
  @override
  late final GeneratedColumn<String> rider = GeneratedColumn<String>(
    'rider',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _frameMeta = const VerificationMeta('frame');
  @override
  late final GeneratedColumn<String> frame = GeneratedColumn<String>(
    'frame',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trainerMeta = const VerificationMeta(
    'trainer',
  );
  @override
  late final GeneratedColumn<String> trainer = GeneratedColumn<String>(
    'trainer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<String> place = GeneratedColumn<String>(
    'place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _intensityMeta = const VerificationMeta(
    'intensity',
  );
  @override
  late final GeneratedColumn<String> intensity = GeneratedColumn<String>(
    'intensity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _focusMeta = const VerificationMeta('focus');
  @override
  late final GeneratedColumn<String> focus = GeneratedColumn<String>(
    'focus',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rateSeatMeta = const VerificationMeta(
    'rateSeat',
  );
  @override
  late final GeneratedColumn<int> rateSeat = GeneratedColumn<int>(
    'rate_seat',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rateLooseMeta = const VerificationMeta(
    'rateLoose',
  );
  @override
  late final GeneratedColumn<int> rateLoose = GeneratedColumn<int>(
    'rate_loose',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rateThroughMeta = const VerificationMeta(
    'rateThrough',
  );
  @override
  late final GeneratedColumn<int> rateThrough = GeneratedColumn<int>(
    'rate_through',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rateSatisfiedMeta = const VerificationMeta(
    'rateSatisfied',
  );
  @override
  late final GeneratedColumn<int> rateSatisfied = GeneratedColumn<int>(
    'rate_satisfied',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherMeta = const VerificationMeta(
    'weather',
  );
  @override
  late final GeneratedColumn<String> weather = GeneratedColumn<String>(
    'weather',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remarkMeta = const VerificationMeta('remark');
  @override
  late final GeneratedColumn<String> remark = GeneratedColumn<String>(
    'remark',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feelingMeta = const VerificationMeta(
    'feeling',
  );
  @override
  late final GeneratedColumn<String> feeling = GeneratedColumn<String>(
    'feeling',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextFocusMeta = const VerificationMeta(
    'nextFocus',
  );
  @override
  late final GeneratedColumn<String> nextFocus = GeneratedColumn<String>(
    'next_focus',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tournamentPlaceMeta = const VerificationMeta(
    'tournamentPlace',
  );
  @override
  late final GeneratedColumn<String> tournamentPlace = GeneratedColumn<String>(
    'tournament_place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _examMeta = const VerificationMeta('exam');
  @override
  late final GeneratedColumn<String> exam = GeneratedColumn<String>(
    'exam',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tournamentClassMeta = const VerificationMeta(
    'tournamentClass',
  );
  @override
  late final GeneratedColumn<String> tournamentClass = GeneratedColumn<String>(
    'tournament_class',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placingMeta = const VerificationMeta(
    'placing',
  );
  @override
  late final GeneratedColumn<String> placing = GeneratedColumn<String>(
    'placing',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeNoMeta = const VerificationMeta(
    'placeNo',
  );
  @override
  late final GeneratedColumn<int> placeNo = GeneratedColumn<int>(
    'place_no',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fieldSizeMeta = const VerificationMeta(
    'fieldSize',
  );
  @override
  late final GeneratedColumn<int> fieldSize = GeneratedColumn<int>(
    'field_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<double> grade = GeneratedColumn<double>(
    'grade',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseAvgMeta = const VerificationMeta(
    'pulseAvg',
  );
  @override
  late final GeneratedColumn<int> pulseAvg = GeneratedColumn<int>(
    'pulse_avg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseMaxMeta = const VerificationMeta(
    'pulseMax',
  );
  @override
  late final GeneratedColumn<int> pulseMax = GeneratedColumn<int>(
    'pulse_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonNoMeta = const VerificationMeta(
    'lessonNo',
  );
  @override
  late final GeneratedColumn<int> lessonNo = GeneratedColumn<int>(
    'lesson_no',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    horseId,
    rider,
    kind,
    frame,
    trainer,
    place,
    minutes,
    cost,
    intensity,
    focus,
    rateSeat,
    rateLoose,
    rateThrough,
    rateSatisfied,
    weather,
    remark,
    feeling,
    nextFocus,
    tournamentPlace,
    exam,
    tournamentClass,
    placing,
    placeNo,
    fieldSize,
    grade,
    pulseAvg,
    pulseMax,
    lessonNo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rides';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ride> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('horse_id')) {
      context.handle(
        _horseIdMeta,
        horseId.isAcceptableOrUnknown(data['horse_id']!, _horseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_horseIdMeta);
    }
    if (data.containsKey('rider')) {
      context.handle(
        _riderMeta,
        rider.isAcceptableOrUnknown(data['rider']!, _riderMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('frame')) {
      context.handle(
        _frameMeta,
        frame.isAcceptableOrUnknown(data['frame']!, _frameMeta),
      );
    }
    if (data.containsKey('trainer')) {
      context.handle(
        _trainerMeta,
        trainer.isAcceptableOrUnknown(data['trainer']!, _trainerMeta),
      );
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('intensity')) {
      context.handle(
        _intensityMeta,
        intensity.isAcceptableOrUnknown(data['intensity']!, _intensityMeta),
      );
    }
    if (data.containsKey('focus')) {
      context.handle(
        _focusMeta,
        focus.isAcceptableOrUnknown(data['focus']!, _focusMeta),
      );
    }
    if (data.containsKey('rate_seat')) {
      context.handle(
        _rateSeatMeta,
        rateSeat.isAcceptableOrUnknown(data['rate_seat']!, _rateSeatMeta),
      );
    }
    if (data.containsKey('rate_loose')) {
      context.handle(
        _rateLooseMeta,
        rateLoose.isAcceptableOrUnknown(data['rate_loose']!, _rateLooseMeta),
      );
    }
    if (data.containsKey('rate_through')) {
      context.handle(
        _rateThroughMeta,
        rateThrough.isAcceptableOrUnknown(
          data['rate_through']!,
          _rateThroughMeta,
        ),
      );
    }
    if (data.containsKey('rate_satisfied')) {
      context.handle(
        _rateSatisfiedMeta,
        rateSatisfied.isAcceptableOrUnknown(
          data['rate_satisfied']!,
          _rateSatisfiedMeta,
        ),
      );
    }
    if (data.containsKey('weather')) {
      context.handle(
        _weatherMeta,
        weather.isAcceptableOrUnknown(data['weather']!, _weatherMeta),
      );
    }
    if (data.containsKey('remark')) {
      context.handle(
        _remarkMeta,
        remark.isAcceptableOrUnknown(data['remark']!, _remarkMeta),
      );
    }
    if (data.containsKey('feeling')) {
      context.handle(
        _feelingMeta,
        feeling.isAcceptableOrUnknown(data['feeling']!, _feelingMeta),
      );
    }
    if (data.containsKey('next_focus')) {
      context.handle(
        _nextFocusMeta,
        nextFocus.isAcceptableOrUnknown(data['next_focus']!, _nextFocusMeta),
      );
    }
    if (data.containsKey('tournament_place')) {
      context.handle(
        _tournamentPlaceMeta,
        tournamentPlace.isAcceptableOrUnknown(
          data['tournament_place']!,
          _tournamentPlaceMeta,
        ),
      );
    }
    if (data.containsKey('exam')) {
      context.handle(
        _examMeta,
        exam.isAcceptableOrUnknown(data['exam']!, _examMeta),
      );
    }
    if (data.containsKey('tournament_class')) {
      context.handle(
        _tournamentClassMeta,
        tournamentClass.isAcceptableOrUnknown(
          data['tournament_class']!,
          _tournamentClassMeta,
        ),
      );
    }
    if (data.containsKey('placing')) {
      context.handle(
        _placingMeta,
        placing.isAcceptableOrUnknown(data['placing']!, _placingMeta),
      );
    }
    if (data.containsKey('place_no')) {
      context.handle(
        _placeNoMeta,
        placeNo.isAcceptableOrUnknown(data['place_no']!, _placeNoMeta),
      );
    }
    if (data.containsKey('field_size')) {
      context.handle(
        _fieldSizeMeta,
        fieldSize.isAcceptableOrUnknown(data['field_size']!, _fieldSizeMeta),
      );
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    }
    if (data.containsKey('pulse_avg')) {
      context.handle(
        _pulseAvgMeta,
        pulseAvg.isAcceptableOrUnknown(data['pulse_avg']!, _pulseAvgMeta),
      );
    }
    if (data.containsKey('pulse_max')) {
      context.handle(
        _pulseMaxMeta,
        pulseMax.isAcceptableOrUnknown(data['pulse_max']!, _pulseMaxMeta),
      );
    }
    if (data.containsKey('lesson_no')) {
      context.handle(
        _lessonNoMeta,
        lessonNo.isAcceptableOrUnknown(data['lesson_no']!, _lessonNoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Ride map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ride(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      horseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}horse_id'],
      )!,
      rider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rider'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      frame: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frame'],
      ),
      trainer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trainer'],
      ),
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place'],
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      ),
      intensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intensity'],
      ),
      focus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus'],
      ),
      rateSeat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_seat'],
      ),
      rateLoose: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_loose'],
      ),
      rateThrough: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_through'],
      ),
      rateSatisfied: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_satisfied'],
      ),
      weather: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weather'],
      ),
      remark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remark'],
      ),
      feeling: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feeling'],
      ),
      nextFocus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_focus'],
      ),
      tournamentPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tournament_place'],
      ),
      exam: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam'],
      ),
      tournamentClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tournament_class'],
      ),
      placing: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}placing'],
      ),
      placeNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}place_no'],
      ),
      fieldSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}field_size'],
      ),
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grade'],
      ),
      pulseAvg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_avg'],
      ),
      pulseMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_max'],
      ),
      lessonNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_no'],
      ),
    );
  }

  @override
  $RidesTable createAlias(String alias) {
    return $RidesTable(attachedDatabase, alias);
  }
}

class Ride extends DataClass implements Insertable<Ride> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String date;
  final String horseId;
  final String? rider;
  final String? kind;
  final String? frame;
  final String? trainer;
  final String? place;
  final int? minutes;
  final double? cost;
  final String? intensity;
  final String? focus;
  final int? rateSeat;
  final int? rateLoose;
  final int? rateThrough;
  final int? rateSatisfied;
  final String? weather;
  final String? remark;
  final String? feeling;
  final String? nextFocus;
  final String? tournamentPlace;
  final String? exam;
  final String? tournamentClass;
  final String? placing;
  final int? placeNo;
  final int? fieldSize;
  final double? grade;
  final int? pulseAvg;
  final int? pulseMax;
  final int? lessonNo;
  const Ride({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.date,
    required this.horseId,
    this.rider,
    this.kind,
    this.frame,
    this.trainer,
    this.place,
    this.minutes,
    this.cost,
    this.intensity,
    this.focus,
    this.rateSeat,
    this.rateLoose,
    this.rateThrough,
    this.rateSatisfied,
    this.weather,
    this.remark,
    this.feeling,
    this.nextFocus,
    this.tournamentPlace,
    this.exam,
    this.tournamentClass,
    this.placing,
    this.placeNo,
    this.fieldSize,
    this.grade,
    this.pulseAvg,
    this.pulseMax,
    this.lessonNo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['date'] = Variable<String>(date);
    map['horse_id'] = Variable<String>(horseId);
    if (!nullToAbsent || rider != null) {
      map['rider'] = Variable<String>(rider);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || frame != null) {
      map['frame'] = Variable<String>(frame);
    }
    if (!nullToAbsent || trainer != null) {
      map['trainer'] = Variable<String>(trainer);
    }
    if (!nullToAbsent || place != null) {
      map['place'] = Variable<String>(place);
    }
    if (!nullToAbsent || minutes != null) {
      map['minutes'] = Variable<int>(minutes);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<double>(cost);
    }
    if (!nullToAbsent || intensity != null) {
      map['intensity'] = Variable<String>(intensity);
    }
    if (!nullToAbsent || focus != null) {
      map['focus'] = Variable<String>(focus);
    }
    if (!nullToAbsent || rateSeat != null) {
      map['rate_seat'] = Variable<int>(rateSeat);
    }
    if (!nullToAbsent || rateLoose != null) {
      map['rate_loose'] = Variable<int>(rateLoose);
    }
    if (!nullToAbsent || rateThrough != null) {
      map['rate_through'] = Variable<int>(rateThrough);
    }
    if (!nullToAbsent || rateSatisfied != null) {
      map['rate_satisfied'] = Variable<int>(rateSatisfied);
    }
    if (!nullToAbsent || weather != null) {
      map['weather'] = Variable<String>(weather);
    }
    if (!nullToAbsent || remark != null) {
      map['remark'] = Variable<String>(remark);
    }
    if (!nullToAbsent || feeling != null) {
      map['feeling'] = Variable<String>(feeling);
    }
    if (!nullToAbsent || nextFocus != null) {
      map['next_focus'] = Variable<String>(nextFocus);
    }
    if (!nullToAbsent || tournamentPlace != null) {
      map['tournament_place'] = Variable<String>(tournamentPlace);
    }
    if (!nullToAbsent || exam != null) {
      map['exam'] = Variable<String>(exam);
    }
    if (!nullToAbsent || tournamentClass != null) {
      map['tournament_class'] = Variable<String>(tournamentClass);
    }
    if (!nullToAbsent || placing != null) {
      map['placing'] = Variable<String>(placing);
    }
    if (!nullToAbsent || placeNo != null) {
      map['place_no'] = Variable<int>(placeNo);
    }
    if (!nullToAbsent || fieldSize != null) {
      map['field_size'] = Variable<int>(fieldSize);
    }
    if (!nullToAbsent || grade != null) {
      map['grade'] = Variable<double>(grade);
    }
    if (!nullToAbsent || pulseAvg != null) {
      map['pulse_avg'] = Variable<int>(pulseAvg);
    }
    if (!nullToAbsent || pulseMax != null) {
      map['pulse_max'] = Variable<int>(pulseMax);
    }
    if (!nullToAbsent || lessonNo != null) {
      map['lesson_no'] = Variable<int>(lessonNo);
    }
    return map;
  }

  RidesCompanion toCompanion(bool nullToAbsent) {
    return RidesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: Value(date),
      horseId: Value(horseId),
      rider: rider == null && nullToAbsent
          ? const Value.absent()
          : Value(rider),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      frame: frame == null && nullToAbsent
          ? const Value.absent()
          : Value(frame),
      trainer: trainer == null && nullToAbsent
          ? const Value.absent()
          : Value(trainer),
      place: place == null && nullToAbsent
          ? const Value.absent()
          : Value(place),
      minutes: minutes == null && nullToAbsent
          ? const Value.absent()
          : Value(minutes),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      intensity: intensity == null && nullToAbsent
          ? const Value.absent()
          : Value(intensity),
      focus: focus == null && nullToAbsent
          ? const Value.absent()
          : Value(focus),
      rateSeat: rateSeat == null && nullToAbsent
          ? const Value.absent()
          : Value(rateSeat),
      rateLoose: rateLoose == null && nullToAbsent
          ? const Value.absent()
          : Value(rateLoose),
      rateThrough: rateThrough == null && nullToAbsent
          ? const Value.absent()
          : Value(rateThrough),
      rateSatisfied: rateSatisfied == null && nullToAbsent
          ? const Value.absent()
          : Value(rateSatisfied),
      weather: weather == null && nullToAbsent
          ? const Value.absent()
          : Value(weather),
      remark: remark == null && nullToAbsent
          ? const Value.absent()
          : Value(remark),
      feeling: feeling == null && nullToAbsent
          ? const Value.absent()
          : Value(feeling),
      nextFocus: nextFocus == null && nullToAbsent
          ? const Value.absent()
          : Value(nextFocus),
      tournamentPlace: tournamentPlace == null && nullToAbsent
          ? const Value.absent()
          : Value(tournamentPlace),
      exam: exam == null && nullToAbsent ? const Value.absent() : Value(exam),
      tournamentClass: tournamentClass == null && nullToAbsent
          ? const Value.absent()
          : Value(tournamentClass),
      placing: placing == null && nullToAbsent
          ? const Value.absent()
          : Value(placing),
      placeNo: placeNo == null && nullToAbsent
          ? const Value.absent()
          : Value(placeNo),
      fieldSize: fieldSize == null && nullToAbsent
          ? const Value.absent()
          : Value(fieldSize),
      grade: grade == null && nullToAbsent
          ? const Value.absent()
          : Value(grade),
      pulseAvg: pulseAvg == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseAvg),
      pulseMax: pulseMax == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseMax),
      lessonNo: lessonNo == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonNo),
    );
  }

  factory Ride.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ride(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String>(json['date']),
      horseId: serializer.fromJson<String>(json['horseId']),
      rider: serializer.fromJson<String?>(json['rider']),
      kind: serializer.fromJson<String?>(json['kind']),
      frame: serializer.fromJson<String?>(json['frame']),
      trainer: serializer.fromJson<String?>(json['trainer']),
      place: serializer.fromJson<String?>(json['place']),
      minutes: serializer.fromJson<int?>(json['minutes']),
      cost: serializer.fromJson<double?>(json['cost']),
      intensity: serializer.fromJson<String?>(json['intensity']),
      focus: serializer.fromJson<String?>(json['focus']),
      rateSeat: serializer.fromJson<int?>(json['rateSeat']),
      rateLoose: serializer.fromJson<int?>(json['rateLoose']),
      rateThrough: serializer.fromJson<int?>(json['rateThrough']),
      rateSatisfied: serializer.fromJson<int?>(json['rateSatisfied']),
      weather: serializer.fromJson<String?>(json['weather']),
      remark: serializer.fromJson<String?>(json['remark']),
      feeling: serializer.fromJson<String?>(json['feeling']),
      nextFocus: serializer.fromJson<String?>(json['nextFocus']),
      tournamentPlace: serializer.fromJson<String?>(json['tournamentPlace']),
      exam: serializer.fromJson<String?>(json['exam']),
      tournamentClass: serializer.fromJson<String?>(json['tournamentClass']),
      placing: serializer.fromJson<String?>(json['placing']),
      placeNo: serializer.fromJson<int?>(json['placeNo']),
      fieldSize: serializer.fromJson<int?>(json['fieldSize']),
      grade: serializer.fromJson<double?>(json['grade']),
      pulseAvg: serializer.fromJson<int?>(json['pulseAvg']),
      pulseMax: serializer.fromJson<int?>(json['pulseMax']),
      lessonNo: serializer.fromJson<int?>(json['lessonNo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String>(date),
      'horseId': serializer.toJson<String>(horseId),
      'rider': serializer.toJson<String?>(rider),
      'kind': serializer.toJson<String?>(kind),
      'frame': serializer.toJson<String?>(frame),
      'trainer': serializer.toJson<String?>(trainer),
      'place': serializer.toJson<String?>(place),
      'minutes': serializer.toJson<int?>(minutes),
      'cost': serializer.toJson<double?>(cost),
      'intensity': serializer.toJson<String?>(intensity),
      'focus': serializer.toJson<String?>(focus),
      'rateSeat': serializer.toJson<int?>(rateSeat),
      'rateLoose': serializer.toJson<int?>(rateLoose),
      'rateThrough': serializer.toJson<int?>(rateThrough),
      'rateSatisfied': serializer.toJson<int?>(rateSatisfied),
      'weather': serializer.toJson<String?>(weather),
      'remark': serializer.toJson<String?>(remark),
      'feeling': serializer.toJson<String?>(feeling),
      'nextFocus': serializer.toJson<String?>(nextFocus),
      'tournamentPlace': serializer.toJson<String?>(tournamentPlace),
      'exam': serializer.toJson<String?>(exam),
      'tournamentClass': serializer.toJson<String?>(tournamentClass),
      'placing': serializer.toJson<String?>(placing),
      'placeNo': serializer.toJson<int?>(placeNo),
      'fieldSize': serializer.toJson<int?>(fieldSize),
      'grade': serializer.toJson<double?>(grade),
      'pulseAvg': serializer.toJson<int?>(pulseAvg),
      'pulseMax': serializer.toJson<int?>(pulseMax),
      'lessonNo': serializer.toJson<int?>(lessonNo),
    };
  }

  Ride copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? date,
    String? horseId,
    Value<String?> rider = const Value.absent(),
    Value<String?> kind = const Value.absent(),
    Value<String?> frame = const Value.absent(),
    Value<String?> trainer = const Value.absent(),
    Value<String?> place = const Value.absent(),
    Value<int?> minutes = const Value.absent(),
    Value<double?> cost = const Value.absent(),
    Value<String?> intensity = const Value.absent(),
    Value<String?> focus = const Value.absent(),
    Value<int?> rateSeat = const Value.absent(),
    Value<int?> rateLoose = const Value.absent(),
    Value<int?> rateThrough = const Value.absent(),
    Value<int?> rateSatisfied = const Value.absent(),
    Value<String?> weather = const Value.absent(),
    Value<String?> remark = const Value.absent(),
    Value<String?> feeling = const Value.absent(),
    Value<String?> nextFocus = const Value.absent(),
    Value<String?> tournamentPlace = const Value.absent(),
    Value<String?> exam = const Value.absent(),
    Value<String?> tournamentClass = const Value.absent(),
    Value<String?> placing = const Value.absent(),
    Value<int?> placeNo = const Value.absent(),
    Value<int?> fieldSize = const Value.absent(),
    Value<double?> grade = const Value.absent(),
    Value<int?> pulseAvg = const Value.absent(),
    Value<int?> pulseMax = const Value.absent(),
    Value<int?> lessonNo = const Value.absent(),
  }) => Ride(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date ?? this.date,
    horseId: horseId ?? this.horseId,
    rider: rider.present ? rider.value : this.rider,
    kind: kind.present ? kind.value : this.kind,
    frame: frame.present ? frame.value : this.frame,
    trainer: trainer.present ? trainer.value : this.trainer,
    place: place.present ? place.value : this.place,
    minutes: minutes.present ? minutes.value : this.minutes,
    cost: cost.present ? cost.value : this.cost,
    intensity: intensity.present ? intensity.value : this.intensity,
    focus: focus.present ? focus.value : this.focus,
    rateSeat: rateSeat.present ? rateSeat.value : this.rateSeat,
    rateLoose: rateLoose.present ? rateLoose.value : this.rateLoose,
    rateThrough: rateThrough.present ? rateThrough.value : this.rateThrough,
    rateSatisfied: rateSatisfied.present
        ? rateSatisfied.value
        : this.rateSatisfied,
    weather: weather.present ? weather.value : this.weather,
    remark: remark.present ? remark.value : this.remark,
    feeling: feeling.present ? feeling.value : this.feeling,
    nextFocus: nextFocus.present ? nextFocus.value : this.nextFocus,
    tournamentPlace: tournamentPlace.present
        ? tournamentPlace.value
        : this.tournamentPlace,
    exam: exam.present ? exam.value : this.exam,
    tournamentClass: tournamentClass.present
        ? tournamentClass.value
        : this.tournamentClass,
    placing: placing.present ? placing.value : this.placing,
    placeNo: placeNo.present ? placeNo.value : this.placeNo,
    fieldSize: fieldSize.present ? fieldSize.value : this.fieldSize,
    grade: grade.present ? grade.value : this.grade,
    pulseAvg: pulseAvg.present ? pulseAvg.value : this.pulseAvg,
    pulseMax: pulseMax.present ? pulseMax.value : this.pulseMax,
    lessonNo: lessonNo.present ? lessonNo.value : this.lessonNo,
  );
  Ride copyWithCompanion(RidesCompanion data) {
    return Ride(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      horseId: data.horseId.present ? data.horseId.value : this.horseId,
      rider: data.rider.present ? data.rider.value : this.rider,
      kind: data.kind.present ? data.kind.value : this.kind,
      frame: data.frame.present ? data.frame.value : this.frame,
      trainer: data.trainer.present ? data.trainer.value : this.trainer,
      place: data.place.present ? data.place.value : this.place,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      cost: data.cost.present ? data.cost.value : this.cost,
      intensity: data.intensity.present ? data.intensity.value : this.intensity,
      focus: data.focus.present ? data.focus.value : this.focus,
      rateSeat: data.rateSeat.present ? data.rateSeat.value : this.rateSeat,
      rateLoose: data.rateLoose.present ? data.rateLoose.value : this.rateLoose,
      rateThrough: data.rateThrough.present
          ? data.rateThrough.value
          : this.rateThrough,
      rateSatisfied: data.rateSatisfied.present
          ? data.rateSatisfied.value
          : this.rateSatisfied,
      weather: data.weather.present ? data.weather.value : this.weather,
      remark: data.remark.present ? data.remark.value : this.remark,
      feeling: data.feeling.present ? data.feeling.value : this.feeling,
      nextFocus: data.nextFocus.present ? data.nextFocus.value : this.nextFocus,
      tournamentPlace: data.tournamentPlace.present
          ? data.tournamentPlace.value
          : this.tournamentPlace,
      exam: data.exam.present ? data.exam.value : this.exam,
      tournamentClass: data.tournamentClass.present
          ? data.tournamentClass.value
          : this.tournamentClass,
      placing: data.placing.present ? data.placing.value : this.placing,
      placeNo: data.placeNo.present ? data.placeNo.value : this.placeNo,
      fieldSize: data.fieldSize.present ? data.fieldSize.value : this.fieldSize,
      grade: data.grade.present ? data.grade.value : this.grade,
      pulseAvg: data.pulseAvg.present ? data.pulseAvg.value : this.pulseAvg,
      pulseMax: data.pulseMax.present ? data.pulseMax.value : this.pulseMax,
      lessonNo: data.lessonNo.present ? data.lessonNo.value : this.lessonNo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ride(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('horseId: $horseId, ')
          ..write('rider: $rider, ')
          ..write('kind: $kind, ')
          ..write('frame: $frame, ')
          ..write('trainer: $trainer, ')
          ..write('place: $place, ')
          ..write('minutes: $minutes, ')
          ..write('cost: $cost, ')
          ..write('intensity: $intensity, ')
          ..write('focus: $focus, ')
          ..write('rateSeat: $rateSeat, ')
          ..write('rateLoose: $rateLoose, ')
          ..write('rateThrough: $rateThrough, ')
          ..write('rateSatisfied: $rateSatisfied, ')
          ..write('weather: $weather, ')
          ..write('remark: $remark, ')
          ..write('feeling: $feeling, ')
          ..write('nextFocus: $nextFocus, ')
          ..write('tournamentPlace: $tournamentPlace, ')
          ..write('exam: $exam, ')
          ..write('tournamentClass: $tournamentClass, ')
          ..write('placing: $placing, ')
          ..write('placeNo: $placeNo, ')
          ..write('fieldSize: $fieldSize, ')
          ..write('grade: $grade, ')
          ..write('pulseAvg: $pulseAvg, ')
          ..write('pulseMax: $pulseMax, ')
          ..write('lessonNo: $lessonNo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    horseId,
    rider,
    kind,
    frame,
    trainer,
    place,
    minutes,
    cost,
    intensity,
    focus,
    rateSeat,
    rateLoose,
    rateThrough,
    rateSatisfied,
    weather,
    remark,
    feeling,
    nextFocus,
    tournamentPlace,
    exam,
    tournamentClass,
    placing,
    placeNo,
    fieldSize,
    grade,
    pulseAvg,
    pulseMax,
    lessonNo,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ride &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.horseId == this.horseId &&
          other.rider == this.rider &&
          other.kind == this.kind &&
          other.frame == this.frame &&
          other.trainer == this.trainer &&
          other.place == this.place &&
          other.minutes == this.minutes &&
          other.cost == this.cost &&
          other.intensity == this.intensity &&
          other.focus == this.focus &&
          other.rateSeat == this.rateSeat &&
          other.rateLoose == this.rateLoose &&
          other.rateThrough == this.rateThrough &&
          other.rateSatisfied == this.rateSatisfied &&
          other.weather == this.weather &&
          other.remark == this.remark &&
          other.feeling == this.feeling &&
          other.nextFocus == this.nextFocus &&
          other.tournamentPlace == this.tournamentPlace &&
          other.exam == this.exam &&
          other.tournamentClass == this.tournamentClass &&
          other.placing == this.placing &&
          other.placeNo == this.placeNo &&
          other.fieldSize == this.fieldSize &&
          other.grade == this.grade &&
          other.pulseAvg == this.pulseAvg &&
          other.pulseMax == this.pulseMax &&
          other.lessonNo == this.lessonNo);
}

class RidesCompanion extends UpdateCompanion<Ride> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> date;
  final Value<String> horseId;
  final Value<String?> rider;
  final Value<String?> kind;
  final Value<String?> frame;
  final Value<String?> trainer;
  final Value<String?> place;
  final Value<int?> minutes;
  final Value<double?> cost;
  final Value<String?> intensity;
  final Value<String?> focus;
  final Value<int?> rateSeat;
  final Value<int?> rateLoose;
  final Value<int?> rateThrough;
  final Value<int?> rateSatisfied;
  final Value<String?> weather;
  final Value<String?> remark;
  final Value<String?> feeling;
  final Value<String?> nextFocus;
  final Value<String?> tournamentPlace;
  final Value<String?> exam;
  final Value<String?> tournamentClass;
  final Value<String?> placing;
  final Value<int?> placeNo;
  final Value<int?> fieldSize;
  final Value<double?> grade;
  final Value<int?> pulseAvg;
  final Value<int?> pulseMax;
  final Value<int?> lessonNo;
  final Value<int> rowid;
  const RidesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.horseId = const Value.absent(),
    this.rider = const Value.absent(),
    this.kind = const Value.absent(),
    this.frame = const Value.absent(),
    this.trainer = const Value.absent(),
    this.place = const Value.absent(),
    this.minutes = const Value.absent(),
    this.cost = const Value.absent(),
    this.intensity = const Value.absent(),
    this.focus = const Value.absent(),
    this.rateSeat = const Value.absent(),
    this.rateLoose = const Value.absent(),
    this.rateThrough = const Value.absent(),
    this.rateSatisfied = const Value.absent(),
    this.weather = const Value.absent(),
    this.remark = const Value.absent(),
    this.feeling = const Value.absent(),
    this.nextFocus = const Value.absent(),
    this.tournamentPlace = const Value.absent(),
    this.exam = const Value.absent(),
    this.tournamentClass = const Value.absent(),
    this.placing = const Value.absent(),
    this.placeNo = const Value.absent(),
    this.fieldSize = const Value.absent(),
    this.grade = const Value.absent(),
    this.pulseAvg = const Value.absent(),
    this.pulseMax = const Value.absent(),
    this.lessonNo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RidesCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String date,
    required String horseId,
    this.rider = const Value.absent(),
    this.kind = const Value.absent(),
    this.frame = const Value.absent(),
    this.trainer = const Value.absent(),
    this.place = const Value.absent(),
    this.minutes = const Value.absent(),
    this.cost = const Value.absent(),
    this.intensity = const Value.absent(),
    this.focus = const Value.absent(),
    this.rateSeat = const Value.absent(),
    this.rateLoose = const Value.absent(),
    this.rateThrough = const Value.absent(),
    this.rateSatisfied = const Value.absent(),
    this.weather = const Value.absent(),
    this.remark = const Value.absent(),
    this.feeling = const Value.absent(),
    this.nextFocus = const Value.absent(),
    this.tournamentPlace = const Value.absent(),
    this.exam = const Value.absent(),
    this.tournamentClass = const Value.absent(),
    this.placing = const Value.absent(),
    this.placeNo = const Value.absent(),
    this.fieldSize = const Value.absent(),
    this.grade = const Value.absent(),
    this.pulseAvg = const Value.absent(),
    this.pulseMax = const Value.absent(),
    this.lessonNo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       date = Value(date),
       horseId = Value(horseId);
  static Insertable<Ride> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<String>? horseId,
    Expression<String>? rider,
    Expression<String>? kind,
    Expression<String>? frame,
    Expression<String>? trainer,
    Expression<String>? place,
    Expression<int>? minutes,
    Expression<double>? cost,
    Expression<String>? intensity,
    Expression<String>? focus,
    Expression<int>? rateSeat,
    Expression<int>? rateLoose,
    Expression<int>? rateThrough,
    Expression<int>? rateSatisfied,
    Expression<String>? weather,
    Expression<String>? remark,
    Expression<String>? feeling,
    Expression<String>? nextFocus,
    Expression<String>? tournamentPlace,
    Expression<String>? exam,
    Expression<String>? tournamentClass,
    Expression<String>? placing,
    Expression<int>? placeNo,
    Expression<int>? fieldSize,
    Expression<double>? grade,
    Expression<int>? pulseAvg,
    Expression<int>? pulseMax,
    Expression<int>? lessonNo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (horseId != null) 'horse_id': horseId,
      if (rider != null) 'rider': rider,
      if (kind != null) 'kind': kind,
      if (frame != null) 'frame': frame,
      if (trainer != null) 'trainer': trainer,
      if (place != null) 'place': place,
      if (minutes != null) 'minutes': minutes,
      if (cost != null) 'cost': cost,
      if (intensity != null) 'intensity': intensity,
      if (focus != null) 'focus': focus,
      if (rateSeat != null) 'rate_seat': rateSeat,
      if (rateLoose != null) 'rate_loose': rateLoose,
      if (rateThrough != null) 'rate_through': rateThrough,
      if (rateSatisfied != null) 'rate_satisfied': rateSatisfied,
      if (weather != null) 'weather': weather,
      if (remark != null) 'remark': remark,
      if (feeling != null) 'feeling': feeling,
      if (nextFocus != null) 'next_focus': nextFocus,
      if (tournamentPlace != null) 'tournament_place': tournamentPlace,
      if (exam != null) 'exam': exam,
      if (tournamentClass != null) 'tournament_class': tournamentClass,
      if (placing != null) 'placing': placing,
      if (placeNo != null) 'place_no': placeNo,
      if (fieldSize != null) 'field_size': fieldSize,
      if (grade != null) 'grade': grade,
      if (pulseAvg != null) 'pulse_avg': pulseAvg,
      if (pulseMax != null) 'pulse_max': pulseMax,
      if (lessonNo != null) 'lesson_no': lessonNo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RidesCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? date,
    Value<String>? horseId,
    Value<String?>? rider,
    Value<String?>? kind,
    Value<String?>? frame,
    Value<String?>? trainer,
    Value<String?>? place,
    Value<int?>? minutes,
    Value<double?>? cost,
    Value<String?>? intensity,
    Value<String?>? focus,
    Value<int?>? rateSeat,
    Value<int?>? rateLoose,
    Value<int?>? rateThrough,
    Value<int?>? rateSatisfied,
    Value<String?>? weather,
    Value<String?>? remark,
    Value<String?>? feeling,
    Value<String?>? nextFocus,
    Value<String?>? tournamentPlace,
    Value<String?>? exam,
    Value<String?>? tournamentClass,
    Value<String?>? placing,
    Value<int?>? placeNo,
    Value<int?>? fieldSize,
    Value<double?>? grade,
    Value<int?>? pulseAvg,
    Value<int?>? pulseMax,
    Value<int?>? lessonNo,
    Value<int>? rowid,
  }) {
    return RidesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      horseId: horseId ?? this.horseId,
      rider: rider ?? this.rider,
      kind: kind ?? this.kind,
      frame: frame ?? this.frame,
      trainer: trainer ?? this.trainer,
      place: place ?? this.place,
      minutes: minutes ?? this.minutes,
      cost: cost ?? this.cost,
      intensity: intensity ?? this.intensity,
      focus: focus ?? this.focus,
      rateSeat: rateSeat ?? this.rateSeat,
      rateLoose: rateLoose ?? this.rateLoose,
      rateThrough: rateThrough ?? this.rateThrough,
      rateSatisfied: rateSatisfied ?? this.rateSatisfied,
      weather: weather ?? this.weather,
      remark: remark ?? this.remark,
      feeling: feeling ?? this.feeling,
      nextFocus: nextFocus ?? this.nextFocus,
      tournamentPlace: tournamentPlace ?? this.tournamentPlace,
      exam: exam ?? this.exam,
      tournamentClass: tournamentClass ?? this.tournamentClass,
      placing: placing ?? this.placing,
      placeNo: placeNo ?? this.placeNo,
      fieldSize: fieldSize ?? this.fieldSize,
      grade: grade ?? this.grade,
      pulseAvg: pulseAvg ?? this.pulseAvg,
      pulseMax: pulseMax ?? this.pulseMax,
      lessonNo: lessonNo ?? this.lessonNo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (horseId.present) {
      map['horse_id'] = Variable<String>(horseId.value);
    }
    if (rider.present) {
      map['rider'] = Variable<String>(rider.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (frame.present) {
      map['frame'] = Variable<String>(frame.value);
    }
    if (trainer.present) {
      map['trainer'] = Variable<String>(trainer.value);
    }
    if (place.present) {
      map['place'] = Variable<String>(place.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (intensity.present) {
      map['intensity'] = Variable<String>(intensity.value);
    }
    if (focus.present) {
      map['focus'] = Variable<String>(focus.value);
    }
    if (rateSeat.present) {
      map['rate_seat'] = Variable<int>(rateSeat.value);
    }
    if (rateLoose.present) {
      map['rate_loose'] = Variable<int>(rateLoose.value);
    }
    if (rateThrough.present) {
      map['rate_through'] = Variable<int>(rateThrough.value);
    }
    if (rateSatisfied.present) {
      map['rate_satisfied'] = Variable<int>(rateSatisfied.value);
    }
    if (weather.present) {
      map['weather'] = Variable<String>(weather.value);
    }
    if (remark.present) {
      map['remark'] = Variable<String>(remark.value);
    }
    if (feeling.present) {
      map['feeling'] = Variable<String>(feeling.value);
    }
    if (nextFocus.present) {
      map['next_focus'] = Variable<String>(nextFocus.value);
    }
    if (tournamentPlace.present) {
      map['tournament_place'] = Variable<String>(tournamentPlace.value);
    }
    if (exam.present) {
      map['exam'] = Variable<String>(exam.value);
    }
    if (tournamentClass.present) {
      map['tournament_class'] = Variable<String>(tournamentClass.value);
    }
    if (placing.present) {
      map['placing'] = Variable<String>(placing.value);
    }
    if (placeNo.present) {
      map['place_no'] = Variable<int>(placeNo.value);
    }
    if (fieldSize.present) {
      map['field_size'] = Variable<int>(fieldSize.value);
    }
    if (grade.present) {
      map['grade'] = Variable<double>(grade.value);
    }
    if (pulseAvg.present) {
      map['pulse_avg'] = Variable<int>(pulseAvg.value);
    }
    if (pulseMax.present) {
      map['pulse_max'] = Variable<int>(pulseMax.value);
    }
    if (lessonNo.present) {
      map['lesson_no'] = Variable<int>(lessonNo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RidesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('horseId: $horseId, ')
          ..write('rider: $rider, ')
          ..write('kind: $kind, ')
          ..write('frame: $frame, ')
          ..write('trainer: $trainer, ')
          ..write('place: $place, ')
          ..write('minutes: $minutes, ')
          ..write('cost: $cost, ')
          ..write('intensity: $intensity, ')
          ..write('focus: $focus, ')
          ..write('rateSeat: $rateSeat, ')
          ..write('rateLoose: $rateLoose, ')
          ..write('rateThrough: $rateThrough, ')
          ..write('rateSatisfied: $rateSatisfied, ')
          ..write('weather: $weather, ')
          ..write('remark: $remark, ')
          ..write('feeling: $feeling, ')
          ..write('nextFocus: $nextFocus, ')
          ..write('tournamentPlace: $tournamentPlace, ')
          ..write('exam: $exam, ')
          ..write('tournamentClass: $tournamentClass, ')
          ..write('placing: $placing, ')
          ..write('placeNo: $placeNo, ')
          ..write('fieldSize: $fieldSize, ')
          ..write('grade: $grade, ')
          ..write('pulseAvg: $pulseAvg, ')
          ..write('pulseMax: $pulseMax, ')
          ..write('lessonNo: $lessonNo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RideDetailsTable extends RideDetails
    with TableInfo<$RideDetailsTable, RideDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RideDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rideIdMeta = const VerificationMeta('rideId');
  @override
  late final GeneratedColumn<String> rideId = GeneratedColumn<String>(
    'ride_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderNoMeta = const VerificationMeta(
    'orderNo',
  );
  @override
  late final GeneratedColumn<int> orderNo = GeneratedColumn<int>(
    'order_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaMeta = const VerificationMeta('area');
  @override
  late final GeneratedColumn<String> area = GeneratedColumn<String>(
    'area',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<String> reps = GeneratedColumn<String>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<int> quality = GeneratedColumn<int>(
    'quality',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reactionMeta = const VerificationMeta(
    'reaction',
  );
  @override
  late final GeneratedColumn<String> reaction = GeneratedColumn<String>(
    'reaction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wentWellMeta = const VerificationMeta(
    'wentWell',
  );
  @override
  late final GeneratedColumn<String> wentWell = GeneratedColumn<String>(
    'went_well',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wasHardMeta = const VerificationMeta(
    'wasHard',
  );
  @override
  late final GeneratedColumn<String> wasHard = GeneratedColumn<String>(
    'was_hard',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextHintMeta = const VerificationMeta(
    'nextHint',
  );
  @override
  late final GeneratedColumn<String> nextHint = GeneratedColumn<String>(
    'next_hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    rideId,
    orderNo,
    section,
    area,
    exercise,
    minutes,
    reps,
    quality,
    difficulty,
    reaction,
    wentWell,
    wasHard,
    nextHint,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ride_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<RideDetail> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('ride_id')) {
      context.handle(
        _rideIdMeta,
        rideId.isAcceptableOrUnknown(data['ride_id']!, _rideIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rideIdMeta);
    }
    if (data.containsKey('order_no')) {
      context.handle(
        _orderNoMeta,
        orderNo.isAcceptableOrUnknown(data['order_no']!, _orderNoMeta),
      );
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    }
    if (data.containsKey('area')) {
      context.handle(
        _areaMeta,
        area.isAcceptableOrUnknown(data['area']!, _areaMeta),
      );
    }
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('reaction')) {
      context.handle(
        _reactionMeta,
        reaction.isAcceptableOrUnknown(data['reaction']!, _reactionMeta),
      );
    }
    if (data.containsKey('went_well')) {
      context.handle(
        _wentWellMeta,
        wentWell.isAcceptableOrUnknown(data['went_well']!, _wentWellMeta),
      );
    }
    if (data.containsKey('was_hard')) {
      context.handle(
        _wasHardMeta,
        wasHard.isAcceptableOrUnknown(data['was_hard']!, _wasHardMeta),
      );
    }
    if (data.containsKey('next_hint')) {
      context.handle(
        _nextHintMeta,
        nextHint.isAcceptableOrUnknown(data['next_hint']!, _nextHintMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RideDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RideDetail(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      rideId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ride_id'],
      )!,
      orderNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_no'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      ),
      area: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area'],
      ),
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      ),
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reps'],
      ),
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quality'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty'],
      ),
      reaction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reaction'],
      ),
      wentWell: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}went_well'],
      ),
      wasHard: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}was_hard'],
      ),
      nextHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_hint'],
      ),
    );
  }

  @override
  $RideDetailsTable createAlias(String alias) {
    return $RideDetailsTable(attachedDatabase, alias);
  }
}

class RideDetail extends DataClass implements Insertable<RideDetail> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String rideId;
  final int orderNo;
  final String? section;
  final String? area;
  final String? exercise;
  final int? minutes;
  final String? reps;
  final int? quality;
  final int? difficulty;
  final String? reaction;
  final String? wentWell;
  final String? wasHard;
  final String? nextHint;
  const RideDetail({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.rideId,
    required this.orderNo,
    this.section,
    this.area,
    this.exercise,
    this.minutes,
    this.reps,
    this.quality,
    this.difficulty,
    this.reaction,
    this.wentWell,
    this.wasHard,
    this.nextHint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['ride_id'] = Variable<String>(rideId);
    map['order_no'] = Variable<int>(orderNo);
    if (!nullToAbsent || section != null) {
      map['section'] = Variable<String>(section);
    }
    if (!nullToAbsent || area != null) {
      map['area'] = Variable<String>(area);
    }
    if (!nullToAbsent || exercise != null) {
      map['exercise'] = Variable<String>(exercise);
    }
    if (!nullToAbsent || minutes != null) {
      map['minutes'] = Variable<int>(minutes);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<String>(reps);
    }
    if (!nullToAbsent || quality != null) {
      map['quality'] = Variable<int>(quality);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<int>(difficulty);
    }
    if (!nullToAbsent || reaction != null) {
      map['reaction'] = Variable<String>(reaction);
    }
    if (!nullToAbsent || wentWell != null) {
      map['went_well'] = Variable<String>(wentWell);
    }
    if (!nullToAbsent || wasHard != null) {
      map['was_hard'] = Variable<String>(wasHard);
    }
    if (!nullToAbsent || nextHint != null) {
      map['next_hint'] = Variable<String>(nextHint);
    }
    return map;
  }

  RideDetailsCompanion toCompanion(bool nullToAbsent) {
    return RideDetailsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      rideId: Value(rideId),
      orderNo: Value(orderNo),
      section: section == null && nullToAbsent
          ? const Value.absent()
          : Value(section),
      area: area == null && nullToAbsent ? const Value.absent() : Value(area),
      exercise: exercise == null && nullToAbsent
          ? const Value.absent()
          : Value(exercise),
      minutes: minutes == null && nullToAbsent
          ? const Value.absent()
          : Value(minutes),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      quality: quality == null && nullToAbsent
          ? const Value.absent()
          : Value(quality),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      reaction: reaction == null && nullToAbsent
          ? const Value.absent()
          : Value(reaction),
      wentWell: wentWell == null && nullToAbsent
          ? const Value.absent()
          : Value(wentWell),
      wasHard: wasHard == null && nullToAbsent
          ? const Value.absent()
          : Value(wasHard),
      nextHint: nextHint == null && nullToAbsent
          ? const Value.absent()
          : Value(nextHint),
    );
  }

  factory RideDetail.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RideDetail(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      rideId: serializer.fromJson<String>(json['rideId']),
      orderNo: serializer.fromJson<int>(json['orderNo']),
      section: serializer.fromJson<String?>(json['section']),
      area: serializer.fromJson<String?>(json['area']),
      exercise: serializer.fromJson<String?>(json['exercise']),
      minutes: serializer.fromJson<int?>(json['minutes']),
      reps: serializer.fromJson<String?>(json['reps']),
      quality: serializer.fromJson<int?>(json['quality']),
      difficulty: serializer.fromJson<int?>(json['difficulty']),
      reaction: serializer.fromJson<String?>(json['reaction']),
      wentWell: serializer.fromJson<String?>(json['wentWell']),
      wasHard: serializer.fromJson<String?>(json['wasHard']),
      nextHint: serializer.fromJson<String?>(json['nextHint']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'rideId': serializer.toJson<String>(rideId),
      'orderNo': serializer.toJson<int>(orderNo),
      'section': serializer.toJson<String?>(section),
      'area': serializer.toJson<String?>(area),
      'exercise': serializer.toJson<String?>(exercise),
      'minutes': serializer.toJson<int?>(minutes),
      'reps': serializer.toJson<String?>(reps),
      'quality': serializer.toJson<int?>(quality),
      'difficulty': serializer.toJson<int?>(difficulty),
      'reaction': serializer.toJson<String?>(reaction),
      'wentWell': serializer.toJson<String?>(wentWell),
      'wasHard': serializer.toJson<String?>(wasHard),
      'nextHint': serializer.toJson<String?>(nextHint),
    };
  }

  RideDetail copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? rideId,
    int? orderNo,
    Value<String?> section = const Value.absent(),
    Value<String?> area = const Value.absent(),
    Value<String?> exercise = const Value.absent(),
    Value<int?> minutes = const Value.absent(),
    Value<String?> reps = const Value.absent(),
    Value<int?> quality = const Value.absent(),
    Value<int?> difficulty = const Value.absent(),
    Value<String?> reaction = const Value.absent(),
    Value<String?> wentWell = const Value.absent(),
    Value<String?> wasHard = const Value.absent(),
    Value<String?> nextHint = const Value.absent(),
  }) => RideDetail(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    rideId: rideId ?? this.rideId,
    orderNo: orderNo ?? this.orderNo,
    section: section.present ? section.value : this.section,
    area: area.present ? area.value : this.area,
    exercise: exercise.present ? exercise.value : this.exercise,
    minutes: minutes.present ? minutes.value : this.minutes,
    reps: reps.present ? reps.value : this.reps,
    quality: quality.present ? quality.value : this.quality,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    reaction: reaction.present ? reaction.value : this.reaction,
    wentWell: wentWell.present ? wentWell.value : this.wentWell,
    wasHard: wasHard.present ? wasHard.value : this.wasHard,
    nextHint: nextHint.present ? nextHint.value : this.nextHint,
  );
  RideDetail copyWithCompanion(RideDetailsCompanion data) {
    return RideDetail(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      rideId: data.rideId.present ? data.rideId.value : this.rideId,
      orderNo: data.orderNo.present ? data.orderNo.value : this.orderNo,
      section: data.section.present ? data.section.value : this.section,
      area: data.area.present ? data.area.value : this.area,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      reps: data.reps.present ? data.reps.value : this.reps,
      quality: data.quality.present ? data.quality.value : this.quality,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      reaction: data.reaction.present ? data.reaction.value : this.reaction,
      wentWell: data.wentWell.present ? data.wentWell.value : this.wentWell,
      wasHard: data.wasHard.present ? data.wasHard.value : this.wasHard,
      nextHint: data.nextHint.present ? data.nextHint.value : this.nextHint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RideDetail(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('rideId: $rideId, ')
          ..write('orderNo: $orderNo, ')
          ..write('section: $section, ')
          ..write('area: $area, ')
          ..write('exercise: $exercise, ')
          ..write('minutes: $minutes, ')
          ..write('reps: $reps, ')
          ..write('quality: $quality, ')
          ..write('difficulty: $difficulty, ')
          ..write('reaction: $reaction, ')
          ..write('wentWell: $wentWell, ')
          ..write('wasHard: $wasHard, ')
          ..write('nextHint: $nextHint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    rideId,
    orderNo,
    section,
    area,
    exercise,
    minutes,
    reps,
    quality,
    difficulty,
    reaction,
    wentWell,
    wasHard,
    nextHint,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RideDetail &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.rideId == this.rideId &&
          other.orderNo == this.orderNo &&
          other.section == this.section &&
          other.area == this.area &&
          other.exercise == this.exercise &&
          other.minutes == this.minutes &&
          other.reps == this.reps &&
          other.quality == this.quality &&
          other.difficulty == this.difficulty &&
          other.reaction == this.reaction &&
          other.wentWell == this.wentWell &&
          other.wasHard == this.wasHard &&
          other.nextHint == this.nextHint);
}

class RideDetailsCompanion extends UpdateCompanion<RideDetail> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> rideId;
  final Value<int> orderNo;
  final Value<String?> section;
  final Value<String?> area;
  final Value<String?> exercise;
  final Value<int?> minutes;
  final Value<String?> reps;
  final Value<int?> quality;
  final Value<int?> difficulty;
  final Value<String?> reaction;
  final Value<String?> wentWell;
  final Value<String?> wasHard;
  final Value<String?> nextHint;
  final Value<int> rowid;
  const RideDetailsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.rideId = const Value.absent(),
    this.orderNo = const Value.absent(),
    this.section = const Value.absent(),
    this.area = const Value.absent(),
    this.exercise = const Value.absent(),
    this.minutes = const Value.absent(),
    this.reps = const Value.absent(),
    this.quality = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.reaction = const Value.absent(),
    this.wentWell = const Value.absent(),
    this.wasHard = const Value.absent(),
    this.nextHint = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RideDetailsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String rideId,
    this.orderNo = const Value.absent(),
    this.section = const Value.absent(),
    this.area = const Value.absent(),
    this.exercise = const Value.absent(),
    this.minutes = const Value.absent(),
    this.reps = const Value.absent(),
    this.quality = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.reaction = const Value.absent(),
    this.wentWell = const Value.absent(),
    this.wasHard = const Value.absent(),
    this.nextHint = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       rideId = Value(rideId);
  static Insertable<RideDetail> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? rideId,
    Expression<int>? orderNo,
    Expression<String>? section,
    Expression<String>? area,
    Expression<String>? exercise,
    Expression<int>? minutes,
    Expression<String>? reps,
    Expression<int>? quality,
    Expression<int>? difficulty,
    Expression<String>? reaction,
    Expression<String>? wentWell,
    Expression<String>? wasHard,
    Expression<String>? nextHint,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (rideId != null) 'ride_id': rideId,
      if (orderNo != null) 'order_no': orderNo,
      if (section != null) 'section': section,
      if (area != null) 'area': area,
      if (exercise != null) 'exercise': exercise,
      if (minutes != null) 'minutes': minutes,
      if (reps != null) 'reps': reps,
      if (quality != null) 'quality': quality,
      if (difficulty != null) 'difficulty': difficulty,
      if (reaction != null) 'reaction': reaction,
      if (wentWell != null) 'went_well': wentWell,
      if (wasHard != null) 'was_hard': wasHard,
      if (nextHint != null) 'next_hint': nextHint,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RideDetailsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? rideId,
    Value<int>? orderNo,
    Value<String?>? section,
    Value<String?>? area,
    Value<String?>? exercise,
    Value<int?>? minutes,
    Value<String?>? reps,
    Value<int?>? quality,
    Value<int?>? difficulty,
    Value<String?>? reaction,
    Value<String?>? wentWell,
    Value<String?>? wasHard,
    Value<String?>? nextHint,
    Value<int>? rowid,
  }) {
    return RideDetailsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      rideId: rideId ?? this.rideId,
      orderNo: orderNo ?? this.orderNo,
      section: section ?? this.section,
      area: area ?? this.area,
      exercise: exercise ?? this.exercise,
      minutes: minutes ?? this.minutes,
      reps: reps ?? this.reps,
      quality: quality ?? this.quality,
      difficulty: difficulty ?? this.difficulty,
      reaction: reaction ?? this.reaction,
      wentWell: wentWell ?? this.wentWell,
      wasHard: wasHard ?? this.wasHard,
      nextHint: nextHint ?? this.nextHint,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (rideId.present) {
      map['ride_id'] = Variable<String>(rideId.value);
    }
    if (orderNo.present) {
      map['order_no'] = Variable<int>(orderNo.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (area.present) {
      map['area'] = Variable<String>(area.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (reps.present) {
      map['reps'] = Variable<String>(reps.value);
    }
    if (quality.present) {
      map['quality'] = Variable<int>(quality.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (reaction.present) {
      map['reaction'] = Variable<String>(reaction.value);
    }
    if (wentWell.present) {
      map['went_well'] = Variable<String>(wentWell.value);
    }
    if (wasHard.present) {
      map['was_hard'] = Variable<String>(wasHard.value);
    }
    if (nextHint.present) {
      map['next_hint'] = Variable<String>(nextHint.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RideDetailsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('rideId: $rideId, ')
          ..write('orderNo: $orderNo, ')
          ..write('section: $section, ')
          ..write('area: $area, ')
          ..write('exercise: $exercise, ')
          ..write('minutes: $minutes, ')
          ..write('reps: $reps, ')
          ..write('quality: $quality, ')
          ..write('difficulty: $difficulty, ')
          ..write('reaction: $reaction, ')
          ..write('wentWell: $wentWell, ')
          ..write('wasHard: $wasHard, ')
          ..write('nextHint: $nextHint, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HorseDaysTable extends HorseDays
    with TableInfo<$HorseDaysTable, HorseDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HorseDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _horseIdMeta = const VerificationMeta(
    'horseId',
  );
  @override
  late final GeneratedColumn<String> horseId = GeneratedColumn<String>(
    'horse_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityMeta = const VerificationMeta(
    'activity',
  );
  @override
  late final GeneratedColumn<String> activity = GeneratedColumn<String>(
    'activity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _whoMeta = const VerificationMeta('who');
  @override
  late final GeneratedColumn<String> who = GeneratedColumn<String>(
    'who',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    horseId,
    activity,
    who,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'horse_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<HorseDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('horse_id')) {
      context.handle(
        _horseIdMeta,
        horseId.isAcceptableOrUnknown(data['horse_id']!, _horseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_horseIdMeta);
    }
    if (data.containsKey('activity')) {
      context.handle(
        _activityMeta,
        activity.isAcceptableOrUnknown(data['activity']!, _activityMeta),
      );
    }
    if (data.containsKey('who')) {
      context.handle(
        _whoMeta,
        who.isAcceptableOrUnknown(data['who']!, _whoMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HorseDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HorseDay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      horseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}horse_id'],
      )!,
      activity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity'],
      ),
      who: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}who'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $HorseDaysTable createAlias(String alias) {
    return $HorseDaysTable(attachedDatabase, alias);
  }
}

class HorseDay extends DataClass implements Insertable<HorseDay> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String date;
  final String horseId;
  final String? activity;
  final String? who;
  final String? note;
  const HorseDay({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.date,
    required this.horseId,
    this.activity,
    this.who,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['date'] = Variable<String>(date);
    map['horse_id'] = Variable<String>(horseId);
    if (!nullToAbsent || activity != null) {
      map['activity'] = Variable<String>(activity);
    }
    if (!nullToAbsent || who != null) {
      map['who'] = Variable<String>(who);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  HorseDaysCompanion toCompanion(bool nullToAbsent) {
    return HorseDaysCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: Value(date),
      horseId: Value(horseId),
      activity: activity == null && nullToAbsent
          ? const Value.absent()
          : Value(activity),
      who: who == null && nullToAbsent ? const Value.absent() : Value(who),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory HorseDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HorseDay(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String>(json['date']),
      horseId: serializer.fromJson<String>(json['horseId']),
      activity: serializer.fromJson<String?>(json['activity']),
      who: serializer.fromJson<String?>(json['who']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String>(date),
      'horseId': serializer.toJson<String>(horseId),
      'activity': serializer.toJson<String?>(activity),
      'who': serializer.toJson<String?>(who),
      'note': serializer.toJson<String?>(note),
    };
  }

  HorseDay copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? date,
    String? horseId,
    Value<String?> activity = const Value.absent(),
    Value<String?> who = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => HorseDay(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date ?? this.date,
    horseId: horseId ?? this.horseId,
    activity: activity.present ? activity.value : this.activity,
    who: who.present ? who.value : this.who,
    note: note.present ? note.value : this.note,
  );
  HorseDay copyWithCompanion(HorseDaysCompanion data) {
    return HorseDay(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      horseId: data.horseId.present ? data.horseId.value : this.horseId,
      activity: data.activity.present ? data.activity.value : this.activity,
      who: data.who.present ? data.who.value : this.who,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HorseDay(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('horseId: $horseId, ')
          ..write('activity: $activity, ')
          ..write('who: $who, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    horseId,
    activity,
    who,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HorseDay &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.horseId == this.horseId &&
          other.activity == this.activity &&
          other.who == this.who &&
          other.note == this.note);
}

class HorseDaysCompanion extends UpdateCompanion<HorseDay> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> date;
  final Value<String> horseId;
  final Value<String?> activity;
  final Value<String?> who;
  final Value<String?> note;
  final Value<int> rowid;
  const HorseDaysCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.horseId = const Value.absent(),
    this.activity = const Value.absent(),
    this.who = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HorseDaysCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String date,
    required String horseId,
    this.activity = const Value.absent(),
    this.who = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       date = Value(date),
       horseId = Value(horseId);
  static Insertable<HorseDay> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<String>? horseId,
    Expression<String>? activity,
    Expression<String>? who,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (horseId != null) 'horse_id': horseId,
      if (activity != null) 'activity': activity,
      if (who != null) 'who': who,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HorseDaysCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? date,
    Value<String>? horseId,
    Value<String?>? activity,
    Value<String?>? who,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return HorseDaysCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      horseId: horseId ?? this.horseId,
      activity: activity ?? this.activity,
      who: who ?? this.who,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (horseId.present) {
      map['horse_id'] = Variable<String>(horseId.value);
    }
    if (activity.present) {
      map['activity'] = Variable<String>(activity.value);
    }
    if (who.present) {
      map['who'] = Variable<String>(who.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HorseDaysCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('horseId: $horseId, ')
          ..write('activity: $activity, ')
          ..write('who: $who, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalendarDaysTable extends CalendarDays
    with TableInfo<$CalendarDaysTable, CalendarDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalendarDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarDay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $CalendarDaysTable createAlias(String alias) {
    return $CalendarDaysTable(attachedDatabase, alias);
  }
}

class CalendarDay extends DataClass implements Insertable<CalendarDay> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String date;
  final String? note;
  const CalendarDay({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.date,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  CalendarDaysCompanion toCompanion(bool nullToAbsent) {
    return CalendarDaysCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: Value(date),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory CalendarDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarDay(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String>(json['date']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String>(date),
      'note': serializer.toJson<String?>(note),
    };
  }

  CalendarDay copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? date,
    Value<String?> note = const Value.absent(),
  }) => CalendarDay(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date ?? this.date,
    note: note.present ? note.value : this.note,
  );
  CalendarDay copyWithCompanion(CalendarDaysCompanion data) {
    return CalendarDay(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarDay(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarDay &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.note == this.note);
}

class CalendarDaysCompanion extends UpdateCompanion<CalendarDay> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> date;
  final Value<String?> note;
  final Value<int> rowid;
  const CalendarDaysCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarDaysCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String date,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       date = Value(date);
  static Insertable<CalendarDay> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarDaysCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? date,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return CalendarDaysCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarDaysCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, Entry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<String> data = GeneratedColumn<String>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _flagMeta = const VerificationMeta('flag');
  @override
  late final GeneratedColumn<bool> flag = GeneratedColumn<bool>(
    'flag',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("flag" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    type,
    title,
    data,
    flag,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Entry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    }
    if (data.containsKey('flag')) {
      context.handle(
        _flagMeta,
        flag.isAcceptableOrUnknown(data['flag']!, _flagMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Entry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Entry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data'],
      )!,
      flag: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}flag'],
      )!,
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }
}

class Entry extends DataClass implements Insertable<Entry> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String type;
  final String title;
  final String data;
  final bool flag;
  const Entry({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.type,
    required this.title,
    required this.data,
    required this.flag,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['data'] = Variable<String>(data);
    map['flag'] = Variable<bool>(flag);
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      type: Value(type),
      title: Value(title),
      data: Value(data),
      flag: Value(flag),
    );
  }

  factory Entry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Entry(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      data: serializer.fromJson<String>(json['data']),
      flag: serializer.fromJson<bool>(json['flag']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'data': serializer.toJson<String>(data),
      'flag': serializer.toJson<bool>(flag),
    };
  }

  Entry copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? type,
    String? title,
    String? data,
    bool? flag,
  }) => Entry(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    type: type ?? this.type,
    title: title ?? this.title,
    data: data ?? this.data,
    flag: flag ?? this.flag,
  );
  Entry copyWithCompanion(EntriesCompanion data) {
    return Entry(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      data: data.data.present ? data.data.value : this.data,
      flag: data.flag.present ? data.flag.value : this.flag,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Entry(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('data: $data, ')
          ..write('flag: $flag')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    type,
    title,
    data,
    flag,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Entry &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.type == this.type &&
          other.title == this.title &&
          other.data == this.data &&
          other.flag == this.flag);
}

class EntriesCompanion extends UpdateCompanion<Entry> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> type;
  final Value<String> title;
  final Value<String> data;
  final Value<bool> flag;
  final Value<int> rowid;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.data = const Value.absent(),
    this.flag = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String type,
    required String title,
    this.data = const Value.absent(),
    this.flag = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       type = Value(type),
       title = Value(title);
  static Insertable<Entry> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? data,
    Expression<bool>? flag,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (data != null) 'data': data,
      if (flag != null) 'flag': flag,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? type,
    Value<String>? title,
    Value<String>? data,
    Value<bool>? flag,
    Value<int>? rowid,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      type: type ?? this.type,
      title: title ?? this.title,
      data: data ?? this.data,
      flag: flag ?? this.flag,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (data.present) {
      map['data'] = Variable<String>(data.value);
    }
    if (flag.present) {
      map['flag'] = Variable<bool>(flag.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('data: $data, ')
          ..write('flag: $flag, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookingsTable extends Bookings with TableInfo<$BookingsTable, Booking> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountMeta = const VerificationMeta(
    'account',
  );
  @override
  late final GeneratedColumn<String> account = GeneratedColumn<String>(
    'account',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subcategoryMeta = const VerificationMeta(
    'subcategory',
  );
  @override
  late final GeneratedColumn<String> subcategory = GeneratedColumn<String>(
    'subcategory',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Ausgabe'),
  );
  static const VerificationMeta _horseIdMeta = const VerificationMeta(
    'horseId',
  );
  @override
  late final GeneratedColumn<String> horseId = GeneratedColumn<String>(
    'horse_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('app'),
  );
  static const VerificationMeta _toAccountMeta = const VerificationMeta(
    'toAccount',
  );
  @override
  late final GeneratedColumn<String> toAccount = GeneratedColumn<String>(
    'to_account',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<String> at = GeneratedColumn<String>(
    'at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oneOffMeta = const VerificationMeta('oneOff');
  @override
  late final GeneratedColumn<bool> oneOff = GeneratedColumn<bool>(
    'one_off',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("one_off" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    year,
    account,
    category,
    subcategory,
    note,
    amount,
    kind,
    horseId,
    source,
    toAccount,
    at,
    description,
    oneOff,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Booking> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMeta);
    }
    if (data.containsKey('account')) {
      context.handle(
        _accountMeta,
        account.isAcceptableOrUnknown(data['account']!, _accountMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('subcategory')) {
      context.handle(
        _subcategoryMeta,
        subcategory.isAcceptableOrUnknown(
          data['subcategory']!,
          _subcategoryMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('horse_id')) {
      context.handle(
        _horseIdMeta,
        horseId.isAcceptableOrUnknown(data['horse_id']!, _horseIdMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('to_account')) {
      context.handle(
        _toAccountMeta,
        toAccount.isAcceptableOrUnknown(data['to_account']!, _toAccountMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('one_off')) {
      context.handle(
        _oneOffMeta,
        oneOff.isAcceptableOrUnknown(data['one_off']!, _oneOffMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Booking map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Booking(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      account: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      subcategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategory'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      horseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}horse_id'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      toAccount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_account'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}at'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      oneOff: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}one_off'],
      )!,
    );
  }

  @override
  $BookingsTable createAlias(String alias) {
    return $BookingsTable(attachedDatabase, alias);
  }
}

class Booking extends DataClass implements Insertable<Booking> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String? date;
  final int year;
  final String? account;
  final String? category;
  final String? subcategory;
  final String? note;
  final double amount;
  final String kind;
  final String? horseId;
  final String source;
  final String? toAccount;
  final String? at;
  final String? description;
  final bool oneOff;
  const Booking({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    this.date,
    required this.year,
    this.account,
    this.category,
    this.subcategory,
    this.note,
    required this.amount,
    required this.kind,
    this.horseId,
    required this.source,
    this.toAccount,
    this.at,
    this.description,
    required this.oneOff,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<String>(date);
    }
    map['year'] = Variable<int>(year);
    if (!nullToAbsent || account != null) {
      map['account'] = Variable<String>(account);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || subcategory != null) {
      map['subcategory'] = Variable<String>(subcategory);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['amount'] = Variable<double>(amount);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || horseId != null) {
      map['horse_id'] = Variable<String>(horseId);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || toAccount != null) {
      map['to_account'] = Variable<String>(toAccount);
    }
    if (!nullToAbsent || at != null) {
      map['at'] = Variable<String>(at);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['one_off'] = Variable<bool>(oneOff);
    return map;
  }

  BookingsCompanion toCompanion(bool nullToAbsent) {
    return BookingsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      year: Value(year),
      account: account == null && nullToAbsent
          ? const Value.absent()
          : Value(account),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      subcategory: subcategory == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategory),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      amount: Value(amount),
      kind: Value(kind),
      horseId: horseId == null && nullToAbsent
          ? const Value.absent()
          : Value(horseId),
      source: Value(source),
      toAccount: toAccount == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccount),
      at: at == null && nullToAbsent ? const Value.absent() : Value(at),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      oneOff: Value(oneOff),
    );
  }

  factory Booking.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Booking(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String?>(json['date']),
      year: serializer.fromJson<int>(json['year']),
      account: serializer.fromJson<String?>(json['account']),
      category: serializer.fromJson<String?>(json['category']),
      subcategory: serializer.fromJson<String?>(json['subcategory']),
      note: serializer.fromJson<String?>(json['note']),
      amount: serializer.fromJson<double>(json['amount']),
      kind: serializer.fromJson<String>(json['kind']),
      horseId: serializer.fromJson<String?>(json['horseId']),
      source: serializer.fromJson<String>(json['source']),
      toAccount: serializer.fromJson<String?>(json['toAccount']),
      at: serializer.fromJson<String?>(json['at']),
      description: serializer.fromJson<String?>(json['description']),
      oneOff: serializer.fromJson<bool>(json['oneOff']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String?>(date),
      'year': serializer.toJson<int>(year),
      'account': serializer.toJson<String?>(account),
      'category': serializer.toJson<String?>(category),
      'subcategory': serializer.toJson<String?>(subcategory),
      'note': serializer.toJson<String?>(note),
      'amount': serializer.toJson<double>(amount),
      'kind': serializer.toJson<String>(kind),
      'horseId': serializer.toJson<String?>(horseId),
      'source': serializer.toJson<String>(source),
      'toAccount': serializer.toJson<String?>(toAccount),
      'at': serializer.toJson<String?>(at),
      'description': serializer.toJson<String?>(description),
      'oneOff': serializer.toJson<bool>(oneOff),
    };
  }

  Booking copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    Value<String?> date = const Value.absent(),
    int? year,
    Value<String?> account = const Value.absent(),
    Value<String?> category = const Value.absent(),
    Value<String?> subcategory = const Value.absent(),
    Value<String?> note = const Value.absent(),
    double? amount,
    String? kind,
    Value<String?> horseId = const Value.absent(),
    String? source,
    Value<String?> toAccount = const Value.absent(),
    Value<String?> at = const Value.absent(),
    Value<String?> description = const Value.absent(),
    bool? oneOff,
  }) => Booking(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date.present ? date.value : this.date,
    year: year ?? this.year,
    account: account.present ? account.value : this.account,
    category: category.present ? category.value : this.category,
    subcategory: subcategory.present ? subcategory.value : this.subcategory,
    note: note.present ? note.value : this.note,
    amount: amount ?? this.amount,
    kind: kind ?? this.kind,
    horseId: horseId.present ? horseId.value : this.horseId,
    source: source ?? this.source,
    toAccount: toAccount.present ? toAccount.value : this.toAccount,
    at: at.present ? at.value : this.at,
    description: description.present ? description.value : this.description,
    oneOff: oneOff ?? this.oneOff,
  );
  Booking copyWithCompanion(BookingsCompanion data) {
    return Booking(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      year: data.year.present ? data.year.value : this.year,
      account: data.account.present ? data.account.value : this.account,
      category: data.category.present ? data.category.value : this.category,
      subcategory: data.subcategory.present
          ? data.subcategory.value
          : this.subcategory,
      note: data.note.present ? data.note.value : this.note,
      amount: data.amount.present ? data.amount.value : this.amount,
      kind: data.kind.present ? data.kind.value : this.kind,
      horseId: data.horseId.present ? data.horseId.value : this.horseId,
      source: data.source.present ? data.source.value : this.source,
      toAccount: data.toAccount.present ? data.toAccount.value : this.toAccount,
      at: data.at.present ? data.at.value : this.at,
      description: data.description.present
          ? data.description.value
          : this.description,
      oneOff: data.oneOff.present ? data.oneOff.value : this.oneOff,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Booking(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('year: $year, ')
          ..write('account: $account, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('note: $note, ')
          ..write('amount: $amount, ')
          ..write('kind: $kind, ')
          ..write('horseId: $horseId, ')
          ..write('source: $source, ')
          ..write('toAccount: $toAccount, ')
          ..write('at: $at, ')
          ..write('description: $description, ')
          ..write('oneOff: $oneOff')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    year,
    account,
    category,
    subcategory,
    note,
    amount,
    kind,
    horseId,
    source,
    toAccount,
    at,
    description,
    oneOff,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Booking &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.year == this.year &&
          other.account == this.account &&
          other.category == this.category &&
          other.subcategory == this.subcategory &&
          other.note == this.note &&
          other.amount == this.amount &&
          other.kind == this.kind &&
          other.horseId == this.horseId &&
          other.source == this.source &&
          other.toAccount == this.toAccount &&
          other.at == this.at &&
          other.description == this.description &&
          other.oneOff == this.oneOff);
}

class BookingsCompanion extends UpdateCompanion<Booking> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String?> date;
  final Value<int> year;
  final Value<String?> account;
  final Value<String?> category;
  final Value<String?> subcategory;
  final Value<String?> note;
  final Value<double> amount;
  final Value<String> kind;
  final Value<String?> horseId;
  final Value<String> source;
  final Value<String?> toAccount;
  final Value<String?> at;
  final Value<String?> description;
  final Value<bool> oneOff;
  final Value<int> rowid;
  const BookingsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.year = const Value.absent(),
    this.account = const Value.absent(),
    this.category = const Value.absent(),
    this.subcategory = const Value.absent(),
    this.note = const Value.absent(),
    this.amount = const Value.absent(),
    this.kind = const Value.absent(),
    this.horseId = const Value.absent(),
    this.source = const Value.absent(),
    this.toAccount = const Value.absent(),
    this.at = const Value.absent(),
    this.description = const Value.absent(),
    this.oneOff = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookingsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    required int year,
    this.account = const Value.absent(),
    this.category = const Value.absent(),
    this.subcategory = const Value.absent(),
    this.note = const Value.absent(),
    required double amount,
    this.kind = const Value.absent(),
    this.horseId = const Value.absent(),
    this.source = const Value.absent(),
    this.toAccount = const Value.absent(),
    this.at = const Value.absent(),
    this.description = const Value.absent(),
    this.oneOff = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       year = Value(year),
       amount = Value(amount);
  static Insertable<Booking> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<int>? year,
    Expression<String>? account,
    Expression<String>? category,
    Expression<String>? subcategory,
    Expression<String>? note,
    Expression<double>? amount,
    Expression<String>? kind,
    Expression<String>? horseId,
    Expression<String>? source,
    Expression<String>? toAccount,
    Expression<String>? at,
    Expression<String>? description,
    Expression<bool>? oneOff,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (year != null) 'year': year,
      if (account != null) 'account': account,
      if (category != null) 'category': category,
      if (subcategory != null) 'subcategory': subcategory,
      if (note != null) 'note': note,
      if (amount != null) 'amount': amount,
      if (kind != null) 'kind': kind,
      if (horseId != null) 'horse_id': horseId,
      if (source != null) 'source': source,
      if (toAccount != null) 'to_account': toAccount,
      if (at != null) 'at': at,
      if (description != null) 'description': description,
      if (oneOff != null) 'one_off': oneOff,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookingsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String?>? date,
    Value<int>? year,
    Value<String?>? account,
    Value<String?>? category,
    Value<String?>? subcategory,
    Value<String?>? note,
    Value<double>? amount,
    Value<String>? kind,
    Value<String?>? horseId,
    Value<String>? source,
    Value<String?>? toAccount,
    Value<String?>? at,
    Value<String?>? description,
    Value<bool>? oneOff,
    Value<int>? rowid,
  }) {
    return BookingsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      year: year ?? this.year,
      account: account ?? this.account,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      note: note ?? this.note,
      amount: amount ?? this.amount,
      kind: kind ?? this.kind,
      horseId: horseId ?? this.horseId,
      source: source ?? this.source,
      toAccount: toAccount ?? this.toAccount,
      at: at ?? this.at,
      description: description ?? this.description,
      oneOff: oneOff ?? this.oneOff,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (account.present) {
      map['account'] = Variable<String>(account.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (subcategory.present) {
      map['subcategory'] = Variable<String>(subcategory.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (horseId.present) {
      map['horse_id'] = Variable<String>(horseId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (toAccount.present) {
      map['to_account'] = Variable<String>(toAccount.value);
    }
    if (at.present) {
      map['at'] = Variable<String>(at.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (oneOff.present) {
      map['one_off'] = Variable<bool>(oneOff.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookingsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('year: $year, ')
          ..write('account: $account, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('note: $note, ')
          ..write('amount: $amount, ')
          ..write('kind: $kind, ')
          ..write('horseId: $horseId, ')
          ..write('source: $source, ')
          ..write('toAccount: $toAccount, ')
          ..write('at: $at, ')
          ..write('description: $description, ')
          ..write('oneOff: $oneOff, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VehiclesTable extends Vehicles with TableInfo<$VehiclesTable, Vehicle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehiclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _firstRegMeta = const VerificationMeta(
    'firstReg',
  );
  @override
  late final GeneratedColumn<String> firstReg = GeneratedColumn<String>(
    'first_reg',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _boughtOnMeta = const VerificationMeta(
    'boughtOn',
  );
  @override
  late final GeneratedColumn<String> boughtOn = GeneratedColumn<String>(
    'bought_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceNoInterestMeta = const VerificationMeta(
    'priceNoInterest',
  );
  @override
  late final GeneratedColumn<double> priceNoInterest = GeneratedColumn<double>(
    'price_no_interest',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceWithInterestMeta = const VerificationMeta(
    'priceWithInterest',
  );
  @override
  late final GeneratedColumn<double> priceWithInterest =
      GeneratedColumn<double>(
        'price_with_interest',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _kmAtPurchaseMeta = const VerificationMeta(
    'kmAtPurchase',
  );
  @override
  late final GeneratedColumn<int> kmAtPurchase = GeneratedColumn<int>(
    'km_at_purchase',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kmNowMeta = const VerificationMeta('kmNow');
  @override
  late final GeneratedColumn<int> kmNow = GeneratedColumn<int>(
    'km_now',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tuvDueMeta = const VerificationMeta('tuvDue');
  @override
  late final GeneratedColumn<String> tuvDue = GeneratedColumn<String>(
    'tuv_due',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellDateMeta = const VerificationMeta(
    'sellDate',
  );
  @override
  late final GeneratedColumn<String> sellDate = GeneratedColumn<String>(
    'sell_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellPriceMeta = const VerificationMeta(
    'sellPrice',
  );
  @override
  late final GeneratedColumn<double> sellPrice = GeneratedColumn<double>(
    'sell_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellKmMeta = const VerificationMeta('sellKm');
  @override
  late final GeneratedColumn<int> sellKm = GeneratedColumn<int>(
    'sell_km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    name,
    firstReg,
    boughtOn,
    priceNoInterest,
    priceWithInterest,
    kmAtPurchase,
    kmNow,
    tuvDue,
    sellDate,
    sellPrice,
    sellKm,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vehicle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('first_reg')) {
      context.handle(
        _firstRegMeta,
        firstReg.isAcceptableOrUnknown(data['first_reg']!, _firstRegMeta),
      );
    }
    if (data.containsKey('bought_on')) {
      context.handle(
        _boughtOnMeta,
        boughtOn.isAcceptableOrUnknown(data['bought_on']!, _boughtOnMeta),
      );
    }
    if (data.containsKey('price_no_interest')) {
      context.handle(
        _priceNoInterestMeta,
        priceNoInterest.isAcceptableOrUnknown(
          data['price_no_interest']!,
          _priceNoInterestMeta,
        ),
      );
    }
    if (data.containsKey('price_with_interest')) {
      context.handle(
        _priceWithInterestMeta,
        priceWithInterest.isAcceptableOrUnknown(
          data['price_with_interest']!,
          _priceWithInterestMeta,
        ),
      );
    }
    if (data.containsKey('km_at_purchase')) {
      context.handle(
        _kmAtPurchaseMeta,
        kmAtPurchase.isAcceptableOrUnknown(
          data['km_at_purchase']!,
          _kmAtPurchaseMeta,
        ),
      );
    }
    if (data.containsKey('km_now')) {
      context.handle(
        _kmNowMeta,
        kmNow.isAcceptableOrUnknown(data['km_now']!, _kmNowMeta),
      );
    }
    if (data.containsKey('tuv_due')) {
      context.handle(
        _tuvDueMeta,
        tuvDue.isAcceptableOrUnknown(data['tuv_due']!, _tuvDueMeta),
      );
    }
    if (data.containsKey('sell_date')) {
      context.handle(
        _sellDateMeta,
        sellDate.isAcceptableOrUnknown(data['sell_date']!, _sellDateMeta),
      );
    }
    if (data.containsKey('sell_price')) {
      context.handle(
        _sellPriceMeta,
        sellPrice.isAcceptableOrUnknown(data['sell_price']!, _sellPriceMeta),
      );
    }
    if (data.containsKey('sell_km')) {
      context.handle(
        _sellKmMeta,
        sellKm.isAcceptableOrUnknown(data['sell_km']!, _sellKmMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vehicle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vehicle(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      firstReg: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_reg'],
      ),
      boughtOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bought_on'],
      ),
      priceNoInterest: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_no_interest'],
      ),
      priceWithInterest: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_with_interest'],
      ),
      kmAtPurchase: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}km_at_purchase'],
      ),
      kmNow: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}km_now'],
      ),
      tuvDue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tuv_due'],
      ),
      sellDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sell_date'],
      ),
      sellPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sell_price'],
      ),
      sellKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sell_km'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $VehiclesTable createAlias(String alias) {
    return $VehiclesTable(attachedDatabase, alias);
  }
}

class Vehicle extends DataClass implements Insertable<Vehicle> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String name;
  final String? firstReg;
  final String? boughtOn;
  final double? priceNoInterest;
  final double? priceWithInterest;
  final int? kmAtPurchase;
  final int? kmNow;
  final String? tuvDue;
  final String? sellDate;
  final double? sellPrice;
  final int? sellKm;
  final String? notes;
  const Vehicle({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.name,
    this.firstReg,
    this.boughtOn,
    this.priceNoInterest,
    this.priceWithInterest,
    this.kmAtPurchase,
    this.kmNow,
    this.tuvDue,
    this.sellDate,
    this.sellPrice,
    this.sellKm,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || firstReg != null) {
      map['first_reg'] = Variable<String>(firstReg);
    }
    if (!nullToAbsent || boughtOn != null) {
      map['bought_on'] = Variable<String>(boughtOn);
    }
    if (!nullToAbsent || priceNoInterest != null) {
      map['price_no_interest'] = Variable<double>(priceNoInterest);
    }
    if (!nullToAbsent || priceWithInterest != null) {
      map['price_with_interest'] = Variable<double>(priceWithInterest);
    }
    if (!nullToAbsent || kmAtPurchase != null) {
      map['km_at_purchase'] = Variable<int>(kmAtPurchase);
    }
    if (!nullToAbsent || kmNow != null) {
      map['km_now'] = Variable<int>(kmNow);
    }
    if (!nullToAbsent || tuvDue != null) {
      map['tuv_due'] = Variable<String>(tuvDue);
    }
    if (!nullToAbsent || sellDate != null) {
      map['sell_date'] = Variable<String>(sellDate);
    }
    if (!nullToAbsent || sellPrice != null) {
      map['sell_price'] = Variable<double>(sellPrice);
    }
    if (!nullToAbsent || sellKm != null) {
      map['sell_km'] = Variable<int>(sellKm);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  VehiclesCompanion toCompanion(bool nullToAbsent) {
    return VehiclesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      name: Value(name),
      firstReg: firstReg == null && nullToAbsent
          ? const Value.absent()
          : Value(firstReg),
      boughtOn: boughtOn == null && nullToAbsent
          ? const Value.absent()
          : Value(boughtOn),
      priceNoInterest: priceNoInterest == null && nullToAbsent
          ? const Value.absent()
          : Value(priceNoInterest),
      priceWithInterest: priceWithInterest == null && nullToAbsent
          ? const Value.absent()
          : Value(priceWithInterest),
      kmAtPurchase: kmAtPurchase == null && nullToAbsent
          ? const Value.absent()
          : Value(kmAtPurchase),
      kmNow: kmNow == null && nullToAbsent
          ? const Value.absent()
          : Value(kmNow),
      tuvDue: tuvDue == null && nullToAbsent
          ? const Value.absent()
          : Value(tuvDue),
      sellDate: sellDate == null && nullToAbsent
          ? const Value.absent()
          : Value(sellDate),
      sellPrice: sellPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(sellPrice),
      sellKm: sellKm == null && nullToAbsent
          ? const Value.absent()
          : Value(sellKm),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory Vehicle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vehicle(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      name: serializer.fromJson<String>(json['name']),
      firstReg: serializer.fromJson<String?>(json['firstReg']),
      boughtOn: serializer.fromJson<String?>(json['boughtOn']),
      priceNoInterest: serializer.fromJson<double?>(json['priceNoInterest']),
      priceWithInterest: serializer.fromJson<double?>(
        json['priceWithInterest'],
      ),
      kmAtPurchase: serializer.fromJson<int?>(json['kmAtPurchase']),
      kmNow: serializer.fromJson<int?>(json['kmNow']),
      tuvDue: serializer.fromJson<String?>(json['tuvDue']),
      sellDate: serializer.fromJson<String?>(json['sellDate']),
      sellPrice: serializer.fromJson<double?>(json['sellPrice']),
      sellKm: serializer.fromJson<int?>(json['sellKm']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'name': serializer.toJson<String>(name),
      'firstReg': serializer.toJson<String?>(firstReg),
      'boughtOn': serializer.toJson<String?>(boughtOn),
      'priceNoInterest': serializer.toJson<double?>(priceNoInterest),
      'priceWithInterest': serializer.toJson<double?>(priceWithInterest),
      'kmAtPurchase': serializer.toJson<int?>(kmAtPurchase),
      'kmNow': serializer.toJson<int?>(kmNow),
      'tuvDue': serializer.toJson<String?>(tuvDue),
      'sellDate': serializer.toJson<String?>(sellDate),
      'sellPrice': serializer.toJson<double?>(sellPrice),
      'sellKm': serializer.toJson<int?>(sellKm),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  Vehicle copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? name,
    Value<String?> firstReg = const Value.absent(),
    Value<String?> boughtOn = const Value.absent(),
    Value<double?> priceNoInterest = const Value.absent(),
    Value<double?> priceWithInterest = const Value.absent(),
    Value<int?> kmAtPurchase = const Value.absent(),
    Value<int?> kmNow = const Value.absent(),
    Value<String?> tuvDue = const Value.absent(),
    Value<String?> sellDate = const Value.absent(),
    Value<double?> sellPrice = const Value.absent(),
    Value<int?> sellKm = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => Vehicle(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    name: name ?? this.name,
    firstReg: firstReg.present ? firstReg.value : this.firstReg,
    boughtOn: boughtOn.present ? boughtOn.value : this.boughtOn,
    priceNoInterest: priceNoInterest.present
        ? priceNoInterest.value
        : this.priceNoInterest,
    priceWithInterest: priceWithInterest.present
        ? priceWithInterest.value
        : this.priceWithInterest,
    kmAtPurchase: kmAtPurchase.present ? kmAtPurchase.value : this.kmAtPurchase,
    kmNow: kmNow.present ? kmNow.value : this.kmNow,
    tuvDue: tuvDue.present ? tuvDue.value : this.tuvDue,
    sellDate: sellDate.present ? sellDate.value : this.sellDate,
    sellPrice: sellPrice.present ? sellPrice.value : this.sellPrice,
    sellKm: sellKm.present ? sellKm.value : this.sellKm,
    notes: notes.present ? notes.value : this.notes,
  );
  Vehicle copyWithCompanion(VehiclesCompanion data) {
    return Vehicle(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      name: data.name.present ? data.name.value : this.name,
      firstReg: data.firstReg.present ? data.firstReg.value : this.firstReg,
      boughtOn: data.boughtOn.present ? data.boughtOn.value : this.boughtOn,
      priceNoInterest: data.priceNoInterest.present
          ? data.priceNoInterest.value
          : this.priceNoInterest,
      priceWithInterest: data.priceWithInterest.present
          ? data.priceWithInterest.value
          : this.priceWithInterest,
      kmAtPurchase: data.kmAtPurchase.present
          ? data.kmAtPurchase.value
          : this.kmAtPurchase,
      kmNow: data.kmNow.present ? data.kmNow.value : this.kmNow,
      tuvDue: data.tuvDue.present ? data.tuvDue.value : this.tuvDue,
      sellDate: data.sellDate.present ? data.sellDate.value : this.sellDate,
      sellPrice: data.sellPrice.present ? data.sellPrice.value : this.sellPrice,
      sellKm: data.sellKm.present ? data.sellKm.value : this.sellKm,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vehicle(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('name: $name, ')
          ..write('firstReg: $firstReg, ')
          ..write('boughtOn: $boughtOn, ')
          ..write('priceNoInterest: $priceNoInterest, ')
          ..write('priceWithInterest: $priceWithInterest, ')
          ..write('kmAtPurchase: $kmAtPurchase, ')
          ..write('kmNow: $kmNow, ')
          ..write('tuvDue: $tuvDue, ')
          ..write('sellDate: $sellDate, ')
          ..write('sellPrice: $sellPrice, ')
          ..write('sellKm: $sellKm, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    name,
    firstReg,
    boughtOn,
    priceNoInterest,
    priceWithInterest,
    kmAtPurchase,
    kmNow,
    tuvDue,
    sellDate,
    sellPrice,
    sellKm,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vehicle &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.name == this.name &&
          other.firstReg == this.firstReg &&
          other.boughtOn == this.boughtOn &&
          other.priceNoInterest == this.priceNoInterest &&
          other.priceWithInterest == this.priceWithInterest &&
          other.kmAtPurchase == this.kmAtPurchase &&
          other.kmNow == this.kmNow &&
          other.tuvDue == this.tuvDue &&
          other.sellDate == this.sellDate &&
          other.sellPrice == this.sellPrice &&
          other.sellKm == this.sellKm &&
          other.notes == this.notes);
}

class VehiclesCompanion extends UpdateCompanion<Vehicle> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> name;
  final Value<String?> firstReg;
  final Value<String?> boughtOn;
  final Value<double?> priceNoInterest;
  final Value<double?> priceWithInterest;
  final Value<int?> kmAtPurchase;
  final Value<int?> kmNow;
  final Value<String?> tuvDue;
  final Value<String?> sellDate;
  final Value<double?> sellPrice;
  final Value<int?> sellKm;
  final Value<String?> notes;
  final Value<int> rowid;
  const VehiclesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.name = const Value.absent(),
    this.firstReg = const Value.absent(),
    this.boughtOn = const Value.absent(),
    this.priceNoInterest = const Value.absent(),
    this.priceWithInterest = const Value.absent(),
    this.kmAtPurchase = const Value.absent(),
    this.kmNow = const Value.absent(),
    this.tuvDue = const Value.absent(),
    this.sellDate = const Value.absent(),
    this.sellPrice = const Value.absent(),
    this.sellKm = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehiclesCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String name,
    this.firstReg = const Value.absent(),
    this.boughtOn = const Value.absent(),
    this.priceNoInterest = const Value.absent(),
    this.priceWithInterest = const Value.absent(),
    this.kmAtPurchase = const Value.absent(),
    this.kmNow = const Value.absent(),
    this.tuvDue = const Value.absent(),
    this.sellDate = const Value.absent(),
    this.sellPrice = const Value.absent(),
    this.sellKm = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       name = Value(name);
  static Insertable<Vehicle> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? name,
    Expression<String>? firstReg,
    Expression<String>? boughtOn,
    Expression<double>? priceNoInterest,
    Expression<double>? priceWithInterest,
    Expression<int>? kmAtPurchase,
    Expression<int>? kmNow,
    Expression<String>? tuvDue,
    Expression<String>? sellDate,
    Expression<double>? sellPrice,
    Expression<int>? sellKm,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (name != null) 'name': name,
      if (firstReg != null) 'first_reg': firstReg,
      if (boughtOn != null) 'bought_on': boughtOn,
      if (priceNoInterest != null) 'price_no_interest': priceNoInterest,
      if (priceWithInterest != null) 'price_with_interest': priceWithInterest,
      if (kmAtPurchase != null) 'km_at_purchase': kmAtPurchase,
      if (kmNow != null) 'km_now': kmNow,
      if (tuvDue != null) 'tuv_due': tuvDue,
      if (sellDate != null) 'sell_date': sellDate,
      if (sellPrice != null) 'sell_price': sellPrice,
      if (sellKm != null) 'sell_km': sellKm,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehiclesCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? name,
    Value<String?>? firstReg,
    Value<String?>? boughtOn,
    Value<double?>? priceNoInterest,
    Value<double?>? priceWithInterest,
    Value<int?>? kmAtPurchase,
    Value<int?>? kmNow,
    Value<String?>? tuvDue,
    Value<String?>? sellDate,
    Value<double?>? sellPrice,
    Value<int?>? sellKm,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return VehiclesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      name: name ?? this.name,
      firstReg: firstReg ?? this.firstReg,
      boughtOn: boughtOn ?? this.boughtOn,
      priceNoInterest: priceNoInterest ?? this.priceNoInterest,
      priceWithInterest: priceWithInterest ?? this.priceWithInterest,
      kmAtPurchase: kmAtPurchase ?? this.kmAtPurchase,
      kmNow: kmNow ?? this.kmNow,
      tuvDue: tuvDue ?? this.tuvDue,
      sellDate: sellDate ?? this.sellDate,
      sellPrice: sellPrice ?? this.sellPrice,
      sellKm: sellKm ?? this.sellKm,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (firstReg.present) {
      map['first_reg'] = Variable<String>(firstReg.value);
    }
    if (boughtOn.present) {
      map['bought_on'] = Variable<String>(boughtOn.value);
    }
    if (priceNoInterest.present) {
      map['price_no_interest'] = Variable<double>(priceNoInterest.value);
    }
    if (priceWithInterest.present) {
      map['price_with_interest'] = Variable<double>(priceWithInterest.value);
    }
    if (kmAtPurchase.present) {
      map['km_at_purchase'] = Variable<int>(kmAtPurchase.value);
    }
    if (kmNow.present) {
      map['km_now'] = Variable<int>(kmNow.value);
    }
    if (tuvDue.present) {
      map['tuv_due'] = Variable<String>(tuvDue.value);
    }
    if (sellDate.present) {
      map['sell_date'] = Variable<String>(sellDate.value);
    }
    if (sellPrice.present) {
      map['sell_price'] = Variable<double>(sellPrice.value);
    }
    if (sellKm.present) {
      map['sell_km'] = Variable<int>(sellKm.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('name: $name, ')
          ..write('firstReg: $firstReg, ')
          ..write('boughtOn: $boughtOn, ')
          ..write('priceNoInterest: $priceNoInterest, ')
          ..write('priceWithInterest: $priceWithInterest, ')
          ..write('kmAtPurchase: $kmAtPurchase, ')
          ..write('kmNow: $kmNow, ')
          ..write('tuvDue: $tuvDue, ')
          ..write('sellDate: $sellDate, ')
          ..write('sellPrice: $sellPrice, ')
          ..write('sellKm: $sellKm, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CarItemsTable extends CarItems with TableInfo<$CarItemsTable, CarItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CarItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _litersMeta = const VerificationMeta('liters');
  @override
  late final GeneratedColumn<double> liters = GeneratedColumn<double>(
    'liters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kmMeta = const VerificationMeta('km');
  @override
  late final GeneratedColumn<int> km = GeneratedColumn<int>(
    'km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    vehicleId,
    kind,
    date,
    category,
    comment,
    amount,
    liters,
    km,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'car_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CarItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('liters')) {
      context.handle(
        _litersMeta,
        liters.isAcceptableOrUnknown(data['liters']!, _litersMeta),
      );
    }
    if (data.containsKey('km')) {
      context.handle(_kmMeta, km.isAcceptableOrUnknown(data['km']!, _kmMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CarItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CarItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      liters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}liters'],
      ),
      km: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}km'],
      ),
    );
  }

  @override
  $CarItemsTable createAlias(String alias) {
    return $CarItemsTable(attachedDatabase, alias);
  }
}

class CarItem extends DataClass implements Insertable<CarItem> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String vehicleId;
  final String kind;
  final String? date;
  final String? category;
  final String? comment;
  final double amount;
  final double? liters;
  final int? km;
  const CarItem({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.vehicleId,
    required this.kind,
    this.date,
    this.category,
    this.comment,
    required this.amount,
    this.liters,
    this.km,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<String>(date);
    }
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || liters != null) {
      map['liters'] = Variable<double>(liters);
    }
    if (!nullToAbsent || km != null) {
      map['km'] = Variable<int>(km);
    }
    return map;
  }

  CarItemsCompanion toCompanion(bool nullToAbsent) {
    return CarItemsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      vehicleId: Value(vehicleId),
      kind: Value(kind),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      amount: Value(amount),
      liters: liters == null && nullToAbsent
          ? const Value.absent()
          : Value(liters),
      km: km == null && nullToAbsent ? const Value.absent() : Value(km),
    );
  }

  factory CarItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CarItem(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      kind: serializer.fromJson<String>(json['kind']),
      date: serializer.fromJson<String?>(json['date']),
      category: serializer.fromJson<String?>(json['category']),
      comment: serializer.fromJson<String?>(json['comment']),
      amount: serializer.fromJson<double>(json['amount']),
      liters: serializer.fromJson<double?>(json['liters']),
      km: serializer.fromJson<int?>(json['km']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'kind': serializer.toJson<String>(kind),
      'date': serializer.toJson<String?>(date),
      'category': serializer.toJson<String?>(category),
      'comment': serializer.toJson<String?>(comment),
      'amount': serializer.toJson<double>(amount),
      'liters': serializer.toJson<double?>(liters),
      'km': serializer.toJson<int?>(km),
    };
  }

  CarItem copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? vehicleId,
    String? kind,
    Value<String?> date = const Value.absent(),
    Value<String?> category = const Value.absent(),
    Value<String?> comment = const Value.absent(),
    double? amount,
    Value<double?> liters = const Value.absent(),
    Value<int?> km = const Value.absent(),
  }) => CarItem(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    vehicleId: vehicleId ?? this.vehicleId,
    kind: kind ?? this.kind,
    date: date.present ? date.value : this.date,
    category: category.present ? category.value : this.category,
    comment: comment.present ? comment.value : this.comment,
    amount: amount ?? this.amount,
    liters: liters.present ? liters.value : this.liters,
    km: km.present ? km.value : this.km,
  );
  CarItem copyWithCompanion(CarItemsCompanion data) {
    return CarItem(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      date: data.date.present ? data.date.value : this.date,
      category: data.category.present ? data.category.value : this.category,
      comment: data.comment.present ? data.comment.value : this.comment,
      amount: data.amount.present ? data.amount.value : this.amount,
      liters: data.liters.present ? data.liters.value : this.liters,
      km: data.km.present ? data.km.value : this.km,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CarItem(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('comment: $comment, ')
          ..write('amount: $amount, ')
          ..write('liters: $liters, ')
          ..write('km: $km')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    vehicleId,
    kind,
    date,
    category,
    comment,
    amount,
    liters,
    km,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CarItem &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.vehicleId == this.vehicleId &&
          other.kind == this.kind &&
          other.date == this.date &&
          other.category == this.category &&
          other.comment == this.comment &&
          other.amount == this.amount &&
          other.liters == this.liters &&
          other.km == this.km);
}

class CarItemsCompanion extends UpdateCompanion<CarItem> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> vehicleId;
  final Value<String> kind;
  final Value<String?> date;
  final Value<String?> category;
  final Value<String?> comment;
  final Value<double> amount;
  final Value<double?> liters;
  final Value<int?> km;
  final Value<int> rowid;
  const CarItemsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.date = const Value.absent(),
    this.category = const Value.absent(),
    this.comment = const Value.absent(),
    this.amount = const Value.absent(),
    this.liters = const Value.absent(),
    this.km = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CarItemsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String vehicleId,
    required String kind,
    this.date = const Value.absent(),
    this.category = const Value.absent(),
    this.comment = const Value.absent(),
    this.amount = const Value.absent(),
    this.liters = const Value.absent(),
    this.km = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       vehicleId = Value(vehicleId),
       kind = Value(kind);
  static Insertable<CarItem> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? vehicleId,
    Expression<String>? kind,
    Expression<String>? date,
    Expression<String>? category,
    Expression<String>? comment,
    Expression<double>? amount,
    Expression<double>? liters,
    Expression<int>? km,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (kind != null) 'kind': kind,
      if (date != null) 'date': date,
      if (category != null) 'category': category,
      if (comment != null) 'comment': comment,
      if (amount != null) 'amount': amount,
      if (liters != null) 'liters': liters,
      if (km != null) 'km': km,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CarItemsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? vehicleId,
    Value<String>? kind,
    Value<String?>? date,
    Value<String?>? category,
    Value<String?>? comment,
    Value<double>? amount,
    Value<double?>? liters,
    Value<int?>? km,
    Value<int>? rowid,
  }) {
    return CarItemsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      vehicleId: vehicleId ?? this.vehicleId,
      kind: kind ?? this.kind,
      date: date ?? this.date,
      category: category ?? this.category,
      comment: comment ?? this.comment,
      amount: amount ?? this.amount,
      liters: liters ?? this.liters,
      km: km ?? this.km,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (liters.present) {
      map['liters'] = Variable<double>(liters.value);
    }
    if (km.present) {
      map['km'] = Variable<int>(km.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CarItemsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('kind: $kind, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('comment: $comment, ')
          ..write('amount: $amount, ')
          ..write('liters: $liters, ')
          ..write('km: $km, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedBillsTable extends MedBills with TableInfo<$MedBillsTable, MedBill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedBillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _billDateMeta = const VerificationMeta(
    'billDate',
  );
  @override
  late final GeneratedColumn<String> billDate = GeneratedColumn<String>(
    'bill_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidOnMeta = const VerificationMeta('paidOn');
  @override
  late final GeneratedColumn<String> paidOn = GeneratedColumn<String>(
    'paid_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aidAppliedMeta = const VerificationMeta(
    'aidApplied',
  );
  @override
  late final GeneratedColumn<String> aidApplied = GeneratedColumn<String>(
    'aid_applied',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aidAmountMeta = const VerificationMeta(
    'aidAmount',
  );
  @override
  late final GeneratedColumn<double> aidAmount = GeneratedColumn<double>(
    'aid_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aidReceivedMeta = const VerificationMeta(
    'aidReceived',
  );
  @override
  late final GeneratedColumn<String> aidReceived = GeneratedColumn<String>(
    'aid_received',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _insAppliedMeta = const VerificationMeta(
    'insApplied',
  );
  @override
  late final GeneratedColumn<String> insApplied = GeneratedColumn<String>(
    'ins_applied',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _insAmountMeta = const VerificationMeta(
    'insAmount',
  );
  @override
  late final GeneratedColumn<double> insAmount = GeneratedColumn<double>(
    'ins_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _insReceivedMeta = const VerificationMeta(
    'insReceived',
  );
  @override
  late final GeneratedColumn<String> insReceived = GeneratedColumn<String>(
    'ins_received',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedMeta = const VerificationMeta('closed');
  @override
  late final GeneratedColumn<bool> closed = GeneratedColumn<bool>(
    'closed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("closed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    title,
    amount,
    billDate,
    paidOn,
    aidApplied,
    aidAmount,
    aidReceived,
    insApplied,
    insAmount,
    insReceived,
    closed,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'med_bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedBill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('bill_date')) {
      context.handle(
        _billDateMeta,
        billDate.isAcceptableOrUnknown(data['bill_date']!, _billDateMeta),
      );
    }
    if (data.containsKey('paid_on')) {
      context.handle(
        _paidOnMeta,
        paidOn.isAcceptableOrUnknown(data['paid_on']!, _paidOnMeta),
      );
    }
    if (data.containsKey('aid_applied')) {
      context.handle(
        _aidAppliedMeta,
        aidApplied.isAcceptableOrUnknown(data['aid_applied']!, _aidAppliedMeta),
      );
    }
    if (data.containsKey('aid_amount')) {
      context.handle(
        _aidAmountMeta,
        aidAmount.isAcceptableOrUnknown(data['aid_amount']!, _aidAmountMeta),
      );
    }
    if (data.containsKey('aid_received')) {
      context.handle(
        _aidReceivedMeta,
        aidReceived.isAcceptableOrUnknown(
          data['aid_received']!,
          _aidReceivedMeta,
        ),
      );
    }
    if (data.containsKey('ins_applied')) {
      context.handle(
        _insAppliedMeta,
        insApplied.isAcceptableOrUnknown(data['ins_applied']!, _insAppliedMeta),
      );
    }
    if (data.containsKey('ins_amount')) {
      context.handle(
        _insAmountMeta,
        insAmount.isAcceptableOrUnknown(data['ins_amount']!, _insAmountMeta),
      );
    }
    if (data.containsKey('ins_received')) {
      context.handle(
        _insReceivedMeta,
        insReceived.isAcceptableOrUnknown(
          data['ins_received']!,
          _insReceivedMeta,
        ),
      );
    }
    if (data.containsKey('closed')) {
      context.handle(
        _closedMeta,
        closed.isAcceptableOrUnknown(data['closed']!, _closedMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedBill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedBill(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      billDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_date'],
      ),
      paidOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_on'],
      ),
      aidApplied: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aid_applied'],
      ),
      aidAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}aid_amount'],
      ),
      aidReceived: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aid_received'],
      ),
      insApplied: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ins_applied'],
      ),
      insAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ins_amount'],
      ),
      insReceived: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ins_received'],
      ),
      closed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}closed'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $MedBillsTable createAlias(String alias) {
    return $MedBillsTable(attachedDatabase, alias);
  }
}

class MedBill extends DataClass implements Insertable<MedBill> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String title;
  final double amount;
  final String? billDate;
  final String? paidOn;
  final String? aidApplied;
  final double? aidAmount;
  final String? aidReceived;
  final String? insApplied;
  final double? insAmount;
  final String? insReceived;
  final bool closed;
  final String? note;
  const MedBill({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.title,
    required this.amount,
    this.billDate,
    this.paidOn,
    this.aidApplied,
    this.aidAmount,
    this.aidReceived,
    this.insApplied,
    this.insAmount,
    this.insReceived,
    required this.closed,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['title'] = Variable<String>(title);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || billDate != null) {
      map['bill_date'] = Variable<String>(billDate);
    }
    if (!nullToAbsent || paidOn != null) {
      map['paid_on'] = Variable<String>(paidOn);
    }
    if (!nullToAbsent || aidApplied != null) {
      map['aid_applied'] = Variable<String>(aidApplied);
    }
    if (!nullToAbsent || aidAmount != null) {
      map['aid_amount'] = Variable<double>(aidAmount);
    }
    if (!nullToAbsent || aidReceived != null) {
      map['aid_received'] = Variable<String>(aidReceived);
    }
    if (!nullToAbsent || insApplied != null) {
      map['ins_applied'] = Variable<String>(insApplied);
    }
    if (!nullToAbsent || insAmount != null) {
      map['ins_amount'] = Variable<double>(insAmount);
    }
    if (!nullToAbsent || insReceived != null) {
      map['ins_received'] = Variable<String>(insReceived);
    }
    map['closed'] = Variable<bool>(closed);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  MedBillsCompanion toCompanion(bool nullToAbsent) {
    return MedBillsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      title: Value(title),
      amount: Value(amount),
      billDate: billDate == null && nullToAbsent
          ? const Value.absent()
          : Value(billDate),
      paidOn: paidOn == null && nullToAbsent
          ? const Value.absent()
          : Value(paidOn),
      aidApplied: aidApplied == null && nullToAbsent
          ? const Value.absent()
          : Value(aidApplied),
      aidAmount: aidAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(aidAmount),
      aidReceived: aidReceived == null && nullToAbsent
          ? const Value.absent()
          : Value(aidReceived),
      insApplied: insApplied == null && nullToAbsent
          ? const Value.absent()
          : Value(insApplied),
      insAmount: insAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(insAmount),
      insReceived: insReceived == null && nullToAbsent
          ? const Value.absent()
          : Value(insReceived),
      closed: Value(closed),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory MedBill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedBill(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<double>(json['amount']),
      billDate: serializer.fromJson<String?>(json['billDate']),
      paidOn: serializer.fromJson<String?>(json['paidOn']),
      aidApplied: serializer.fromJson<String?>(json['aidApplied']),
      aidAmount: serializer.fromJson<double?>(json['aidAmount']),
      aidReceived: serializer.fromJson<String?>(json['aidReceived']),
      insApplied: serializer.fromJson<String?>(json['insApplied']),
      insAmount: serializer.fromJson<double?>(json['insAmount']),
      insReceived: serializer.fromJson<String?>(json['insReceived']),
      closed: serializer.fromJson<bool>(json['closed']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<double>(amount),
      'billDate': serializer.toJson<String?>(billDate),
      'paidOn': serializer.toJson<String?>(paidOn),
      'aidApplied': serializer.toJson<String?>(aidApplied),
      'aidAmount': serializer.toJson<double?>(aidAmount),
      'aidReceived': serializer.toJson<String?>(aidReceived),
      'insApplied': serializer.toJson<String?>(insApplied),
      'insAmount': serializer.toJson<double?>(insAmount),
      'insReceived': serializer.toJson<String?>(insReceived),
      'closed': serializer.toJson<bool>(closed),
      'note': serializer.toJson<String?>(note),
    };
  }

  MedBill copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? title,
    double? amount,
    Value<String?> billDate = const Value.absent(),
    Value<String?> paidOn = const Value.absent(),
    Value<String?> aidApplied = const Value.absent(),
    Value<double?> aidAmount = const Value.absent(),
    Value<String?> aidReceived = const Value.absent(),
    Value<String?> insApplied = const Value.absent(),
    Value<double?> insAmount = const Value.absent(),
    Value<String?> insReceived = const Value.absent(),
    bool? closed,
    Value<String?> note = const Value.absent(),
  }) => MedBill(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    billDate: billDate.present ? billDate.value : this.billDate,
    paidOn: paidOn.present ? paidOn.value : this.paidOn,
    aidApplied: aidApplied.present ? aidApplied.value : this.aidApplied,
    aidAmount: aidAmount.present ? aidAmount.value : this.aidAmount,
    aidReceived: aidReceived.present ? aidReceived.value : this.aidReceived,
    insApplied: insApplied.present ? insApplied.value : this.insApplied,
    insAmount: insAmount.present ? insAmount.value : this.insAmount,
    insReceived: insReceived.present ? insReceived.value : this.insReceived,
    closed: closed ?? this.closed,
    note: note.present ? note.value : this.note,
  );
  MedBill copyWithCompanion(MedBillsCompanion data) {
    return MedBill(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      billDate: data.billDate.present ? data.billDate.value : this.billDate,
      paidOn: data.paidOn.present ? data.paidOn.value : this.paidOn,
      aidApplied: data.aidApplied.present
          ? data.aidApplied.value
          : this.aidApplied,
      aidAmount: data.aidAmount.present ? data.aidAmount.value : this.aidAmount,
      aidReceived: data.aidReceived.present
          ? data.aidReceived.value
          : this.aidReceived,
      insApplied: data.insApplied.present
          ? data.insApplied.value
          : this.insApplied,
      insAmount: data.insAmount.present ? data.insAmount.value : this.insAmount,
      insReceived: data.insReceived.present
          ? data.insReceived.value
          : this.insReceived,
      closed: data.closed.present ? data.closed.value : this.closed,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedBill(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('billDate: $billDate, ')
          ..write('paidOn: $paidOn, ')
          ..write('aidApplied: $aidApplied, ')
          ..write('aidAmount: $aidAmount, ')
          ..write('aidReceived: $aidReceived, ')
          ..write('insApplied: $insApplied, ')
          ..write('insAmount: $insAmount, ')
          ..write('insReceived: $insReceived, ')
          ..write('closed: $closed, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    title,
    amount,
    billDate,
    paidOn,
    aidApplied,
    aidAmount,
    aidReceived,
    insApplied,
    insAmount,
    insReceived,
    closed,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedBill &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.billDate == this.billDate &&
          other.paidOn == this.paidOn &&
          other.aidApplied == this.aidApplied &&
          other.aidAmount == this.aidAmount &&
          other.aidReceived == this.aidReceived &&
          other.insApplied == this.insApplied &&
          other.insAmount == this.insAmount &&
          other.insReceived == this.insReceived &&
          other.closed == this.closed &&
          other.note == this.note);
}

class MedBillsCompanion extends UpdateCompanion<MedBill> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> title;
  final Value<double> amount;
  final Value<String?> billDate;
  final Value<String?> paidOn;
  final Value<String?> aidApplied;
  final Value<double?> aidAmount;
  final Value<String?> aidReceived;
  final Value<String?> insApplied;
  final Value<double?> insAmount;
  final Value<String?> insReceived;
  final Value<bool> closed;
  final Value<String?> note;
  final Value<int> rowid;
  const MedBillsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.billDate = const Value.absent(),
    this.paidOn = const Value.absent(),
    this.aidApplied = const Value.absent(),
    this.aidAmount = const Value.absent(),
    this.aidReceived = const Value.absent(),
    this.insApplied = const Value.absent(),
    this.insAmount = const Value.absent(),
    this.insReceived = const Value.absent(),
    this.closed = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedBillsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String title,
    this.amount = const Value.absent(),
    this.billDate = const Value.absent(),
    this.paidOn = const Value.absent(),
    this.aidApplied = const Value.absent(),
    this.aidAmount = const Value.absent(),
    this.aidReceived = const Value.absent(),
    this.insApplied = const Value.absent(),
    this.insAmount = const Value.absent(),
    this.insReceived = const Value.absent(),
    this.closed = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       title = Value(title);
  static Insertable<MedBill> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? title,
    Expression<double>? amount,
    Expression<String>? billDate,
    Expression<String>? paidOn,
    Expression<String>? aidApplied,
    Expression<double>? aidAmount,
    Expression<String>? aidReceived,
    Expression<String>? insApplied,
    Expression<double>? insAmount,
    Expression<String>? insReceived,
    Expression<bool>? closed,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (billDate != null) 'bill_date': billDate,
      if (paidOn != null) 'paid_on': paidOn,
      if (aidApplied != null) 'aid_applied': aidApplied,
      if (aidAmount != null) 'aid_amount': aidAmount,
      if (aidReceived != null) 'aid_received': aidReceived,
      if (insApplied != null) 'ins_applied': insApplied,
      if (insAmount != null) 'ins_amount': insAmount,
      if (insReceived != null) 'ins_received': insReceived,
      if (closed != null) 'closed': closed,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedBillsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? title,
    Value<double>? amount,
    Value<String?>? billDate,
    Value<String?>? paidOn,
    Value<String?>? aidApplied,
    Value<double?>? aidAmount,
    Value<String?>? aidReceived,
    Value<String?>? insApplied,
    Value<double?>? insAmount,
    Value<String?>? insReceived,
    Value<bool>? closed,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return MedBillsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      billDate: billDate ?? this.billDate,
      paidOn: paidOn ?? this.paidOn,
      aidApplied: aidApplied ?? this.aidApplied,
      aidAmount: aidAmount ?? this.aidAmount,
      aidReceived: aidReceived ?? this.aidReceived,
      insApplied: insApplied ?? this.insApplied,
      insAmount: insAmount ?? this.insAmount,
      insReceived: insReceived ?? this.insReceived,
      closed: closed ?? this.closed,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (billDate.present) {
      map['bill_date'] = Variable<String>(billDate.value);
    }
    if (paidOn.present) {
      map['paid_on'] = Variable<String>(paidOn.value);
    }
    if (aidApplied.present) {
      map['aid_applied'] = Variable<String>(aidApplied.value);
    }
    if (aidAmount.present) {
      map['aid_amount'] = Variable<double>(aidAmount.value);
    }
    if (aidReceived.present) {
      map['aid_received'] = Variable<String>(aidReceived.value);
    }
    if (insApplied.present) {
      map['ins_applied'] = Variable<String>(insApplied.value);
    }
    if (insAmount.present) {
      map['ins_amount'] = Variable<double>(insAmount.value);
    }
    if (insReceived.present) {
      map['ins_received'] = Variable<String>(insReceived.value);
    }
    if (closed.present) {
      map['closed'] = Variable<bool>(closed.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedBillsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('billDate: $billDate, ')
          ..write('paidOn: $paidOn, ')
          ..write('aidApplied: $aidApplied, ')
          ..write('aidAmount: $aidAmount, ')
          ..write('aidReceived: $aidReceived, ')
          ..write('insApplied: $insApplied, ')
          ..write('insAmount: $insAmount, ')
          ..write('insReceived: $insReceived, ')
          ..write('closed: $closed, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkDaysTable extends WorkDays with TableInfo<$WorkDaysTable, WorkDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeMeta = const VerificationMeta('change');
  @override
  late final GeneratedColumn<String> change = GeneratedColumn<String>(
    'change',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plannedMeta = const VerificationMeta(
    'planned',
  );
  @override
  late final GeneratedColumn<String> planned = GeneratedColumn<String>(
    'planned',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hoursMeta = const VerificationMeta('hours');
  @override
  late final GeneratedColumn<int> hours = GeneratedColumn<int>(
    'hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nightMinMeta = const VerificationMeta(
    'nightMin',
  );
  @override
  late final GeneratedColumn<int> nightMin = GeneratedColumn<int>(
    'night_min',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    change,
    planned,
    hours,
    nightMin,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'work_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('change')) {
      context.handle(
        _changeMeta,
        change.isAcceptableOrUnknown(data['change']!, _changeMeta),
      );
    }
    if (data.containsKey('planned')) {
      context.handle(
        _plannedMeta,
        planned.isAcceptableOrUnknown(data['planned']!, _plannedMeta),
      );
    }
    if (data.containsKey('hours')) {
      context.handle(
        _hoursMeta,
        hours.isAcceptableOrUnknown(data['hours']!, _hoursMeta),
      );
    }
    if (data.containsKey('night_min')) {
      context.handle(
        _nightMinMeta,
        nightMin.isAcceptableOrUnknown(data['night_min']!, _nightMinMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkDay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      change: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change'],
      ),
      planned: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned'],
      ),
      hours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hours'],
      ),
      nightMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}night_min'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $WorkDaysTable createAlias(String alias) {
    return $WorkDaysTable(attachedDatabase, alias);
  }
}

class WorkDay extends DataClass implements Insertable<WorkDay> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String date;
  final String? change;
  final String? planned;
  final int? hours;
  final int? nightMin;
  final String? note;
  const WorkDay({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.date,
    this.change,
    this.planned,
    this.hours,
    this.nightMin,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || change != null) {
      map['change'] = Variable<String>(change);
    }
    if (!nullToAbsent || planned != null) {
      map['planned'] = Variable<String>(planned);
    }
    if (!nullToAbsent || hours != null) {
      map['hours'] = Variable<int>(hours);
    }
    if (!nullToAbsent || nightMin != null) {
      map['night_min'] = Variable<int>(nightMin);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  WorkDaysCompanion toCompanion(bool nullToAbsent) {
    return WorkDaysCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: Value(date),
      change: change == null && nullToAbsent
          ? const Value.absent()
          : Value(change),
      planned: planned == null && nullToAbsent
          ? const Value.absent()
          : Value(planned),
      hours: hours == null && nullToAbsent
          ? const Value.absent()
          : Value(hours),
      nightMin: nightMin == null && nullToAbsent
          ? const Value.absent()
          : Value(nightMin),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory WorkDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkDay(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String>(json['date']),
      change: serializer.fromJson<String?>(json['change']),
      planned: serializer.fromJson<String?>(json['planned']),
      hours: serializer.fromJson<int?>(json['hours']),
      nightMin: serializer.fromJson<int?>(json['nightMin']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String>(date),
      'change': serializer.toJson<String?>(change),
      'planned': serializer.toJson<String?>(planned),
      'hours': serializer.toJson<int?>(hours),
      'nightMin': serializer.toJson<int?>(nightMin),
      'note': serializer.toJson<String?>(note),
    };
  }

  WorkDay copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? date,
    Value<String?> change = const Value.absent(),
    Value<String?> planned = const Value.absent(),
    Value<int?> hours = const Value.absent(),
    Value<int?> nightMin = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => WorkDay(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date ?? this.date,
    change: change.present ? change.value : this.change,
    planned: planned.present ? planned.value : this.planned,
    hours: hours.present ? hours.value : this.hours,
    nightMin: nightMin.present ? nightMin.value : this.nightMin,
    note: note.present ? note.value : this.note,
  );
  WorkDay copyWithCompanion(WorkDaysCompanion data) {
    return WorkDay(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      change: data.change.present ? data.change.value : this.change,
      planned: data.planned.present ? data.planned.value : this.planned,
      hours: data.hours.present ? data.hours.value : this.hours,
      nightMin: data.nightMin.present ? data.nightMin.value : this.nightMin,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkDay(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('change: $change, ')
          ..write('planned: $planned, ')
          ..write('hours: $hours, ')
          ..write('nightMin: $nightMin, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    change,
    planned,
    hours,
    nightMin,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkDay &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.change == this.change &&
          other.planned == this.planned &&
          other.hours == this.hours &&
          other.nightMin == this.nightMin &&
          other.note == this.note);
}

class WorkDaysCompanion extends UpdateCompanion<WorkDay> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> date;
  final Value<String?> change;
  final Value<String?> planned;
  final Value<int?> hours;
  final Value<int?> nightMin;
  final Value<String?> note;
  final Value<int> rowid;
  const WorkDaysCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.change = const Value.absent(),
    this.planned = const Value.absent(),
    this.hours = const Value.absent(),
    this.nightMin = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkDaysCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String date,
    this.change = const Value.absent(),
    this.planned = const Value.absent(),
    this.hours = const Value.absent(),
    this.nightMin = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       date = Value(date);
  static Insertable<WorkDay> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<String>? change,
    Expression<String>? planned,
    Expression<int>? hours,
    Expression<int>? nightMin,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (change != null) 'change': change,
      if (planned != null) 'planned': planned,
      if (hours != null) 'hours': hours,
      if (nightMin != null) 'night_min': nightMin,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkDaysCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? date,
    Value<String?>? change,
    Value<String?>? planned,
    Value<int?>? hours,
    Value<int?>? nightMin,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return WorkDaysCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      change: change ?? this.change,
      planned: planned ?? this.planned,
      hours: hours ?? this.hours,
      nightMin: nightMin ?? this.nightMin,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (change.present) {
      map['change'] = Variable<String>(change.value);
    }
    if (planned.present) {
      map['planned'] = Variable<String>(planned.value);
    }
    if (hours.present) {
      map['hours'] = Variable<int>(hours.value);
    }
    if (nightMin.present) {
      map['night_min'] = Variable<int>(nightMin.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkDaysCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('change: $change, ')
          ..write('planned: $planned, ')
          ..write('hours: $hours, ')
          ..write('nightMin: $nightMin, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SportRunsTable extends SportRuns
    with TableInfo<$SportRunsTable, SportRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SportRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kmMeta = const VerificationMeta('km');
  @override
  late final GeneratedColumn<double> km = GeneratedColumn<double>(
    'km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseAvgMeta = const VerificationMeta(
    'pulseAvg',
  );
  @override
  late final GeneratedColumn<int> pulseAvg = GeneratedColumn<int>(
    'pulse_avg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseMaxMeta = const VerificationMeta(
    'pulseMax',
  );
  @override
  late final GeneratedColumn<int> pulseMax = GeneratedColumn<int>(
    'pulse_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherMeta = const VerificationMeta(
    'weather',
  );
  @override
  late final GeneratedColumn<String> weather = GeneratedColumn<String>(
    'weather',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shoesMeta = const VerificationMeta('shoes');
  @override
  late final GeneratedColumn<String> shoes = GeneratedColumn<String>(
    'shoes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _watchMeta = const VerificationMeta('watch');
  @override
  late final GeneratedColumn<String> watch = GeneratedColumn<String>(
    'watch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('erledigt'),
  );
  static const VerificationMeta _effortMeta = const VerificationMeta('effort');
  @override
  late final GeneratedColumn<int> effort = GeneratedColumn<int>(
    'effort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    kind,
    km,
    seconds,
    pulseAvg,
    pulseMax,
    note,
    weather,
    shoes,
    watch,
    state,
    effort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sport_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SportRun> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('km')) {
      context.handle(_kmMeta, km.isAcceptableOrUnknown(data['km']!, _kmMeta));
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('pulse_avg')) {
      context.handle(
        _pulseAvgMeta,
        pulseAvg.isAcceptableOrUnknown(data['pulse_avg']!, _pulseAvgMeta),
      );
    }
    if (data.containsKey('pulse_max')) {
      context.handle(
        _pulseMaxMeta,
        pulseMax.isAcceptableOrUnknown(data['pulse_max']!, _pulseMaxMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('weather')) {
      context.handle(
        _weatherMeta,
        weather.isAcceptableOrUnknown(data['weather']!, _weatherMeta),
      );
    }
    if (data.containsKey('shoes')) {
      context.handle(
        _shoesMeta,
        shoes.isAcceptableOrUnknown(data['shoes']!, _shoesMeta),
      );
    }
    if (data.containsKey('watch')) {
      context.handle(
        _watchMeta,
        watch.isAcceptableOrUnknown(data['watch']!, _watchMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('effort')) {
      context.handle(
        _effortMeta,
        effort.isAcceptableOrUnknown(data['effort']!, _effortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SportRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SportRun(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      km: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}km'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      pulseAvg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_avg'],
      ),
      pulseMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_max'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      weather: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weather'],
      ),
      shoes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shoes'],
      ),
      watch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      effort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effort'],
      ),
    );
  }

  @override
  $SportRunsTable createAlias(String alias) {
    return $SportRunsTable(attachedDatabase, alias);
  }
}

class SportRun extends DataClass implements Insertable<SportRun> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String date;
  final String? kind;
  final double? km;
  final int? seconds;
  final int? pulseAvg;
  final int? pulseMax;
  final String? note;
  final String? weather;
  final String? shoes;
  final String? watch;
  final String state;
  final int? effort;
  const SportRun({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.date,
    this.kind,
    this.km,
    this.seconds,
    this.pulseAvg,
    this.pulseMax,
    this.note,
    this.weather,
    this.shoes,
    this.watch,
    required this.state,
    this.effort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || km != null) {
      map['km'] = Variable<double>(km);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    if (!nullToAbsent || pulseAvg != null) {
      map['pulse_avg'] = Variable<int>(pulseAvg);
    }
    if (!nullToAbsent || pulseMax != null) {
      map['pulse_max'] = Variable<int>(pulseMax);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || weather != null) {
      map['weather'] = Variable<String>(weather);
    }
    if (!nullToAbsent || shoes != null) {
      map['shoes'] = Variable<String>(shoes);
    }
    if (!nullToAbsent || watch != null) {
      map['watch'] = Variable<String>(watch);
    }
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || effort != null) {
      map['effort'] = Variable<int>(effort);
    }
    return map;
  }

  SportRunsCompanion toCompanion(bool nullToAbsent) {
    return SportRunsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: Value(date),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      km: km == null && nullToAbsent ? const Value.absent() : Value(km),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      pulseAvg: pulseAvg == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseAvg),
      pulseMax: pulseMax == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseMax),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      weather: weather == null && nullToAbsent
          ? const Value.absent()
          : Value(weather),
      shoes: shoes == null && nullToAbsent
          ? const Value.absent()
          : Value(shoes),
      watch: watch == null && nullToAbsent
          ? const Value.absent()
          : Value(watch),
      state: Value(state),
      effort: effort == null && nullToAbsent
          ? const Value.absent()
          : Value(effort),
    );
  }

  factory SportRun.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SportRun(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String>(json['date']),
      kind: serializer.fromJson<String?>(json['kind']),
      km: serializer.fromJson<double?>(json['km']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      pulseAvg: serializer.fromJson<int?>(json['pulseAvg']),
      pulseMax: serializer.fromJson<int?>(json['pulseMax']),
      note: serializer.fromJson<String?>(json['note']),
      weather: serializer.fromJson<String?>(json['weather']),
      shoes: serializer.fromJson<String?>(json['shoes']),
      watch: serializer.fromJson<String?>(json['watch']),
      state: serializer.fromJson<String>(json['state']),
      effort: serializer.fromJson<int?>(json['effort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String>(date),
      'kind': serializer.toJson<String?>(kind),
      'km': serializer.toJson<double?>(km),
      'seconds': serializer.toJson<int?>(seconds),
      'pulseAvg': serializer.toJson<int?>(pulseAvg),
      'pulseMax': serializer.toJson<int?>(pulseMax),
      'note': serializer.toJson<String?>(note),
      'weather': serializer.toJson<String?>(weather),
      'shoes': serializer.toJson<String?>(shoes),
      'watch': serializer.toJson<String?>(watch),
      'state': serializer.toJson<String>(state),
      'effort': serializer.toJson<int?>(effort),
    };
  }

  SportRun copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? date,
    Value<String?> kind = const Value.absent(),
    Value<double?> km = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    Value<int?> pulseAvg = const Value.absent(),
    Value<int?> pulseMax = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> weather = const Value.absent(),
    Value<String?> shoes = const Value.absent(),
    Value<String?> watch = const Value.absent(),
    String? state,
    Value<int?> effort = const Value.absent(),
  }) => SportRun(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date ?? this.date,
    kind: kind.present ? kind.value : this.kind,
    km: km.present ? km.value : this.km,
    seconds: seconds.present ? seconds.value : this.seconds,
    pulseAvg: pulseAvg.present ? pulseAvg.value : this.pulseAvg,
    pulseMax: pulseMax.present ? pulseMax.value : this.pulseMax,
    note: note.present ? note.value : this.note,
    weather: weather.present ? weather.value : this.weather,
    shoes: shoes.present ? shoes.value : this.shoes,
    watch: watch.present ? watch.value : this.watch,
    state: state ?? this.state,
    effort: effort.present ? effort.value : this.effort,
  );
  SportRun copyWithCompanion(SportRunsCompanion data) {
    return SportRun(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      km: data.km.present ? data.km.value : this.km,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      pulseAvg: data.pulseAvg.present ? data.pulseAvg.value : this.pulseAvg,
      pulseMax: data.pulseMax.present ? data.pulseMax.value : this.pulseMax,
      note: data.note.present ? data.note.value : this.note,
      weather: data.weather.present ? data.weather.value : this.weather,
      shoes: data.shoes.present ? data.shoes.value : this.shoes,
      watch: data.watch.present ? data.watch.value : this.watch,
      state: data.state.present ? data.state.value : this.state,
      effort: data.effort.present ? data.effort.value : this.effort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SportRun(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('km: $km, ')
          ..write('seconds: $seconds, ')
          ..write('pulseAvg: $pulseAvg, ')
          ..write('pulseMax: $pulseMax, ')
          ..write('note: $note, ')
          ..write('weather: $weather, ')
          ..write('shoes: $shoes, ')
          ..write('watch: $watch, ')
          ..write('state: $state, ')
          ..write('effort: $effort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    kind,
    km,
    seconds,
    pulseAvg,
    pulseMax,
    note,
    weather,
    shoes,
    watch,
    state,
    effort,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SportRun &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.km == this.km &&
          other.seconds == this.seconds &&
          other.pulseAvg == this.pulseAvg &&
          other.pulseMax == this.pulseMax &&
          other.note == this.note &&
          other.weather == this.weather &&
          other.shoes == this.shoes &&
          other.watch == this.watch &&
          other.state == this.state &&
          other.effort == this.effort);
}

class SportRunsCompanion extends UpdateCompanion<SportRun> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> date;
  final Value<String?> kind;
  final Value<double?> km;
  final Value<int?> seconds;
  final Value<int?> pulseAvg;
  final Value<int?> pulseMax;
  final Value<String?> note;
  final Value<String?> weather;
  final Value<String?> shoes;
  final Value<String?> watch;
  final Value<String> state;
  final Value<int?> effort;
  final Value<int> rowid;
  const SportRunsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.km = const Value.absent(),
    this.seconds = const Value.absent(),
    this.pulseAvg = const Value.absent(),
    this.pulseMax = const Value.absent(),
    this.note = const Value.absent(),
    this.weather = const Value.absent(),
    this.shoes = const Value.absent(),
    this.watch = const Value.absent(),
    this.state = const Value.absent(),
    this.effort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SportRunsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String date,
    this.kind = const Value.absent(),
    this.km = const Value.absent(),
    this.seconds = const Value.absent(),
    this.pulseAvg = const Value.absent(),
    this.pulseMax = const Value.absent(),
    this.note = const Value.absent(),
    this.weather = const Value.absent(),
    this.shoes = const Value.absent(),
    this.watch = const Value.absent(),
    this.state = const Value.absent(),
    this.effort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       date = Value(date);
  static Insertable<SportRun> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<String>? kind,
    Expression<double>? km,
    Expression<int>? seconds,
    Expression<int>? pulseAvg,
    Expression<int>? pulseMax,
    Expression<String>? note,
    Expression<String>? weather,
    Expression<String>? shoes,
    Expression<String>? watch,
    Expression<String>? state,
    Expression<int>? effort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (km != null) 'km': km,
      if (seconds != null) 'seconds': seconds,
      if (pulseAvg != null) 'pulse_avg': pulseAvg,
      if (pulseMax != null) 'pulse_max': pulseMax,
      if (note != null) 'note': note,
      if (weather != null) 'weather': weather,
      if (shoes != null) 'shoes': shoes,
      if (watch != null) 'watch': watch,
      if (state != null) 'state': state,
      if (effort != null) 'effort': effort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SportRunsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? date,
    Value<String?>? kind,
    Value<double?>? km,
    Value<int?>? seconds,
    Value<int?>? pulseAvg,
    Value<int?>? pulseMax,
    Value<String?>? note,
    Value<String?>? weather,
    Value<String?>? shoes,
    Value<String?>? watch,
    Value<String>? state,
    Value<int?>? effort,
    Value<int>? rowid,
  }) {
    return SportRunsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      km: km ?? this.km,
      seconds: seconds ?? this.seconds,
      pulseAvg: pulseAvg ?? this.pulseAvg,
      pulseMax: pulseMax ?? this.pulseMax,
      note: note ?? this.note,
      weather: weather ?? this.weather,
      shoes: shoes ?? this.shoes,
      watch: watch ?? this.watch,
      state: state ?? this.state,
      effort: effort ?? this.effort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (km.present) {
      map['km'] = Variable<double>(km.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (pulseAvg.present) {
      map['pulse_avg'] = Variable<int>(pulseAvg.value);
    }
    if (pulseMax.present) {
      map['pulse_max'] = Variable<int>(pulseMax.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (weather.present) {
      map['weather'] = Variable<String>(weather.value);
    }
    if (shoes.present) {
      map['shoes'] = Variable<String>(shoes.value);
    }
    if (watch.present) {
      map['watch'] = Variable<String>(watch.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (effort.present) {
      map['effort'] = Variable<int>(effort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SportRunsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('km: $km, ')
          ..write('seconds: $seconds, ')
          ..write('pulseAvg: $pulseAvg, ')
          ..write('pulseMax: $pulseMax, ')
          ..write('note: $note, ')
          ..write('weather: $weather, ')
          ..write('shoes: $shoes, ')
          ..write('watch: $watch, ')
          ..write('state: $state, ')
          ..write('effort: $effort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SportSetsTable extends SportSets
    with TableInfo<$SportSetsTable, SportSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SportSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  @override
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseMeta = const VerificationMeta(
    'exercise',
  );
  @override
  late final GeneratedColumn<String> exercise = GeneratedColumn<String>(
    'exercise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _variantMeta = const VerificationMeta(
    'variant',
  );
  @override
  late final GeneratedColumn<String> variant = GeneratedColumn<String>(
    'variant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  @override
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
    'side',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _setNoMeta = const VerificationMeta('setNo');
  @override
  late final GeneratedColumn<int> setNo = GeneratedColumn<int>(
    'set_no',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kgMeta = const VerificationMeta('kg');
  @override
  late final GeneratedColumn<double> kg = GeneratedColumn<double>(
    'kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artMeta = const VerificationMeta('art');
  @override
  late final GeneratedColumn<String> art = GeneratedColumn<String>(
    'art',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseAvgMeta = const VerificationMeta(
    'pulseAvg',
  );
  @override
  late final GeneratedColumn<int> pulseAvg = GeneratedColumn<int>(
    'pulse_avg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effortMeta = const VerificationMeta('effort');
  @override
  late final GeneratedColumn<int> effort = GeneratedColumn<int>(
    'effort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('erledigt'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    ord,
    goal,
    exercise,
    device,
    variant,
    side,
    setNo,
    kg,
    reps,
    art,
    note,
    seconds,
    pulseAvg,
    effort,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sport_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<SportSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    }
    if (data.containsKey('exercise')) {
      context.handle(
        _exerciseMeta,
        exercise.isAcceptableOrUnknown(data['exercise']!, _exerciseMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseMeta);
    }
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    }
    if (data.containsKey('variant')) {
      context.handle(
        _variantMeta,
        variant.isAcceptableOrUnknown(data['variant']!, _variantMeta),
      );
    }
    if (data.containsKey('side')) {
      context.handle(
        _sideMeta,
        side.isAcceptableOrUnknown(data['side']!, _sideMeta),
      );
    }
    if (data.containsKey('set_no')) {
      context.handle(
        _setNoMeta,
        setNo.isAcceptableOrUnknown(data['set_no']!, _setNoMeta),
      );
    }
    if (data.containsKey('kg')) {
      context.handle(_kgMeta, kg.isAcceptableOrUnknown(data['kg']!, _kgMeta));
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('art')) {
      context.handle(
        _artMeta,
        art.isAcceptableOrUnknown(data['art']!, _artMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('pulse_avg')) {
      context.handle(
        _pulseAvgMeta,
        pulseAvg.isAcceptableOrUnknown(data['pulse_avg']!, _pulseAvgMeta),
      );
    }
    if (data.containsKey('effort')) {
      context.handle(
        _effortMeta,
        effort.isAcceptableOrUnknown(data['effort']!, _effortMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SportSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SportSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      ),
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      ),
      exercise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise'],
      )!,
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      ),
      variant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant'],
      ),
      side: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side'],
      ),
      setNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_no'],
      ),
      kg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kg'],
      ),
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      ),
      art: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}art'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      pulseAvg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_avg'],
      ),
      effort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effort'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $SportSetsTable createAlias(String alias) {
    return $SportSetsTable(attachedDatabase, alias);
  }
}

class SportSet extends DataClass implements Insertable<SportSet> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String date;
  final int? ord;
  final String? goal;
  final String exercise;
  final String? device;
  final String? variant;
  final String? side;
  final int? setNo;
  final double? kg;
  final int? reps;
  final String? art;
  final String? note;
  final int? seconds;
  final int? pulseAvg;
  final int? effort;
  final String state;
  const SportSet({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.date,
    this.ord,
    this.goal,
    required this.exercise,
    this.device,
    this.variant,
    this.side,
    this.setNo,
    this.kg,
    this.reps,
    this.art,
    this.note,
    this.seconds,
    this.pulseAvg,
    this.effort,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || ord != null) {
      map['ord'] = Variable<int>(ord);
    }
    if (!nullToAbsent || goal != null) {
      map['goal'] = Variable<String>(goal);
    }
    map['exercise'] = Variable<String>(exercise);
    if (!nullToAbsent || device != null) {
      map['device'] = Variable<String>(device);
    }
    if (!nullToAbsent || variant != null) {
      map['variant'] = Variable<String>(variant);
    }
    if (!nullToAbsent || side != null) {
      map['side'] = Variable<String>(side);
    }
    if (!nullToAbsent || setNo != null) {
      map['set_no'] = Variable<int>(setNo);
    }
    if (!nullToAbsent || kg != null) {
      map['kg'] = Variable<double>(kg);
    }
    if (!nullToAbsent || reps != null) {
      map['reps'] = Variable<int>(reps);
    }
    if (!nullToAbsent || art != null) {
      map['art'] = Variable<String>(art);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    if (!nullToAbsent || pulseAvg != null) {
      map['pulse_avg'] = Variable<int>(pulseAvg);
    }
    if (!nullToAbsent || effort != null) {
      map['effort'] = Variable<int>(effort);
    }
    map['state'] = Variable<String>(state);
    return map;
  }

  SportSetsCompanion toCompanion(bool nullToAbsent) {
    return SportSetsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: Value(date),
      ord: ord == null && nullToAbsent ? const Value.absent() : Value(ord),
      goal: goal == null && nullToAbsent ? const Value.absent() : Value(goal),
      exercise: Value(exercise),
      device: device == null && nullToAbsent
          ? const Value.absent()
          : Value(device),
      variant: variant == null && nullToAbsent
          ? const Value.absent()
          : Value(variant),
      side: side == null && nullToAbsent ? const Value.absent() : Value(side),
      setNo: setNo == null && nullToAbsent
          ? const Value.absent()
          : Value(setNo),
      kg: kg == null && nullToAbsent ? const Value.absent() : Value(kg),
      reps: reps == null && nullToAbsent ? const Value.absent() : Value(reps),
      art: art == null && nullToAbsent ? const Value.absent() : Value(art),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      pulseAvg: pulseAvg == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseAvg),
      effort: effort == null && nullToAbsent
          ? const Value.absent()
          : Value(effort),
      state: Value(state),
    );
  }

  factory SportSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SportSet(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String>(json['date']),
      ord: serializer.fromJson<int?>(json['ord']),
      goal: serializer.fromJson<String?>(json['goal']),
      exercise: serializer.fromJson<String>(json['exercise']),
      device: serializer.fromJson<String?>(json['device']),
      variant: serializer.fromJson<String?>(json['variant']),
      side: serializer.fromJson<String?>(json['side']),
      setNo: serializer.fromJson<int?>(json['setNo']),
      kg: serializer.fromJson<double?>(json['kg']),
      reps: serializer.fromJson<int?>(json['reps']),
      art: serializer.fromJson<String?>(json['art']),
      note: serializer.fromJson<String?>(json['note']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      pulseAvg: serializer.fromJson<int?>(json['pulseAvg']),
      effort: serializer.fromJson<int?>(json['effort']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String>(date),
      'ord': serializer.toJson<int?>(ord),
      'goal': serializer.toJson<String?>(goal),
      'exercise': serializer.toJson<String>(exercise),
      'device': serializer.toJson<String?>(device),
      'variant': serializer.toJson<String?>(variant),
      'side': serializer.toJson<String?>(side),
      'setNo': serializer.toJson<int?>(setNo),
      'kg': serializer.toJson<double?>(kg),
      'reps': serializer.toJson<int?>(reps),
      'art': serializer.toJson<String?>(art),
      'note': serializer.toJson<String?>(note),
      'seconds': serializer.toJson<int?>(seconds),
      'pulseAvg': serializer.toJson<int?>(pulseAvg),
      'effort': serializer.toJson<int?>(effort),
      'state': serializer.toJson<String>(state),
    };
  }

  SportSet copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? date,
    Value<int?> ord = const Value.absent(),
    Value<String?> goal = const Value.absent(),
    String? exercise,
    Value<String?> device = const Value.absent(),
    Value<String?> variant = const Value.absent(),
    Value<String?> side = const Value.absent(),
    Value<int?> setNo = const Value.absent(),
    Value<double?> kg = const Value.absent(),
    Value<int?> reps = const Value.absent(),
    Value<String?> art = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    Value<int?> pulseAvg = const Value.absent(),
    Value<int?> effort = const Value.absent(),
    String? state,
  }) => SportSet(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date ?? this.date,
    ord: ord.present ? ord.value : this.ord,
    goal: goal.present ? goal.value : this.goal,
    exercise: exercise ?? this.exercise,
    device: device.present ? device.value : this.device,
    variant: variant.present ? variant.value : this.variant,
    side: side.present ? side.value : this.side,
    setNo: setNo.present ? setNo.value : this.setNo,
    kg: kg.present ? kg.value : this.kg,
    reps: reps.present ? reps.value : this.reps,
    art: art.present ? art.value : this.art,
    note: note.present ? note.value : this.note,
    seconds: seconds.present ? seconds.value : this.seconds,
    pulseAvg: pulseAvg.present ? pulseAvg.value : this.pulseAvg,
    effort: effort.present ? effort.value : this.effort,
    state: state ?? this.state,
  );
  SportSet copyWithCompanion(SportSetsCompanion data) {
    return SportSet(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      ord: data.ord.present ? data.ord.value : this.ord,
      goal: data.goal.present ? data.goal.value : this.goal,
      exercise: data.exercise.present ? data.exercise.value : this.exercise,
      device: data.device.present ? data.device.value : this.device,
      variant: data.variant.present ? data.variant.value : this.variant,
      side: data.side.present ? data.side.value : this.side,
      setNo: data.setNo.present ? data.setNo.value : this.setNo,
      kg: data.kg.present ? data.kg.value : this.kg,
      reps: data.reps.present ? data.reps.value : this.reps,
      art: data.art.present ? data.art.value : this.art,
      note: data.note.present ? data.note.value : this.note,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      pulseAvg: data.pulseAvg.present ? data.pulseAvg.value : this.pulseAvg,
      effort: data.effort.present ? data.effort.value : this.effort,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SportSet(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('ord: $ord, ')
          ..write('goal: $goal, ')
          ..write('exercise: $exercise, ')
          ..write('device: $device, ')
          ..write('variant: $variant, ')
          ..write('side: $side, ')
          ..write('setNo: $setNo, ')
          ..write('kg: $kg, ')
          ..write('reps: $reps, ')
          ..write('art: $art, ')
          ..write('note: $note, ')
          ..write('seconds: $seconds, ')
          ..write('pulseAvg: $pulseAvg, ')
          ..write('effort: $effort, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    ord,
    goal,
    exercise,
    device,
    variant,
    side,
    setNo,
    kg,
    reps,
    art,
    note,
    seconds,
    pulseAvg,
    effort,
    state,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SportSet &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.ord == this.ord &&
          other.goal == this.goal &&
          other.exercise == this.exercise &&
          other.device == this.device &&
          other.variant == this.variant &&
          other.side == this.side &&
          other.setNo == this.setNo &&
          other.kg == this.kg &&
          other.reps == this.reps &&
          other.art == this.art &&
          other.note == this.note &&
          other.seconds == this.seconds &&
          other.pulseAvg == this.pulseAvg &&
          other.effort == this.effort &&
          other.state == this.state);
}

class SportSetsCompanion extends UpdateCompanion<SportSet> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> date;
  final Value<int?> ord;
  final Value<String?> goal;
  final Value<String> exercise;
  final Value<String?> device;
  final Value<String?> variant;
  final Value<String?> side;
  final Value<int?> setNo;
  final Value<double?> kg;
  final Value<int?> reps;
  final Value<String?> art;
  final Value<String?> note;
  final Value<int?> seconds;
  final Value<int?> pulseAvg;
  final Value<int?> effort;
  final Value<String> state;
  final Value<int> rowid;
  const SportSetsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.ord = const Value.absent(),
    this.goal = const Value.absent(),
    this.exercise = const Value.absent(),
    this.device = const Value.absent(),
    this.variant = const Value.absent(),
    this.side = const Value.absent(),
    this.setNo = const Value.absent(),
    this.kg = const Value.absent(),
    this.reps = const Value.absent(),
    this.art = const Value.absent(),
    this.note = const Value.absent(),
    this.seconds = const Value.absent(),
    this.pulseAvg = const Value.absent(),
    this.effort = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SportSetsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String date,
    this.ord = const Value.absent(),
    this.goal = const Value.absent(),
    required String exercise,
    this.device = const Value.absent(),
    this.variant = const Value.absent(),
    this.side = const Value.absent(),
    this.setNo = const Value.absent(),
    this.kg = const Value.absent(),
    this.reps = const Value.absent(),
    this.art = const Value.absent(),
    this.note = const Value.absent(),
    this.seconds = const Value.absent(),
    this.pulseAvg = const Value.absent(),
    this.effort = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       date = Value(date),
       exercise = Value(exercise);
  static Insertable<SportSet> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<int>? ord,
    Expression<String>? goal,
    Expression<String>? exercise,
    Expression<String>? device,
    Expression<String>? variant,
    Expression<String>? side,
    Expression<int>? setNo,
    Expression<double>? kg,
    Expression<int>? reps,
    Expression<String>? art,
    Expression<String>? note,
    Expression<int>? seconds,
    Expression<int>? pulseAvg,
    Expression<int>? effort,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (ord != null) 'ord': ord,
      if (goal != null) 'goal': goal,
      if (exercise != null) 'exercise': exercise,
      if (device != null) 'device': device,
      if (variant != null) 'variant': variant,
      if (side != null) 'side': side,
      if (setNo != null) 'set_no': setNo,
      if (kg != null) 'kg': kg,
      if (reps != null) 'reps': reps,
      if (art != null) 'art': art,
      if (note != null) 'note': note,
      if (seconds != null) 'seconds': seconds,
      if (pulseAvg != null) 'pulse_avg': pulseAvg,
      if (effort != null) 'effort': effort,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SportSetsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? date,
    Value<int?>? ord,
    Value<String?>? goal,
    Value<String>? exercise,
    Value<String?>? device,
    Value<String?>? variant,
    Value<String?>? side,
    Value<int?>? setNo,
    Value<double?>? kg,
    Value<int?>? reps,
    Value<String?>? art,
    Value<String?>? note,
    Value<int?>? seconds,
    Value<int?>? pulseAvg,
    Value<int?>? effort,
    Value<String>? state,
    Value<int>? rowid,
  }) {
    return SportSetsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      ord: ord ?? this.ord,
      goal: goal ?? this.goal,
      exercise: exercise ?? this.exercise,
      device: device ?? this.device,
      variant: variant ?? this.variant,
      side: side ?? this.side,
      setNo: setNo ?? this.setNo,
      kg: kg ?? this.kg,
      reps: reps ?? this.reps,
      art: art ?? this.art,
      note: note ?? this.note,
      seconds: seconds ?? this.seconds,
      pulseAvg: pulseAvg ?? this.pulseAvg,
      effort: effort ?? this.effort,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (exercise.present) {
      map['exercise'] = Variable<String>(exercise.value);
    }
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    if (variant.present) {
      map['variant'] = Variable<String>(variant.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    if (setNo.present) {
      map['set_no'] = Variable<int>(setNo.value);
    }
    if (kg.present) {
      map['kg'] = Variable<double>(kg.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (art.present) {
      map['art'] = Variable<String>(art.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (pulseAvg.present) {
      map['pulse_avg'] = Variable<int>(pulseAvg.value);
    }
    if (effort.present) {
      map['effort'] = Variable<int>(effort.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SportSetsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('ord: $ord, ')
          ..write('goal: $goal, ')
          ..write('exercise: $exercise, ')
          ..write('device: $device, ')
          ..write('variant: $variant, ')
          ..write('side: $side, ')
          ..write('setNo: $setNo, ')
          ..write('kg: $kg, ')
          ..write('reps: $reps, ')
          ..write('art: $art, ')
          ..write('note: $note, ')
          ..write('seconds: $seconds, ')
          ..write('pulseAvg: $pulseAvg, ')
          ..write('effort: $effort, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SportOtherTable extends SportOther
    with TableInfo<$SportOtherTable, SportOtherData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SportOtherTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sportMeta = const VerificationMeta('sport');
  @override
  late final GeneratedColumn<String> sport = GeneratedColumn<String>(
    'sport',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kmMeta = const VerificationMeta('km');
  @override
  late final GeneratedColumn<double> km = GeneratedColumn<double>(
    'km',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseAvgMeta = const VerificationMeta(
    'pulseAvg',
  );
  @override
  late final GeneratedColumn<int> pulseAvg = GeneratedColumn<int>(
    'pulse_avg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pulseMaxMeta = const VerificationMeta(
    'pulseMax',
  );
  @override
  late final GeneratedColumn<int> pulseMax = GeneratedColumn<int>(
    'pulse_max',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weatherMeta = const VerificationMeta(
    'weather',
  );
  @override
  late final GeneratedColumn<String> weather = GeneratedColumn<String>(
    'weather',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _watchMeta = const VerificationMeta('watch');
  @override
  late final GeneratedColumn<String> watch = GeneratedColumn<String>(
    'watch',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('erledigt'),
  );
  static const VerificationMeta _effortMeta = const VerificationMeta('effort');
  @override
  late final GeneratedColumn<int> effort = GeneratedColumn<int>(
    'effort',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    sport,
    km,
    seconds,
    pulseAvg,
    pulseMax,
    note,
    weather,
    cost,
    watch,
    state,
    effort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sport_other';
  @override
  VerificationContext validateIntegrity(
    Insertable<SportOtherData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('sport')) {
      context.handle(
        _sportMeta,
        sport.isAcceptableOrUnknown(data['sport']!, _sportMeta),
      );
    } else if (isInserting) {
      context.missing(_sportMeta);
    }
    if (data.containsKey('km')) {
      context.handle(_kmMeta, km.isAcceptableOrUnknown(data['km']!, _kmMeta));
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('pulse_avg')) {
      context.handle(
        _pulseAvgMeta,
        pulseAvg.isAcceptableOrUnknown(data['pulse_avg']!, _pulseAvgMeta),
      );
    }
    if (data.containsKey('pulse_max')) {
      context.handle(
        _pulseMaxMeta,
        pulseMax.isAcceptableOrUnknown(data['pulse_max']!, _pulseMaxMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('weather')) {
      context.handle(
        _weatherMeta,
        weather.isAcceptableOrUnknown(data['weather']!, _weatherMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('watch')) {
      context.handle(
        _watchMeta,
        watch.isAcceptableOrUnknown(data['watch']!, _watchMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('effort')) {
      context.handle(
        _effortMeta,
        effort.isAcceptableOrUnknown(data['effort']!, _effortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SportOtherData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SportOtherData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      sport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sport'],
      )!,
      km: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}km'],
      ),
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      ),
      pulseAvg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_avg'],
      ),
      pulseMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pulse_max'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      weather: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weather'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost'],
      ),
      watch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}watch'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      effort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effort'],
      ),
    );
  }

  @override
  $SportOtherTable createAlias(String alias) {
    return $SportOtherTable(attachedDatabase, alias);
  }
}

class SportOtherData extends DataClass implements Insertable<SportOtherData> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String date;
  final String sport;
  final double? km;
  final int? seconds;
  final int? pulseAvg;
  final int? pulseMax;
  final String? note;
  final String? weather;
  final double? cost;
  final String? watch;
  final String state;
  final int? effort;
  const SportOtherData({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.date,
    required this.sport,
    this.km,
    this.seconds,
    this.pulseAvg,
    this.pulseMax,
    this.note,
    this.weather,
    this.cost,
    this.watch,
    required this.state,
    this.effort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['date'] = Variable<String>(date);
    map['sport'] = Variable<String>(sport);
    if (!nullToAbsent || km != null) {
      map['km'] = Variable<double>(km);
    }
    if (!nullToAbsent || seconds != null) {
      map['seconds'] = Variable<int>(seconds);
    }
    if (!nullToAbsent || pulseAvg != null) {
      map['pulse_avg'] = Variable<int>(pulseAvg);
    }
    if (!nullToAbsent || pulseMax != null) {
      map['pulse_max'] = Variable<int>(pulseMax);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || weather != null) {
      map['weather'] = Variable<String>(weather);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<double>(cost);
    }
    if (!nullToAbsent || watch != null) {
      map['watch'] = Variable<String>(watch);
    }
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || effort != null) {
      map['effort'] = Variable<int>(effort);
    }
    return map;
  }

  SportOtherCompanion toCompanion(bool nullToAbsent) {
    return SportOtherCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: Value(date),
      sport: Value(sport),
      km: km == null && nullToAbsent ? const Value.absent() : Value(km),
      seconds: seconds == null && nullToAbsent
          ? const Value.absent()
          : Value(seconds),
      pulseAvg: pulseAvg == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseAvg),
      pulseMax: pulseMax == null && nullToAbsent
          ? const Value.absent()
          : Value(pulseMax),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      weather: weather == null && nullToAbsent
          ? const Value.absent()
          : Value(weather),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      watch: watch == null && nullToAbsent
          ? const Value.absent()
          : Value(watch),
      state: Value(state),
      effort: effort == null && nullToAbsent
          ? const Value.absent()
          : Value(effort),
    );
  }

  factory SportOtherData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SportOtherData(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String>(json['date']),
      sport: serializer.fromJson<String>(json['sport']),
      km: serializer.fromJson<double?>(json['km']),
      seconds: serializer.fromJson<int?>(json['seconds']),
      pulseAvg: serializer.fromJson<int?>(json['pulseAvg']),
      pulseMax: serializer.fromJson<int?>(json['pulseMax']),
      note: serializer.fromJson<String?>(json['note']),
      weather: serializer.fromJson<String?>(json['weather']),
      cost: serializer.fromJson<double?>(json['cost']),
      watch: serializer.fromJson<String?>(json['watch']),
      state: serializer.fromJson<String>(json['state']),
      effort: serializer.fromJson<int?>(json['effort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String>(date),
      'sport': serializer.toJson<String>(sport),
      'km': serializer.toJson<double?>(km),
      'seconds': serializer.toJson<int?>(seconds),
      'pulseAvg': serializer.toJson<int?>(pulseAvg),
      'pulseMax': serializer.toJson<int?>(pulseMax),
      'note': serializer.toJson<String?>(note),
      'weather': serializer.toJson<String?>(weather),
      'cost': serializer.toJson<double?>(cost),
      'watch': serializer.toJson<String?>(watch),
      'state': serializer.toJson<String>(state),
      'effort': serializer.toJson<int?>(effort),
    };
  }

  SportOtherData copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? date,
    String? sport,
    Value<double?> km = const Value.absent(),
    Value<int?> seconds = const Value.absent(),
    Value<int?> pulseAvg = const Value.absent(),
    Value<int?> pulseMax = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> weather = const Value.absent(),
    Value<double?> cost = const Value.absent(),
    Value<String?> watch = const Value.absent(),
    String? state,
    Value<int?> effort = const Value.absent(),
  }) => SportOtherData(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date ?? this.date,
    sport: sport ?? this.sport,
    km: km.present ? km.value : this.km,
    seconds: seconds.present ? seconds.value : this.seconds,
    pulseAvg: pulseAvg.present ? pulseAvg.value : this.pulseAvg,
    pulseMax: pulseMax.present ? pulseMax.value : this.pulseMax,
    note: note.present ? note.value : this.note,
    weather: weather.present ? weather.value : this.weather,
    cost: cost.present ? cost.value : this.cost,
    watch: watch.present ? watch.value : this.watch,
    state: state ?? this.state,
    effort: effort.present ? effort.value : this.effort,
  );
  SportOtherData copyWithCompanion(SportOtherCompanion data) {
    return SportOtherData(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      sport: data.sport.present ? data.sport.value : this.sport,
      km: data.km.present ? data.km.value : this.km,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      pulseAvg: data.pulseAvg.present ? data.pulseAvg.value : this.pulseAvg,
      pulseMax: data.pulseMax.present ? data.pulseMax.value : this.pulseMax,
      note: data.note.present ? data.note.value : this.note,
      weather: data.weather.present ? data.weather.value : this.weather,
      cost: data.cost.present ? data.cost.value : this.cost,
      watch: data.watch.present ? data.watch.value : this.watch,
      state: data.state.present ? data.state.value : this.state,
      effort: data.effort.present ? data.effort.value : this.effort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SportOtherData(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('sport: $sport, ')
          ..write('km: $km, ')
          ..write('seconds: $seconds, ')
          ..write('pulseAvg: $pulseAvg, ')
          ..write('pulseMax: $pulseMax, ')
          ..write('note: $note, ')
          ..write('weather: $weather, ')
          ..write('cost: $cost, ')
          ..write('watch: $watch, ')
          ..write('state: $state, ')
          ..write('effort: $effort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    sport,
    km,
    seconds,
    pulseAvg,
    pulseMax,
    note,
    weather,
    cost,
    watch,
    state,
    effort,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SportOtherData &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.sport == this.sport &&
          other.km == this.km &&
          other.seconds == this.seconds &&
          other.pulseAvg == this.pulseAvg &&
          other.pulseMax == this.pulseMax &&
          other.note == this.note &&
          other.weather == this.weather &&
          other.cost == this.cost &&
          other.watch == this.watch &&
          other.state == this.state &&
          other.effort == this.effort);
}

class SportOtherCompanion extends UpdateCompanion<SportOtherData> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> date;
  final Value<String> sport;
  final Value<double?> km;
  final Value<int?> seconds;
  final Value<int?> pulseAvg;
  final Value<int?> pulseMax;
  final Value<String?> note;
  final Value<String?> weather;
  final Value<double?> cost;
  final Value<String?> watch;
  final Value<String> state;
  final Value<int?> effort;
  final Value<int> rowid;
  const SportOtherCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.sport = const Value.absent(),
    this.km = const Value.absent(),
    this.seconds = const Value.absent(),
    this.pulseAvg = const Value.absent(),
    this.pulseMax = const Value.absent(),
    this.note = const Value.absent(),
    this.weather = const Value.absent(),
    this.cost = const Value.absent(),
    this.watch = const Value.absent(),
    this.state = const Value.absent(),
    this.effort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SportOtherCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String date,
    required String sport,
    this.km = const Value.absent(),
    this.seconds = const Value.absent(),
    this.pulseAvg = const Value.absent(),
    this.pulseMax = const Value.absent(),
    this.note = const Value.absent(),
    this.weather = const Value.absent(),
    this.cost = const Value.absent(),
    this.watch = const Value.absent(),
    this.state = const Value.absent(),
    this.effort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       date = Value(date),
       sport = Value(sport);
  static Insertable<SportOtherData> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<String>? sport,
    Expression<double>? km,
    Expression<int>? seconds,
    Expression<int>? pulseAvg,
    Expression<int>? pulseMax,
    Expression<String>? note,
    Expression<String>? weather,
    Expression<double>? cost,
    Expression<String>? watch,
    Expression<String>? state,
    Expression<int>? effort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (sport != null) 'sport': sport,
      if (km != null) 'km': km,
      if (seconds != null) 'seconds': seconds,
      if (pulseAvg != null) 'pulse_avg': pulseAvg,
      if (pulseMax != null) 'pulse_max': pulseMax,
      if (note != null) 'note': note,
      if (weather != null) 'weather': weather,
      if (cost != null) 'cost': cost,
      if (watch != null) 'watch': watch,
      if (state != null) 'state': state,
      if (effort != null) 'effort': effort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SportOtherCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? date,
    Value<String>? sport,
    Value<double?>? km,
    Value<int?>? seconds,
    Value<int?>? pulseAvg,
    Value<int?>? pulseMax,
    Value<String?>? note,
    Value<String?>? weather,
    Value<double?>? cost,
    Value<String?>? watch,
    Value<String>? state,
    Value<int?>? effort,
    Value<int>? rowid,
  }) {
    return SportOtherCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      sport: sport ?? this.sport,
      km: km ?? this.km,
      seconds: seconds ?? this.seconds,
      pulseAvg: pulseAvg ?? this.pulseAvg,
      pulseMax: pulseMax ?? this.pulseMax,
      note: note ?? this.note,
      weather: weather ?? this.weather,
      cost: cost ?? this.cost,
      watch: watch ?? this.watch,
      state: state ?? this.state,
      effort: effort ?? this.effort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (sport.present) {
      map['sport'] = Variable<String>(sport.value);
    }
    if (km.present) {
      map['km'] = Variable<double>(km.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (pulseAvg.present) {
      map['pulse_avg'] = Variable<int>(pulseAvg.value);
    }
    if (pulseMax.present) {
      map['pulse_max'] = Variable<int>(pulseMax.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (weather.present) {
      map['weather'] = Variable<String>(weather.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (watch.present) {
      map['watch'] = Variable<String>(watch.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (effort.present) {
      map['effort'] = Variable<int>(effort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SportOtherCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('sport: $sport, ')
          ..write('km: $km, ')
          ..write('seconds: $seconds, ')
          ..write('pulseAvg: $pulseAvg, ')
          ..write('pulseMax: $pulseMax, ')
          ..write('note: $note, ')
          ..write('weather: $weather, ')
          ..write('cost: $cost, ')
          ..write('watch: $watch, ')
          ..write('state: $state, ')
          ..write('effort: $effort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SportMetricsTable extends SportMetrics
    with TableInfo<$SportMetricsTable, SportMetric> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SportMetricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Eigene'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extraMeta = const VerificationMeta('extra');
  @override
  late final GeneratedColumn<String> extra = GeneratedColumn<String>(
    'extra',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    kind,
    value,
    source,
    note,
    extra,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sport_metrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<SportMetric> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('extra')) {
      context.handle(
        _extraMeta,
        extra.isAcceptableOrUnknown(data['extra']!, _extraMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SportMetric map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SportMetric(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      extra: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra'],
      ),
    );
  }

  @override
  $SportMetricsTable createAlias(String alias) {
    return $SportMetricsTable(attachedDatabase, alias);
  }
}

class SportMetric extends DataClass implements Insertable<SportMetric> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String date;
  final String kind;
  final double? value;
  final String source;
  final String? note;
  final String? extra;
  const SportMetric({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.date,
    required this.kind,
    this.value,
    required this.source,
    this.note,
    this.extra,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['date'] = Variable<String>(date);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<double>(value);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || extra != null) {
      map['extra'] = Variable<String>(extra);
    }
    return map;
  }

  SportMetricsCompanion toCompanion(bool nullToAbsent) {
    return SportMetricsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      date: Value(date),
      kind: Value(kind),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      source: Value(source),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      extra: extra == null && nullToAbsent
          ? const Value.absent()
          : Value(extra),
    );
  }

  factory SportMetric.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SportMetric(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      date: serializer.fromJson<String>(json['date']),
      kind: serializer.fromJson<String>(json['kind']),
      value: serializer.fromJson<double?>(json['value']),
      source: serializer.fromJson<String>(json['source']),
      note: serializer.fromJson<String?>(json['note']),
      extra: serializer.fromJson<String?>(json['extra']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'date': serializer.toJson<String>(date),
      'kind': serializer.toJson<String>(kind),
      'value': serializer.toJson<double?>(value),
      'source': serializer.toJson<String>(source),
      'note': serializer.toJson<String?>(note),
      'extra': serializer.toJson<String?>(extra),
    };
  }

  SportMetric copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? date,
    String? kind,
    Value<double?> value = const Value.absent(),
    String? source,
    Value<String?> note = const Value.absent(),
    Value<String?> extra = const Value.absent(),
  }) => SportMetric(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    value: value.present ? value.value : this.value,
    source: source ?? this.source,
    note: note.present ? note.value : this.note,
    extra: extra.present ? extra.value : this.extra,
  );
  SportMetric copyWithCompanion(SportMetricsCompanion data) {
    return SportMetric(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
      source: data.source.present ? data.source.value : this.source,
      note: data.note.present ? data.note.value : this.note,
      extra: data.extra.present ? data.extra.value : this.extra,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SportMetric(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('extra: $extra')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    date,
    kind,
    value,
    source,
    note,
    extra,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SportMetric &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.value == this.value &&
          other.source == this.source &&
          other.note == this.note &&
          other.extra == this.extra);
}

class SportMetricsCompanion extends UpdateCompanion<SportMetric> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> date;
  final Value<String> kind;
  final Value<double?> value;
  final Value<String> source;
  final Value<String?> note;
  final Value<String?> extra;
  final Value<int> rowid;
  const SportMetricsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.extra = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SportMetricsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String date,
    required String kind,
    this.value = const Value.absent(),
    this.source = const Value.absent(),
    this.note = const Value.absent(),
    this.extra = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       date = Value(date),
       kind = Value(kind);
  static Insertable<SportMetric> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? date,
    Expression<String>? kind,
    Expression<double>? value,
    Expression<String>? source,
    Expression<String>? note,
    Expression<String>? extra,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (source != null) 'source': source,
      if (note != null) 'note': note,
      if (extra != null) 'extra': extra,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SportMetricsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? date,
    Value<String>? kind,
    Value<double?>? value,
    Value<String>? source,
    Value<String?>? note,
    Value<String?>? extra,
    Value<int>? rowid,
  }) {
    return SportMetricsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      source: source ?? this.source,
      note: note ?? this.note,
      extra: extra ?? this.extra,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (extra.present) {
      map['extra'] = Variable<String>(extra.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SportMetricsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('source: $source, ')
          ..write('note: $note, ')
          ..write('extra: $extra, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppointmentsTable extends Appointments
    with TableInfo<$AppointmentsTable, Appointment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppointmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAtMeta = const VerificationMeta(
    'startAt',
  );
  @override
  late final GeneratedColumn<String> startAt = GeneratedColumn<String>(
    'start_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtMeta = const VerificationMeta('endAt');
  @override
  late final GeneratedColumn<String> endAt = GeneratedColumn<String>(
    'end_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _allDayMeta = const VerificationMeta('allDay');
  @override
  late final GeneratedColumn<bool> allDay = GeneratedColumn<bool>(
    'all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurrenceMeta = const VerificationMeta(
    'recurrence',
  );
  @override
  late final GeneratedColumn<String> recurrence = GeneratedColumn<String>(
    'recurrence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exdatesMeta = const VerificationMeta(
    'exdates',
  );
  @override
  late final GeneratedColumn<String> exdates = GeneratedColumn<String>(
    'exdates',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderMeta = const VerificationMeta(
    'reminder',
  );
  @override
  late final GeneratedColumn<String> reminder = GeneratedColumn<String>(
    'reminder',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    title,
    startAt,
    endAt,
    allDay,
    categoryId,
    location,
    note,
    recurrence,
    exdates,
    reminder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'appointments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Appointment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_at')) {
      context.handle(
        _startAtMeta,
        startAt.isAcceptableOrUnknown(data['start_at']!, _startAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startAtMeta);
    }
    if (data.containsKey('end_at')) {
      context.handle(
        _endAtMeta,
        endAt.isAcceptableOrUnknown(data['end_at']!, _endAtMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtMeta);
    }
    if (data.containsKey('all_day')) {
      context.handle(
        _allDayMeta,
        allDay.isAcceptableOrUnknown(data['all_day']!, _allDayMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('recurrence')) {
      context.handle(
        _recurrenceMeta,
        recurrence.isAcceptableOrUnknown(data['recurrence']!, _recurrenceMeta),
      );
    }
    if (data.containsKey('exdates')) {
      context.handle(
        _exdatesMeta,
        exdates.isAcceptableOrUnknown(data['exdates']!, _exdatesMeta),
      );
    }
    if (data.containsKey('reminder')) {
      context.handle(
        _reminderMeta,
        reminder.isAcceptableOrUnknown(data['reminder']!, _reminderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Appointment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Appointment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_at'],
      )!,
      endAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_at'],
      )!,
      allDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}all_day'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      recurrence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence'],
      ),
      exdates: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exdates'],
      ),
      reminder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder'],
      ),
    );
  }

  @override
  $AppointmentsTable createAlias(String alias) {
    return $AppointmentsTable(attachedDatabase, alias);
  }
}

class Appointment extends DataClass implements Insertable<Appointment> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String title;
  final String startAt;
  final String endAt;
  final bool allDay;
  final String? categoryId;
  final String? location;
  final String? note;
  final String? recurrence;
  final String? exdates;
  final String? reminder;
  const Appointment({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.allDay,
    this.categoryId,
    this.location,
    this.note,
    this.recurrence,
    this.exdates,
    this.reminder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['title'] = Variable<String>(title);
    map['start_at'] = Variable<String>(startAt);
    map['end_at'] = Variable<String>(endAt);
    map['all_day'] = Variable<bool>(allDay);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || location != null) {
      map['location'] = Variable<String>(location);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || recurrence != null) {
      map['recurrence'] = Variable<String>(recurrence);
    }
    if (!nullToAbsent || exdates != null) {
      map['exdates'] = Variable<String>(exdates);
    }
    if (!nullToAbsent || reminder != null) {
      map['reminder'] = Variable<String>(reminder);
    }
    return map;
  }

  AppointmentsCompanion toCompanion(bool nullToAbsent) {
    return AppointmentsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      title: Value(title),
      startAt: Value(startAt),
      endAt: Value(endAt),
      allDay: Value(allDay),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      location: location == null && nullToAbsent
          ? const Value.absent()
          : Value(location),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      recurrence: recurrence == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrence),
      exdates: exdates == null && nullToAbsent
          ? const Value.absent()
          : Value(exdates),
      reminder: reminder == null && nullToAbsent
          ? const Value.absent()
          : Value(reminder),
    );
  }

  factory Appointment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Appointment(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      title: serializer.fromJson<String>(json['title']),
      startAt: serializer.fromJson<String>(json['startAt']),
      endAt: serializer.fromJson<String>(json['endAt']),
      allDay: serializer.fromJson<bool>(json['allDay']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      location: serializer.fromJson<String?>(json['location']),
      note: serializer.fromJson<String?>(json['note']),
      recurrence: serializer.fromJson<String?>(json['recurrence']),
      exdates: serializer.fromJson<String?>(json['exdates']),
      reminder: serializer.fromJson<String?>(json['reminder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'title': serializer.toJson<String>(title),
      'startAt': serializer.toJson<String>(startAt),
      'endAt': serializer.toJson<String>(endAt),
      'allDay': serializer.toJson<bool>(allDay),
      'categoryId': serializer.toJson<String?>(categoryId),
      'location': serializer.toJson<String?>(location),
      'note': serializer.toJson<String?>(note),
      'recurrence': serializer.toJson<String?>(recurrence),
      'exdates': serializer.toJson<String?>(exdates),
      'reminder': serializer.toJson<String?>(reminder),
    };
  }

  Appointment copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? title,
    String? startAt,
    String? endAt,
    bool? allDay,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> location = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> recurrence = const Value.absent(),
    Value<String?> exdates = const Value.absent(),
    Value<String?> reminder = const Value.absent(),
  }) => Appointment(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    title: title ?? this.title,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    allDay: allDay ?? this.allDay,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    location: location.present ? location.value : this.location,
    note: note.present ? note.value : this.note,
    recurrence: recurrence.present ? recurrence.value : this.recurrence,
    exdates: exdates.present ? exdates.value : this.exdates,
    reminder: reminder.present ? reminder.value : this.reminder,
  );
  Appointment copyWithCompanion(AppointmentsCompanion data) {
    return Appointment(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      title: data.title.present ? data.title.value : this.title,
      startAt: data.startAt.present ? data.startAt.value : this.startAt,
      endAt: data.endAt.present ? data.endAt.value : this.endAt,
      allDay: data.allDay.present ? data.allDay.value : this.allDay,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      location: data.location.present ? data.location.value : this.location,
      note: data.note.present ? data.note.value : this.note,
      recurrence: data.recurrence.present
          ? data.recurrence.value
          : this.recurrence,
      exdates: data.exdates.present ? data.exdates.value : this.exdates,
      reminder: data.reminder.present ? data.reminder.value : this.reminder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Appointment(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('title: $title, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('allDay: $allDay, ')
          ..write('categoryId: $categoryId, ')
          ..write('location: $location, ')
          ..write('note: $note, ')
          ..write('recurrence: $recurrence, ')
          ..write('exdates: $exdates, ')
          ..write('reminder: $reminder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    title,
    startAt,
    endAt,
    allDay,
    categoryId,
    location,
    note,
    recurrence,
    exdates,
    reminder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Appointment &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.title == this.title &&
          other.startAt == this.startAt &&
          other.endAt == this.endAt &&
          other.allDay == this.allDay &&
          other.categoryId == this.categoryId &&
          other.location == this.location &&
          other.note == this.note &&
          other.recurrence == this.recurrence &&
          other.exdates == this.exdates &&
          other.reminder == this.reminder);
}

class AppointmentsCompanion extends UpdateCompanion<Appointment> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> title;
  final Value<String> startAt;
  final Value<String> endAt;
  final Value<bool> allDay;
  final Value<String?> categoryId;
  final Value<String?> location;
  final Value<String?> note;
  final Value<String?> recurrence;
  final Value<String?> exdates;
  final Value<String?> reminder;
  final Value<int> rowid;
  const AppointmentsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.title = const Value.absent(),
    this.startAt = const Value.absent(),
    this.endAt = const Value.absent(),
    this.allDay = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.location = const Value.absent(),
    this.note = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.exdates = const Value.absent(),
    this.reminder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppointmentsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String title,
    required String startAt,
    required String endAt,
    this.allDay = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.location = const Value.absent(),
    this.note = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.exdates = const Value.absent(),
    this.reminder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       title = Value(title),
       startAt = Value(startAt),
       endAt = Value(endAt);
  static Insertable<Appointment> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? title,
    Expression<String>? startAt,
    Expression<String>? endAt,
    Expression<bool>? allDay,
    Expression<String>? categoryId,
    Expression<String>? location,
    Expression<String>? note,
    Expression<String>? recurrence,
    Expression<String>? exdates,
    Expression<String>? reminder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (title != null) 'title': title,
      if (startAt != null) 'start_at': startAt,
      if (endAt != null) 'end_at': endAt,
      if (allDay != null) 'all_day': allDay,
      if (categoryId != null) 'category_id': categoryId,
      if (location != null) 'location': location,
      if (note != null) 'note': note,
      if (recurrence != null) 'recurrence': recurrence,
      if (exdates != null) 'exdates': exdates,
      if (reminder != null) 'reminder': reminder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppointmentsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? title,
    Value<String>? startAt,
    Value<String>? endAt,
    Value<bool>? allDay,
    Value<String?>? categoryId,
    Value<String?>? location,
    Value<String?>? note,
    Value<String?>? recurrence,
    Value<String?>? exdates,
    Value<String?>? reminder,
    Value<int>? rowid,
  }) {
    return AppointmentsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      title: title ?? this.title,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      allDay: allDay ?? this.allDay,
      categoryId: categoryId ?? this.categoryId,
      location: location ?? this.location,
      note: note ?? this.note,
      recurrence: recurrence ?? this.recurrence,
      exdates: exdates ?? this.exdates,
      reminder: reminder ?? this.reminder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startAt.present) {
      map['start_at'] = Variable<String>(startAt.value);
    }
    if (endAt.present) {
      map['end_at'] = Variable<String>(endAt.value);
    }
    if (allDay.present) {
      map['all_day'] = Variable<bool>(allDay.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (recurrence.present) {
      map['recurrence'] = Variable<String>(recurrence.value);
    }
    if (exdates.present) {
      map['exdates'] = Variable<String>(exdates.value);
    }
    if (reminder.present) {
      map['reminder'] = Variable<String>(reminder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppointmentsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('title: $title, ')
          ..write('startAt: $startAt, ')
          ..write('endAt: $endAt, ')
          ..write('allDay: $allDay, ')
          ..write('categoryId: $categoryId, ')
          ..write('location: $location, ')
          ..write('note: $note, ')
          ..write('recurrence: $recurrence, ')
          ..write('exdates: $exdates, ')
          ..write('reminder: $reminder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalCategoriesTable extends CalCategories
    with TableInfo<$CalCategoriesTable, CalCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originMeta = const VerificationMeta('origin');
  @override
  late final GeneratedColumn<String> origin = GeneratedColumn<String>(
    'origin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inStatsMeta = const VerificationMeta(
    'inStats',
  );
  @override
  late final GeneratedColumn<bool> inStats = GeneratedColumn<bool>(
    'in_stats',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_stats" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    name,
    color,
    inStats,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cal_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('origin')) {
      context.handle(
        _originMeta,
        origin.isAcceptableOrUnknown(data['origin']!, _originMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('in_stats')) {
      context.handle(
        _inStatsMeta,
        inStats.isAcceptableOrUnknown(data['in_stats']!, _inStatsMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      origin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      inStats: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_stats'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CalCategoriesTable createAlias(String alias) {
    return $CalCategoriesTable(attachedDatabase, alias);
  }
}

class CalCategory extends DataClass implements Insertable<CalCategory> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final int createdAt;
  final String? origin;
  final String name;
  final int color;
  final bool inStats;
  final int sortOrder;
  const CalCategory({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.createdAt,
    this.origin,
    required this.name,
    required this.color,
    required this.inStats,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || origin != null) {
      map['origin'] = Variable<String>(origin);
    }
    map['name'] = Variable<String>(name);
    map['color'] = Variable<int>(color);
    map['in_stats'] = Variable<bool>(inStats);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CalCategoriesCompanion toCompanion(bool nullToAbsent) {
    return CalCategoriesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      createdAt: Value(createdAt),
      origin: origin == null && nullToAbsent
          ? const Value.absent()
          : Value(origin),
      name: Value(name),
      color: Value(color),
      inStats: Value(inStats),
      sortOrder: Value(sortOrder),
    );
  }

  factory CalCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalCategory(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      origin: serializer.fromJson<String?>(json['origin']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int>(json['color']),
      inStats: serializer.fromJson<bool>(json['inStats']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'createdAt': serializer.toJson<int>(createdAt),
      'origin': serializer.toJson<String?>(origin),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int>(color),
      'inStats': serializer.toJson<bool>(inStats),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CalCategory copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    int? createdAt,
    Value<String?> origin = const Value.absent(),
    String? name,
    int? color,
    bool? inStats,
    int? sortOrder,
  }) => CalCategory(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    createdAt: createdAt ?? this.createdAt,
    origin: origin.present ? origin.value : this.origin,
    name: name ?? this.name,
    color: color ?? this.color,
    inStats: inStats ?? this.inStats,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  CalCategory copyWithCompanion(CalCategoriesCompanion data) {
    return CalCategory(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      origin: data.origin.present ? data.origin.value : this.origin,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      inStats: data.inStats.present ? data.inStats.value : this.inStats,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalCategory(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('inStats: $inStats, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    createdAt,
    origin,
    name,
    color,
    inStats,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalCategory &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.createdAt == this.createdAt &&
          other.origin == this.origin &&
          other.name == this.name &&
          other.color == this.color &&
          other.inStats == this.inStats &&
          other.sortOrder == this.sortOrder);
}

class CalCategoriesCompanion extends UpdateCompanion<CalCategory> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<int> createdAt;
  final Value<String?> origin;
  final Value<String> name;
  final Value<int> color;
  final Value<bool> inStats;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const CalCategoriesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.origin = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.inStats = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalCategoriesCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required int createdAt,
    this.origin = const Value.absent(),
    required String name,
    required int color,
    this.inStats = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       createdAt = Value(createdAt),
       name = Value(name),
       color = Value(color);
  static Insertable<CalCategory> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<int>? createdAt,
    Expression<String>? origin,
    Expression<String>? name,
    Expression<int>? color,
    Expression<bool>? inStats,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (createdAt != null) 'created_at': createdAt,
      if (origin != null) 'origin': origin,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (inStats != null) 'in_stats': inStats,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalCategoriesCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<int>? createdAt,
    Value<String?>? origin,
    Value<String>? name,
    Value<int>? color,
    Value<bool>? inStats,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return CalCategoriesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      createdAt: createdAt ?? this.createdAt,
      origin: origin ?? this.origin,
      name: name ?? this.name,
      color: color ?? this.color,
      inStats: inStats ?? this.inStats,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(origin.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (inStats.present) {
      map['in_stats'] = Variable<bool>(inStats.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('origin: $origin, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('inStats: $inStats, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConflictsTable extends Conflicts
    with TableInfo<$ConflictsTable, Conflict> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConflictsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tblMeta = const VerificationMeta('tbl');
  @override
  late final GeneratedColumn<String> tbl = GeneratedColumn<String>(
    'tbl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loserMeta = const VerificationMeta('loser');
  @override
  late final GeneratedColumn<String> loser = GeneratedColumn<String>(
    'loser',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loserStampMeta = const VerificationMeta(
    'loserStamp',
  );
  @override
  late final GeneratedColumn<int> loserStamp = GeneratedColumn<int>(
    'loser_stamp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loserByMeta = const VerificationMeta(
    'loserBy',
  );
  @override
  late final GeneratedColumn<String> loserBy = GeneratedColumn<String>(
    'loser_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedMeta = const VerificationMeta(
    'resolved',
  );
  @override
  late final GeneratedColumn<bool> resolved = GeneratedColumn<bool>(
    'resolved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resolved" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tbl,
    rowId,
    loser,
    loserStamp,
    loserBy,
    createdAt,
    resolved,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conflicts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conflict> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tbl')) {
      context.handle(
        _tblMeta,
        tbl.isAcceptableOrUnknown(data['tbl']!, _tblMeta),
      );
    } else if (isInserting) {
      context.missing(_tblMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('loser')) {
      context.handle(
        _loserMeta,
        loser.isAcceptableOrUnknown(data['loser']!, _loserMeta),
      );
    } else if (isInserting) {
      context.missing(_loserMeta);
    }
    if (data.containsKey('loser_stamp')) {
      context.handle(
        _loserStampMeta,
        loserStamp.isAcceptableOrUnknown(data['loser_stamp']!, _loserStampMeta),
      );
    } else if (isInserting) {
      context.missing(_loserStampMeta);
    }
    if (data.containsKey('loser_by')) {
      context.handle(
        _loserByMeta,
        loserBy.isAcceptableOrUnknown(data['loser_by']!, _loserByMeta),
      );
    } else if (isInserting) {
      context.missing(_loserByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('resolved')) {
      context.handle(
        _resolvedMeta,
        resolved.isAcceptableOrUnknown(data['resolved']!, _resolvedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conflict map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conflict(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tbl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tbl'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      loser: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loser'],
      )!,
      loserStamp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loser_stamp'],
      )!,
      loserBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loser_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      resolved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resolved'],
      )!,
    );
  }

  @override
  $ConflictsTable createAlias(String alias) {
    return $ConflictsTable(attachedDatabase, alias);
  }
}

class Conflict extends DataClass implements Insertable<Conflict> {
  final int id;
  final String tbl;
  final String rowId;
  final String loser;
  final int loserStamp;
  final String loserBy;
  final int createdAt;
  final bool resolved;
  const Conflict({
    required this.id,
    required this.tbl,
    required this.rowId,
    required this.loser,
    required this.loserStamp,
    required this.loserBy,
    required this.createdAt,
    required this.resolved,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tbl'] = Variable<String>(tbl);
    map['row_id'] = Variable<String>(rowId);
    map['loser'] = Variable<String>(loser);
    map['loser_stamp'] = Variable<int>(loserStamp);
    map['loser_by'] = Variable<String>(loserBy);
    map['created_at'] = Variable<int>(createdAt);
    map['resolved'] = Variable<bool>(resolved);
    return map;
  }

  ConflictsCompanion toCompanion(bool nullToAbsent) {
    return ConflictsCompanion(
      id: Value(id),
      tbl: Value(tbl),
      rowId: Value(rowId),
      loser: Value(loser),
      loserStamp: Value(loserStamp),
      loserBy: Value(loserBy),
      createdAt: Value(createdAt),
      resolved: Value(resolved),
    );
  }

  factory Conflict.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conflict(
      id: serializer.fromJson<int>(json['id']),
      tbl: serializer.fromJson<String>(json['tbl']),
      rowId: serializer.fromJson<String>(json['rowId']),
      loser: serializer.fromJson<String>(json['loser']),
      loserStamp: serializer.fromJson<int>(json['loserStamp']),
      loserBy: serializer.fromJson<String>(json['loserBy']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      resolved: serializer.fromJson<bool>(json['resolved']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tbl': serializer.toJson<String>(tbl),
      'rowId': serializer.toJson<String>(rowId),
      'loser': serializer.toJson<String>(loser),
      'loserStamp': serializer.toJson<int>(loserStamp),
      'loserBy': serializer.toJson<String>(loserBy),
      'createdAt': serializer.toJson<int>(createdAt),
      'resolved': serializer.toJson<bool>(resolved),
    };
  }

  Conflict copyWith({
    int? id,
    String? tbl,
    String? rowId,
    String? loser,
    int? loserStamp,
    String? loserBy,
    int? createdAt,
    bool? resolved,
  }) => Conflict(
    id: id ?? this.id,
    tbl: tbl ?? this.tbl,
    rowId: rowId ?? this.rowId,
    loser: loser ?? this.loser,
    loserStamp: loserStamp ?? this.loserStamp,
    loserBy: loserBy ?? this.loserBy,
    createdAt: createdAt ?? this.createdAt,
    resolved: resolved ?? this.resolved,
  );
  Conflict copyWithCompanion(ConflictsCompanion data) {
    return Conflict(
      id: data.id.present ? data.id.value : this.id,
      tbl: data.tbl.present ? data.tbl.value : this.tbl,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      loser: data.loser.present ? data.loser.value : this.loser,
      loserStamp: data.loserStamp.present
          ? data.loserStamp.value
          : this.loserStamp,
      loserBy: data.loserBy.present ? data.loserBy.value : this.loserBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      resolved: data.resolved.present ? data.resolved.value : this.resolved,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conflict(')
          ..write('id: $id, ')
          ..write('tbl: $tbl, ')
          ..write('rowId: $rowId, ')
          ..write('loser: $loser, ')
          ..write('loserStamp: $loserStamp, ')
          ..write('loserBy: $loserBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolved: $resolved')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tbl,
    rowId,
    loser,
    loserStamp,
    loserBy,
    createdAt,
    resolved,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conflict &&
          other.id == this.id &&
          other.tbl == this.tbl &&
          other.rowId == this.rowId &&
          other.loser == this.loser &&
          other.loserStamp == this.loserStamp &&
          other.loserBy == this.loserBy &&
          other.createdAt == this.createdAt &&
          other.resolved == this.resolved);
}

class ConflictsCompanion extends UpdateCompanion<Conflict> {
  final Value<int> id;
  final Value<String> tbl;
  final Value<String> rowId;
  final Value<String> loser;
  final Value<int> loserStamp;
  final Value<String> loserBy;
  final Value<int> createdAt;
  final Value<bool> resolved;
  const ConflictsCompanion({
    this.id = const Value.absent(),
    this.tbl = const Value.absent(),
    this.rowId = const Value.absent(),
    this.loser = const Value.absent(),
    this.loserStamp = const Value.absent(),
    this.loserBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resolved = const Value.absent(),
  });
  ConflictsCompanion.insert({
    this.id = const Value.absent(),
    required String tbl,
    required String rowId,
    required String loser,
    required int loserStamp,
    required String loserBy,
    required int createdAt,
    this.resolved = const Value.absent(),
  }) : tbl = Value(tbl),
       rowId = Value(rowId),
       loser = Value(loser),
       loserStamp = Value(loserStamp),
       loserBy = Value(loserBy),
       createdAt = Value(createdAt);
  static Insertable<Conflict> custom({
    Expression<int>? id,
    Expression<String>? tbl,
    Expression<String>? rowId,
    Expression<String>? loser,
    Expression<int>? loserStamp,
    Expression<String>? loserBy,
    Expression<int>? createdAt,
    Expression<bool>? resolved,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tbl != null) 'tbl': tbl,
      if (rowId != null) 'row_id': rowId,
      if (loser != null) 'loser': loser,
      if (loserStamp != null) 'loser_stamp': loserStamp,
      if (loserBy != null) 'loser_by': loserBy,
      if (createdAt != null) 'created_at': createdAt,
      if (resolved != null) 'resolved': resolved,
    });
  }

  ConflictsCompanion copyWith({
    Value<int>? id,
    Value<String>? tbl,
    Value<String>? rowId,
    Value<String>? loser,
    Value<int>? loserStamp,
    Value<String>? loserBy,
    Value<int>? createdAt,
    Value<bool>? resolved,
  }) {
    return ConflictsCompanion(
      id: id ?? this.id,
      tbl: tbl ?? this.tbl,
      rowId: rowId ?? this.rowId,
      loser: loser ?? this.loser,
      loserStamp: loserStamp ?? this.loserStamp,
      loserBy: loserBy ?? this.loserBy,
      createdAt: createdAt ?? this.createdAt,
      resolved: resolved ?? this.resolved,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tbl.present) {
      map['tbl'] = Variable<String>(tbl.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (loser.present) {
      map['loser'] = Variable<String>(loser.value);
    }
    if (loserStamp.present) {
      map['loser_stamp'] = Variable<int>(loserStamp.value);
    }
    if (loserBy.present) {
      map['loser_by'] = Variable<String>(loserBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (resolved.present) {
      map['resolved'] = Variable<bool>(resolved.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConflictsCompanion(')
          ..write('id: $id, ')
          ..write('tbl: $tbl, ')
          ..write('rowId: $rowId, ')
          ..write('loser: $loser, ')
          ..write('loserStamp: $loserStamp, ')
          ..write('loserBy: $loserBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolved: $resolved')
          ..write(')'))
        .toString();
  }
}

class $ChangeLogTable extends ChangeLog
    with TableInfo<$ChangeLogTable, ChangeLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChangeLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tblMeta = const VerificationMeta('tbl');
  @override
  late final GeneratedColumn<String> tbl = GeneratedColumn<String>(
    'tbl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beforeMeta = const VerificationMeta('before');
  @override
  late final GeneratedColumn<String> before = GeneratedColumn<String>(
    'before',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afterMeta = const VerificationMeta('after');
  @override
  late final GeneratedColumn<String> after = GeneratedColumn<String>(
    'after',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _byDeviceMeta = const VerificationMeta(
    'byDevice',
  );
  @override
  late final GeneratedColumn<String> byDevice = GeneratedColumn<String>(
    'by_device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    tbl,
    rowId,
    action,
    before,
    after,
    byDevice,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'change_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChangeLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('tbl')) {
      context.handle(
        _tblMeta,
        tbl.isAcceptableOrUnknown(data['tbl']!, _tblMeta),
      );
    } else if (isInserting) {
      context.missing(_tblMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('before')) {
      context.handle(
        _beforeMeta,
        before.isAcceptableOrUnknown(data['before']!, _beforeMeta),
      );
    }
    if (data.containsKey('after')) {
      context.handle(
        _afterMeta,
        after.isAcceptableOrUnknown(data['after']!, _afterMeta),
      );
    }
    if (data.containsKey('by_device')) {
      context.handle(
        _byDeviceMeta,
        byDevice.isAcceptableOrUnknown(data['by_device']!, _byDeviceMeta),
      );
    } else if (isInserting) {
      context.missing(_byDeviceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChangeLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChangeLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      tbl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tbl'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      before: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}before'],
      ),
      after: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after'],
      ),
      byDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}by_device'],
      )!,
    );
  }

  @override
  $ChangeLogTable createAlias(String alias) {
    return $ChangeLogTable(attachedDatabase, alias);
  }
}

class ChangeLogData extends DataClass implements Insertable<ChangeLogData> {
  final int id;
  final int at;
  final String tbl;
  final String rowId;
  final String action;
  final String? before;
  final String? after;
  final String byDevice;
  const ChangeLogData({
    required this.id,
    required this.at,
    required this.tbl,
    required this.rowId,
    required this.action,
    this.before,
    this.after,
    required this.byDevice,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<int>(at);
    map['tbl'] = Variable<String>(tbl);
    map['row_id'] = Variable<String>(rowId);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || before != null) {
      map['before'] = Variable<String>(before);
    }
    if (!nullToAbsent || after != null) {
      map['after'] = Variable<String>(after);
    }
    map['by_device'] = Variable<String>(byDevice);
    return map;
  }

  ChangeLogCompanion toCompanion(bool nullToAbsent) {
    return ChangeLogCompanion(
      id: Value(id),
      at: Value(at),
      tbl: Value(tbl),
      rowId: Value(rowId),
      action: Value(action),
      before: before == null && nullToAbsent
          ? const Value.absent()
          : Value(before),
      after: after == null && nullToAbsent
          ? const Value.absent()
          : Value(after),
      byDevice: Value(byDevice),
    );
  }

  factory ChangeLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChangeLogData(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<int>(json['at']),
      tbl: serializer.fromJson<String>(json['tbl']),
      rowId: serializer.fromJson<String>(json['rowId']),
      action: serializer.fromJson<String>(json['action']),
      before: serializer.fromJson<String?>(json['before']),
      after: serializer.fromJson<String?>(json['after']),
      byDevice: serializer.fromJson<String>(json['byDevice']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<int>(at),
      'tbl': serializer.toJson<String>(tbl),
      'rowId': serializer.toJson<String>(rowId),
      'action': serializer.toJson<String>(action),
      'before': serializer.toJson<String?>(before),
      'after': serializer.toJson<String?>(after),
      'byDevice': serializer.toJson<String>(byDevice),
    };
  }

  ChangeLogData copyWith({
    int? id,
    int? at,
    String? tbl,
    String? rowId,
    String? action,
    Value<String?> before = const Value.absent(),
    Value<String?> after = const Value.absent(),
    String? byDevice,
  }) => ChangeLogData(
    id: id ?? this.id,
    at: at ?? this.at,
    tbl: tbl ?? this.tbl,
    rowId: rowId ?? this.rowId,
    action: action ?? this.action,
    before: before.present ? before.value : this.before,
    after: after.present ? after.value : this.after,
    byDevice: byDevice ?? this.byDevice,
  );
  ChangeLogData copyWithCompanion(ChangeLogCompanion data) {
    return ChangeLogData(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      tbl: data.tbl.present ? data.tbl.value : this.tbl,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      action: data.action.present ? data.action.value : this.action,
      before: data.before.present ? data.before.value : this.before,
      after: data.after.present ? data.after.value : this.after,
      byDevice: data.byDevice.present ? data.byDevice.value : this.byDevice,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogData(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('tbl: $tbl, ')
          ..write('rowId: $rowId, ')
          ..write('action: $action, ')
          ..write('before: $before, ')
          ..write('after: $after, ')
          ..write('byDevice: $byDevice')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, tbl, rowId, action, before, after, byDevice);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChangeLogData &&
          other.id == this.id &&
          other.at == this.at &&
          other.tbl == this.tbl &&
          other.rowId == this.rowId &&
          other.action == this.action &&
          other.before == this.before &&
          other.after == this.after &&
          other.byDevice == this.byDevice);
}

class ChangeLogCompanion extends UpdateCompanion<ChangeLogData> {
  final Value<int> id;
  final Value<int> at;
  final Value<String> tbl;
  final Value<String> rowId;
  final Value<String> action;
  final Value<String?> before;
  final Value<String?> after;
  final Value<String> byDevice;
  const ChangeLogCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.tbl = const Value.absent(),
    this.rowId = const Value.absent(),
    this.action = const Value.absent(),
    this.before = const Value.absent(),
    this.after = const Value.absent(),
    this.byDevice = const Value.absent(),
  });
  ChangeLogCompanion.insert({
    this.id = const Value.absent(),
    required int at,
    required String tbl,
    required String rowId,
    required String action,
    this.before = const Value.absent(),
    this.after = const Value.absent(),
    required String byDevice,
  }) : at = Value(at),
       tbl = Value(tbl),
       rowId = Value(rowId),
       action = Value(action),
       byDevice = Value(byDevice);
  static Insertable<ChangeLogData> custom({
    Expression<int>? id,
    Expression<int>? at,
    Expression<String>? tbl,
    Expression<String>? rowId,
    Expression<String>? action,
    Expression<String>? before,
    Expression<String>? after,
    Expression<String>? byDevice,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (tbl != null) 'tbl': tbl,
      if (rowId != null) 'row_id': rowId,
      if (action != null) 'action': action,
      if (before != null) 'before': before,
      if (after != null) 'after': after,
      if (byDevice != null) 'by_device': byDevice,
    });
  }

  ChangeLogCompanion copyWith({
    Value<int>? id,
    Value<int>? at,
    Value<String>? tbl,
    Value<String>? rowId,
    Value<String>? action,
    Value<String?>? before,
    Value<String?>? after,
    Value<String>? byDevice,
  }) {
    return ChangeLogCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      tbl: tbl ?? this.tbl,
      rowId: rowId ?? this.rowId,
      action: action ?? this.action,
      before: before ?? this.before,
      after: after ?? this.after,
      byDevice: byDevice ?? this.byDevice,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (tbl.present) {
      map['tbl'] = Variable<String>(tbl.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (before.present) {
      map['before'] = Variable<String>(before.value);
    }
    if (after.present) {
      map['after'] = Variable<String>(after.value);
    }
    if (byDevice.present) {
      map['by_device'] = Variable<String>(byDevice.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChangeLogCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('tbl: $tbl, ')
          ..write('rowId: $rowId, ')
          ..write('action: $action, ')
          ..write('before: $before, ')
          ..write('after: $after, ')
          ..write('byDevice: $byDevice')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $ChoicesTable choices = $ChoicesTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $LocalMetaTable localMeta = $LocalMetaTable(this);
  late final $HorsesTable horses = $HorsesTable(this);
  late final $HorsePhotosTable horsePhotos = $HorsePhotosTable(this);
  late final $HorseHealthTable horseHealth = $HorseHealthTable(this);
  late final $HorseWeightsTable horseWeights = $HorseWeightsTable(this);
  late final $RidesTable rides = $RidesTable(this);
  late final $RideDetailsTable rideDetails = $RideDetailsTable(this);
  late final $HorseDaysTable horseDays = $HorseDaysTable(this);
  late final $CalendarDaysTable calendarDays = $CalendarDaysTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $BookingsTable bookings = $BookingsTable(this);
  late final $VehiclesTable vehicles = $VehiclesTable(this);
  late final $CarItemsTable carItems = $CarItemsTable(this);
  late final $MedBillsTable medBills = $MedBillsTable(this);
  late final $WorkDaysTable workDays = $WorkDaysTable(this);
  late final $SportRunsTable sportRuns = $SportRunsTable(this);
  late final $SportSetsTable sportSets = $SportSetsTable(this);
  late final $SportOtherTable sportOther = $SportOtherTable(this);
  late final $SportMetricsTable sportMetrics = $SportMetricsTable(this);
  late final $AppointmentsTable appointments = $AppointmentsTable(this);
  late final $CalCategoriesTable calCategories = $CalCategoriesTable(this);
  late final $ConflictsTable conflicts = $ConflictsTable(this);
  late final $ChangeLogTable changeLog = $ChangeLogTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettings,
    choices,
    tasks,
    localMeta,
    horses,
    horsePhotos,
    horseHealth,
    horseWeights,
    rides,
    rideDetails,
    horseDays,
    calendarDays,
    entries,
    bookings,
    vehicles,
    carItems,
    medBills,
    workDays,
    sportRuns,
    sportSets,
    sportOther,
    sportMetrics,
    appointments,
    calCategories,
    conflicts,
    changeLog,
  ];
}

typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$ChoicesTableCreateCompanionBuilder = ChoicesCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String listKey,
  required String label,
  Value<int> sortOrder,
  Value<bool> hidden,
  Value<int> rowid,
});
typedef $$ChoicesTableUpdateCompanionBuilder = ChoicesCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> listKey,
  Value<String> label,
  Value<int> sortOrder,
  Value<bool> hidden,
  Value<int> rowid,
});

class $$ChoicesTableFilterComposer
    extends Composer<_$AppDatabase, $ChoicesTable> {
  $$ChoicesTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listKey => $composableBuilder(
    column: $table.listKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChoicesTable> {
  $$ChoicesTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listKey => $composableBuilder(
    column: $table.listKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChoicesTable> {
  $$ChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get listKey =>
      $composableBuilder(column: $table.listKey, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);
}

class $$ChoicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChoicesTable,
          Choice,
          $$ChoicesTableFilterComposer,
          $$ChoicesTableOrderingComposer,
          $$ChoicesTableAnnotationComposer,
          $$ChoicesTableCreateCompanionBuilder,
          $$ChoicesTableUpdateCompanionBuilder,
          (Choice, BaseReferences<_$AppDatabase, $ChoicesTable, Choice>),
          Choice,
          PrefetchHooks Function()
        > {
  $$ChoicesTableTableManager(_$AppDatabase db, $ChoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> listKey = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChoicesCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                listKey: listKey,
                label: label,
                sortOrder: sortOrder,
                hidden: hidden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String listKey,
                required String label,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChoicesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                listKey: listKey,
                label: label,
                sortOrder: sortOrder,
                hidden: hidden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChoicesTable, Choice>(table),
                  BaseReferences<_$AppDatabase, $ChoicesTable, Choice>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChoicesTable,
      Choice,
      $$ChoicesTableFilterComposer,
      $$ChoicesTableOrderingComposer,
      $$ChoicesTableAnnotationComposer,
      $$ChoicesTableCreateCompanionBuilder,
      $$ChoicesTableUpdateCompanionBuilder,
      (Choice, BaseReferences<_$AppDatabase, $ChoicesTable, Choice>),
      Choice,
      PrefetchHooks Function()
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String title,
  Value<String> area,
  Value<String?> horse,
  Value<String> priority,
  Value<String> status,
  Value<String?> dueOn,
  Value<String?> doneOn,
  Value<String?> note,
  Value<String?> repeat,
  Value<int?> dueDay,
  Value<int?> startMonth,
  Value<String?> reminder,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> title,
  Value<String> area,
  Value<String?> horse,
  Value<String> priority,
  Value<String> status,
  Value<String?> dueOn,
  Value<String?> doneOn,
  Value<String?> note,
  Value<String?> repeat,
  Value<int?> dueDay,
  Value<int?> startMonth,
  Value<String?> reminder,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horse => $composableBuilder(
    column: $table.horse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doneOn => $composableBuilder(
    column: $table.doneOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMonth => $composableBuilder(
    column: $table.startMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horse => $composableBuilder(
    column: $table.horse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doneOn => $composableBuilder(
    column: $table.doneOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMonth => $composableBuilder(
    column: $table.startMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<String> get horse =>
      $composableBuilder(column: $table.horse, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get dueOn =>
      $composableBuilder(column: $table.dueOn, builder: (column) => column);

  GeneratedColumn<String> get doneOn =>
      $composableBuilder(column: $table.doneOn, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get startMonth => $composableBuilder(
    column: $table.startMonth,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminder =>
      $composableBuilder(column: $table.reminder, builder: (column) => column);
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          Task,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (Task, BaseReferences<_$AppDatabase, $TasksTable, Task>),
          Task,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> area = const Value.absent(),
                Value<String?> horse = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> dueOn = const Value.absent(),
                Value<String?> doneOn = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> repeat = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int?> startMonth = const Value.absent(),
                Value<String?> reminder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                title: title,
                area: area,
                horse: horse,
                priority: priority,
                status: status,
                dueOn: dueOn,
                doneOn: doneOn,
                note: note,
                repeat: repeat,
                dueDay: dueDay,
                startMonth: startMonth,
                reminder: reminder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String title,
                Value<String> area = const Value.absent(),
                Value<String?> horse = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> dueOn = const Value.absent(),
                Value<String?> doneOn = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> repeat = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int?> startMonth = const Value.absent(),
                Value<String?> reminder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                title: title,
                area: area,
                horse: horse,
                priority: priority,
                status: status,
                dueOn: dueOn,
                doneOn: doneOn,
                note: note,
                repeat: repeat,
                dueDay: dueDay,
                startMonth: startMonth,
                reminder: reminder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, Task>(table),
                  BaseReferences<_$AppDatabase, $TasksTable, Task>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      Task,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (Task, BaseReferences<_$AppDatabase, $TasksTable, Task>),
      Task,
      PrefetchHooks Function()
    >;
typedef $$LocalMetaTableCreateCompanionBuilder = LocalMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$LocalMetaTableUpdateCompanionBuilder = LocalMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$LocalMetaTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMetaTable> {
  $$LocalMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMetaTable> {
  $$LocalMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMetaTable> {
  $$LocalMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$LocalMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMetaTable,
          LocalMetaData,
          $$LocalMetaTableFilterComposer,
          $$LocalMetaTableOrderingComposer,
          $$LocalMetaTableAnnotationComposer,
          $$LocalMetaTableCreateCompanionBuilder,
          $$LocalMetaTableUpdateCompanionBuilder,
          (
            LocalMetaData,
            BaseReferences<_$AppDatabase, $LocalMetaTable, LocalMetaData>,
          ),
          LocalMetaData,
          PrefetchHooks Function()
        > {
  $$LocalMetaTableTableManager(_$AppDatabase db, $LocalMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => LocalMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalMetaTable, LocalMetaData>(table),
                  BaseReferences<_$AppDatabase, $LocalMetaTable, LocalMetaData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMetaTable,
      LocalMetaData,
      $$LocalMetaTableFilterComposer,
      $$LocalMetaTableOrderingComposer,
      $$LocalMetaTableAnnotationComposer,
      $$LocalMetaTableCreateCompanionBuilder,
      $$LocalMetaTableUpdateCompanionBuilder,
      (
        LocalMetaData,
        BaseReferences<_$AppDatabase, $LocalMetaTable, LocalMetaData>,
      ),
      LocalMetaData,
      PrefetchHooks Function()
    >;
typedef $$HorsesTableCreateCompanionBuilder = HorsesCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String name,
  Value<String?> breedingName,
  Value<String?> status,
  Value<String?> since,
  Value<String?> place,
  Value<String?> breed,
  Value<String?> sex,
  Value<int?> birthYear,
  Value<String?> owner,
  Value<String?> level,
  Value<String?> quirks,
  Value<String?> father,
  Value<String?> mother,
  Value<String?> chip,
  Value<String?> passport,
  Value<String?> stable,
  Value<String?> vet,
  Value<String?> farrier,
  Value<String?> insurance,
  Value<String?> emergency,
  Value<String?> goals,
  Value<String?> photo,
  Value<bool> favorite,
  Value<int> rowid,
});
typedef $$HorsesTableUpdateCompanionBuilder = HorsesCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> name,
  Value<String?> breedingName,
  Value<String?> status,
  Value<String?> since,
  Value<String?> place,
  Value<String?> breed,
  Value<String?> sex,
  Value<int?> birthYear,
  Value<String?> owner,
  Value<String?> level,
  Value<String?> quirks,
  Value<String?> father,
  Value<String?> mother,
  Value<String?> chip,
  Value<String?> passport,
  Value<String?> stable,
  Value<String?> vet,
  Value<String?> farrier,
  Value<String?> insurance,
  Value<String?> emergency,
  Value<String?> goals,
  Value<String?> photo,
  Value<bool> favorite,
  Value<int> rowid,
});

class $$HorsesTableFilterComposer
    extends Composer<_$AppDatabase, $HorsesTable> {
  $$HorsesTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breedingName => $composableBuilder(
    column: $table.breedingName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breed => $composableBuilder(
    column: $table.breed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quirks => $composableBuilder(
    column: $table.quirks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get father => $composableBuilder(
    column: $table.father,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mother => $composableBuilder(
    column: $table.mother,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chip => $composableBuilder(
    column: $table.chip,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passport => $composableBuilder(
    column: $table.passport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stable => $composableBuilder(
    column: $table.stable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vet => $composableBuilder(
    column: $table.vet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farrier => $composableBuilder(
    column: $table.farrier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get insurance => $composableBuilder(
    column: $table.insurance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emergency => $composableBuilder(
    column: $table.emergency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goals => $composableBuilder(
    column: $table.goals,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HorsesTableOrderingComposer
    extends Composer<_$AppDatabase, $HorsesTable> {
  $$HorsesTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breedingName => $composableBuilder(
    column: $table.breedingName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breed => $composableBuilder(
    column: $table.breed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quirks => $composableBuilder(
    column: $table.quirks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get father => $composableBuilder(
    column: $table.father,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mother => $composableBuilder(
    column: $table.mother,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chip => $composableBuilder(
    column: $table.chip,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passport => $composableBuilder(
    column: $table.passport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stable => $composableBuilder(
    column: $table.stable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vet => $composableBuilder(
    column: $table.vet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farrier => $composableBuilder(
    column: $table.farrier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get insurance => $composableBuilder(
    column: $table.insurance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emergency => $composableBuilder(
    column: $table.emergency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goals => $composableBuilder(
    column: $table.goals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HorsesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HorsesTable> {
  $$HorsesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get breedingName => $composableBuilder(
    column: $table.breedingName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get breed =>
      $composableBuilder(column: $table.breed, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get birthYear =>
      $composableBuilder(column: $table.birthYear, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get quirks =>
      $composableBuilder(column: $table.quirks, builder: (column) => column);

  GeneratedColumn<String> get father =>
      $composableBuilder(column: $table.father, builder: (column) => column);

  GeneratedColumn<String> get mother =>
      $composableBuilder(column: $table.mother, builder: (column) => column);

  GeneratedColumn<String> get chip =>
      $composableBuilder(column: $table.chip, builder: (column) => column);

  GeneratedColumn<String> get passport =>
      $composableBuilder(column: $table.passport, builder: (column) => column);

  GeneratedColumn<String> get stable =>
      $composableBuilder(column: $table.stable, builder: (column) => column);

  GeneratedColumn<String> get vet =>
      $composableBuilder(column: $table.vet, builder: (column) => column);

  GeneratedColumn<String> get farrier =>
      $composableBuilder(column: $table.farrier, builder: (column) => column);

  GeneratedColumn<String> get insurance =>
      $composableBuilder(column: $table.insurance, builder: (column) => column);

  GeneratedColumn<String> get emergency =>
      $composableBuilder(column: $table.emergency, builder: (column) => column);

  GeneratedColumn<String> get goals =>
      $composableBuilder(column: $table.goals, builder: (column) => column);

  GeneratedColumn<String> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);
}

class $$HorsesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HorsesTable,
          Horse,
          $$HorsesTableFilterComposer,
          $$HorsesTableOrderingComposer,
          $$HorsesTableAnnotationComposer,
          $$HorsesTableCreateCompanionBuilder,
          $$HorsesTableUpdateCompanionBuilder,
          (Horse, BaseReferences<_$AppDatabase, $HorsesTable, Horse>),
          Horse,
          PrefetchHooks Function()
        > {
  $$HorsesTableTableManager(_$AppDatabase db, $HorsesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HorsesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HorsesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HorsesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> breedingName = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<String?> since = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<String?> breed = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<int?> birthYear = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String?> level = const Value.absent(),
                Value<String?> quirks = const Value.absent(),
                Value<String?> father = const Value.absent(),
                Value<String?> mother = const Value.absent(),
                Value<String?> chip = const Value.absent(),
                Value<String?> passport = const Value.absent(),
                Value<String?> stable = const Value.absent(),
                Value<String?> vet = const Value.absent(),
                Value<String?> farrier = const Value.absent(),
                Value<String?> insurance = const Value.absent(),
                Value<String?> emergency = const Value.absent(),
                Value<String?> goals = const Value.absent(),
                Value<String?> photo = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorsesCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                name: name,
                breedingName: breedingName,
                status: status,
                since: since,
                place: place,
                breed: breed,
                sex: sex,
                birthYear: birthYear,
                owner: owner,
                level: level,
                quirks: quirks,
                father: father,
                mother: mother,
                chip: chip,
                passport: passport,
                stable: stable,
                vet: vet,
                farrier: farrier,
                insurance: insurance,
                emergency: emergency,
                goals: goals,
                photo: photo,
                favorite: favorite,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String name,
                Value<String?> breedingName = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<String?> since = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<String?> breed = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<int?> birthYear = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String?> level = const Value.absent(),
                Value<String?> quirks = const Value.absent(),
                Value<String?> father = const Value.absent(),
                Value<String?> mother = const Value.absent(),
                Value<String?> chip = const Value.absent(),
                Value<String?> passport = const Value.absent(),
                Value<String?> stable = const Value.absent(),
                Value<String?> vet = const Value.absent(),
                Value<String?> farrier = const Value.absent(),
                Value<String?> insurance = const Value.absent(),
                Value<String?> emergency = const Value.absent(),
                Value<String?> goals = const Value.absent(),
                Value<String?> photo = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorsesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                name: name,
                breedingName: breedingName,
                status: status,
                since: since,
                place: place,
                breed: breed,
                sex: sex,
                birthYear: birthYear,
                owner: owner,
                level: level,
                quirks: quirks,
                father: father,
                mother: mother,
                chip: chip,
                passport: passport,
                stable: stable,
                vet: vet,
                farrier: farrier,
                insurance: insurance,
                emergency: emergency,
                goals: goals,
                photo: photo,
                favorite: favorite,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HorsesTable, Horse>(table),
                  BaseReferences<_$AppDatabase, $HorsesTable, Horse>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HorsesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HorsesTable,
      Horse,
      $$HorsesTableFilterComposer,
      $$HorsesTableOrderingComposer,
      $$HorsesTableAnnotationComposer,
      $$HorsesTableCreateCompanionBuilder,
      $$HorsesTableUpdateCompanionBuilder,
      (Horse, BaseReferences<_$AppDatabase, $HorsesTable, Horse>),
      Horse,
      PrefetchHooks Function()
    >;
typedef $$HorsePhotosTableCreateCompanionBuilder =
    HorsePhotosCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String horseId,
      required String image,
      Value<int> rowid,
    });
typedef $$HorsePhotosTableUpdateCompanionBuilder =
    HorsePhotosCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> horseId,
      Value<String> image,
      Value<int> rowid,
    });

class $$HorsePhotosTableFilterComposer
    extends Composer<_$AppDatabase, $HorsePhotosTable> {
  $$HorsePhotosTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HorsePhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $HorsePhotosTable> {
  $$HorsePhotosTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HorsePhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $HorsePhotosTable> {
  $$HorsePhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get horseId =>
      $composableBuilder(column: $table.horseId, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);
}

class $$HorsePhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HorsePhotosTable,
          HorsePhoto,
          $$HorsePhotosTableFilterComposer,
          $$HorsePhotosTableOrderingComposer,
          $$HorsePhotosTableAnnotationComposer,
          $$HorsePhotosTableCreateCompanionBuilder,
          $$HorsePhotosTableUpdateCompanionBuilder,
          (
            HorsePhoto,
            BaseReferences<_$AppDatabase, $HorsePhotosTable, HorsePhoto>,
          ),
          HorsePhoto,
          PrefetchHooks Function()
        > {
  $$HorsePhotosTableTableManager(_$AppDatabase db, $HorsePhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HorsePhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HorsePhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HorsePhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> horseId = const Value.absent(),
                Value<String> image = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorsePhotosCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                horseId: horseId,
                image: image,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String horseId,
                required String image,
                Value<int> rowid = const Value.absent(),
              }) => HorsePhotosCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                horseId: horseId,
                image: image,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HorsePhotosTable, HorsePhoto>(table),
                  BaseReferences<_$AppDatabase, $HorsePhotosTable, HorsePhoto>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HorsePhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HorsePhotosTable,
      HorsePhoto,
      $$HorsePhotosTableFilterComposer,
      $$HorsePhotosTableOrderingComposer,
      $$HorsePhotosTableAnnotationComposer,
      $$HorsePhotosTableCreateCompanionBuilder,
      $$HorsePhotosTableUpdateCompanionBuilder,
      (
        HorsePhoto,
        BaseReferences<_$AppDatabase, $HorsePhotosTable, HorsePhoto>,
      ),
      HorsePhoto,
      PrefetchHooks Function()
    >;
typedef $$HorseHealthTableCreateCompanionBuilder =
    HorseHealthCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String horseId,
      required String kind,
      Value<String?> lastOn,
      Value<int?> intervalWeeks,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$HorseHealthTableUpdateCompanionBuilder =
    HorseHealthCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> horseId,
      Value<String> kind,
      Value<String?> lastOn,
      Value<int?> intervalWeeks,
      Value<String?> note,
      Value<int> rowid,
    });

class $$HorseHealthTableFilterComposer
    extends Composer<_$AppDatabase, $HorseHealthTable> {
  $$HorseHealthTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastOn => $composableBuilder(
    column: $table.lastOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalWeeks => $composableBuilder(
    column: $table.intervalWeeks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HorseHealthTableOrderingComposer
    extends Composer<_$AppDatabase, $HorseHealthTable> {
  $$HorseHealthTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastOn => $composableBuilder(
    column: $table.lastOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalWeeks => $composableBuilder(
    column: $table.intervalWeeks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HorseHealthTableAnnotationComposer
    extends Composer<_$AppDatabase, $HorseHealthTable> {
  $$HorseHealthTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get horseId =>
      $composableBuilder(column: $table.horseId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get lastOn =>
      $composableBuilder(column: $table.lastOn, builder: (column) => column);

  GeneratedColumn<int> get intervalWeeks => $composableBuilder(
    column: $table.intervalWeeks,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$HorseHealthTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HorseHealthTable,
          HorseHealthData,
          $$HorseHealthTableFilterComposer,
          $$HorseHealthTableOrderingComposer,
          $$HorseHealthTableAnnotationComposer,
          $$HorseHealthTableCreateCompanionBuilder,
          $$HorseHealthTableUpdateCompanionBuilder,
          (
            HorseHealthData,
            BaseReferences<_$AppDatabase, $HorseHealthTable, HorseHealthData>,
          ),
          HorseHealthData,
          PrefetchHooks Function()
        > {
  $$HorseHealthTableTableManager(_$AppDatabase db, $HorseHealthTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HorseHealthTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HorseHealthTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HorseHealthTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> horseId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> lastOn = const Value.absent(),
                Value<int?> intervalWeeks = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorseHealthCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                horseId: horseId,
                kind: kind,
                lastOn: lastOn,
                intervalWeeks: intervalWeeks,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String horseId,
                required String kind,
                Value<String?> lastOn = const Value.absent(),
                Value<int?> intervalWeeks = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorseHealthCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                horseId: horseId,
                kind: kind,
                lastOn: lastOn,
                intervalWeeks: intervalWeeks,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HorseHealthTable, HorseHealthData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HorseHealthTable,
                    HorseHealthData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HorseHealthTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HorseHealthTable,
      HorseHealthData,
      $$HorseHealthTableFilterComposer,
      $$HorseHealthTableOrderingComposer,
      $$HorseHealthTableAnnotationComposer,
      $$HorseHealthTableCreateCompanionBuilder,
      $$HorseHealthTableUpdateCompanionBuilder,
      (
        HorseHealthData,
        BaseReferences<_$AppDatabase, $HorseHealthTable, HorseHealthData>,
      ),
      HorseHealthData,
      PrefetchHooks Function()
    >;
typedef $$HorseWeightsTableCreateCompanionBuilder =
    HorseWeightsCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String horseId,
      required String on,
      required double kg,
      Value<int> rowid,
    });
typedef $$HorseWeightsTableUpdateCompanionBuilder =
    HorseWeightsCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> horseId,
      Value<String> on,
      Value<double> kg,
      Value<int> rowid,
    });

class $$HorseWeightsTableFilterComposer
    extends Composer<_$AppDatabase, $HorseWeightsTable> {
  $$HorseWeightsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get on => $composableBuilder(
    column: $table.on,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kg => $composableBuilder(
    column: $table.kg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HorseWeightsTableOrderingComposer
    extends Composer<_$AppDatabase, $HorseWeightsTable> {
  $$HorseWeightsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get on => $composableBuilder(
    column: $table.on,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kg => $composableBuilder(
    column: $table.kg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HorseWeightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HorseWeightsTable> {
  $$HorseWeightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get horseId =>
      $composableBuilder(column: $table.horseId, builder: (column) => column);

  GeneratedColumn<String> get on =>
      $composableBuilder(column: $table.on, builder: (column) => column);

  GeneratedColumn<double> get kg =>
      $composableBuilder(column: $table.kg, builder: (column) => column);
}

class $$HorseWeightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HorseWeightsTable,
          HorseWeight,
          $$HorseWeightsTableFilterComposer,
          $$HorseWeightsTableOrderingComposer,
          $$HorseWeightsTableAnnotationComposer,
          $$HorseWeightsTableCreateCompanionBuilder,
          $$HorseWeightsTableUpdateCompanionBuilder,
          (
            HorseWeight,
            BaseReferences<_$AppDatabase, $HorseWeightsTable, HorseWeight>,
          ),
          HorseWeight,
          PrefetchHooks Function()
        > {
  $$HorseWeightsTableTableManager(_$AppDatabase db, $HorseWeightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HorseWeightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HorseWeightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HorseWeightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> horseId = const Value.absent(),
                Value<String> on = const Value.absent(),
                Value<double> kg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorseWeightsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                horseId: horseId,
                on: on,
                kg: kg,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String horseId,
                required String on,
                required double kg,
                Value<int> rowid = const Value.absent(),
              }) => HorseWeightsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                horseId: horseId,
                on: on,
                kg: kg,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HorseWeightsTable, HorseWeight>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HorseWeightsTable,
                    HorseWeight
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HorseWeightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HorseWeightsTable,
      HorseWeight,
      $$HorseWeightsTableFilterComposer,
      $$HorseWeightsTableOrderingComposer,
      $$HorseWeightsTableAnnotationComposer,
      $$HorseWeightsTableCreateCompanionBuilder,
      $$HorseWeightsTableUpdateCompanionBuilder,
      (
        HorseWeight,
        BaseReferences<_$AppDatabase, $HorseWeightsTable, HorseWeight>,
      ),
      HorseWeight,
      PrefetchHooks Function()
    >;
typedef $$RidesTableCreateCompanionBuilder = RidesCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String date,
  required String horseId,
  Value<String?> rider,
  Value<String?> kind,
  Value<String?> frame,
  Value<String?> trainer,
  Value<String?> place,
  Value<int?> minutes,
  Value<double?> cost,
  Value<String?> intensity,
  Value<String?> focus,
  Value<int?> rateSeat,
  Value<int?> rateLoose,
  Value<int?> rateThrough,
  Value<int?> rateSatisfied,
  Value<String?> weather,
  Value<String?> remark,
  Value<String?> feeling,
  Value<String?> nextFocus,
  Value<String?> tournamentPlace,
  Value<String?> exam,
  Value<String?> tournamentClass,
  Value<String?> placing,
  Value<int?> placeNo,
  Value<int?> fieldSize,
  Value<double?> grade,
  Value<int?> pulseAvg,
  Value<int?> pulseMax,
  Value<int?> lessonNo,
  Value<int> rowid,
});
typedef $$RidesTableUpdateCompanionBuilder = RidesCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> date,
  Value<String> horseId,
  Value<String?> rider,
  Value<String?> kind,
  Value<String?> frame,
  Value<String?> trainer,
  Value<String?> place,
  Value<int?> minutes,
  Value<double?> cost,
  Value<String?> intensity,
  Value<String?> focus,
  Value<int?> rateSeat,
  Value<int?> rateLoose,
  Value<int?> rateThrough,
  Value<int?> rateSatisfied,
  Value<String?> weather,
  Value<String?> remark,
  Value<String?> feeling,
  Value<String?> nextFocus,
  Value<String?> tournamentPlace,
  Value<String?> exam,
  Value<String?> tournamentClass,
  Value<String?> placing,
  Value<int?> placeNo,
  Value<int?> fieldSize,
  Value<double?> grade,
  Value<int?> pulseAvg,
  Value<int?> pulseMax,
  Value<int?> lessonNo,
  Value<int> rowid,
});

class $$RidesTableFilterComposer extends Composer<_$AppDatabase, $RidesTable> {
  $$RidesTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rider => $composableBuilder(
    column: $table.rider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frame => $composableBuilder(
    column: $table.frame,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trainer => $composableBuilder(
    column: $table.trainer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateSeat => $composableBuilder(
    column: $table.rateSeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateLoose => $composableBuilder(
    column: $table.rateLoose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateThrough => $composableBuilder(
    column: $table.rateThrough,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateSatisfied => $composableBuilder(
    column: $table.rateSatisfied,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remark => $composableBuilder(
    column: $table.remark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feeling => $composableBuilder(
    column: $table.feeling,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextFocus => $composableBuilder(
    column: $table.nextFocus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tournamentPlace => $composableBuilder(
    column: $table.tournamentPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tournamentClass => $composableBuilder(
    column: $table.tournamentClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placing => $composableBuilder(
    column: $table.placing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get placeNo => $composableBuilder(
    column: $table.placeNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fieldSize => $composableBuilder(
    column: $table.fieldSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseAvg => $composableBuilder(
    column: $table.pulseAvg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseMax => $composableBuilder(
    column: $table.pulseMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonNo => $composableBuilder(
    column: $table.lessonNo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RidesTableOrderingComposer
    extends Composer<_$AppDatabase, $RidesTable> {
  $$RidesTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rider => $composableBuilder(
    column: $table.rider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frame => $composableBuilder(
    column: $table.frame,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trainer => $composableBuilder(
    column: $table.trainer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateSeat => $composableBuilder(
    column: $table.rateSeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateLoose => $composableBuilder(
    column: $table.rateLoose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateThrough => $composableBuilder(
    column: $table.rateThrough,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateSatisfied => $composableBuilder(
    column: $table.rateSatisfied,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remark => $composableBuilder(
    column: $table.remark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feeling => $composableBuilder(
    column: $table.feeling,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextFocus => $composableBuilder(
    column: $table.nextFocus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tournamentPlace => $composableBuilder(
    column: $table.tournamentPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exam => $composableBuilder(
    column: $table.exam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tournamentClass => $composableBuilder(
    column: $table.tournamentClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placing => $composableBuilder(
    column: $table.placing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get placeNo => $composableBuilder(
    column: $table.placeNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fieldSize => $composableBuilder(
    column: $table.fieldSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseAvg => $composableBuilder(
    column: $table.pulseAvg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseMax => $composableBuilder(
    column: $table.pulseMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonNo => $composableBuilder(
    column: $table.lessonNo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RidesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RidesTable> {
  $$RidesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get horseId =>
      $composableBuilder(column: $table.horseId, builder: (column) => column);

  GeneratedColumn<String> get rider =>
      $composableBuilder(column: $table.rider, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get frame =>
      $composableBuilder(column: $table.frame, builder: (column) => column);

  GeneratedColumn<String> get trainer =>
      $composableBuilder(column: $table.trainer, builder: (column) => column);

  GeneratedColumn<String> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<String> get intensity =>
      $composableBuilder(column: $table.intensity, builder: (column) => column);

  GeneratedColumn<String> get focus =>
      $composableBuilder(column: $table.focus, builder: (column) => column);

  GeneratedColumn<int> get rateSeat =>
      $composableBuilder(column: $table.rateSeat, builder: (column) => column);

  GeneratedColumn<int> get rateLoose =>
      $composableBuilder(column: $table.rateLoose, builder: (column) => column);

  GeneratedColumn<int> get rateThrough => $composableBuilder(
    column: $table.rateThrough,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rateSatisfied => $composableBuilder(
    column: $table.rateSatisfied,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weather =>
      $composableBuilder(column: $table.weather, builder: (column) => column);

  GeneratedColumn<String> get remark =>
      $composableBuilder(column: $table.remark, builder: (column) => column);

  GeneratedColumn<String> get feeling =>
      $composableBuilder(column: $table.feeling, builder: (column) => column);

  GeneratedColumn<String> get nextFocus =>
      $composableBuilder(column: $table.nextFocus, builder: (column) => column);

  GeneratedColumn<String> get tournamentPlace => $composableBuilder(
    column: $table.tournamentPlace,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exam =>
      $composableBuilder(column: $table.exam, builder: (column) => column);

  GeneratedColumn<String> get tournamentClass => $composableBuilder(
    column: $table.tournamentClass,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placing =>
      $composableBuilder(column: $table.placing, builder: (column) => column);

  GeneratedColumn<int> get placeNo =>
      $composableBuilder(column: $table.placeNo, builder: (column) => column);

  GeneratedColumn<int> get fieldSize =>
      $composableBuilder(column: $table.fieldSize, builder: (column) => column);

  GeneratedColumn<double> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<int> get pulseAvg =>
      $composableBuilder(column: $table.pulseAvg, builder: (column) => column);

  GeneratedColumn<int> get pulseMax =>
      $composableBuilder(column: $table.pulseMax, builder: (column) => column);

  GeneratedColumn<int> get lessonNo =>
      $composableBuilder(column: $table.lessonNo, builder: (column) => column);
}

class $$RidesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RidesTable,
          Ride,
          $$RidesTableFilterComposer,
          $$RidesTableOrderingComposer,
          $$RidesTableAnnotationComposer,
          $$RidesTableCreateCompanionBuilder,
          $$RidesTableUpdateCompanionBuilder,
          (Ride, BaseReferences<_$AppDatabase, $RidesTable, Ride>),
          Ride,
          PrefetchHooks Function()
        > {
  $$RidesTableTableManager(_$AppDatabase db, $RidesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RidesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RidesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RidesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> horseId = const Value.absent(),
                Value<String?> rider = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> frame = const Value.absent(),
                Value<String?> trainer = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<int?> minutes = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<String?> intensity = const Value.absent(),
                Value<String?> focus = const Value.absent(),
                Value<int?> rateSeat = const Value.absent(),
                Value<int?> rateLoose = const Value.absent(),
                Value<int?> rateThrough = const Value.absent(),
                Value<int?> rateSatisfied = const Value.absent(),
                Value<String?> weather = const Value.absent(),
                Value<String?> remark = const Value.absent(),
                Value<String?> feeling = const Value.absent(),
                Value<String?> nextFocus = const Value.absent(),
                Value<String?> tournamentPlace = const Value.absent(),
                Value<String?> exam = const Value.absent(),
                Value<String?> tournamentClass = const Value.absent(),
                Value<String?> placing = const Value.absent(),
                Value<int?> placeNo = const Value.absent(),
                Value<int?> fieldSize = const Value.absent(),
                Value<double?> grade = const Value.absent(),
                Value<int?> pulseAvg = const Value.absent(),
                Value<int?> pulseMax = const Value.absent(),
                Value<int?> lessonNo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RidesCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                horseId: horseId,
                rider: rider,
                kind: kind,
                frame: frame,
                trainer: trainer,
                place: place,
                minutes: minutes,
                cost: cost,
                intensity: intensity,
                focus: focus,
                rateSeat: rateSeat,
                rateLoose: rateLoose,
                rateThrough: rateThrough,
                rateSatisfied: rateSatisfied,
                weather: weather,
                remark: remark,
                feeling: feeling,
                nextFocus: nextFocus,
                tournamentPlace: tournamentPlace,
                exam: exam,
                tournamentClass: tournamentClass,
                placing: placing,
                placeNo: placeNo,
                fieldSize: fieldSize,
                grade: grade,
                pulseAvg: pulseAvg,
                pulseMax: pulseMax,
                lessonNo: lessonNo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String date,
                required String horseId,
                Value<String?> rider = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> frame = const Value.absent(),
                Value<String?> trainer = const Value.absent(),
                Value<String?> place = const Value.absent(),
                Value<int?> minutes = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<String?> intensity = const Value.absent(),
                Value<String?> focus = const Value.absent(),
                Value<int?> rateSeat = const Value.absent(),
                Value<int?> rateLoose = const Value.absent(),
                Value<int?> rateThrough = const Value.absent(),
                Value<int?> rateSatisfied = const Value.absent(),
                Value<String?> weather = const Value.absent(),
                Value<String?> remark = const Value.absent(),
                Value<String?> feeling = const Value.absent(),
                Value<String?> nextFocus = const Value.absent(),
                Value<String?> tournamentPlace = const Value.absent(),
                Value<String?> exam = const Value.absent(),
                Value<String?> tournamentClass = const Value.absent(),
                Value<String?> placing = const Value.absent(),
                Value<int?> placeNo = const Value.absent(),
                Value<int?> fieldSize = const Value.absent(),
                Value<double?> grade = const Value.absent(),
                Value<int?> pulseAvg = const Value.absent(),
                Value<int?> pulseMax = const Value.absent(),
                Value<int?> lessonNo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RidesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                horseId: horseId,
                rider: rider,
                kind: kind,
                frame: frame,
                trainer: trainer,
                place: place,
                minutes: minutes,
                cost: cost,
                intensity: intensity,
                focus: focus,
                rateSeat: rateSeat,
                rateLoose: rateLoose,
                rateThrough: rateThrough,
                rateSatisfied: rateSatisfied,
                weather: weather,
                remark: remark,
                feeling: feeling,
                nextFocus: nextFocus,
                tournamentPlace: tournamentPlace,
                exam: exam,
                tournamentClass: tournamentClass,
                placing: placing,
                placeNo: placeNo,
                fieldSize: fieldSize,
                grade: grade,
                pulseAvg: pulseAvg,
                pulseMax: pulseMax,
                lessonNo: lessonNo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RidesTable, Ride>(table),
                  BaseReferences<_$AppDatabase, $RidesTable, Ride>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RidesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RidesTable,
      Ride,
      $$RidesTableFilterComposer,
      $$RidesTableOrderingComposer,
      $$RidesTableAnnotationComposer,
      $$RidesTableCreateCompanionBuilder,
      $$RidesTableUpdateCompanionBuilder,
      (Ride, BaseReferences<_$AppDatabase, $RidesTable, Ride>),
      Ride,
      PrefetchHooks Function()
    >;
typedef $$RideDetailsTableCreateCompanionBuilder =
    RideDetailsCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String rideId,
      Value<int> orderNo,
      Value<String?> section,
      Value<String?> area,
      Value<String?> exercise,
      Value<int?> minutes,
      Value<String?> reps,
      Value<int?> quality,
      Value<int?> difficulty,
      Value<String?> reaction,
      Value<String?> wentWell,
      Value<String?> wasHard,
      Value<String?> nextHint,
      Value<int> rowid,
    });
typedef $$RideDetailsTableUpdateCompanionBuilder =
    RideDetailsCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> rideId,
      Value<int> orderNo,
      Value<String?> section,
      Value<String?> area,
      Value<String?> exercise,
      Value<int?> minutes,
      Value<String?> reps,
      Value<int?> quality,
      Value<int?> difficulty,
      Value<String?> reaction,
      Value<String?> wentWell,
      Value<String?> wasHard,
      Value<String?> nextHint,
      Value<int> rowid,
    });

class $$RideDetailsTableFilterComposer
    extends Composer<_$AppDatabase, $RideDetailsTable> {
  $$RideDetailsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rideId => $composableBuilder(
    column: $table.rideId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderNo => $composableBuilder(
    column: $table.orderNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reaction => $composableBuilder(
    column: $table.reaction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wentWell => $composableBuilder(
    column: $table.wentWell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wasHard => $composableBuilder(
    column: $table.wasHard,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextHint => $composableBuilder(
    column: $table.nextHint,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RideDetailsTableOrderingComposer
    extends Composer<_$AppDatabase, $RideDetailsTable> {
  $$RideDetailsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rideId => $composableBuilder(
    column: $table.rideId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderNo => $composableBuilder(
    column: $table.orderNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get area => $composableBuilder(
    column: $table.area,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reaction => $composableBuilder(
    column: $table.reaction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wentWell => $composableBuilder(
    column: $table.wentWell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wasHard => $composableBuilder(
    column: $table.wasHard,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextHint => $composableBuilder(
    column: $table.nextHint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RideDetailsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RideDetailsTable> {
  $$RideDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get rideId =>
      $composableBuilder(column: $table.rideId, builder: (column) => column);

  GeneratedColumn<int> get orderNo =>
      $composableBuilder(column: $table.orderNo, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<String> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reaction =>
      $composableBuilder(column: $table.reaction, builder: (column) => column);

  GeneratedColumn<String> get wentWell =>
      $composableBuilder(column: $table.wentWell, builder: (column) => column);

  GeneratedColumn<String> get wasHard =>
      $composableBuilder(column: $table.wasHard, builder: (column) => column);

  GeneratedColumn<String> get nextHint =>
      $composableBuilder(column: $table.nextHint, builder: (column) => column);
}

class $$RideDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RideDetailsTable,
          RideDetail,
          $$RideDetailsTableFilterComposer,
          $$RideDetailsTableOrderingComposer,
          $$RideDetailsTableAnnotationComposer,
          $$RideDetailsTableCreateCompanionBuilder,
          $$RideDetailsTableUpdateCompanionBuilder,
          (
            RideDetail,
            BaseReferences<_$AppDatabase, $RideDetailsTable, RideDetail>,
          ),
          RideDetail,
          PrefetchHooks Function()
        > {
  $$RideDetailsTableTableManager(_$AppDatabase db, $RideDetailsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RideDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RideDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RideDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> rideId = const Value.absent(),
                Value<int> orderNo = const Value.absent(),
                Value<String?> section = const Value.absent(),
                Value<String?> area = const Value.absent(),
                Value<String?> exercise = const Value.absent(),
                Value<int?> minutes = const Value.absent(),
                Value<String?> reps = const Value.absent(),
                Value<int?> quality = const Value.absent(),
                Value<int?> difficulty = const Value.absent(),
                Value<String?> reaction = const Value.absent(),
                Value<String?> wentWell = const Value.absent(),
                Value<String?> wasHard = const Value.absent(),
                Value<String?> nextHint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RideDetailsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                rideId: rideId,
                orderNo: orderNo,
                section: section,
                area: area,
                exercise: exercise,
                minutes: minutes,
                reps: reps,
                quality: quality,
                difficulty: difficulty,
                reaction: reaction,
                wentWell: wentWell,
                wasHard: wasHard,
                nextHint: nextHint,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String rideId,
                Value<int> orderNo = const Value.absent(),
                Value<String?> section = const Value.absent(),
                Value<String?> area = const Value.absent(),
                Value<String?> exercise = const Value.absent(),
                Value<int?> minutes = const Value.absent(),
                Value<String?> reps = const Value.absent(),
                Value<int?> quality = const Value.absent(),
                Value<int?> difficulty = const Value.absent(),
                Value<String?> reaction = const Value.absent(),
                Value<String?> wentWell = const Value.absent(),
                Value<String?> wasHard = const Value.absent(),
                Value<String?> nextHint = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RideDetailsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                rideId: rideId,
                orderNo: orderNo,
                section: section,
                area: area,
                exercise: exercise,
                minutes: minutes,
                reps: reps,
                quality: quality,
                difficulty: difficulty,
                reaction: reaction,
                wentWell: wentWell,
                wasHard: wasHard,
                nextHint: nextHint,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RideDetailsTable, RideDetail>(table),
                  BaseReferences<_$AppDatabase, $RideDetailsTable, RideDetail>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RideDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RideDetailsTable,
      RideDetail,
      $$RideDetailsTableFilterComposer,
      $$RideDetailsTableOrderingComposer,
      $$RideDetailsTableAnnotationComposer,
      $$RideDetailsTableCreateCompanionBuilder,
      $$RideDetailsTableUpdateCompanionBuilder,
      (
        RideDetail,
        BaseReferences<_$AppDatabase, $RideDetailsTable, RideDetail>,
      ),
      RideDetail,
      PrefetchHooks Function()
    >;
typedef $$HorseDaysTableCreateCompanionBuilder = HorseDaysCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String date,
  required String horseId,
  Value<String?> activity,
  Value<String?> who,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$HorseDaysTableUpdateCompanionBuilder = HorseDaysCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> date,
  Value<String> horseId,
  Value<String?> activity,
  Value<String?> who,
  Value<String?> note,
  Value<int> rowid,
});

class $$HorseDaysTableFilterComposer
    extends Composer<_$AppDatabase, $HorseDaysTable> {
  $$HorseDaysTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get who => $composableBuilder(
    column: $table.who,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HorseDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $HorseDaysTable> {
  $$HorseDaysTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activity => $composableBuilder(
    column: $table.activity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get who => $composableBuilder(
    column: $table.who,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HorseDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $HorseDaysTable> {
  $$HorseDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get horseId =>
      $composableBuilder(column: $table.horseId, builder: (column) => column);

  GeneratedColumn<String> get activity =>
      $composableBuilder(column: $table.activity, builder: (column) => column);

  GeneratedColumn<String> get who =>
      $composableBuilder(column: $table.who, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$HorseDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HorseDaysTable,
          HorseDay,
          $$HorseDaysTableFilterComposer,
          $$HorseDaysTableOrderingComposer,
          $$HorseDaysTableAnnotationComposer,
          $$HorseDaysTableCreateCompanionBuilder,
          $$HorseDaysTableUpdateCompanionBuilder,
          (HorseDay, BaseReferences<_$AppDatabase, $HorseDaysTable, HorseDay>),
          HorseDay,
          PrefetchHooks Function()
        > {
  $$HorseDaysTableTableManager(_$AppDatabase db, $HorseDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HorseDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HorseDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HorseDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> horseId = const Value.absent(),
                Value<String?> activity = const Value.absent(),
                Value<String?> who = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorseDaysCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                horseId: horseId,
                activity: activity,
                who: who,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String date,
                required String horseId,
                Value<String?> activity = const Value.absent(),
                Value<String?> who = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HorseDaysCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                horseId: horseId,
                activity: activity,
                who: who,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HorseDaysTable, HorseDay>(table),
                  BaseReferences<_$AppDatabase, $HorseDaysTable, HorseDay>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HorseDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HorseDaysTable,
      HorseDay,
      $$HorseDaysTableFilterComposer,
      $$HorseDaysTableOrderingComposer,
      $$HorseDaysTableAnnotationComposer,
      $$HorseDaysTableCreateCompanionBuilder,
      $$HorseDaysTableUpdateCompanionBuilder,
      (HorseDay, BaseReferences<_$AppDatabase, $HorseDaysTable, HorseDay>),
      HorseDay,
      PrefetchHooks Function()
    >;
typedef $$CalendarDaysTableCreateCompanionBuilder =
    CalendarDaysCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String date,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$CalendarDaysTableUpdateCompanionBuilder =
    CalendarDaysCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> date,
      Value<String?> note,
      Value<int> rowid,
    });

class $$CalendarDaysTableFilterComposer
    extends Composer<_$AppDatabase, $CalendarDaysTable> {
  $$CalendarDaysTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalendarDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $CalendarDaysTable> {
  $$CalendarDaysTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalendarDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalendarDaysTable> {
  $$CalendarDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$CalendarDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalendarDaysTable,
          CalendarDay,
          $$CalendarDaysTableFilterComposer,
          $$CalendarDaysTableOrderingComposer,
          $$CalendarDaysTableAnnotationComposer,
          $$CalendarDaysTableCreateCompanionBuilder,
          $$CalendarDaysTableUpdateCompanionBuilder,
          (
            CalendarDay,
            BaseReferences<_$AppDatabase, $CalendarDaysTable, CalendarDay>,
          ),
          CalendarDay,
          PrefetchHooks Function()
        > {
  $$CalendarDaysTableTableManager(_$AppDatabase db, $CalendarDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarDaysCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String date,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarDaysCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalendarDaysTable, CalendarDay>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CalendarDaysTable,
                    CalendarDay
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalendarDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalendarDaysTable,
      CalendarDay,
      $$CalendarDaysTableFilterComposer,
      $$CalendarDaysTableOrderingComposer,
      $$CalendarDaysTableAnnotationComposer,
      $$CalendarDaysTableCreateCompanionBuilder,
      $$CalendarDaysTableUpdateCompanionBuilder,
      (
        CalendarDay,
        BaseReferences<_$AppDatabase, $CalendarDaysTable, CalendarDay>,
      ),
      CalendarDay,
      PrefetchHooks Function()
    >;
typedef $$EntriesTableCreateCompanionBuilder = EntriesCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String type,
  required String title,
  Value<String> data,
  Value<bool> flag,
  Value<int> rowid,
});
typedef $$EntriesTableUpdateCompanionBuilder = EntriesCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> type,
  Value<String> title,
  Value<String> data,
  Value<bool> flag,
  Value<int> rowid,
});

class $$EntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get flag => $composableBuilder(
    column: $table.flag,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get flag => $composableBuilder(
    column: $table.flag,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  GeneratedColumn<bool> get flag =>
      $composableBuilder(column: $table.flag, builder: (column) => column);
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntriesTable,
          Entry,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (Entry, BaseReferences<_$AppDatabase, $EntriesTable, Entry>),
          Entry,
          PrefetchHooks Function()
        > {
  $$EntriesTableTableManager(_$AppDatabase db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> data = const Value.absent(),
                Value<bool> flag = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                type: type,
                title: title,
                data: data,
                flag: flag,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String type,
                required String title,
                Value<String> data = const Value.absent(),
                Value<bool> flag = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                type: type,
                title: title,
                data: data,
                flag: flag,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTable, Entry>(table),
                  BaseReferences<_$AppDatabase, $EntriesTable, Entry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntriesTable,
      Entry,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (Entry, BaseReferences<_$AppDatabase, $EntriesTable, Entry>),
      Entry,
      PrefetchHooks Function()
    >;
typedef $$BookingsTableCreateCompanionBuilder = BookingsCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  Value<String?> date,
  required int year,
  Value<String?> account,
  Value<String?> category,
  Value<String?> subcategory,
  Value<String?> note,
  required double amount,
  Value<String> kind,
  Value<String?> horseId,
  Value<String> source,
  Value<String?> toAccount,
  Value<String?> at,
  Value<String?> description,
  Value<bool> oneOff,
  Value<int> rowid,
});
typedef $$BookingsTableUpdateCompanionBuilder = BookingsCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String?> date,
  Value<int> year,
  Value<String?> account,
  Value<String?> category,
  Value<String?> subcategory,
  Value<String?> note,
  Value<double> amount,
  Value<String> kind,
  Value<String?> horseId,
  Value<String> source,
  Value<String?> toAccount,
  Value<String?> at,
  Value<String?> description,
  Value<bool> oneOff,
  Value<int> rowid,
});

class $$BookingsTableFilterComposer
    extends Composer<_$AppDatabase, $BookingsTable> {
  $$BookingsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAccount => $composableBuilder(
    column: $table.toAccount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get oneOff => $composableBuilder(
    column: $table.oneOff,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookingsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookingsTable> {
  $$BookingsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account => $composableBuilder(
    column: $table.account,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get horseId => $composableBuilder(
    column: $table.horseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAccount => $composableBuilder(
    column: $table.toAccount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get oneOff => $composableBuilder(
    column: $table.oneOff,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookingsTable> {
  $$BookingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get account =>
      $composableBuilder(column: $table.account, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get horseId =>
      $composableBuilder(column: $table.horseId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get toAccount =>
      $composableBuilder(column: $table.toAccount, builder: (column) => column);

  GeneratedColumn<String> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get oneOff =>
      $composableBuilder(column: $table.oneOff, builder: (column) => column);
}

class $$BookingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookingsTable,
          Booking,
          $$BookingsTableFilterComposer,
          $$BookingsTableOrderingComposer,
          $$BookingsTableAnnotationComposer,
          $$BookingsTableCreateCompanionBuilder,
          $$BookingsTableUpdateCompanionBuilder,
          (Booking, BaseReferences<_$AppDatabase, $BookingsTable, Booking>),
          Booking,
          PrefetchHooks Function()
        > {
  $$BookingsTableTableManager(_$AppDatabase db, $BookingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String?> date = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<String?> account = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> subcategory = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> horseId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> toAccount = const Value.absent(),
                Value<String?> at = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> oneOff = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookingsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                year: year,
                account: account,
                category: category,
                subcategory: subcategory,
                note: note,
                amount: amount,
                kind: kind,
                horseId: horseId,
                source: source,
                toAccount: toAccount,
                at: at,
                description: description,
                oneOff: oneOff,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                Value<String?> date = const Value.absent(),
                required int year,
                Value<String?> account = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> subcategory = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required double amount,
                Value<String> kind = const Value.absent(),
                Value<String?> horseId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> toAccount = const Value.absent(),
                Value<String?> at = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<bool> oneOff = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookingsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                year: year,
                account: account,
                category: category,
                subcategory: subcategory,
                note: note,
                amount: amount,
                kind: kind,
                horseId: horseId,
                source: source,
                toAccount: toAccount,
                at: at,
                description: description,
                oneOff: oneOff,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookingsTable, Booking>(table),
                  BaseReferences<_$AppDatabase, $BookingsTable, Booking>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookingsTable,
      Booking,
      $$BookingsTableFilterComposer,
      $$BookingsTableOrderingComposer,
      $$BookingsTableAnnotationComposer,
      $$BookingsTableCreateCompanionBuilder,
      $$BookingsTableUpdateCompanionBuilder,
      (Booking, BaseReferences<_$AppDatabase, $BookingsTable, Booking>),
      Booking,
      PrefetchHooks Function()
    >;
typedef $$VehiclesTableCreateCompanionBuilder = VehiclesCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String name,
  Value<String?> firstReg,
  Value<String?> boughtOn,
  Value<double?> priceNoInterest,
  Value<double?> priceWithInterest,
  Value<int?> kmAtPurchase,
  Value<int?> kmNow,
  Value<String?> tuvDue,
  Value<String?> sellDate,
  Value<double?> sellPrice,
  Value<int?> sellKm,
  Value<String?> notes,
  Value<int> rowid,
});
typedef $$VehiclesTableUpdateCompanionBuilder = VehiclesCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> name,
  Value<String?> firstReg,
  Value<String?> boughtOn,
  Value<double?> priceNoInterest,
  Value<double?> priceWithInterest,
  Value<int?> kmAtPurchase,
  Value<int?> kmNow,
  Value<String?> tuvDue,
  Value<String?> sellDate,
  Value<double?> sellPrice,
  Value<int?> sellKm,
  Value<String?> notes,
  Value<int> rowid,
});

class $$VehiclesTableFilterComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstReg => $composableBuilder(
    column: $table.firstReg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get boughtOn => $composableBuilder(
    column: $table.boughtOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceNoInterest => $composableBuilder(
    column: $table.priceNoInterest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceWithInterest => $composableBuilder(
    column: $table.priceWithInterest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kmAtPurchase => $composableBuilder(
    column: $table.kmAtPurchase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kmNow => $composableBuilder(
    column: $table.kmNow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tuvDue => $composableBuilder(
    column: $table.tuvDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sellDate => $composableBuilder(
    column: $table.sellDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sellPrice => $composableBuilder(
    column: $table.sellPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellKm => $composableBuilder(
    column: $table.sellKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VehiclesTableOrderingComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstReg => $composableBuilder(
    column: $table.firstReg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get boughtOn => $composableBuilder(
    column: $table.boughtOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceNoInterest => $composableBuilder(
    column: $table.priceNoInterest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceWithInterest => $composableBuilder(
    column: $table.priceWithInterest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kmAtPurchase => $composableBuilder(
    column: $table.kmAtPurchase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kmNow => $composableBuilder(
    column: $table.kmNow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tuvDue => $composableBuilder(
    column: $table.tuvDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sellDate => $composableBuilder(
    column: $table.sellDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sellPrice => $composableBuilder(
    column: $table.sellPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellKm => $composableBuilder(
    column: $table.sellKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehiclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VehiclesTable> {
  $$VehiclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get firstReg =>
      $composableBuilder(column: $table.firstReg, builder: (column) => column);

  GeneratedColumn<String> get boughtOn =>
      $composableBuilder(column: $table.boughtOn, builder: (column) => column);

  GeneratedColumn<double> get priceNoInterest => $composableBuilder(
    column: $table.priceNoInterest,
    builder: (column) => column,
  );

  GeneratedColumn<double> get priceWithInterest => $composableBuilder(
    column: $table.priceWithInterest,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kmAtPurchase => $composableBuilder(
    column: $table.kmAtPurchase,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kmNow =>
      $composableBuilder(column: $table.kmNow, builder: (column) => column);

  GeneratedColumn<String> get tuvDue =>
      $composableBuilder(column: $table.tuvDue, builder: (column) => column);

  GeneratedColumn<String> get sellDate =>
      $composableBuilder(column: $table.sellDate, builder: (column) => column);

  GeneratedColumn<double> get sellPrice =>
      $composableBuilder(column: $table.sellPrice, builder: (column) => column);

  GeneratedColumn<int> get sellKm =>
      $composableBuilder(column: $table.sellKm, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$VehiclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VehiclesTable,
          Vehicle,
          $$VehiclesTableFilterComposer,
          $$VehiclesTableOrderingComposer,
          $$VehiclesTableAnnotationComposer,
          $$VehiclesTableCreateCompanionBuilder,
          $$VehiclesTableUpdateCompanionBuilder,
          (Vehicle, BaseReferences<_$AppDatabase, $VehiclesTable, Vehicle>),
          Vehicle,
          PrefetchHooks Function()
        > {
  $$VehiclesTableTableManager(_$AppDatabase db, $VehiclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehiclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehiclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehiclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> firstReg = const Value.absent(),
                Value<String?> boughtOn = const Value.absent(),
                Value<double?> priceNoInterest = const Value.absent(),
                Value<double?> priceWithInterest = const Value.absent(),
                Value<int?> kmAtPurchase = const Value.absent(),
                Value<int?> kmNow = const Value.absent(),
                Value<String?> tuvDue = const Value.absent(),
                Value<String?> sellDate = const Value.absent(),
                Value<double?> sellPrice = const Value.absent(),
                Value<int?> sellKm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                name: name,
                firstReg: firstReg,
                boughtOn: boughtOn,
                priceNoInterest: priceNoInterest,
                priceWithInterest: priceWithInterest,
                kmAtPurchase: kmAtPurchase,
                kmNow: kmNow,
                tuvDue: tuvDue,
                sellDate: sellDate,
                sellPrice: sellPrice,
                sellKm: sellKm,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String name,
                Value<String?> firstReg = const Value.absent(),
                Value<String?> boughtOn = const Value.absent(),
                Value<double?> priceNoInterest = const Value.absent(),
                Value<double?> priceWithInterest = const Value.absent(),
                Value<int?> kmAtPurchase = const Value.absent(),
                Value<int?> kmNow = const Value.absent(),
                Value<String?> tuvDue = const Value.absent(),
                Value<String?> sellDate = const Value.absent(),
                Value<double?> sellPrice = const Value.absent(),
                Value<int?> sellKm = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                name: name,
                firstReg: firstReg,
                boughtOn: boughtOn,
                priceNoInterest: priceNoInterest,
                priceWithInterest: priceWithInterest,
                kmAtPurchase: kmAtPurchase,
                kmNow: kmNow,
                tuvDue: tuvDue,
                sellDate: sellDate,
                sellPrice: sellPrice,
                sellKm: sellKm,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehiclesTable, Vehicle>(table),
                  BaseReferences<_$AppDatabase, $VehiclesTable, Vehicle>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VehiclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VehiclesTable,
      Vehicle,
      $$VehiclesTableFilterComposer,
      $$VehiclesTableOrderingComposer,
      $$VehiclesTableAnnotationComposer,
      $$VehiclesTableCreateCompanionBuilder,
      $$VehiclesTableUpdateCompanionBuilder,
      (Vehicle, BaseReferences<_$AppDatabase, $VehiclesTable, Vehicle>),
      Vehicle,
      PrefetchHooks Function()
    >;
typedef $$CarItemsTableCreateCompanionBuilder = CarItemsCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String vehicleId,
  required String kind,
  Value<String?> date,
  Value<String?> category,
  Value<String?> comment,
  Value<double> amount,
  Value<double?> liters,
  Value<int?> km,
  Value<int> rowid,
});
typedef $$CarItemsTableUpdateCompanionBuilder = CarItemsCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> vehicleId,
  Value<String> kind,
  Value<String?> date,
  Value<String?> category,
  Value<String?> comment,
  Value<double> amount,
  Value<double?> liters,
  Value<int?> km,
  Value<int> rowid,
});

class $$CarItemsTableFilterComposer
    extends Composer<_$AppDatabase, $CarItemsTable> {
  $$CarItemsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get liters => $composableBuilder(
    column: $table.liters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CarItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CarItemsTable> {
  $$CarItemsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vehicleId => $composableBuilder(
    column: $table.vehicleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get liters => $composableBuilder(
    column: $table.liters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CarItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CarItemsTable> {
  $$CarItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get vehicleId =>
      $composableBuilder(column: $table.vehicleId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<double> get liters =>
      $composableBuilder(column: $table.liters, builder: (column) => column);

  GeneratedColumn<int> get km =>
      $composableBuilder(column: $table.km, builder: (column) => column);
}

class $$CarItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CarItemsTable,
          CarItem,
          $$CarItemsTableFilterComposer,
          $$CarItemsTableOrderingComposer,
          $$CarItemsTableAnnotationComposer,
          $$CarItemsTableCreateCompanionBuilder,
          $$CarItemsTableUpdateCompanionBuilder,
          (CarItem, BaseReferences<_$AppDatabase, $CarItemsTable, CarItem>),
          CarItem,
          PrefetchHooks Function()
        > {
  $$CarItemsTableTableManager(_$AppDatabase db, $CarItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CarItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CarItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CarItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> date = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double?> liters = const Value.absent(),
                Value<int?> km = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CarItemsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                vehicleId: vehicleId,
                kind: kind,
                date: date,
                category: category,
                comment: comment,
                amount: amount,
                liters: liters,
                km: km,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String vehicleId,
                required String kind,
                Value<String?> date = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<double?> liters = const Value.absent(),
                Value<int?> km = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CarItemsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                vehicleId: vehicleId,
                kind: kind,
                date: date,
                category: category,
                comment: comment,
                amount: amount,
                liters: liters,
                km: km,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CarItemsTable, CarItem>(table),
                  BaseReferences<_$AppDatabase, $CarItemsTable, CarItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CarItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CarItemsTable,
      CarItem,
      $$CarItemsTableFilterComposer,
      $$CarItemsTableOrderingComposer,
      $$CarItemsTableAnnotationComposer,
      $$CarItemsTableCreateCompanionBuilder,
      $$CarItemsTableUpdateCompanionBuilder,
      (CarItem, BaseReferences<_$AppDatabase, $CarItemsTable, CarItem>),
      CarItem,
      PrefetchHooks Function()
    >;
typedef $$MedBillsTableCreateCompanionBuilder = MedBillsCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String title,
  Value<double> amount,
  Value<String?> billDate,
  Value<String?> paidOn,
  Value<String?> aidApplied,
  Value<double?> aidAmount,
  Value<String?> aidReceived,
  Value<String?> insApplied,
  Value<double?> insAmount,
  Value<String?> insReceived,
  Value<bool> closed,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$MedBillsTableUpdateCompanionBuilder = MedBillsCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> title,
  Value<double> amount,
  Value<String?> billDate,
  Value<String?> paidOn,
  Value<String?> aidApplied,
  Value<double?> aidAmount,
  Value<String?> aidReceived,
  Value<String?> insApplied,
  Value<double?> insAmount,
  Value<String?> insReceived,
  Value<bool> closed,
  Value<String?> note,
  Value<int> rowid,
});

class $$MedBillsTableFilterComposer
    extends Composer<_$AppDatabase, $MedBillsTable> {
  $$MedBillsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billDate => $composableBuilder(
    column: $table.billDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aidApplied => $composableBuilder(
    column: $table.aidApplied,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get aidAmount => $composableBuilder(
    column: $table.aidAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aidReceived => $composableBuilder(
    column: $table.aidReceived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get insApplied => $composableBuilder(
    column: $table.insApplied,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get insAmount => $composableBuilder(
    column: $table.insAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get insReceived => $composableBuilder(
    column: $table.insReceived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get closed => $composableBuilder(
    column: $table.closed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MedBillsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedBillsTable> {
  $$MedBillsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billDate => $composableBuilder(
    column: $table.billDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aidApplied => $composableBuilder(
    column: $table.aidApplied,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get aidAmount => $composableBuilder(
    column: $table.aidAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aidReceived => $composableBuilder(
    column: $table.aidReceived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get insApplied => $composableBuilder(
    column: $table.insApplied,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get insAmount => $composableBuilder(
    column: $table.insAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get insReceived => $composableBuilder(
    column: $table.insReceived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get closed => $composableBuilder(
    column: $table.closed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedBillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedBillsTable> {
  $$MedBillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get billDate =>
      $composableBuilder(column: $table.billDate, builder: (column) => column);

  GeneratedColumn<String> get paidOn =>
      $composableBuilder(column: $table.paidOn, builder: (column) => column);

  GeneratedColumn<String> get aidApplied => $composableBuilder(
    column: $table.aidApplied,
    builder: (column) => column,
  );

  GeneratedColumn<double> get aidAmount =>
      $composableBuilder(column: $table.aidAmount, builder: (column) => column);

  GeneratedColumn<String> get aidReceived => $composableBuilder(
    column: $table.aidReceived,
    builder: (column) => column,
  );

  GeneratedColumn<String> get insApplied => $composableBuilder(
    column: $table.insApplied,
    builder: (column) => column,
  );

  GeneratedColumn<double> get insAmount =>
      $composableBuilder(column: $table.insAmount, builder: (column) => column);

  GeneratedColumn<String> get insReceived => $composableBuilder(
    column: $table.insReceived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get closed =>
      $composableBuilder(column: $table.closed, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$MedBillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedBillsTable,
          MedBill,
          $$MedBillsTableFilterComposer,
          $$MedBillsTableOrderingComposer,
          $$MedBillsTableAnnotationComposer,
          $$MedBillsTableCreateCompanionBuilder,
          $$MedBillsTableUpdateCompanionBuilder,
          (MedBill, BaseReferences<_$AppDatabase, $MedBillsTable, MedBill>),
          MedBill,
          PrefetchHooks Function()
        > {
  $$MedBillsTableTableManager(_$AppDatabase db, $MedBillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedBillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedBillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedBillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String?> billDate = const Value.absent(),
                Value<String?> paidOn = const Value.absent(),
                Value<String?> aidApplied = const Value.absent(),
                Value<double?> aidAmount = const Value.absent(),
                Value<String?> aidReceived = const Value.absent(),
                Value<String?> insApplied = const Value.absent(),
                Value<double?> insAmount = const Value.absent(),
                Value<String?> insReceived = const Value.absent(),
                Value<bool> closed = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedBillsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                title: title,
                amount: amount,
                billDate: billDate,
                paidOn: paidOn,
                aidApplied: aidApplied,
                aidAmount: aidAmount,
                aidReceived: aidReceived,
                insApplied: insApplied,
                insAmount: insAmount,
                insReceived: insReceived,
                closed: closed,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String title,
                Value<double> amount = const Value.absent(),
                Value<String?> billDate = const Value.absent(),
                Value<String?> paidOn = const Value.absent(),
                Value<String?> aidApplied = const Value.absent(),
                Value<double?> aidAmount = const Value.absent(),
                Value<String?> aidReceived = const Value.absent(),
                Value<String?> insApplied = const Value.absent(),
                Value<double?> insAmount = const Value.absent(),
                Value<String?> insReceived = const Value.absent(),
                Value<bool> closed = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedBillsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                title: title,
                amount: amount,
                billDate: billDate,
                paidOn: paidOn,
                aidApplied: aidApplied,
                aidAmount: aidAmount,
                aidReceived: aidReceived,
                insApplied: insApplied,
                insAmount: insAmount,
                insReceived: insReceived,
                closed: closed,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedBillsTable, MedBill>(table),
                  BaseReferences<_$AppDatabase, $MedBillsTable, MedBill>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MedBillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedBillsTable,
      MedBill,
      $$MedBillsTableFilterComposer,
      $$MedBillsTableOrderingComposer,
      $$MedBillsTableAnnotationComposer,
      $$MedBillsTableCreateCompanionBuilder,
      $$MedBillsTableUpdateCompanionBuilder,
      (MedBill, BaseReferences<_$AppDatabase, $MedBillsTable, MedBill>),
      MedBill,
      PrefetchHooks Function()
    >;
typedef $$WorkDaysTableCreateCompanionBuilder = WorkDaysCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String date,
  Value<String?> change,
  Value<String?> planned,
  Value<int?> hours,
  Value<int?> nightMin,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$WorkDaysTableUpdateCompanionBuilder = WorkDaysCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> date,
  Value<String?> change,
  Value<String?> planned,
  Value<int?> hours,
  Value<int?> nightMin,
  Value<String?> note,
  Value<int> rowid,
});

class $$WorkDaysTableFilterComposer
    extends Composer<_$AppDatabase, $WorkDaysTable> {
  $$WorkDaysTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get change => $composableBuilder(
    column: $table.change,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hours => $composableBuilder(
    column: $table.hours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nightMin => $composableBuilder(
    column: $table.nightMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkDaysTable> {
  $$WorkDaysTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get change => $composableBuilder(
    column: $table.change,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hours => $composableBuilder(
    column: $table.hours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nightMin => $composableBuilder(
    column: $table.nightMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkDaysTable> {
  $$WorkDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get change =>
      $composableBuilder(column: $table.change, builder: (column) => column);

  GeneratedColumn<String> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => column);

  GeneratedColumn<int> get hours =>
      $composableBuilder(column: $table.hours, builder: (column) => column);

  GeneratedColumn<int> get nightMin =>
      $composableBuilder(column: $table.nightMin, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$WorkDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkDaysTable,
          WorkDay,
          $$WorkDaysTableFilterComposer,
          $$WorkDaysTableOrderingComposer,
          $$WorkDaysTableAnnotationComposer,
          $$WorkDaysTableCreateCompanionBuilder,
          $$WorkDaysTableUpdateCompanionBuilder,
          (WorkDay, BaseReferences<_$AppDatabase, $WorkDaysTable, WorkDay>),
          WorkDay,
          PrefetchHooks Function()
        > {
  $$WorkDaysTableTableManager(_$AppDatabase db, $WorkDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> change = const Value.absent(),
                Value<String?> planned = const Value.absent(),
                Value<int?> hours = const Value.absent(),
                Value<int?> nightMin = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkDaysCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                change: change,
                planned: planned,
                hours: hours,
                nightMin: nightMin,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String date,
                Value<String?> change = const Value.absent(),
                Value<String?> planned = const Value.absent(),
                Value<int?> hours = const Value.absent(),
                Value<int?> nightMin = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkDaysCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                change: change,
                planned: planned,
                hours: hours,
                nightMin: nightMin,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkDaysTable, WorkDay>(table),
                  BaseReferences<_$AppDatabase, $WorkDaysTable, WorkDay>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkDaysTable,
      WorkDay,
      $$WorkDaysTableFilterComposer,
      $$WorkDaysTableOrderingComposer,
      $$WorkDaysTableAnnotationComposer,
      $$WorkDaysTableCreateCompanionBuilder,
      $$WorkDaysTableUpdateCompanionBuilder,
      (WorkDay, BaseReferences<_$AppDatabase, $WorkDaysTable, WorkDay>),
      WorkDay,
      PrefetchHooks Function()
    >;
typedef $$SportRunsTableCreateCompanionBuilder = SportRunsCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String date,
  Value<String?> kind,
  Value<double?> km,
  Value<int?> seconds,
  Value<int?> pulseAvg,
  Value<int?> pulseMax,
  Value<String?> note,
  Value<String?> weather,
  Value<String?> shoes,
  Value<String?> watch,
  Value<String> state,
  Value<int?> effort,
  Value<int> rowid,
});
typedef $$SportRunsTableUpdateCompanionBuilder = SportRunsCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> date,
  Value<String?> kind,
  Value<double?> km,
  Value<int?> seconds,
  Value<int?> pulseAvg,
  Value<int?> pulseMax,
  Value<String?> note,
  Value<String?> weather,
  Value<String?> shoes,
  Value<String?> watch,
  Value<String> state,
  Value<int?> effort,
  Value<int> rowid,
});

class $$SportRunsTableFilterComposer
    extends Composer<_$AppDatabase, $SportRunsTable> {
  $$SportRunsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseAvg => $composableBuilder(
    column: $table.pulseAvg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseMax => $composableBuilder(
    column: $table.pulseMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shoes => $composableBuilder(
    column: $table.shoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get watch => $composableBuilder(
    column: $table.watch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SportRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $SportRunsTable> {
  $$SportRunsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseAvg => $composableBuilder(
    column: $table.pulseAvg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseMax => $composableBuilder(
    column: $table.pulseMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shoes => $composableBuilder(
    column: $table.shoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get watch => $composableBuilder(
    column: $table.watch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SportRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SportRunsTable> {
  $$SportRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get km =>
      $composableBuilder(column: $table.km, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<int> get pulseAvg =>
      $composableBuilder(column: $table.pulseAvg, builder: (column) => column);

  GeneratedColumn<int> get pulseMax =>
      $composableBuilder(column: $table.pulseMax, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get weather =>
      $composableBuilder(column: $table.weather, builder: (column) => column);

  GeneratedColumn<String> get shoes =>
      $composableBuilder(column: $table.shoes, builder: (column) => column);

  GeneratedColumn<String> get watch =>
      $composableBuilder(column: $table.watch, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get effort =>
      $composableBuilder(column: $table.effort, builder: (column) => column);
}

class $$SportRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SportRunsTable,
          SportRun,
          $$SportRunsTableFilterComposer,
          $$SportRunsTableOrderingComposer,
          $$SportRunsTableAnnotationComposer,
          $$SportRunsTableCreateCompanionBuilder,
          $$SportRunsTableUpdateCompanionBuilder,
          (SportRun, BaseReferences<_$AppDatabase, $SportRunsTable, SportRun>),
          SportRun,
          PrefetchHooks Function()
        > {
  $$SportRunsTableTableManager(_$AppDatabase db, $SportRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SportRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SportRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SportRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<double?> km = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<int?> pulseAvg = const Value.absent(),
                Value<int?> pulseMax = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> weather = const Value.absent(),
                Value<String?> shoes = const Value.absent(),
                Value<String?> watch = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SportRunsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                kind: kind,
                km: km,
                seconds: seconds,
                pulseAvg: pulseAvg,
                pulseMax: pulseMax,
                note: note,
                weather: weather,
                shoes: shoes,
                watch: watch,
                state: state,
                effort: effort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String date,
                Value<String?> kind = const Value.absent(),
                Value<double?> km = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<int?> pulseAvg = const Value.absent(),
                Value<int?> pulseMax = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> weather = const Value.absent(),
                Value<String?> shoes = const Value.absent(),
                Value<String?> watch = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SportRunsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                kind: kind,
                km: km,
                seconds: seconds,
                pulseAvg: pulseAvg,
                pulseMax: pulseMax,
                note: note,
                weather: weather,
                shoes: shoes,
                watch: watch,
                state: state,
                effort: effort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SportRunsTable, SportRun>(table),
                  BaseReferences<_$AppDatabase, $SportRunsTable, SportRun>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SportRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SportRunsTable,
      SportRun,
      $$SportRunsTableFilterComposer,
      $$SportRunsTableOrderingComposer,
      $$SportRunsTableAnnotationComposer,
      $$SportRunsTableCreateCompanionBuilder,
      $$SportRunsTableUpdateCompanionBuilder,
      (SportRun, BaseReferences<_$AppDatabase, $SportRunsTable, SportRun>),
      SportRun,
      PrefetchHooks Function()
    >;
typedef $$SportSetsTableCreateCompanionBuilder = SportSetsCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String date,
  Value<int?> ord,
  Value<String?> goal,
  required String exercise,
  Value<String?> device,
  Value<String?> variant,
  Value<String?> side,
  Value<int?> setNo,
  Value<double?> kg,
  Value<int?> reps,
  Value<String?> art,
  Value<String?> note,
  Value<int?> seconds,
  Value<int?> pulseAvg,
  Value<int?> effort,
  Value<String> state,
  Value<int> rowid,
});
typedef $$SportSetsTableUpdateCompanionBuilder = SportSetsCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> date,
  Value<int?> ord,
  Value<String?> goal,
  Value<String> exercise,
  Value<String?> device,
  Value<String?> variant,
  Value<String?> side,
  Value<int?> setNo,
  Value<double?> kg,
  Value<int?> reps,
  Value<String?> art,
  Value<String?> note,
  Value<int?> seconds,
  Value<int?> pulseAvg,
  Value<int?> effort,
  Value<String> state,
  Value<int> rowid,
});

class $$SportSetsTableFilterComposer
    extends Composer<_$AppDatabase, $SportSetsTable> {
  $$SportSetsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setNo => $composableBuilder(
    column: $table.setNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kg => $composableBuilder(
    column: $table.kg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseAvg => $composableBuilder(
    column: $table.pulseAvg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SportSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $SportSetsTable> {
  $$SportSetsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exercise => $composableBuilder(
    column: $table.exercise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setNo => $composableBuilder(
    column: $table.setNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kg => $composableBuilder(
    column: $table.kg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseAvg => $composableBuilder(
    column: $table.pulseAvg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SportSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SportSetsTable> {
  $$SportSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get exercise =>
      $composableBuilder(column: $table.exercise, builder: (column) => column);

  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<String> get variant =>
      $composableBuilder(column: $table.variant, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);

  GeneratedColumn<int> get setNo =>
      $composableBuilder(column: $table.setNo, builder: (column) => column);

  GeneratedColumn<double> get kg =>
      $composableBuilder(column: $table.kg, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<String> get art =>
      $composableBuilder(column: $table.art, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<int> get pulseAvg =>
      $composableBuilder(column: $table.pulseAvg, builder: (column) => column);

  GeneratedColumn<int> get effort =>
      $composableBuilder(column: $table.effort, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$SportSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SportSetsTable,
          SportSet,
          $$SportSetsTableFilterComposer,
          $$SportSetsTableOrderingComposer,
          $$SportSetsTableAnnotationComposer,
          $$SportSetsTableCreateCompanionBuilder,
          $$SportSetsTableUpdateCompanionBuilder,
          (SportSet, BaseReferences<_$AppDatabase, $SportSetsTable, SportSet>),
          SportSet,
          PrefetchHooks Function()
        > {
  $$SportSetsTableTableManager(_$AppDatabase db, $SportSetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SportSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SportSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SportSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int?> ord = const Value.absent(),
                Value<String?> goal = const Value.absent(),
                Value<String> exercise = const Value.absent(),
                Value<String?> device = const Value.absent(),
                Value<String?> variant = const Value.absent(),
                Value<String?> side = const Value.absent(),
                Value<int?> setNo = const Value.absent(),
                Value<double?> kg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<String?> art = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<int?> pulseAvg = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SportSetsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                ord: ord,
                goal: goal,
                exercise: exercise,
                device: device,
                variant: variant,
                side: side,
                setNo: setNo,
                kg: kg,
                reps: reps,
                art: art,
                note: note,
                seconds: seconds,
                pulseAvg: pulseAvg,
                effort: effort,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String date,
                Value<int?> ord = const Value.absent(),
                Value<String?> goal = const Value.absent(),
                required String exercise,
                Value<String?> device = const Value.absent(),
                Value<String?> variant = const Value.absent(),
                Value<String?> side = const Value.absent(),
                Value<int?> setNo = const Value.absent(),
                Value<double?> kg = const Value.absent(),
                Value<int?> reps = const Value.absent(),
                Value<String?> art = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<int?> pulseAvg = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SportSetsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                ord: ord,
                goal: goal,
                exercise: exercise,
                device: device,
                variant: variant,
                side: side,
                setNo: setNo,
                kg: kg,
                reps: reps,
                art: art,
                note: note,
                seconds: seconds,
                pulseAvg: pulseAvg,
                effort: effort,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SportSetsTable, SportSet>(table),
                  BaseReferences<_$AppDatabase, $SportSetsTable, SportSet>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SportSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SportSetsTable,
      SportSet,
      $$SportSetsTableFilterComposer,
      $$SportSetsTableOrderingComposer,
      $$SportSetsTableAnnotationComposer,
      $$SportSetsTableCreateCompanionBuilder,
      $$SportSetsTableUpdateCompanionBuilder,
      (SportSet, BaseReferences<_$AppDatabase, $SportSetsTable, SportSet>),
      SportSet,
      PrefetchHooks Function()
    >;
typedef $$SportOtherTableCreateCompanionBuilder = SportOtherCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required int createdAt,
  Value<String?> origin,
  required String date,
  required String sport,
  Value<double?> km,
  Value<int?> seconds,
  Value<int?> pulseAvg,
  Value<int?> pulseMax,
  Value<String?> note,
  Value<String?> weather,
  Value<double?> cost,
  Value<String?> watch,
  Value<String> state,
  Value<int?> effort,
  Value<int> rowid,
});
typedef $$SportOtherTableUpdateCompanionBuilder = SportOtherCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<int> createdAt,
  Value<String?> origin,
  Value<String> date,
  Value<String> sport,
  Value<double?> km,
  Value<int?> seconds,
  Value<int?> pulseAvg,
  Value<int?> pulseMax,
  Value<String?> note,
  Value<String?> weather,
  Value<double?> cost,
  Value<String?> watch,
  Value<String> state,
  Value<int?> effort,
  Value<int> rowid,
});

class $$SportOtherTableFilterComposer
    extends Composer<_$AppDatabase, $SportOtherTable> {
  $$SportOtherTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sport => $composableBuilder(
    column: $table.sport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseAvg => $composableBuilder(
    column: $table.pulseAvg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pulseMax => $composableBuilder(
    column: $table.pulseMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get watch => $composableBuilder(
    column: $table.watch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SportOtherTableOrderingComposer
    extends Composer<_$AppDatabase, $SportOtherTable> {
  $$SportOtherTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sport => $composableBuilder(
    column: $table.sport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseAvg => $composableBuilder(
    column: $table.pulseAvg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pulseMax => $composableBuilder(
    column: $table.pulseMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weather => $composableBuilder(
    column: $table.weather,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get watch => $composableBuilder(
    column: $table.watch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effort => $composableBuilder(
    column: $table.effort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SportOtherTableAnnotationComposer
    extends Composer<_$AppDatabase, $SportOtherTable> {
  $$SportOtherTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get sport =>
      $composableBuilder(column: $table.sport, builder: (column) => column);

  GeneratedColumn<double> get km =>
      $composableBuilder(column: $table.km, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<int> get pulseAvg =>
      $composableBuilder(column: $table.pulseAvg, builder: (column) => column);

  GeneratedColumn<int> get pulseMax =>
      $composableBuilder(column: $table.pulseMax, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get weather =>
      $composableBuilder(column: $table.weather, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<String> get watch =>
      $composableBuilder(column: $table.watch, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get effort =>
      $composableBuilder(column: $table.effort, builder: (column) => column);
}

class $$SportOtherTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SportOtherTable,
          SportOtherData,
          $$SportOtherTableFilterComposer,
          $$SportOtherTableOrderingComposer,
          $$SportOtherTableAnnotationComposer,
          $$SportOtherTableCreateCompanionBuilder,
          $$SportOtherTableUpdateCompanionBuilder,
          (
            SportOtherData,
            BaseReferences<_$AppDatabase, $SportOtherTable, SportOtherData>,
          ),
          SportOtherData,
          PrefetchHooks Function()
        > {
  $$SportOtherTableTableManager(_$AppDatabase db, $SportOtherTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SportOtherTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SportOtherTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SportOtherTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> sport = const Value.absent(),
                Value<double?> km = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<int?> pulseAvg = const Value.absent(),
                Value<int?> pulseMax = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> weather = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<String?> watch = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SportOtherCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                sport: sport,
                km: km,
                seconds: seconds,
                pulseAvg: pulseAvg,
                pulseMax: pulseMax,
                note: note,
                weather: weather,
                cost: cost,
                watch: watch,
                state: state,
                effort: effort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String date,
                required String sport,
                Value<double?> km = const Value.absent(),
                Value<int?> seconds = const Value.absent(),
                Value<int?> pulseAvg = const Value.absent(),
                Value<int?> pulseMax = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> weather = const Value.absent(),
                Value<double?> cost = const Value.absent(),
                Value<String?> watch = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int?> effort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SportOtherCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                sport: sport,
                km: km,
                seconds: seconds,
                pulseAvg: pulseAvg,
                pulseMax: pulseMax,
                note: note,
                weather: weather,
                cost: cost,
                watch: watch,
                state: state,
                effort: effort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SportOtherTable, SportOtherData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SportOtherTable,
                    SportOtherData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SportOtherTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SportOtherTable,
      SportOtherData,
      $$SportOtherTableFilterComposer,
      $$SportOtherTableOrderingComposer,
      $$SportOtherTableAnnotationComposer,
      $$SportOtherTableCreateCompanionBuilder,
      $$SportOtherTableUpdateCompanionBuilder,
      (
        SportOtherData,
        BaseReferences<_$AppDatabase, $SportOtherTable, SportOtherData>,
      ),
      SportOtherData,
      PrefetchHooks Function()
    >;
typedef $$SportMetricsTableCreateCompanionBuilder =
    SportMetricsCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String date,
      required String kind,
      Value<double?> value,
      Value<String> source,
      Value<String?> note,
      Value<String?> extra,
      Value<int> rowid,
    });
typedef $$SportMetricsTableUpdateCompanionBuilder =
    SportMetricsCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> date,
      Value<String> kind,
      Value<double?> value,
      Value<String> source,
      Value<String?> note,
      Value<String?> extra,
      Value<int> rowid,
    });

class $$SportMetricsTableFilterComposer
    extends Composer<_$AppDatabase, $SportMetricsTable> {
  $$SportMetricsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extra => $composableBuilder(
    column: $table.extra,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SportMetricsTableOrderingComposer
    extends Composer<_$AppDatabase, $SportMetricsTable> {
  $$SportMetricsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extra => $composableBuilder(
    column: $table.extra,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SportMetricsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SportMetricsTable> {
  $$SportMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get extra =>
      $composableBuilder(column: $table.extra, builder: (column) => column);
}

class $$SportMetricsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SportMetricsTable,
          SportMetric,
          $$SportMetricsTableFilterComposer,
          $$SportMetricsTableOrderingComposer,
          $$SportMetricsTableAnnotationComposer,
          $$SportMetricsTableCreateCompanionBuilder,
          $$SportMetricsTableUpdateCompanionBuilder,
          (
            SportMetric,
            BaseReferences<_$AppDatabase, $SportMetricsTable, SportMetric>,
          ),
          SportMetric,
          PrefetchHooks Function()
        > {
  $$SportMetricsTableTableManager(_$AppDatabase db, $SportMetricsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SportMetricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SportMetricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SportMetricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double?> value = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> extra = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SportMetricsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                kind: kind,
                value: value,
                source: source,
                note: note,
                extra: extra,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String date,
                required String kind,
                Value<double?> value = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> extra = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SportMetricsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                date: date,
                kind: kind,
                value: value,
                source: source,
                note: note,
                extra: extra,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SportMetricsTable, SportMetric>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SportMetricsTable,
                    SportMetric
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SportMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SportMetricsTable,
      SportMetric,
      $$SportMetricsTableFilterComposer,
      $$SportMetricsTableOrderingComposer,
      $$SportMetricsTableAnnotationComposer,
      $$SportMetricsTableCreateCompanionBuilder,
      $$SportMetricsTableUpdateCompanionBuilder,
      (
        SportMetric,
        BaseReferences<_$AppDatabase, $SportMetricsTable, SportMetric>,
      ),
      SportMetric,
      PrefetchHooks Function()
    >;
typedef $$AppointmentsTableCreateCompanionBuilder =
    AppointmentsCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String title,
      required String startAt,
      required String endAt,
      Value<bool> allDay,
      Value<String?> categoryId,
      Value<String?> location,
      Value<String?> note,
      Value<String?> recurrence,
      Value<String?> exdates,
      Value<String?> reminder,
      Value<int> rowid,
    });
typedef $$AppointmentsTableUpdateCompanionBuilder =
    AppointmentsCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> title,
      Value<String> startAt,
      Value<String> endAt,
      Value<bool> allDay,
      Value<String?> categoryId,
      Value<String?> location,
      Value<String?> note,
      Value<String?> recurrence,
      Value<String?> exdates,
      Value<String?> reminder,
      Value<int> rowid,
    });

class $$AppointmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exdates => $composableBuilder(
    column: $table.exdates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppointmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startAt => $composableBuilder(
    column: $table.startAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endAt => $composableBuilder(
    column: $table.endAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allDay => $composableBuilder(
    column: $table.allDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exdates => $composableBuilder(
    column: $table.exdates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppointmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppointmentsTable> {
  $$AppointmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get startAt =>
      $composableBuilder(column: $table.startAt, builder: (column) => column);

  GeneratedColumn<String> get endAt =>
      $composableBuilder(column: $table.endAt, builder: (column) => column);

  GeneratedColumn<bool> get allDay =>
      $composableBuilder(column: $table.allDay, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exdates =>
      $composableBuilder(column: $table.exdates, builder: (column) => column);

  GeneratedColumn<String> get reminder =>
      $composableBuilder(column: $table.reminder, builder: (column) => column);
}

class $$AppointmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppointmentsTable,
          Appointment,
          $$AppointmentsTableFilterComposer,
          $$AppointmentsTableOrderingComposer,
          $$AppointmentsTableAnnotationComposer,
          $$AppointmentsTableCreateCompanionBuilder,
          $$AppointmentsTableUpdateCompanionBuilder,
          (
            Appointment,
            BaseReferences<_$AppDatabase, $AppointmentsTable, Appointment>,
          ),
          Appointment,
          PrefetchHooks Function()
        > {
  $$AppointmentsTableTableManager(_$AppDatabase db, $AppointmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppointmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppointmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppointmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> startAt = const Value.absent(),
                Value<String> endAt = const Value.absent(),
                Value<bool> allDay = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> recurrence = const Value.absent(),
                Value<String?> exdates = const Value.absent(),
                Value<String?> reminder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppointmentsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                title: title,
                startAt: startAt,
                endAt: endAt,
                allDay: allDay,
                categoryId: categoryId,
                location: location,
                note: note,
                recurrence: recurrence,
                exdates: exdates,
                reminder: reminder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String title,
                required String startAt,
                required String endAt,
                Value<bool> allDay = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> location = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> recurrence = const Value.absent(),
                Value<String?> exdates = const Value.absent(),
                Value<String?> reminder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppointmentsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                title: title,
                startAt: startAt,
                endAt: endAt,
                allDay: allDay,
                categoryId: categoryId,
                location: location,
                note: note,
                recurrence: recurrence,
                exdates: exdates,
                reminder: reminder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppointmentsTable, Appointment>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppointmentsTable,
                    Appointment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppointmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppointmentsTable,
      Appointment,
      $$AppointmentsTableFilterComposer,
      $$AppointmentsTableOrderingComposer,
      $$AppointmentsTableAnnotationComposer,
      $$AppointmentsTableCreateCompanionBuilder,
      $$AppointmentsTableUpdateCompanionBuilder,
      (
        Appointment,
        BaseReferences<_$AppDatabase, $AppointmentsTable, Appointment>,
      ),
      Appointment,
      PrefetchHooks Function()
    >;
typedef $$CalCategoriesTableCreateCompanionBuilder =
    CalCategoriesCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required int createdAt,
      Value<String?> origin,
      required String name,
      required int color,
      Value<bool> inStats,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$CalCategoriesTableUpdateCompanionBuilder =
    CalCategoriesCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<int> createdAt,
      Value<String?> origin,
      Value<String> name,
      Value<int> color,
      Value<bool> inStats,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$CalCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CalCategoriesTable> {
  $$CalCategoriesTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inStats => $composableBuilder(
    column: $table.inStats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CalCategoriesTable> {
  $$CalCategoriesTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inStats => $composableBuilder(
    column: $table.inStats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalCategoriesTable> {
  $$CalCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<bool> get inStats =>
      $composableBuilder(column: $table.inStats, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$CalCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalCategoriesTable,
          CalCategory,
          $$CalCategoriesTableFilterComposer,
          $$CalCategoriesTableOrderingComposer,
          $$CalCategoriesTableAnnotationComposer,
          $$CalCategoriesTableCreateCompanionBuilder,
          $$CalCategoriesTableUpdateCompanionBuilder,
          (
            CalCategory,
            BaseReferences<_$AppDatabase, $CalCategoriesTable, CalCategory>,
          ),
          CalCategory,
          PrefetchHooks Function()
        > {
  $$CalCategoriesTableTableManager(_$AppDatabase db, $CalCategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String?> origin = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<bool> inStats = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalCategoriesCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                name: name,
                color: color,
                inStats: inStats,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required int createdAt,
                Value<String?> origin = const Value.absent(),
                required String name,
                required int color,
                Value<bool> inStats = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalCategoriesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                createdAt: createdAt,
                origin: origin,
                name: name,
                color: color,
                inStats: inStats,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalCategoriesTable, CalCategory>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CalCategoriesTable,
                    CalCategory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalCategoriesTable,
      CalCategory,
      $$CalCategoriesTableFilterComposer,
      $$CalCategoriesTableOrderingComposer,
      $$CalCategoriesTableAnnotationComposer,
      $$CalCategoriesTableCreateCompanionBuilder,
      $$CalCategoriesTableUpdateCompanionBuilder,
      (
        CalCategory,
        BaseReferences<_$AppDatabase, $CalCategoriesTable, CalCategory>,
      ),
      CalCategory,
      PrefetchHooks Function()
    >;
typedef $$ConflictsTableCreateCompanionBuilder = ConflictsCompanion Function({
  Value<int> id,
  required String tbl,
  required String rowId,
  required String loser,
  required int loserStamp,
  required String loserBy,
  required int createdAt,
  Value<bool> resolved,
});
typedef $$ConflictsTableUpdateCompanionBuilder = ConflictsCompanion Function({
  Value<int> id,
  Value<String> tbl,
  Value<String> rowId,
  Value<String> loser,
  Value<int> loserStamp,
  Value<String> loserBy,
  Value<int> createdAt,
  Value<bool> resolved,
});

class $$ConflictsTableFilterComposer
    extends Composer<_$AppDatabase, $ConflictsTable> {
  $$ConflictsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loser => $composableBuilder(
    column: $table.loser,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loserStamp => $composableBuilder(
    column: $table.loserStamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loserBy => $composableBuilder(
    column: $table.loserBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resolved => $composableBuilder(
    column: $table.resolved,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConflictsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConflictsTable> {
  $$ConflictsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loser => $composableBuilder(
    column: $table.loser,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loserStamp => $composableBuilder(
    column: $table.loserStamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loserBy => $composableBuilder(
    column: $table.loserBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resolved => $composableBuilder(
    column: $table.resolved,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConflictsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConflictsTable> {
  $$ConflictsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tbl =>
      $composableBuilder(column: $table.tbl, builder: (column) => column);

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get loser =>
      $composableBuilder(column: $table.loser, builder: (column) => column);

  GeneratedColumn<int> get loserStamp => $composableBuilder(
    column: $table.loserStamp,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loserBy =>
      $composableBuilder(column: $table.loserBy, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get resolved =>
      $composableBuilder(column: $table.resolved, builder: (column) => column);
}

class $$ConflictsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConflictsTable,
          Conflict,
          $$ConflictsTableFilterComposer,
          $$ConflictsTableOrderingComposer,
          $$ConflictsTableAnnotationComposer,
          $$ConflictsTableCreateCompanionBuilder,
          $$ConflictsTableUpdateCompanionBuilder,
          (Conflict, BaseReferences<_$AppDatabase, $ConflictsTable, Conflict>),
          Conflict,
          PrefetchHooks Function()
        > {
  $$ConflictsTableTableManager(_$AppDatabase db, $ConflictsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConflictsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConflictsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConflictsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tbl = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> loser = const Value.absent(),
                Value<int> loserStamp = const Value.absent(),
                Value<String> loserBy = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<bool> resolved = const Value.absent(),
              }) => ConflictsCompanion(
                id: id,
                tbl: tbl,
                rowId: rowId,
                loser: loser,
                loserStamp: loserStamp,
                loserBy: loserBy,
                createdAt: createdAt,
                resolved: resolved,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tbl,
                required String rowId,
                required String loser,
                required int loserStamp,
                required String loserBy,
                required int createdAt,
                Value<bool> resolved = const Value.absent(),
              }) => ConflictsCompanion.insert(
                id: id,
                tbl: tbl,
                rowId: rowId,
                loser: loser,
                loserStamp: loserStamp,
                loserBy: loserBy,
                createdAt: createdAt,
                resolved: resolved,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConflictsTable, Conflict>(table),
                  BaseReferences<_$AppDatabase, $ConflictsTable, Conflict>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConflictsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConflictsTable,
      Conflict,
      $$ConflictsTableFilterComposer,
      $$ConflictsTableOrderingComposer,
      $$ConflictsTableAnnotationComposer,
      $$ConflictsTableCreateCompanionBuilder,
      $$ConflictsTableUpdateCompanionBuilder,
      (Conflict, BaseReferences<_$AppDatabase, $ConflictsTable, Conflict>),
      Conflict,
      PrefetchHooks Function()
    >;
typedef $$ChangeLogTableCreateCompanionBuilder = ChangeLogCompanion Function({
  Value<int> id,
  required int at,
  required String tbl,
  required String rowId,
  required String action,
  Value<String?> before,
  Value<String?> after,
  required String byDevice,
});
typedef $$ChangeLogTableUpdateCompanionBuilder = ChangeLogCompanion Function({
  Value<int> id,
  Value<int> at,
  Value<String> tbl,
  Value<String> rowId,
  Value<String> action,
  Value<String?> before,
  Value<String?> after,
  Value<String> byDevice,
});

class $$ChangeLogTableFilterComposer
    extends Composer<_$AppDatabase, $ChangeLogTable> {
  $$ChangeLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get before => $composableBuilder(
    column: $table.before,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get after => $composableBuilder(
    column: $table.after,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get byDevice => $composableBuilder(
    column: $table.byDevice,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChangeLogTableOrderingComposer
    extends Composer<_$AppDatabase, $ChangeLogTable> {
  $$ChangeLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get before => $composableBuilder(
    column: $table.before,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get after => $composableBuilder(
    column: $table.after,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get byDevice => $composableBuilder(
    column: $table.byDevice,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChangeLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChangeLogTable> {
  $$ChangeLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get tbl =>
      $composableBuilder(column: $table.tbl, builder: (column) => column);

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get before =>
      $composableBuilder(column: $table.before, builder: (column) => column);

  GeneratedColumn<String> get after =>
      $composableBuilder(column: $table.after, builder: (column) => column);

  GeneratedColumn<String> get byDevice =>
      $composableBuilder(column: $table.byDevice, builder: (column) => column);
}

class $$ChangeLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChangeLogTable,
          ChangeLogData,
          $$ChangeLogTableFilterComposer,
          $$ChangeLogTableOrderingComposer,
          $$ChangeLogTableAnnotationComposer,
          $$ChangeLogTableCreateCompanionBuilder,
          $$ChangeLogTableUpdateCompanionBuilder,
          (
            ChangeLogData,
            BaseReferences<_$AppDatabase, $ChangeLogTable, ChangeLogData>,
          ),
          ChangeLogData,
          PrefetchHooks Function()
        > {
  $$ChangeLogTableTableManager(_$AppDatabase db, $ChangeLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChangeLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChangeLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChangeLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> tbl = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String?> before = const Value.absent(),
                Value<String?> after = const Value.absent(),
                Value<String> byDevice = const Value.absent(),
              }) => ChangeLogCompanion(
                id: id,
                at: at,
                tbl: tbl,
                rowId: rowId,
                action: action,
                before: before,
                after: after,
                byDevice: byDevice,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int at,
                required String tbl,
                required String rowId,
                required String action,
                Value<String?> before = const Value.absent(),
                Value<String?> after = const Value.absent(),
                required String byDevice,
              }) => ChangeLogCompanion.insert(
                id: id,
                at: at,
                tbl: tbl,
                rowId: rowId,
                action: action,
                before: before,
                after: after,
                byDevice: byDevice,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChangeLogTable, ChangeLogData>(table),
                  BaseReferences<_$AppDatabase, $ChangeLogTable, ChangeLogData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChangeLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChangeLogTable,
      ChangeLogData,
      $$ChangeLogTableFilterComposer,
      $$ChangeLogTableOrderingComposer,
      $$ChangeLogTableAnnotationComposer,
      $$ChangeLogTableCreateCompanionBuilder,
      $$ChangeLogTableUpdateCompanionBuilder,
      (
        ChangeLogData,
        BaseReferences<_$AppDatabase, $ChangeLogTable, ChangeLogData>,
      ),
      ChangeLogData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$ChoicesTableTableManager get choices =>
      $$ChoicesTableTableManager(_db, _db.choices);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$LocalMetaTableTableManager get localMeta =>
      $$LocalMetaTableTableManager(_db, _db.localMeta);
  $$HorsesTableTableManager get horses =>
      $$HorsesTableTableManager(_db, _db.horses);
  $$HorsePhotosTableTableManager get horsePhotos =>
      $$HorsePhotosTableTableManager(_db, _db.horsePhotos);
  $$HorseHealthTableTableManager get horseHealth =>
      $$HorseHealthTableTableManager(_db, _db.horseHealth);
  $$HorseWeightsTableTableManager get horseWeights =>
      $$HorseWeightsTableTableManager(_db, _db.horseWeights);
  $$RidesTableTableManager get rides =>
      $$RidesTableTableManager(_db, _db.rides);
  $$RideDetailsTableTableManager get rideDetails =>
      $$RideDetailsTableTableManager(_db, _db.rideDetails);
  $$HorseDaysTableTableManager get horseDays =>
      $$HorseDaysTableTableManager(_db, _db.horseDays);
  $$CalendarDaysTableTableManager get calendarDays =>
      $$CalendarDaysTableTableManager(_db, _db.calendarDays);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$BookingsTableTableManager get bookings =>
      $$BookingsTableTableManager(_db, _db.bookings);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db, _db.vehicles);
  $$CarItemsTableTableManager get carItems =>
      $$CarItemsTableTableManager(_db, _db.carItems);
  $$MedBillsTableTableManager get medBills =>
      $$MedBillsTableTableManager(_db, _db.medBills);
  $$WorkDaysTableTableManager get workDays =>
      $$WorkDaysTableTableManager(_db, _db.workDays);
  $$SportRunsTableTableManager get sportRuns =>
      $$SportRunsTableTableManager(_db, _db.sportRuns);
  $$SportSetsTableTableManager get sportSets =>
      $$SportSetsTableTableManager(_db, _db.sportSets);
  $$SportOtherTableTableManager get sportOther =>
      $$SportOtherTableTableManager(_db, _db.sportOther);
  $$SportMetricsTableTableManager get sportMetrics =>
      $$SportMetricsTableTableManager(_db, _db.sportMetrics);
  $$AppointmentsTableTableManager get appointments =>
      $$AppointmentsTableTableManager(_db, _db.appointments);
  $$CalCategoriesTableTableManager get calCategories =>
      $$CalCategoriesTableTableManager(_db, _db.calCategories);
  $$ConflictsTableTableManager get conflicts =>
      $$ConflictsTableTableManager(_db, _db.conflicts);
  $$ChangeLogTableTableManager get changeLog =>
      $$ChangeLogTableTableManager(_db, _db.changeLog);
}
