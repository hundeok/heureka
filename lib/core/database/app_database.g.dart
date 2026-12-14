// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SavedAtomsTable extends SavedAtoms
    with TableInfo<$SavedAtomsTable, SavedAtom> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedAtomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rarityMeta = const VerificationMeta('rarity');
  @override
  late final GeneratedColumn<String> rarity = GeneratedColumn<String>(
    'rarity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, label, summary, category, rarity];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_atoms';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedAtom> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('rarity')) {
      context.handle(
        _rarityMeta,
        rarity.isAcceptableOrUnknown(data['rarity']!, _rarityMeta),
      );
    } else if (isInserting) {
      context.missing(_rarityMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedAtom map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedAtom(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      rarity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rarity'],
      )!,
    );
  }

  @override
  $SavedAtomsTable createAlias(String alias) {
    return $SavedAtomsTable(attachedDatabase, alias);
  }
}

class SavedAtom extends DataClass implements Insertable<SavedAtom> {
  final String id;
  final String label;
  final String summary;
  final String category;
  final String rarity;
  const SavedAtom({
    required this.id,
    required this.label,
    required this.summary,
    required this.category,
    required this.rarity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['label'] = Variable<String>(label);
    map['summary'] = Variable<String>(summary);
    map['category'] = Variable<String>(category);
    map['rarity'] = Variable<String>(rarity);
    return map;
  }

  SavedAtomsCompanion toCompanion(bool nullToAbsent) {
    return SavedAtomsCompanion(
      id: Value(id),
      label: Value(label),
      summary: Value(summary),
      category: Value(category),
      rarity: Value(rarity),
    );
  }

  factory SavedAtom.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedAtom(
      id: serializer.fromJson<String>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      summary: serializer.fromJson<String>(json['summary']),
      category: serializer.fromJson<String>(json['category']),
      rarity: serializer.fromJson<String>(json['rarity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'label': serializer.toJson<String>(label),
      'summary': serializer.toJson<String>(summary),
      'category': serializer.toJson<String>(category),
      'rarity': serializer.toJson<String>(rarity),
    };
  }

  SavedAtom copyWith({
    String? id,
    String? label,
    String? summary,
    String? category,
    String? rarity,
  }) => SavedAtom(
    id: id ?? this.id,
    label: label ?? this.label,
    summary: summary ?? this.summary,
    category: category ?? this.category,
    rarity: rarity ?? this.rarity,
  );
  SavedAtom copyWithCompanion(SavedAtomsCompanion data) {
    return SavedAtom(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      summary: data.summary.present ? data.summary.value : this.summary,
      category: data.category.present ? data.category.value : this.category,
      rarity: data.rarity.present ? data.rarity.value : this.rarity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedAtom(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('summary: $summary, ')
          ..write('category: $category, ')
          ..write('rarity: $rarity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, label, summary, category, rarity);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedAtom &&
          other.id == this.id &&
          other.label == this.label &&
          other.summary == this.summary &&
          other.category == this.category &&
          other.rarity == this.rarity);
}

class SavedAtomsCompanion extends UpdateCompanion<SavedAtom> {
  final Value<String> id;
  final Value<String> label;
  final Value<String> summary;
  final Value<String> category;
  final Value<String> rarity;
  final Value<int> rowid;
  const SavedAtomsCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.summary = const Value.absent(),
    this.category = const Value.absent(),
    this.rarity = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedAtomsCompanion.insert({
    required String id,
    required String label,
    required String summary,
    required String category,
    required String rarity,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       label = Value(label),
       summary = Value(summary),
       category = Value(category),
       rarity = Value(rarity);
  static Insertable<SavedAtom> custom({
    Expression<String>? id,
    Expression<String>? label,
    Expression<String>? summary,
    Expression<String>? category,
    Expression<String>? rarity,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (summary != null) 'summary': summary,
      if (category != null) 'category': category,
      if (rarity != null) 'rarity': rarity,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedAtomsCompanion copyWith({
    Value<String>? id,
    Value<String>? label,
    Value<String>? summary,
    Value<String>? category,
    Value<String>? rarity,
    Value<int>? rowid,
  }) {
    return SavedAtomsCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      summary: summary ?? this.summary,
      category: category ?? this.category,
      rarity: rarity ?? this.rarity,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (rarity.present) {
      map['rarity'] = Variable<String>(rarity.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedAtomsCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('summary: $summary, ')
          ..write('category: $category, ')
          ..write('rarity: $rarity, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedDiscoveriesTable extends SavedDiscoveries
    with TableInfo<$SavedDiscoveriesTable, SavedDiscovery> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedDiscoveriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atomIdsJsonMeta = const VerificationMeta(
    'atomIdsJson',
  );
  @override
  late final GeneratedColumn<String> atomIdsJson = GeneratedColumn<String>(
    'atom_ids_json',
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
  static const VerificationMeta _pitchMeta = const VerificationMeta('pitch');
  @override
  late final GeneratedColumn<String> pitch = GeneratedColumn<String>(
    'pitch',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _whyItWorksMeta = const VerificationMeta(
    'whyItWorks',
  );
  @override
  late final GeneratedColumn<String> whyItWorks = GeneratedColumn<String>(
    'why_it_works',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _possibleFormsJsonMeta = const VerificationMeta(
    'possibleFormsJson',
  );
  @override
  late final GeneratedColumn<String> possibleFormsJson =
      GeneratedColumn<String>(
        'possible_forms_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _noveltyScoreMeta = const VerificationMeta(
    'noveltyScore',
  );
  @override
  late final GeneratedColumn<double> noveltyScore = GeneratedColumn<double>(
    'novelty_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feasibilityScoreMeta = const VerificationMeta(
    'feasibilityScore',
  );
  @override
  late final GeneratedColumn<double> feasibilityScore = GeneratedColumn<double>(
    'feasibility_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _originTypeMeta = const VerificationMeta(
    'originType',
  );
  @override
  late final GeneratedColumn<String> originType = GeneratedColumn<String>(
    'origin_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('curated'),
  );
  static const VerificationMeta _sourcePackIdMeta = const VerificationMeta(
    'sourcePackId',
  );
  @override
  late final GeneratedColumn<String> sourcePackId = GeneratedColumn<String>(
    'source_pack_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mutationsJsonMeta = const VerificationMeta(
    'mutationsJson',
  );
  @override
  late final GeneratedColumn<String> mutationsJson = GeneratedColumn<String>(
    'mutations_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atomIdsJson,
    title,
    pitch,
    whyItWorks,
    tagsJson,
    possibleFormsJson,
    noveltyScore,
    feasibilityScore,
    createdAt,
    originType,
    sourcePackId,
    mutationsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_discoveries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedDiscovery> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atom_ids_json')) {
      context.handle(
        _atomIdsJsonMeta,
        atomIdsJson.isAcceptableOrUnknown(
          data['atom_ids_json']!,
          _atomIdsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atomIdsJsonMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('pitch')) {
      context.handle(
        _pitchMeta,
        pitch.isAcceptableOrUnknown(data['pitch']!, _pitchMeta),
      );
    } else if (isInserting) {
      context.missing(_pitchMeta);
    }
    if (data.containsKey('why_it_works')) {
      context.handle(
        _whyItWorksMeta,
        whyItWorks.isAcceptableOrUnknown(
          data['why_it_works']!,
          _whyItWorksMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_whyItWorksMeta);
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_tagsJsonMeta);
    }
    if (data.containsKey('possible_forms_json')) {
      context.handle(
        _possibleFormsJsonMeta,
        possibleFormsJson.isAcceptableOrUnknown(
          data['possible_forms_json']!,
          _possibleFormsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_possibleFormsJsonMeta);
    }
    if (data.containsKey('novelty_score')) {
      context.handle(
        _noveltyScoreMeta,
        noveltyScore.isAcceptableOrUnknown(
          data['novelty_score']!,
          _noveltyScoreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_noveltyScoreMeta);
    }
    if (data.containsKey('feasibility_score')) {
      context.handle(
        _feasibilityScoreMeta,
        feasibilityScore.isAcceptableOrUnknown(
          data['feasibility_score']!,
          _feasibilityScoreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_feasibilityScoreMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('origin_type')) {
      context.handle(
        _originTypeMeta,
        originType.isAcceptableOrUnknown(data['origin_type']!, _originTypeMeta),
      );
    }
    if (data.containsKey('source_pack_id')) {
      context.handle(
        _sourcePackIdMeta,
        sourcePackId.isAcceptableOrUnknown(
          data['source_pack_id']!,
          _sourcePackIdMeta,
        ),
      );
    }
    if (data.containsKey('mutations_json')) {
      context.handle(
        _mutationsJsonMeta,
        mutationsJson.isAcceptableOrUnknown(
          data['mutations_json']!,
          _mutationsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedDiscovery map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedDiscovery(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atomIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}atom_ids_json'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      pitch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pitch'],
      )!,
      whyItWorks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}why_it_works'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      possibleFormsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}possible_forms_json'],
      )!,
      noveltyScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}novelty_score'],
      )!,
      feasibilityScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}feasibility_score'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      originType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_type'],
      )!,
      sourcePackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_pack_id'],
      ),
      mutationsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutations_json'],
      )!,
    );
  }

  @override
  $SavedDiscoveriesTable createAlias(String alias) {
    return $SavedDiscoveriesTable(attachedDatabase, alias);
  }
}

class SavedDiscovery extends DataClass implements Insertable<SavedDiscovery> {
  final String id;
  final String atomIdsJson;
  final String title;
  final String pitch;
  final String whyItWorks;
  final String tagsJson;
  final String possibleFormsJson;
  final double noveltyScore;
  final double feasibilityScore;
  final DateTime createdAt;
  final String originType;
  final String? sourcePackId;
  final String mutationsJson;
  const SavedDiscovery({
    required this.id,
    required this.atomIdsJson,
    required this.title,
    required this.pitch,
    required this.whyItWorks,
    required this.tagsJson,
    required this.possibleFormsJson,
    required this.noveltyScore,
    required this.feasibilityScore,
    required this.createdAt,
    required this.originType,
    this.sourcePackId,
    required this.mutationsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['atom_ids_json'] = Variable<String>(atomIdsJson);
    map['title'] = Variable<String>(title);
    map['pitch'] = Variable<String>(pitch);
    map['why_it_works'] = Variable<String>(whyItWorks);
    map['tags_json'] = Variable<String>(tagsJson);
    map['possible_forms_json'] = Variable<String>(possibleFormsJson);
    map['novelty_score'] = Variable<double>(noveltyScore);
    map['feasibility_score'] = Variable<double>(feasibilityScore);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['origin_type'] = Variable<String>(originType);
    if (!nullToAbsent || sourcePackId != null) {
      map['source_pack_id'] = Variable<String>(sourcePackId);
    }
    map['mutations_json'] = Variable<String>(mutationsJson);
    return map;
  }

  SavedDiscoveriesCompanion toCompanion(bool nullToAbsent) {
    return SavedDiscoveriesCompanion(
      id: Value(id),
      atomIdsJson: Value(atomIdsJson),
      title: Value(title),
      pitch: Value(pitch),
      whyItWorks: Value(whyItWorks),
      tagsJson: Value(tagsJson),
      possibleFormsJson: Value(possibleFormsJson),
      noveltyScore: Value(noveltyScore),
      feasibilityScore: Value(feasibilityScore),
      createdAt: Value(createdAt),
      originType: Value(originType),
      sourcePackId: sourcePackId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePackId),
      mutationsJson: Value(mutationsJson),
    );
  }

  factory SavedDiscovery.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedDiscovery(
      id: serializer.fromJson<String>(json['id']),
      atomIdsJson: serializer.fromJson<String>(json['atomIdsJson']),
      title: serializer.fromJson<String>(json['title']),
      pitch: serializer.fromJson<String>(json['pitch']),
      whyItWorks: serializer.fromJson<String>(json['whyItWorks']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      possibleFormsJson: serializer.fromJson<String>(json['possibleFormsJson']),
      noveltyScore: serializer.fromJson<double>(json['noveltyScore']),
      feasibilityScore: serializer.fromJson<double>(json['feasibilityScore']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      originType: serializer.fromJson<String>(json['originType']),
      sourcePackId: serializer.fromJson<String?>(json['sourcePackId']),
      mutationsJson: serializer.fromJson<String>(json['mutationsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atomIdsJson': serializer.toJson<String>(atomIdsJson),
      'title': serializer.toJson<String>(title),
      'pitch': serializer.toJson<String>(pitch),
      'whyItWorks': serializer.toJson<String>(whyItWorks),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'possibleFormsJson': serializer.toJson<String>(possibleFormsJson),
      'noveltyScore': serializer.toJson<double>(noveltyScore),
      'feasibilityScore': serializer.toJson<double>(feasibilityScore),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'originType': serializer.toJson<String>(originType),
      'sourcePackId': serializer.toJson<String?>(sourcePackId),
      'mutationsJson': serializer.toJson<String>(mutationsJson),
    };
  }

  SavedDiscovery copyWith({
    String? id,
    String? atomIdsJson,
    String? title,
    String? pitch,
    String? whyItWorks,
    String? tagsJson,
    String? possibleFormsJson,
    double? noveltyScore,
    double? feasibilityScore,
    DateTime? createdAt,
    String? originType,
    Value<String?> sourcePackId = const Value.absent(),
    String? mutationsJson,
  }) => SavedDiscovery(
    id: id ?? this.id,
    atomIdsJson: atomIdsJson ?? this.atomIdsJson,
    title: title ?? this.title,
    pitch: pitch ?? this.pitch,
    whyItWorks: whyItWorks ?? this.whyItWorks,
    tagsJson: tagsJson ?? this.tagsJson,
    possibleFormsJson: possibleFormsJson ?? this.possibleFormsJson,
    noveltyScore: noveltyScore ?? this.noveltyScore,
    feasibilityScore: feasibilityScore ?? this.feasibilityScore,
    createdAt: createdAt ?? this.createdAt,
    originType: originType ?? this.originType,
    sourcePackId: sourcePackId.present ? sourcePackId.value : this.sourcePackId,
    mutationsJson: mutationsJson ?? this.mutationsJson,
  );
  SavedDiscovery copyWithCompanion(SavedDiscoveriesCompanion data) {
    return SavedDiscovery(
      id: data.id.present ? data.id.value : this.id,
      atomIdsJson: data.atomIdsJson.present
          ? data.atomIdsJson.value
          : this.atomIdsJson,
      title: data.title.present ? data.title.value : this.title,
      pitch: data.pitch.present ? data.pitch.value : this.pitch,
      whyItWorks: data.whyItWorks.present
          ? data.whyItWorks.value
          : this.whyItWorks,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      possibleFormsJson: data.possibleFormsJson.present
          ? data.possibleFormsJson.value
          : this.possibleFormsJson,
      noveltyScore: data.noveltyScore.present
          ? data.noveltyScore.value
          : this.noveltyScore,
      feasibilityScore: data.feasibilityScore.present
          ? data.feasibilityScore.value
          : this.feasibilityScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      originType: data.originType.present
          ? data.originType.value
          : this.originType,
      sourcePackId: data.sourcePackId.present
          ? data.sourcePackId.value
          : this.sourcePackId,
      mutationsJson: data.mutationsJson.present
          ? data.mutationsJson.value
          : this.mutationsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedDiscovery(')
          ..write('id: $id, ')
          ..write('atomIdsJson: $atomIdsJson, ')
          ..write('title: $title, ')
          ..write('pitch: $pitch, ')
          ..write('whyItWorks: $whyItWorks, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('possibleFormsJson: $possibleFormsJson, ')
          ..write('noveltyScore: $noveltyScore, ')
          ..write('feasibilityScore: $feasibilityScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('originType: $originType, ')
          ..write('sourcePackId: $sourcePackId, ')
          ..write('mutationsJson: $mutationsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    atomIdsJson,
    title,
    pitch,
    whyItWorks,
    tagsJson,
    possibleFormsJson,
    noveltyScore,
    feasibilityScore,
    createdAt,
    originType,
    sourcePackId,
    mutationsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedDiscovery &&
          other.id == this.id &&
          other.atomIdsJson == this.atomIdsJson &&
          other.title == this.title &&
          other.pitch == this.pitch &&
          other.whyItWorks == this.whyItWorks &&
          other.tagsJson == this.tagsJson &&
          other.possibleFormsJson == this.possibleFormsJson &&
          other.noveltyScore == this.noveltyScore &&
          other.feasibilityScore == this.feasibilityScore &&
          other.createdAt == this.createdAt &&
          other.originType == this.originType &&
          other.sourcePackId == this.sourcePackId &&
          other.mutationsJson == this.mutationsJson);
}

class SavedDiscoveriesCompanion extends UpdateCompanion<SavedDiscovery> {
  final Value<String> id;
  final Value<String> atomIdsJson;
  final Value<String> title;
  final Value<String> pitch;
  final Value<String> whyItWorks;
  final Value<String> tagsJson;
  final Value<String> possibleFormsJson;
  final Value<double> noveltyScore;
  final Value<double> feasibilityScore;
  final Value<DateTime> createdAt;
  final Value<String> originType;
  final Value<String?> sourcePackId;
  final Value<String> mutationsJson;
  final Value<int> rowid;
  const SavedDiscoveriesCompanion({
    this.id = const Value.absent(),
    this.atomIdsJson = const Value.absent(),
    this.title = const Value.absent(),
    this.pitch = const Value.absent(),
    this.whyItWorks = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.possibleFormsJson = const Value.absent(),
    this.noveltyScore = const Value.absent(),
    this.feasibilityScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.originType = const Value.absent(),
    this.sourcePackId = const Value.absent(),
    this.mutationsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedDiscoveriesCompanion.insert({
    required String id,
    required String atomIdsJson,
    required String title,
    required String pitch,
    required String whyItWorks,
    required String tagsJson,
    required String possibleFormsJson,
    required double noveltyScore,
    required double feasibilityScore,
    this.createdAt = const Value.absent(),
    this.originType = const Value.absent(),
    this.sourcePackId = const Value.absent(),
    this.mutationsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       atomIdsJson = Value(atomIdsJson),
       title = Value(title),
       pitch = Value(pitch),
       whyItWorks = Value(whyItWorks),
       tagsJson = Value(tagsJson),
       possibleFormsJson = Value(possibleFormsJson),
       noveltyScore = Value(noveltyScore),
       feasibilityScore = Value(feasibilityScore);
  static Insertable<SavedDiscovery> custom({
    Expression<String>? id,
    Expression<String>? atomIdsJson,
    Expression<String>? title,
    Expression<String>? pitch,
    Expression<String>? whyItWorks,
    Expression<String>? tagsJson,
    Expression<String>? possibleFormsJson,
    Expression<double>? noveltyScore,
    Expression<double>? feasibilityScore,
    Expression<DateTime>? createdAt,
    Expression<String>? originType,
    Expression<String>? sourcePackId,
    Expression<String>? mutationsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atomIdsJson != null) 'atom_ids_json': atomIdsJson,
      if (title != null) 'title': title,
      if (pitch != null) 'pitch': pitch,
      if (whyItWorks != null) 'why_it_works': whyItWorks,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (possibleFormsJson != null) 'possible_forms_json': possibleFormsJson,
      if (noveltyScore != null) 'novelty_score': noveltyScore,
      if (feasibilityScore != null) 'feasibility_score': feasibilityScore,
      if (createdAt != null) 'created_at': createdAt,
      if (originType != null) 'origin_type': originType,
      if (sourcePackId != null) 'source_pack_id': sourcePackId,
      if (mutationsJson != null) 'mutations_json': mutationsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedDiscoveriesCompanion copyWith({
    Value<String>? id,
    Value<String>? atomIdsJson,
    Value<String>? title,
    Value<String>? pitch,
    Value<String>? whyItWorks,
    Value<String>? tagsJson,
    Value<String>? possibleFormsJson,
    Value<double>? noveltyScore,
    Value<double>? feasibilityScore,
    Value<DateTime>? createdAt,
    Value<String>? originType,
    Value<String?>? sourcePackId,
    Value<String>? mutationsJson,
    Value<int>? rowid,
  }) {
    return SavedDiscoveriesCompanion(
      id: id ?? this.id,
      atomIdsJson: atomIdsJson ?? this.atomIdsJson,
      title: title ?? this.title,
      pitch: pitch ?? this.pitch,
      whyItWorks: whyItWorks ?? this.whyItWorks,
      tagsJson: tagsJson ?? this.tagsJson,
      possibleFormsJson: possibleFormsJson ?? this.possibleFormsJson,
      noveltyScore: noveltyScore ?? this.noveltyScore,
      feasibilityScore: feasibilityScore ?? this.feasibilityScore,
      createdAt: createdAt ?? this.createdAt,
      originType: originType ?? this.originType,
      sourcePackId: sourcePackId ?? this.sourcePackId,
      mutationsJson: mutationsJson ?? this.mutationsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atomIdsJson.present) {
      map['atom_ids_json'] = Variable<String>(atomIdsJson.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (pitch.present) {
      map['pitch'] = Variable<String>(pitch.value);
    }
    if (whyItWorks.present) {
      map['why_it_works'] = Variable<String>(whyItWorks.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (possibleFormsJson.present) {
      map['possible_forms_json'] = Variable<String>(possibleFormsJson.value);
    }
    if (noveltyScore.present) {
      map['novelty_score'] = Variable<double>(noveltyScore.value);
    }
    if (feasibilityScore.present) {
      map['feasibility_score'] = Variable<double>(feasibilityScore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (originType.present) {
      map['origin_type'] = Variable<String>(originType.value);
    }
    if (sourcePackId.present) {
      map['source_pack_id'] = Variable<String>(sourcePackId.value);
    }
    if (mutationsJson.present) {
      map['mutations_json'] = Variable<String>(mutationsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedDiscoveriesCompanion(')
          ..write('id: $id, ')
          ..write('atomIdsJson: $atomIdsJson, ')
          ..write('title: $title, ')
          ..write('pitch: $pitch, ')
          ..write('whyItWorks: $whyItWorks, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('possibleFormsJson: $possibleFormsJson, ')
          ..write('noveltyScore: $noveltyScore, ')
          ..write('feasibilityScore: $feasibilityScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('originType: $originType, ')
          ..write('sourcePackId: $sourcePackId, ')
          ..write('mutationsJson: $mutationsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DiscoveryLineagesTable extends DiscoveryLineages
    with TableInfo<$DiscoveryLineagesTable, DiscoveryLineage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiscoveryLineagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _discoveryIdMeta = const VerificationMeta(
    'discoveryId',
  );
  @override
  late final GeneratedColumn<String> discoveryId = GeneratedColumn<String>(
    'discovery_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentDiscoveryIdMeta = const VerificationMeta(
    'parentDiscoveryId',
  );
  @override
  late final GeneratedColumn<String> parentDiscoveryId =
      GeneratedColumn<String>(
        'parent_discovery_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _originTypeMeta = const VerificationMeta(
    'originType',
  );
  @override
  late final GeneratedColumn<String> originType = GeneratedColumn<String>(
    'origin_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mutationAxisMeta = const VerificationMeta(
    'mutationAxis',
  );
  @override
  late final GeneratedColumn<String> mutationAxis = GeneratedColumn<String>(
    'mutation_axis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourcePackIdMeta = const VerificationMeta(
    'sourcePackId',
  );
  @override
  late final GeneratedColumn<String> sourcePackId = GeneratedColumn<String>(
    'source_pack_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _generationMeta = const VerificationMeta(
    'generation',
  );
  @override
  late final GeneratedColumn<int> generation = GeneratedColumn<int>(
    'generation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _ancestorAtomIdsJsonMeta =
      const VerificationMeta('ancestorAtomIdsJson');
  @override
  late final GeneratedColumn<String> ancestorAtomIdsJson =
      GeneratedColumn<String>(
        'ancestor_atom_ids_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    discoveryId,
    parentDiscoveryId,
    originType,
    mutationAxis,
    sourcePackId,
    generation,
    ancestorAtomIdsJson,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'discovery_lineages';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiscoveryLineage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('discovery_id')) {
      context.handle(
        _discoveryIdMeta,
        discoveryId.isAcceptableOrUnknown(
          data['discovery_id']!,
          _discoveryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_discoveryIdMeta);
    }
    if (data.containsKey('parent_discovery_id')) {
      context.handle(
        _parentDiscoveryIdMeta,
        parentDiscoveryId.isAcceptableOrUnknown(
          data['parent_discovery_id']!,
          _parentDiscoveryIdMeta,
        ),
      );
    }
    if (data.containsKey('origin_type')) {
      context.handle(
        _originTypeMeta,
        originType.isAcceptableOrUnknown(data['origin_type']!, _originTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_originTypeMeta);
    }
    if (data.containsKey('mutation_axis')) {
      context.handle(
        _mutationAxisMeta,
        mutationAxis.isAcceptableOrUnknown(
          data['mutation_axis']!,
          _mutationAxisMeta,
        ),
      );
    }
    if (data.containsKey('source_pack_id')) {
      context.handle(
        _sourcePackIdMeta,
        sourcePackId.isAcceptableOrUnknown(
          data['source_pack_id']!,
          _sourcePackIdMeta,
        ),
      );
    }
    if (data.containsKey('generation')) {
      context.handle(
        _generationMeta,
        generation.isAcceptableOrUnknown(data['generation']!, _generationMeta),
      );
    }
    if (data.containsKey('ancestor_atom_ids_json')) {
      context.handle(
        _ancestorAtomIdsJsonMeta,
        ancestorAtomIdsJson.isAcceptableOrUnknown(
          data['ancestor_atom_ids_json']!,
          _ancestorAtomIdsJsonMeta,
        ),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {discoveryId};
  @override
  DiscoveryLineage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiscoveryLineage(
      discoveryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discovery_id'],
      )!,
      parentDiscoveryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_discovery_id'],
      ),
      originType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_type'],
      )!,
      mutationAxis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_axis'],
      ),
      sourcePackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_pack_id'],
      ),
      generation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation'],
      )!,
      ancestorAtomIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ancestor_atom_ids_json'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $DiscoveryLineagesTable createAlias(String alias) {
    return $DiscoveryLineagesTable(attachedDatabase, alias);
  }
}

class DiscoveryLineage extends DataClass
    implements Insertable<DiscoveryLineage> {
  final String discoveryId;
  final String? parentDiscoveryId;
  final String originType;
  final String? mutationAxis;
  final String? sourcePackId;
  final int generation;
  final String ancestorAtomIdsJson;
  final DateTime recordedAt;
  const DiscoveryLineage({
    required this.discoveryId,
    this.parentDiscoveryId,
    required this.originType,
    this.mutationAxis,
    this.sourcePackId,
    required this.generation,
    required this.ancestorAtomIdsJson,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['discovery_id'] = Variable<String>(discoveryId);
    if (!nullToAbsent || parentDiscoveryId != null) {
      map['parent_discovery_id'] = Variable<String>(parentDiscoveryId);
    }
    map['origin_type'] = Variable<String>(originType);
    if (!nullToAbsent || mutationAxis != null) {
      map['mutation_axis'] = Variable<String>(mutationAxis);
    }
    if (!nullToAbsent || sourcePackId != null) {
      map['source_pack_id'] = Variable<String>(sourcePackId);
    }
    map['generation'] = Variable<int>(generation);
    map['ancestor_atom_ids_json'] = Variable<String>(ancestorAtomIdsJson);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  DiscoveryLineagesCompanion toCompanion(bool nullToAbsent) {
    return DiscoveryLineagesCompanion(
      discoveryId: Value(discoveryId),
      parentDiscoveryId: parentDiscoveryId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentDiscoveryId),
      originType: Value(originType),
      mutationAxis: mutationAxis == null && nullToAbsent
          ? const Value.absent()
          : Value(mutationAxis),
      sourcePackId: sourcePackId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourcePackId),
      generation: Value(generation),
      ancestorAtomIdsJson: Value(ancestorAtomIdsJson),
      recordedAt: Value(recordedAt),
    );
  }

  factory DiscoveryLineage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiscoveryLineage(
      discoveryId: serializer.fromJson<String>(json['discoveryId']),
      parentDiscoveryId: serializer.fromJson<String?>(
        json['parentDiscoveryId'],
      ),
      originType: serializer.fromJson<String>(json['originType']),
      mutationAxis: serializer.fromJson<String?>(json['mutationAxis']),
      sourcePackId: serializer.fromJson<String?>(json['sourcePackId']),
      generation: serializer.fromJson<int>(json['generation']),
      ancestorAtomIdsJson: serializer.fromJson<String>(
        json['ancestorAtomIdsJson'],
      ),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'discoveryId': serializer.toJson<String>(discoveryId),
      'parentDiscoveryId': serializer.toJson<String?>(parentDiscoveryId),
      'originType': serializer.toJson<String>(originType),
      'mutationAxis': serializer.toJson<String?>(mutationAxis),
      'sourcePackId': serializer.toJson<String?>(sourcePackId),
      'generation': serializer.toJson<int>(generation),
      'ancestorAtomIdsJson': serializer.toJson<String>(ancestorAtomIdsJson),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  DiscoveryLineage copyWith({
    String? discoveryId,
    Value<String?> parentDiscoveryId = const Value.absent(),
    String? originType,
    Value<String?> mutationAxis = const Value.absent(),
    Value<String?> sourcePackId = const Value.absent(),
    int? generation,
    String? ancestorAtomIdsJson,
    DateTime? recordedAt,
  }) => DiscoveryLineage(
    discoveryId: discoveryId ?? this.discoveryId,
    parentDiscoveryId: parentDiscoveryId.present
        ? parentDiscoveryId.value
        : this.parentDiscoveryId,
    originType: originType ?? this.originType,
    mutationAxis: mutationAxis.present ? mutationAxis.value : this.mutationAxis,
    sourcePackId: sourcePackId.present ? sourcePackId.value : this.sourcePackId,
    generation: generation ?? this.generation,
    ancestorAtomIdsJson: ancestorAtomIdsJson ?? this.ancestorAtomIdsJson,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  DiscoveryLineage copyWithCompanion(DiscoveryLineagesCompanion data) {
    return DiscoveryLineage(
      discoveryId: data.discoveryId.present
          ? data.discoveryId.value
          : this.discoveryId,
      parentDiscoveryId: data.parentDiscoveryId.present
          ? data.parentDiscoveryId.value
          : this.parentDiscoveryId,
      originType: data.originType.present
          ? data.originType.value
          : this.originType,
      mutationAxis: data.mutationAxis.present
          ? data.mutationAxis.value
          : this.mutationAxis,
      sourcePackId: data.sourcePackId.present
          ? data.sourcePackId.value
          : this.sourcePackId,
      generation: data.generation.present
          ? data.generation.value
          : this.generation,
      ancestorAtomIdsJson: data.ancestorAtomIdsJson.present
          ? data.ancestorAtomIdsJson.value
          : this.ancestorAtomIdsJson,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiscoveryLineage(')
          ..write('discoveryId: $discoveryId, ')
          ..write('parentDiscoveryId: $parentDiscoveryId, ')
          ..write('originType: $originType, ')
          ..write('mutationAxis: $mutationAxis, ')
          ..write('sourcePackId: $sourcePackId, ')
          ..write('generation: $generation, ')
          ..write('ancestorAtomIdsJson: $ancestorAtomIdsJson, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    discoveryId,
    parentDiscoveryId,
    originType,
    mutationAxis,
    sourcePackId,
    generation,
    ancestorAtomIdsJson,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiscoveryLineage &&
          other.discoveryId == this.discoveryId &&
          other.parentDiscoveryId == this.parentDiscoveryId &&
          other.originType == this.originType &&
          other.mutationAxis == this.mutationAxis &&
          other.sourcePackId == this.sourcePackId &&
          other.generation == this.generation &&
          other.ancestorAtomIdsJson == this.ancestorAtomIdsJson &&
          other.recordedAt == this.recordedAt);
}

class DiscoveryLineagesCompanion extends UpdateCompanion<DiscoveryLineage> {
  final Value<String> discoveryId;
  final Value<String?> parentDiscoveryId;
  final Value<String> originType;
  final Value<String?> mutationAxis;
  final Value<String?> sourcePackId;
  final Value<int> generation;
  final Value<String> ancestorAtomIdsJson;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const DiscoveryLineagesCompanion({
    this.discoveryId = const Value.absent(),
    this.parentDiscoveryId = const Value.absent(),
    this.originType = const Value.absent(),
    this.mutationAxis = const Value.absent(),
    this.sourcePackId = const Value.absent(),
    this.generation = const Value.absent(),
    this.ancestorAtomIdsJson = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DiscoveryLineagesCompanion.insert({
    required String discoveryId,
    this.parentDiscoveryId = const Value.absent(),
    required String originType,
    this.mutationAxis = const Value.absent(),
    this.sourcePackId = const Value.absent(),
    this.generation = const Value.absent(),
    this.ancestorAtomIdsJson = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : discoveryId = Value(discoveryId),
       originType = Value(originType);
  static Insertable<DiscoveryLineage> custom({
    Expression<String>? discoveryId,
    Expression<String>? parentDiscoveryId,
    Expression<String>? originType,
    Expression<String>? mutationAxis,
    Expression<String>? sourcePackId,
    Expression<int>? generation,
    Expression<String>? ancestorAtomIdsJson,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (discoveryId != null) 'discovery_id': discoveryId,
      if (parentDiscoveryId != null) 'parent_discovery_id': parentDiscoveryId,
      if (originType != null) 'origin_type': originType,
      if (mutationAxis != null) 'mutation_axis': mutationAxis,
      if (sourcePackId != null) 'source_pack_id': sourcePackId,
      if (generation != null) 'generation': generation,
      if (ancestorAtomIdsJson != null)
        'ancestor_atom_ids_json': ancestorAtomIdsJson,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DiscoveryLineagesCompanion copyWith({
    Value<String>? discoveryId,
    Value<String?>? parentDiscoveryId,
    Value<String>? originType,
    Value<String?>? mutationAxis,
    Value<String?>? sourcePackId,
    Value<int>? generation,
    Value<String>? ancestorAtomIdsJson,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return DiscoveryLineagesCompanion(
      discoveryId: discoveryId ?? this.discoveryId,
      parentDiscoveryId: parentDiscoveryId ?? this.parentDiscoveryId,
      originType: originType ?? this.originType,
      mutationAxis: mutationAxis ?? this.mutationAxis,
      sourcePackId: sourcePackId ?? this.sourcePackId,
      generation: generation ?? this.generation,
      ancestorAtomIdsJson: ancestorAtomIdsJson ?? this.ancestorAtomIdsJson,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (discoveryId.present) {
      map['discovery_id'] = Variable<String>(discoveryId.value);
    }
    if (parentDiscoveryId.present) {
      map['parent_discovery_id'] = Variable<String>(parentDiscoveryId.value);
    }
    if (originType.present) {
      map['origin_type'] = Variable<String>(originType.value);
    }
    if (mutationAxis.present) {
      map['mutation_axis'] = Variable<String>(mutationAxis.value);
    }
    if (sourcePackId.present) {
      map['source_pack_id'] = Variable<String>(sourcePackId.value);
    }
    if (generation.present) {
      map['generation'] = Variable<int>(generation.value);
    }
    if (ancestorAtomIdsJson.present) {
      map['ancestor_atom_ids_json'] = Variable<String>(
        ancestorAtomIdsJson.value,
      );
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiscoveryLineagesCompanion(')
          ..write('discoveryId: $discoveryId, ')
          ..write('parentDiscoveryId: $parentDiscoveryId, ')
          ..write('originType: $originType, ')
          ..write('mutationAxis: $mutationAxis, ')
          ..write('sourcePackId: $sourcePackId, ')
          ..write('generation: $generation, ')
          ..write('ancestorAtomIdsJson: $ancestorAtomIdsJson, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppPreferencesTable extends AppPreferences
    with TableInfo<$AppPreferencesTable, AppPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppPreferencesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppPreference> instance, {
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppPreference(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppPreferencesTable createAlias(String alias) {
    return $AppPreferencesTable(attachedDatabase, alias);
  }
}

class AppPreference extends DataClass implements Insertable<AppPreference> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const AppPreference({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppPreferencesCompanion toCompanion(bool nullToAbsent) {
    return AppPreferencesCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppPreference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppPreference copyWith({String? key, String? value, DateTime? updatedAt}) =>
      AppPreference(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppPreference copyWithCompanion(AppPreferencesCompanion data) {
    return AppPreference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppPreference(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppPreference &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppPreferencesCompanion extends UpdateCompanion<AppPreference> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppPreferencesCompanion.insert({
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppPreference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedRemotePacksTable extends CachedRemotePacks
    with TableInfo<$CachedRemotePacksTable, CachedRemotePack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedRemotePacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checksumSha256Meta = const VerificationMeta(
    'checksumSha256',
  );
  @override
  late final GeneratedColumn<String> checksumSha256 = GeneratedColumn<String>(
    'checksum_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetBasePackIdMeta = const VerificationMeta(
    'targetBasePackId',
  );
  @override
  late final GeneratedColumn<String> targetBasePackId = GeneratedColumn<String>(
    'target_base_pack_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    version,
    etag,
    checksumSha256,
    targetBasePackId,
    payloadJson,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_remote_packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedRemotePack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('checksum_sha256')) {
      context.handle(
        _checksumSha256Meta,
        checksumSha256.isAcceptableOrUnknown(
          data['checksum_sha256']!,
          _checksumSha256Meta,
        ),
      );
    }
    if (data.containsKey('target_base_pack_id')) {
      context.handle(
        _targetBasePackIdMeta,
        targetBasePackId.isAcceptableOrUnknown(
          data['target_base_pack_id']!,
          _targetBasePackIdMeta,
        ),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedRemotePack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedRemotePack(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      checksumSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum_sha256'],
      ),
      targetBasePackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_base_pack_id'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $CachedRemotePacksTable createAlias(String alias) {
    return $CachedRemotePacksTable(attachedDatabase, alias);
  }
}

class CachedRemotePack extends DataClass
    implements Insertable<CachedRemotePack> {
  final String id;
  final String kind;
  final String version;
  final String? etag;
  final String? checksumSha256;
  final String? targetBasePackId;
  final String payloadJson;
  final DateTime syncedAt;
  const CachedRemotePack({
    required this.id,
    required this.kind,
    required this.version,
    this.etag,
    this.checksumSha256,
    this.targetBasePackId,
    required this.payloadJson,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['version'] = Variable<String>(version);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || checksumSha256 != null) {
      map['checksum_sha256'] = Variable<String>(checksumSha256);
    }
    if (!nullToAbsent || targetBasePackId != null) {
      map['target_base_pack_id'] = Variable<String>(targetBasePackId);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['synced_at'] = Variable<DateTime>(syncedAt);
    return map;
  }

  CachedRemotePacksCompanion toCompanion(bool nullToAbsent) {
    return CachedRemotePacksCompanion(
      id: Value(id),
      kind: Value(kind),
      version: Value(version),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      checksumSha256: checksumSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(checksumSha256),
      targetBasePackId: targetBasePackId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetBasePackId),
      payloadJson: Value(payloadJson),
      syncedAt: Value(syncedAt),
    );
  }

  factory CachedRemotePack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedRemotePack(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      version: serializer.fromJson<String>(json['version']),
      etag: serializer.fromJson<String?>(json['etag']),
      checksumSha256: serializer.fromJson<String?>(json['checksumSha256']),
      targetBasePackId: serializer.fromJson<String?>(json['targetBasePackId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      syncedAt: serializer.fromJson<DateTime>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'version': serializer.toJson<String>(version),
      'etag': serializer.toJson<String?>(etag),
      'checksumSha256': serializer.toJson<String?>(checksumSha256),
      'targetBasePackId': serializer.toJson<String?>(targetBasePackId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'syncedAt': serializer.toJson<DateTime>(syncedAt),
    };
  }

  CachedRemotePack copyWith({
    String? id,
    String? kind,
    String? version,
    Value<String?> etag = const Value.absent(),
    Value<String?> checksumSha256 = const Value.absent(),
    Value<String?> targetBasePackId = const Value.absent(),
    String? payloadJson,
    DateTime? syncedAt,
  }) => CachedRemotePack(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    version: version ?? this.version,
    etag: etag.present ? etag.value : this.etag,
    checksumSha256: checksumSha256.present
        ? checksumSha256.value
        : this.checksumSha256,
    targetBasePackId: targetBasePackId.present
        ? targetBasePackId.value
        : this.targetBasePackId,
    payloadJson: payloadJson ?? this.payloadJson,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  CachedRemotePack copyWithCompanion(CachedRemotePacksCompanion data) {
    return CachedRemotePack(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      version: data.version.present ? data.version.value : this.version,
      etag: data.etag.present ? data.etag.value : this.etag,
      checksumSha256: data.checksumSha256.present
          ? data.checksumSha256.value
          : this.checksumSha256,
      targetBasePackId: data.targetBasePackId.present
          ? data.targetBasePackId.value
          : this.targetBasePackId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedRemotePack(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('version: $version, ')
          ..write('etag: $etag, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('targetBasePackId: $targetBasePackId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    version,
    etag,
    checksumSha256,
    targetBasePackId,
    payloadJson,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedRemotePack &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.version == this.version &&
          other.etag == this.etag &&
          other.checksumSha256 == this.checksumSha256 &&
          other.targetBasePackId == this.targetBasePackId &&
          other.payloadJson == this.payloadJson &&
          other.syncedAt == this.syncedAt);
}

class CachedRemotePacksCompanion extends UpdateCompanion<CachedRemotePack> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> version;
  final Value<String?> etag;
  final Value<String?> checksumSha256;
  final Value<String?> targetBasePackId;
  final Value<String> payloadJson;
  final Value<DateTime> syncedAt;
  final Value<int> rowid;
  const CachedRemotePacksCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.version = const Value.absent(),
    this.etag = const Value.absent(),
    this.checksumSha256 = const Value.absent(),
    this.targetBasePackId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedRemotePacksCompanion.insert({
    required String id,
    required String kind,
    required String version,
    this.etag = const Value.absent(),
    this.checksumSha256 = const Value.absent(),
    this.targetBasePackId = const Value.absent(),
    required String payloadJson,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       version = Value(version),
       payloadJson = Value(payloadJson);
  static Insertable<CachedRemotePack> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? version,
    Expression<String>? etag,
    Expression<String>? checksumSha256,
    Expression<String>? targetBasePackId,
    Expression<String>? payloadJson,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (version != null) 'version': version,
      if (etag != null) 'etag': etag,
      if (checksumSha256 != null) 'checksum_sha256': checksumSha256,
      if (targetBasePackId != null) 'target_base_pack_id': targetBasePackId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedRemotePacksCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? version,
    Value<String?>? etag,
    Value<String?>? checksumSha256,
    Value<String?>? targetBasePackId,
    Value<String>? payloadJson,
    Value<DateTime>? syncedAt,
    Value<int>? rowid,
  }) {
    return CachedRemotePacksCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      version: version ?? this.version,
      etag: etag ?? this.etag,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      targetBasePackId: targetBasePackId ?? this.targetBasePackId,
      payloadJson: payloadJson ?? this.payloadJson,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (checksumSha256.present) {
      map['checksum_sha256'] = Variable<String>(checksumSha256.value);
    }
    if (targetBasePackId.present) {
      map['target_base_pack_id'] = Variable<String>(targetBasePackId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedRemotePacksCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('version: $version, ')
          ..write('etag: $etag, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('targetBasePackId: $targetBasePackId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _endpointMeta = const VerificationMeta(
    'endpoint',
  );
  @override
  late final GeneratedColumn<String> endpoint = GeneratedColumn<String>(
    'endpoint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manifestJsonMeta = const VerificationMeta(
    'manifestJson',
  );
  @override
  late final GeneratedColumn<String> manifestJson = GeneratedColumn<String>(
    'manifest_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    endpoint,
    etag,
    manifestJson,
    lastSyncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('endpoint')) {
      context.handle(
        _endpointMeta,
        endpoint.isAcceptableOrUnknown(data['endpoint']!, _endpointMeta),
      );
    } else if (isInserting) {
      context.missing(_endpointMeta);
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('manifest_json')) {
      context.handle(
        _manifestJsonMeta,
        manifestJson.isAcceptableOrUnknown(
          data['manifest_json']!,
          _manifestJsonMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {endpoint};
  @override
  SyncState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncState(
      endpoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endpoint'],
      )!,
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      ),
      manifestJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manifest_json'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      )!,
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncState extends DataClass implements Insertable<SyncState> {
  final String endpoint;
  final String? etag;
  final String? manifestJson;
  final DateTime lastSyncedAt;
  const SyncState({
    required this.endpoint,
    this.etag,
    this.manifestJson,
    required this.lastSyncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['endpoint'] = Variable<String>(endpoint);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    if (!nullToAbsent || manifestJson != null) {
      map['manifest_json'] = Variable<String>(manifestJson);
    }
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      endpoint: Value(endpoint),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      manifestJson: manifestJson == null && nullToAbsent
          ? const Value.absent()
          : Value(manifestJson),
      lastSyncedAt: Value(lastSyncedAt),
    );
  }

  factory SyncState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncState(
      endpoint: serializer.fromJson<String>(json['endpoint']),
      etag: serializer.fromJson<String?>(json['etag']),
      manifestJson: serializer.fromJson<String?>(json['manifestJson']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'endpoint': serializer.toJson<String>(endpoint),
      'etag': serializer.toJson<String?>(etag),
      'manifestJson': serializer.toJson<String?>(manifestJson),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
    };
  }

  SyncState copyWith({
    String? endpoint,
    Value<String?> etag = const Value.absent(),
    Value<String?> manifestJson = const Value.absent(),
    DateTime? lastSyncedAt,
  }) => SyncState(
    endpoint: endpoint ?? this.endpoint,
    etag: etag.present ? etag.value : this.etag,
    manifestJson: manifestJson.present ? manifestJson.value : this.manifestJson,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
  );
  SyncState copyWithCompanion(SyncStatesCompanion data) {
    return SyncState(
      endpoint: data.endpoint.present ? data.endpoint.value : this.endpoint,
      etag: data.etag.present ? data.etag.value : this.etag,
      manifestJson: data.manifestJson.present
          ? data.manifestJson.value
          : this.manifestJson,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncState(')
          ..write('endpoint: $endpoint, ')
          ..write('etag: $etag, ')
          ..write('manifestJson: $manifestJson, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(endpoint, etag, manifestJson, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncState &&
          other.endpoint == this.endpoint &&
          other.etag == this.etag &&
          other.manifestJson == this.manifestJson &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class SyncStatesCompanion extends UpdateCompanion<SyncState> {
  final Value<String> endpoint;
  final Value<String?> etag;
  final Value<String?> manifestJson;
  final Value<DateTime> lastSyncedAt;
  final Value<int> rowid;
  const SyncStatesCompanion({
    this.endpoint = const Value.absent(),
    this.etag = const Value.absent(),
    this.manifestJson = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    required String endpoint,
    this.etag = const Value.absent(),
    this.manifestJson = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : endpoint = Value(endpoint);
  static Insertable<SyncState> custom({
    Expression<String>? endpoint,
    Expression<String>? etag,
    Expression<String>? manifestJson,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (endpoint != null) 'endpoint': endpoint,
      if (etag != null) 'etag': etag,
      if (manifestJson != null) 'manifest_json': manifestJson,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStatesCompanion copyWith({
    Value<String>? endpoint,
    Value<String?>? etag,
    Value<String?>? manifestJson,
    Value<DateTime>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return SyncStatesCompanion(
      endpoint: endpoint ?? this.endpoint,
      etag: etag ?? this.etag,
      manifestJson: manifestJson ?? this.manifestJson,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (endpoint.present) {
      map['endpoint'] = Variable<String>(endpoint.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (manifestJson.present) {
      map['manifest_json'] = Variable<String>(manifestJson.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('endpoint: $endpoint, ')
          ..write('etag: $etag, ')
          ..write('manifestJson: $manifestJson, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SavedAtomsTable savedAtoms = $SavedAtomsTable(this);
  late final $SavedDiscoveriesTable savedDiscoveries = $SavedDiscoveriesTable(
    this,
  );
  late final $DiscoveryLineagesTable discoveryLineages =
      $DiscoveryLineagesTable(this);
  late final $AppPreferencesTable appPreferences = $AppPreferencesTable(this);
  late final $CachedRemotePacksTable cachedRemotePacks =
      $CachedRemotePacksTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final Index idxSavedDiscoveriesCreatedAt = Index(
    'idx_saved_discoveries_created_at',
    'CREATE INDEX idx_saved_discoveries_created_at ON saved_discoveries (created_at)',
  );
  late final Index idxDiscoveryLineagesParentId = Index(
    'idx_discovery_lineages_parent_id',
    'CREATE INDEX idx_discovery_lineages_parent_id ON discovery_lineages (parent_discovery_id)',
  );
  late final Index idxCachedRemotePacksKind = Index(
    'idx_cached_remote_packs_kind',
    'CREATE INDEX idx_cached_remote_packs_kind ON cached_remote_packs (kind)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    savedAtoms,
    savedDiscoveries,
    discoveryLineages,
    appPreferences,
    cachedRemotePacks,
    syncStates,
    idxSavedDiscoveriesCreatedAt,
    idxDiscoveryLineagesParentId,
    idxCachedRemotePacksKind,
  ];
}

typedef $$SavedAtomsTableCreateCompanionBuilder =
    SavedAtomsCompanion Function({
      required String id,
      required String label,
      required String summary,
      required String category,
      required String rarity,
      Value<int> rowid,
    });
typedef $$SavedAtomsTableUpdateCompanionBuilder =
    SavedAtomsCompanion Function({
      Value<String> id,
      Value<String> label,
      Value<String> summary,
      Value<String> category,
      Value<String> rarity,
      Value<int> rowid,
    });

class $$SavedAtomsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedAtomsTable> {
  $$SavedAtomsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedAtomsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedAtomsTable> {
  $$SavedAtomsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rarity => $composableBuilder(
    column: $table.rarity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedAtomsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedAtomsTable> {
  $$SavedAtomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get rarity =>
      $composableBuilder(column: $table.rarity, builder: (column) => column);
}

class $$SavedAtomsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedAtomsTable,
          SavedAtom,
          $$SavedAtomsTableFilterComposer,
          $$SavedAtomsTableOrderingComposer,
          $$SavedAtomsTableAnnotationComposer,
          $$SavedAtomsTableCreateCompanionBuilder,
          $$SavedAtomsTableUpdateCompanionBuilder,
          (
            SavedAtom,
            BaseReferences<_$AppDatabase, $SavedAtomsTable, SavedAtom>,
          ),
          SavedAtom,
          PrefetchHooks Function()
        > {
  $$SavedAtomsTableTableManager(_$AppDatabase db, $SavedAtomsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedAtomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedAtomsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedAtomsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> rarity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedAtomsCompanion(
                id: id,
                label: label,
                summary: summary,
                category: category,
                rarity: rarity,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String label,
                required String summary,
                required String category,
                required String rarity,
                Value<int> rowid = const Value.absent(),
              }) => SavedAtomsCompanion.insert(
                id: id,
                label: label,
                summary: summary,
                category: category,
                rarity: rarity,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedAtomsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedAtomsTable,
      SavedAtom,
      $$SavedAtomsTableFilterComposer,
      $$SavedAtomsTableOrderingComposer,
      $$SavedAtomsTableAnnotationComposer,
      $$SavedAtomsTableCreateCompanionBuilder,
      $$SavedAtomsTableUpdateCompanionBuilder,
      (SavedAtom, BaseReferences<_$AppDatabase, $SavedAtomsTable, SavedAtom>),
      SavedAtom,
      PrefetchHooks Function()
    >;
typedef $$SavedDiscoveriesTableCreateCompanionBuilder =
    SavedDiscoveriesCompanion Function({
      required String id,
      required String atomIdsJson,
      required String title,
      required String pitch,
      required String whyItWorks,
      required String tagsJson,
      required String possibleFormsJson,
      required double noveltyScore,
      required double feasibilityScore,
      Value<DateTime> createdAt,
      Value<String> originType,
      Value<String?> sourcePackId,
      Value<String> mutationsJson,
      Value<int> rowid,
    });
typedef $$SavedDiscoveriesTableUpdateCompanionBuilder =
    SavedDiscoveriesCompanion Function({
      Value<String> id,
      Value<String> atomIdsJson,
      Value<String> title,
      Value<String> pitch,
      Value<String> whyItWorks,
      Value<String> tagsJson,
      Value<String> possibleFormsJson,
      Value<double> noveltyScore,
      Value<double> feasibilityScore,
      Value<DateTime> createdAt,
      Value<String> originType,
      Value<String?> sourcePackId,
      Value<String> mutationsJson,
      Value<int> rowid,
    });

class $$SavedDiscoveriesTableFilterComposer
    extends Composer<_$AppDatabase, $SavedDiscoveriesTable> {
  $$SavedDiscoveriesTableFilterComposer({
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

  ColumnFilters<String> get atomIdsJson => $composableBuilder(
    column: $table.atomIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pitch => $composableBuilder(
    column: $table.pitch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get whyItWorks => $composableBuilder(
    column: $table.whyItWorks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get possibleFormsJson => $composableBuilder(
    column: $table.possibleFormsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get noveltyScore => $composableBuilder(
    column: $table.noveltyScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get feasibilityScore => $composableBuilder(
    column: $table.feasibilityScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originType => $composableBuilder(
    column: $table.originType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePackId => $composableBuilder(
    column: $table.sourcePackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mutationsJson => $composableBuilder(
    column: $table.mutationsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedDiscoveriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedDiscoveriesTable> {
  $$SavedDiscoveriesTableOrderingComposer({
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

  ColumnOrderings<String> get atomIdsJson => $composableBuilder(
    column: $table.atomIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pitch => $composableBuilder(
    column: $table.pitch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get whyItWorks => $composableBuilder(
    column: $table.whyItWorks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get possibleFormsJson => $composableBuilder(
    column: $table.possibleFormsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get noveltyScore => $composableBuilder(
    column: $table.noveltyScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get feasibilityScore => $composableBuilder(
    column: $table.feasibilityScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originType => $composableBuilder(
    column: $table.originType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePackId => $composableBuilder(
    column: $table.sourcePackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mutationsJson => $composableBuilder(
    column: $table.mutationsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedDiscoveriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedDiscoveriesTable> {
  $$SavedDiscoveriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get atomIdsJson => $composableBuilder(
    column: $table.atomIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get pitch =>
      $composableBuilder(column: $table.pitch, builder: (column) => column);

  GeneratedColumn<String> get whyItWorks => $composableBuilder(
    column: $table.whyItWorks,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<String> get possibleFormsJson => $composableBuilder(
    column: $table.possibleFormsJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get noveltyScore => $composableBuilder(
    column: $table.noveltyScore,
    builder: (column) => column,
  );

  GeneratedColumn<double> get feasibilityScore => $composableBuilder(
    column: $table.feasibilityScore,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get originType => $composableBuilder(
    column: $table.originType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourcePackId => $composableBuilder(
    column: $table.sourcePackId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mutationsJson => $composableBuilder(
    column: $table.mutationsJson,
    builder: (column) => column,
  );
}

class $$SavedDiscoveriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedDiscoveriesTable,
          SavedDiscovery,
          $$SavedDiscoveriesTableFilterComposer,
          $$SavedDiscoveriesTableOrderingComposer,
          $$SavedDiscoveriesTableAnnotationComposer,
          $$SavedDiscoveriesTableCreateCompanionBuilder,
          $$SavedDiscoveriesTableUpdateCompanionBuilder,
          (
            SavedDiscovery,
            BaseReferences<
              _$AppDatabase,
              $SavedDiscoveriesTable,
              SavedDiscovery
            >,
          ),
          SavedDiscovery,
          PrefetchHooks Function()
        > {
  $$SavedDiscoveriesTableTableManager(
    _$AppDatabase db,
    $SavedDiscoveriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedDiscoveriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedDiscoveriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedDiscoveriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> atomIdsJson = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> pitch = const Value.absent(),
                Value<String> whyItWorks = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<String> possibleFormsJson = const Value.absent(),
                Value<double> noveltyScore = const Value.absent(),
                Value<double> feasibilityScore = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> originType = const Value.absent(),
                Value<String?> sourcePackId = const Value.absent(),
                Value<String> mutationsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedDiscoveriesCompanion(
                id: id,
                atomIdsJson: atomIdsJson,
                title: title,
                pitch: pitch,
                whyItWorks: whyItWorks,
                tagsJson: tagsJson,
                possibleFormsJson: possibleFormsJson,
                noveltyScore: noveltyScore,
                feasibilityScore: feasibilityScore,
                createdAt: createdAt,
                originType: originType,
                sourcePackId: sourcePackId,
                mutationsJson: mutationsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String atomIdsJson,
                required String title,
                required String pitch,
                required String whyItWorks,
                required String tagsJson,
                required String possibleFormsJson,
                required double noveltyScore,
                required double feasibilityScore,
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> originType = const Value.absent(),
                Value<String?> sourcePackId = const Value.absent(),
                Value<String> mutationsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedDiscoveriesCompanion.insert(
                id: id,
                atomIdsJson: atomIdsJson,
                title: title,
                pitch: pitch,
                whyItWorks: whyItWorks,
                tagsJson: tagsJson,
                possibleFormsJson: possibleFormsJson,
                noveltyScore: noveltyScore,
                feasibilityScore: feasibilityScore,
                createdAt: createdAt,
                originType: originType,
                sourcePackId: sourcePackId,
                mutationsJson: mutationsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedDiscoveriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedDiscoveriesTable,
      SavedDiscovery,
      $$SavedDiscoveriesTableFilterComposer,
      $$SavedDiscoveriesTableOrderingComposer,
      $$SavedDiscoveriesTableAnnotationComposer,
      $$SavedDiscoveriesTableCreateCompanionBuilder,
      $$SavedDiscoveriesTableUpdateCompanionBuilder,
      (
        SavedDiscovery,
        BaseReferences<_$AppDatabase, $SavedDiscoveriesTable, SavedDiscovery>,
      ),
      SavedDiscovery,
      PrefetchHooks Function()
    >;
typedef $$DiscoveryLineagesTableCreateCompanionBuilder =
    DiscoveryLineagesCompanion Function({
      required String discoveryId,
      Value<String?> parentDiscoveryId,
      required String originType,
      Value<String?> mutationAxis,
      Value<String?> sourcePackId,
      Value<int> generation,
      Value<String> ancestorAtomIdsJson,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });
typedef $$DiscoveryLineagesTableUpdateCompanionBuilder =
    DiscoveryLineagesCompanion Function({
      Value<String> discoveryId,
      Value<String?> parentDiscoveryId,
      Value<String> originType,
      Value<String?> mutationAxis,
      Value<String?> sourcePackId,
      Value<int> generation,
      Value<String> ancestorAtomIdsJson,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

class $$DiscoveryLineagesTableFilterComposer
    extends Composer<_$AppDatabase, $DiscoveryLineagesTable> {
  $$DiscoveryLineagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get discoveryId => $composableBuilder(
    column: $table.discoveryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentDiscoveryId => $composableBuilder(
    column: $table.parentDiscoveryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originType => $composableBuilder(
    column: $table.originType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mutationAxis => $composableBuilder(
    column: $table.mutationAxis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourcePackId => $composableBuilder(
    column: $table.sourcePackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ancestorAtomIdsJson => $composableBuilder(
    column: $table.ancestorAtomIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DiscoveryLineagesTableOrderingComposer
    extends Composer<_$AppDatabase, $DiscoveryLineagesTable> {
  $$DiscoveryLineagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get discoveryId => $composableBuilder(
    column: $table.discoveryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentDiscoveryId => $composableBuilder(
    column: $table.parentDiscoveryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originType => $composableBuilder(
    column: $table.originType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mutationAxis => $composableBuilder(
    column: $table.mutationAxis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourcePackId => $composableBuilder(
    column: $table.sourcePackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ancestorAtomIdsJson => $composableBuilder(
    column: $table.ancestorAtomIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiscoveryLineagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiscoveryLineagesTable> {
  $$DiscoveryLineagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get discoveryId => $composableBuilder(
    column: $table.discoveryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parentDiscoveryId => $composableBuilder(
    column: $table.parentDiscoveryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originType => $composableBuilder(
    column: $table.originType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mutationAxis => $composableBuilder(
    column: $table.mutationAxis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourcePackId => $composableBuilder(
    column: $table.sourcePackId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ancestorAtomIdsJson => $composableBuilder(
    column: $table.ancestorAtomIdsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );
}

class $$DiscoveryLineagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiscoveryLineagesTable,
          DiscoveryLineage,
          $$DiscoveryLineagesTableFilterComposer,
          $$DiscoveryLineagesTableOrderingComposer,
          $$DiscoveryLineagesTableAnnotationComposer,
          $$DiscoveryLineagesTableCreateCompanionBuilder,
          $$DiscoveryLineagesTableUpdateCompanionBuilder,
          (
            DiscoveryLineage,
            BaseReferences<
              _$AppDatabase,
              $DiscoveryLineagesTable,
              DiscoveryLineage
            >,
          ),
          DiscoveryLineage,
          PrefetchHooks Function()
        > {
  $$DiscoveryLineagesTableTableManager(
    _$AppDatabase db,
    $DiscoveryLineagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiscoveryLineagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiscoveryLineagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiscoveryLineagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> discoveryId = const Value.absent(),
                Value<String?> parentDiscoveryId = const Value.absent(),
                Value<String> originType = const Value.absent(),
                Value<String?> mutationAxis = const Value.absent(),
                Value<String?> sourcePackId = const Value.absent(),
                Value<int> generation = const Value.absent(),
                Value<String> ancestorAtomIdsJson = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DiscoveryLineagesCompanion(
                discoveryId: discoveryId,
                parentDiscoveryId: parentDiscoveryId,
                originType: originType,
                mutationAxis: mutationAxis,
                sourcePackId: sourcePackId,
                generation: generation,
                ancestorAtomIdsJson: ancestorAtomIdsJson,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String discoveryId,
                Value<String?> parentDiscoveryId = const Value.absent(),
                required String originType,
                Value<String?> mutationAxis = const Value.absent(),
                Value<String?> sourcePackId = const Value.absent(),
                Value<int> generation = const Value.absent(),
                Value<String> ancestorAtomIdsJson = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DiscoveryLineagesCompanion.insert(
                discoveryId: discoveryId,
                parentDiscoveryId: parentDiscoveryId,
                originType: originType,
                mutationAxis: mutationAxis,
                sourcePackId: sourcePackId,
                generation: generation,
                ancestorAtomIdsJson: ancestorAtomIdsJson,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DiscoveryLineagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiscoveryLineagesTable,
      DiscoveryLineage,
      $$DiscoveryLineagesTableFilterComposer,
      $$DiscoveryLineagesTableOrderingComposer,
      $$DiscoveryLineagesTableAnnotationComposer,
      $$DiscoveryLineagesTableCreateCompanionBuilder,
      $$DiscoveryLineagesTableUpdateCompanionBuilder,
      (
        DiscoveryLineage,
        BaseReferences<
          _$AppDatabase,
          $DiscoveryLineagesTable,
          DiscoveryLineage
        >,
      ),
      DiscoveryLineage,
      PrefetchHooks Function()
    >;
typedef $$AppPreferencesTableCreateCompanionBuilder =
    AppPreferencesCompanion Function({
      required String key,
      required String value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$AppPreferencesTableUpdateCompanionBuilder =
    AppPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppPreferencesTable> {
  $$AppPreferencesTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppPreferencesTable,
          AppPreference,
          $$AppPreferencesTableFilterComposer,
          $$AppPreferencesTableOrderingComposer,
          $$AppPreferencesTableAnnotationComposer,
          $$AppPreferencesTableCreateCompanionBuilder,
          $$AppPreferencesTableUpdateCompanionBuilder,
          (
            AppPreference,
            BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreference>,
          ),
          AppPreference,
          PrefetchHooks Function()
        > {
  $$AppPreferencesTableTableManager(
    _$AppDatabase db,
    $AppPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppPreferencesCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppPreferencesTable,
      AppPreference,
      $$AppPreferencesTableFilterComposer,
      $$AppPreferencesTableOrderingComposer,
      $$AppPreferencesTableAnnotationComposer,
      $$AppPreferencesTableCreateCompanionBuilder,
      $$AppPreferencesTableUpdateCompanionBuilder,
      (
        AppPreference,
        BaseReferences<_$AppDatabase, $AppPreferencesTable, AppPreference>,
      ),
      AppPreference,
      PrefetchHooks Function()
    >;
typedef $$CachedRemotePacksTableCreateCompanionBuilder =
    CachedRemotePacksCompanion Function({
      required String id,
      required String kind,
      required String version,
      Value<String?> etag,
      Value<String?> checksumSha256,
      Value<String?> targetBasePackId,
      required String payloadJson,
      Value<DateTime> syncedAt,
      Value<int> rowid,
    });
typedef $$CachedRemotePacksTableUpdateCompanionBuilder =
    CachedRemotePacksCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> version,
      Value<String?> etag,
      Value<String?> checksumSha256,
      Value<String?> targetBasePackId,
      Value<String> payloadJson,
      Value<DateTime> syncedAt,
      Value<int> rowid,
    });

class $$CachedRemotePacksTableFilterComposer
    extends Composer<_$AppDatabase, $CachedRemotePacksTable> {
  $$CachedRemotePacksTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetBasePackId => $composableBuilder(
    column: $table.targetBasePackId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedRemotePacksTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedRemotePacksTable> {
  $$CachedRemotePacksTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetBasePackId => $composableBuilder(
    column: $table.targetBasePackId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedRemotePacksTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedRemotePacksTable> {
  $$CachedRemotePacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetBasePackId => $composableBuilder(
    column: $table.targetBasePackId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$CachedRemotePacksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedRemotePacksTable,
          CachedRemotePack,
          $$CachedRemotePacksTableFilterComposer,
          $$CachedRemotePacksTableOrderingComposer,
          $$CachedRemotePacksTableAnnotationComposer,
          $$CachedRemotePacksTableCreateCompanionBuilder,
          $$CachedRemotePacksTableUpdateCompanionBuilder,
          (
            CachedRemotePack,
            BaseReferences<
              _$AppDatabase,
              $CachedRemotePacksTable,
              CachedRemotePack
            >,
          ),
          CachedRemotePack,
          PrefetchHooks Function()
        > {
  $$CachedRemotePacksTableTableManager(
    _$AppDatabase db,
    $CachedRemotePacksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedRemotePacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedRemotePacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedRemotePacksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> checksumSha256 = const Value.absent(),
                Value<String?> targetBasePackId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRemotePacksCompanion(
                id: id,
                kind: kind,
                version: version,
                etag: etag,
                checksumSha256: checksumSha256,
                targetBasePackId: targetBasePackId,
                payloadJson: payloadJson,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String version,
                Value<String?> etag = const Value.absent(),
                Value<String?> checksumSha256 = const Value.absent(),
                Value<String?> targetBasePackId = const Value.absent(),
                required String payloadJson,
                Value<DateTime> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRemotePacksCompanion.insert(
                id: id,
                kind: kind,
                version: version,
                etag: etag,
                checksumSha256: checksumSha256,
                targetBasePackId: targetBasePackId,
                payloadJson: payloadJson,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedRemotePacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedRemotePacksTable,
      CachedRemotePack,
      $$CachedRemotePacksTableFilterComposer,
      $$CachedRemotePacksTableOrderingComposer,
      $$CachedRemotePacksTableAnnotationComposer,
      $$CachedRemotePacksTableCreateCompanionBuilder,
      $$CachedRemotePacksTableUpdateCompanionBuilder,
      (
        CachedRemotePack,
        BaseReferences<
          _$AppDatabase,
          $CachedRemotePacksTable,
          CachedRemotePack
        >,
      ),
      CachedRemotePack,
      PrefetchHooks Function()
    >;
typedef $$SyncStatesTableCreateCompanionBuilder =
    SyncStatesCompanion Function({
      required String endpoint,
      Value<String?> etag,
      Value<String?> manifestJson,
      Value<DateTime> lastSyncedAt,
      Value<int> rowid,
    });
typedef $$SyncStatesTableUpdateCompanionBuilder =
    SyncStatesCompanion Function({
      Value<String> endpoint,
      Value<String?> etag,
      Value<String?> manifestJson,
      Value<DateTime> lastSyncedAt,
      Value<int> rowid,
    });

class $$SyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manifestJson => $composableBuilder(
    column: $table.manifestJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get endpoint => $composableBuilder(
    column: $table.endpoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manifestJson => $composableBuilder(
    column: $table.manifestJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get endpoint =>
      $composableBuilder(column: $table.endpoint, builder: (column) => column);

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get manifestJson => $composableBuilder(
    column: $table.manifestJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStatesTable,
          SyncState,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (
            SyncState,
            BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>,
          ),
          SyncState,
          PrefetchHooks Function()
        > {
  $$SyncStatesTableTableManager(_$AppDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> endpoint = const Value.absent(),
                Value<String?> etag = const Value.absent(),
                Value<String?> manifestJson = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion(
                endpoint: endpoint,
                etag: etag,
                manifestJson: manifestJson,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String endpoint,
                Value<String?> etag = const Value.absent(),
                Value<String?> manifestJson = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion.insert(
                endpoint: endpoint,
                etag: etag,
                manifestJson: manifestJson,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStatesTable,
      SyncState,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (SyncState, BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>),
      SyncState,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SavedAtomsTableTableManager get savedAtoms =>
      $$SavedAtomsTableTableManager(_db, _db.savedAtoms);
  $$SavedDiscoveriesTableTableManager get savedDiscoveries =>
      $$SavedDiscoveriesTableTableManager(_db, _db.savedDiscoveries);
  $$DiscoveryLineagesTableTableManager get discoveryLineages =>
      $$DiscoveryLineagesTableTableManager(_db, _db.discoveryLineages);
  $$AppPreferencesTableTableManager get appPreferences =>
      $$AppPreferencesTableTableManager(_db, _db.appPreferences);
  $$CachedRemotePacksTableTableManager get cachedRemotePacks =>
      $$CachedRemotePacksTableTableManager(_db, _db.cachedRemotePacks);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
}
