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
          ..write('createdAt: $createdAt')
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
          other.createdAt == this.createdAt);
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
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    savedAtoms,
    savedDiscoveries,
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SavedAtomsTableTableManager get savedAtoms =>
      $$SavedAtomsTableTableManager(_db, _db.savedAtoms);
  $$SavedDiscoveriesTableTableManager get savedDiscoveries =>
      $$SavedDiscoveriesTableTableManager(_db, _db.savedDiscoveries);
}
