// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PetsTable extends Pets with TableInfo<$PetsTable, PetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetsTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<String> species = GeneratedColumn<String>(
    'species',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subspeciesOrBreedMeta = const VerificationMeta(
    'subspeciesOrBreed',
  );
  @override
  late final GeneratedColumn<String> subspeciesOrBreed =
      GeneratedColumn<String>(
        'subspecies_or_breed',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sizeClassMeta = const VerificationMeta(
    'sizeClass',
  );
  @override
  late final GeneratedColumn<String> sizeClass = GeneratedColumn<String>(
    'size_class',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthDateMeta = const VerificationMeta(
    'birthDate',
  );
  @override
  late final GeneratedColumn<DateTime> birthDate = GeneratedColumn<DateTime>(
    'birth_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _birthDateEstimatedMeta =
      const VerificationMeta('birthDateEstimated');
  @override
  late final GeneratedColumn<bool> birthDateEstimated = GeneratedColumn<bool>(
    'birth_date_estimated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("birth_date_estimated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _neuteredMeta = const VerificationMeta(
    'neutered',
  );
  @override
  late final GeneratedColumn<String> neutered = GeneratedColumn<String>(
    'neutered',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _earTypeMeta = const VerificationMeta(
    'earType',
  );
  @override
  late final GeneratedColumn<String> earType = GeneratedColumn<String>(
    'ear_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coatColorsMeta = const VerificationMeta(
    'coatColors',
  );
  @override
  late final GeneratedColumn<String> coatColors = GeneratedColumn<String>(
    'coat_colors',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _chronicConditionsMeta = const VerificationMeta(
    'chronicConditions',
  );
  @override
  late final GeneratedColumn<String> chronicConditions =
      GeneratedColumn<String>(
        'chronic_conditions',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _allergiesMeta = const VerificationMeta(
    'allergies',
  );
  @override
  late final GeneratedColumn<String> allergies = GeneratedColumn<String>(
    'allergies',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usualClinicIdMeta = const VerificationMeta(
    'usualClinicId',
  );
  @override
  late final GeneratedColumn<String> usualClinicId = GeneratedColumn<String>(
    'usual_clinic_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    species,
    subspeciesOrBreed,
    sizeClass,
    birthDate,
    birthDateEstimated,
    sex,
    neutered,
    earType,
    coatColors,
    chronicConditions,
    allergies,
    usualClinicId,
    archived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PetRow> instance, {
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
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesMeta);
    }
    if (data.containsKey('subspecies_or_breed')) {
      context.handle(
        _subspeciesOrBreedMeta,
        subspeciesOrBreed.isAcceptableOrUnknown(
          data['subspecies_or_breed']!,
          _subspeciesOrBreedMeta,
        ),
      );
    }
    if (data.containsKey('size_class')) {
      context.handle(
        _sizeClassMeta,
        sizeClass.isAcceptableOrUnknown(data['size_class']!, _sizeClassMeta),
      );
    }
    if (data.containsKey('birth_date')) {
      context.handle(
        _birthDateMeta,
        birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta),
      );
    }
    if (data.containsKey('birth_date_estimated')) {
      context.handle(
        _birthDateEstimatedMeta,
        birthDateEstimated.isAcceptableOrUnknown(
          data['birth_date_estimated']!,
          _birthDateEstimatedMeta,
        ),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    }
    if (data.containsKey('neutered')) {
      context.handle(
        _neuteredMeta,
        neutered.isAcceptableOrUnknown(data['neutered']!, _neuteredMeta),
      );
    }
    if (data.containsKey('ear_type')) {
      context.handle(
        _earTypeMeta,
        earType.isAcceptableOrUnknown(data['ear_type']!, _earTypeMeta),
      );
    }
    if (data.containsKey('coat_colors')) {
      context.handle(
        _coatColorsMeta,
        coatColors.isAcceptableOrUnknown(data['coat_colors']!, _coatColorsMeta),
      );
    }
    if (data.containsKey('chronic_conditions')) {
      context.handle(
        _chronicConditionsMeta,
        chronicConditions.isAcceptableOrUnknown(
          data['chronic_conditions']!,
          _chronicConditionsMeta,
        ),
      );
    }
    if (data.containsKey('allergies')) {
      context.handle(
        _allergiesMeta,
        allergies.isAcceptableOrUnknown(data['allergies']!, _allergiesMeta),
      );
    }
    if (data.containsKey('usual_clinic_id')) {
      context.handle(
        _usualClinicIdMeta,
        usualClinicId.isAcceptableOrUnknown(
          data['usual_clinic_id']!,
          _usualClinicIdMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species'],
      )!,
      subspeciesOrBreed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subspecies_or_breed'],
      ),
      sizeClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}size_class'],
      ),
      birthDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}birth_date'],
      ),
      birthDateEstimated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}birth_date_estimated'],
      )!,
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      neutered: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}neutered'],
      )!,
      earType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ear_type'],
      ),
      coatColors: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coat_colors'],
      )!,
      chronicConditions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chronic_conditions'],
      )!,
      allergies: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allergies'],
      ),
      usualClinicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usual_clinic_id'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PetsTable createAlias(String alias) {
    return $PetsTable(attachedDatabase, alias);
  }
}

class PetRow extends DataClass implements Insertable<PetRow> {
  /// UUID v7.
  final String id;

  /// Name given by the owner.
  final String name;

  /// `rabbit`, `hamster`, `guinea_pig`, `tortoise`, `parrot`, `other`.
  final String species;

  /// Subspecies or breed code or free text, e.g. `syrian`, `holland_lop`.
  final String? subspeciesOrBreed;

  /// `small`, `medium`, `large`.
  final String? sizeClass;

  /// Birth date (UTC midnight).
  final DateTime? birthDate;

  /// Whether [birthDate] was derived from an estimated age (F0.1 AC2).
  final bool birthDateEstimated;

  /// `male`, `female`, `unknown`.
  final String sex;

  /// `yes`, `no`, `unknown`.
  final String neutered;

  /// `erect`, `lop`.
  final String? earType;

  /// JSON list of colour codes (avatar, M0.8).
  final String coatColors;

  /// JSON list of condition labels the vet has told the owner about.
  final String chronicConditions;

  /// Free text.
  final String? allergies;

  /// Clinic ID (clinics arrive in M0.7).
  final String? usualClinicId;

  /// Archived after death or rehoming; data is kept.
  final bool archived;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const PetRow({
    required this.id,
    required this.name,
    required this.species,
    this.subspeciesOrBreed,
    this.sizeClass,
    this.birthDate,
    required this.birthDateEstimated,
    required this.sex,
    required this.neutered,
    this.earType,
    required this.coatColors,
    required this.chronicConditions,
    this.allergies,
    this.usualClinicId,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['species'] = Variable<String>(species);
    if (!nullToAbsent || subspeciesOrBreed != null) {
      map['subspecies_or_breed'] = Variable<String>(subspeciesOrBreed);
    }
    if (!nullToAbsent || sizeClass != null) {
      map['size_class'] = Variable<String>(sizeClass);
    }
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<DateTime>(birthDate);
    }
    map['birth_date_estimated'] = Variable<bool>(birthDateEstimated);
    map['sex'] = Variable<String>(sex);
    map['neutered'] = Variable<String>(neutered);
    if (!nullToAbsent || earType != null) {
      map['ear_type'] = Variable<String>(earType);
    }
    map['coat_colors'] = Variable<String>(coatColors);
    map['chronic_conditions'] = Variable<String>(chronicConditions);
    if (!nullToAbsent || allergies != null) {
      map['allergies'] = Variable<String>(allergies);
    }
    if (!nullToAbsent || usualClinicId != null) {
      map['usual_clinic_id'] = Variable<String>(usualClinicId);
    }
    map['archived'] = Variable<bool>(archived);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PetsCompanion toCompanion(bool nullToAbsent) {
    return PetsCompanion(
      id: Value(id),
      name: Value(name),
      species: Value(species),
      subspeciesOrBreed: subspeciesOrBreed == null && nullToAbsent
          ? const Value.absent()
          : Value(subspeciesOrBreed),
      sizeClass: sizeClass == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeClass),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      birthDateEstimated: Value(birthDateEstimated),
      sex: Value(sex),
      neutered: Value(neutered),
      earType: earType == null && nullToAbsent
          ? const Value.absent()
          : Value(earType),
      coatColors: Value(coatColors),
      chronicConditions: Value(chronicConditions),
      allergies: allergies == null && nullToAbsent
          ? const Value.absent()
          : Value(allergies),
      usualClinicId: usualClinicId == null && nullToAbsent
          ? const Value.absent()
          : Value(usualClinicId),
      archived: Value(archived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PetRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      species: serializer.fromJson<String>(json['species']),
      subspeciesOrBreed: serializer.fromJson<String?>(
        json['subspeciesOrBreed'],
      ),
      sizeClass: serializer.fromJson<String?>(json['sizeClass']),
      birthDate: serializer.fromJson<DateTime?>(json['birthDate']),
      birthDateEstimated: serializer.fromJson<bool>(json['birthDateEstimated']),
      sex: serializer.fromJson<String>(json['sex']),
      neutered: serializer.fromJson<String>(json['neutered']),
      earType: serializer.fromJson<String?>(json['earType']),
      coatColors: serializer.fromJson<String>(json['coatColors']),
      chronicConditions: serializer.fromJson<String>(json['chronicConditions']),
      allergies: serializer.fromJson<String?>(json['allergies']),
      usualClinicId: serializer.fromJson<String?>(json['usualClinicId']),
      archived: serializer.fromJson<bool>(json['archived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'species': serializer.toJson<String>(species),
      'subspeciesOrBreed': serializer.toJson<String?>(subspeciesOrBreed),
      'sizeClass': serializer.toJson<String?>(sizeClass),
      'birthDate': serializer.toJson<DateTime?>(birthDate),
      'birthDateEstimated': serializer.toJson<bool>(birthDateEstimated),
      'sex': serializer.toJson<String>(sex),
      'neutered': serializer.toJson<String>(neutered),
      'earType': serializer.toJson<String?>(earType),
      'coatColors': serializer.toJson<String>(coatColors),
      'chronicConditions': serializer.toJson<String>(chronicConditions),
      'allergies': serializer.toJson<String?>(allergies),
      'usualClinicId': serializer.toJson<String?>(usualClinicId),
      'archived': serializer.toJson<bool>(archived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PetRow copyWith({
    String? id,
    String? name,
    String? species,
    Value<String?> subspeciesOrBreed = const Value.absent(),
    Value<String?> sizeClass = const Value.absent(),
    Value<DateTime?> birthDate = const Value.absent(),
    bool? birthDateEstimated,
    String? sex,
    String? neutered,
    Value<String?> earType = const Value.absent(),
    String? coatColors,
    String? chronicConditions,
    Value<String?> allergies = const Value.absent(),
    Value<String?> usualClinicId = const Value.absent(),
    bool? archived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PetRow(
    id: id ?? this.id,
    name: name ?? this.name,
    species: species ?? this.species,
    subspeciesOrBreed: subspeciesOrBreed.present
        ? subspeciesOrBreed.value
        : this.subspeciesOrBreed,
    sizeClass: sizeClass.present ? sizeClass.value : this.sizeClass,
    birthDate: birthDate.present ? birthDate.value : this.birthDate,
    birthDateEstimated: birthDateEstimated ?? this.birthDateEstimated,
    sex: sex ?? this.sex,
    neutered: neutered ?? this.neutered,
    earType: earType.present ? earType.value : this.earType,
    coatColors: coatColors ?? this.coatColors,
    chronicConditions: chronicConditions ?? this.chronicConditions,
    allergies: allergies.present ? allergies.value : this.allergies,
    usualClinicId: usualClinicId.present
        ? usualClinicId.value
        : this.usualClinicId,
    archived: archived ?? this.archived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PetRow copyWithCompanion(PetsCompanion data) {
    return PetRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      species: data.species.present ? data.species.value : this.species,
      subspeciesOrBreed: data.subspeciesOrBreed.present
          ? data.subspeciesOrBreed.value
          : this.subspeciesOrBreed,
      sizeClass: data.sizeClass.present ? data.sizeClass.value : this.sizeClass,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      birthDateEstimated: data.birthDateEstimated.present
          ? data.birthDateEstimated.value
          : this.birthDateEstimated,
      sex: data.sex.present ? data.sex.value : this.sex,
      neutered: data.neutered.present ? data.neutered.value : this.neutered,
      earType: data.earType.present ? data.earType.value : this.earType,
      coatColors: data.coatColors.present
          ? data.coatColors.value
          : this.coatColors,
      chronicConditions: data.chronicConditions.present
          ? data.chronicConditions.value
          : this.chronicConditions,
      allergies: data.allergies.present ? data.allergies.value : this.allergies,
      usualClinicId: data.usualClinicId.present
          ? data.usualClinicId.value
          : this.usualClinicId,
      archived: data.archived.present ? data.archived.value : this.archived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PetRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('species: $species, ')
          ..write('subspeciesOrBreed: $subspeciesOrBreed, ')
          ..write('sizeClass: $sizeClass, ')
          ..write('birthDate: $birthDate, ')
          ..write('birthDateEstimated: $birthDateEstimated, ')
          ..write('sex: $sex, ')
          ..write('neutered: $neutered, ')
          ..write('earType: $earType, ')
          ..write('coatColors: $coatColors, ')
          ..write('chronicConditions: $chronicConditions, ')
          ..write('allergies: $allergies, ')
          ..write('usualClinicId: $usualClinicId, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    species,
    subspeciesOrBreed,
    sizeClass,
    birthDate,
    birthDateEstimated,
    sex,
    neutered,
    earType,
    coatColors,
    chronicConditions,
    allergies,
    usualClinicId,
    archived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PetRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.species == this.species &&
          other.subspeciesOrBreed == this.subspeciesOrBreed &&
          other.sizeClass == this.sizeClass &&
          other.birthDate == this.birthDate &&
          other.birthDateEstimated == this.birthDateEstimated &&
          other.sex == this.sex &&
          other.neutered == this.neutered &&
          other.earType == this.earType &&
          other.coatColors == this.coatColors &&
          other.chronicConditions == this.chronicConditions &&
          other.allergies == this.allergies &&
          other.usualClinicId == this.usualClinicId &&
          other.archived == this.archived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PetsCompanion extends UpdateCompanion<PetRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> species;
  final Value<String?> subspeciesOrBreed;
  final Value<String?> sizeClass;
  final Value<DateTime?> birthDate;
  final Value<bool> birthDateEstimated;
  final Value<String> sex;
  final Value<String> neutered;
  final Value<String?> earType;
  final Value<String> coatColors;
  final Value<String> chronicConditions;
  final Value<String?> allergies;
  final Value<String?> usualClinicId;
  final Value<bool> archived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.species = const Value.absent(),
    this.subspeciesOrBreed = const Value.absent(),
    this.sizeClass = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.birthDateEstimated = const Value.absent(),
    this.sex = const Value.absent(),
    this.neutered = const Value.absent(),
    this.earType = const Value.absent(),
    this.coatColors = const Value.absent(),
    this.chronicConditions = const Value.absent(),
    this.allergies = const Value.absent(),
    this.usualClinicId = const Value.absent(),
    this.archived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PetsCompanion.insert({
    required String id,
    required String name,
    required String species,
    this.subspeciesOrBreed = const Value.absent(),
    this.sizeClass = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.birthDateEstimated = const Value.absent(),
    this.sex = const Value.absent(),
    this.neutered = const Value.absent(),
    this.earType = const Value.absent(),
    this.coatColors = const Value.absent(),
    this.chronicConditions = const Value.absent(),
    this.allergies = const Value.absent(),
    this.usualClinicId = const Value.absent(),
    this.archived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       species = Value(species),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PetRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? species,
    Expression<String>? subspeciesOrBreed,
    Expression<String>? sizeClass,
    Expression<DateTime>? birthDate,
    Expression<bool>? birthDateEstimated,
    Expression<String>? sex,
    Expression<String>? neutered,
    Expression<String>? earType,
    Expression<String>? coatColors,
    Expression<String>? chronicConditions,
    Expression<String>? allergies,
    Expression<String>? usualClinicId,
    Expression<bool>? archived,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (species != null) 'species': species,
      if (subspeciesOrBreed != null) 'subspecies_or_breed': subspeciesOrBreed,
      if (sizeClass != null) 'size_class': sizeClass,
      if (birthDate != null) 'birth_date': birthDate,
      if (birthDateEstimated != null)
        'birth_date_estimated': birthDateEstimated,
      if (sex != null) 'sex': sex,
      if (neutered != null) 'neutered': neutered,
      if (earType != null) 'ear_type': earType,
      if (coatColors != null) 'coat_colors': coatColors,
      if (chronicConditions != null) 'chronic_conditions': chronicConditions,
      if (allergies != null) 'allergies': allergies,
      if (usualClinicId != null) 'usual_clinic_id': usualClinicId,
      if (archived != null) 'archived': archived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PetsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? species,
    Value<String?>? subspeciesOrBreed,
    Value<String?>? sizeClass,
    Value<DateTime?>? birthDate,
    Value<bool>? birthDateEstimated,
    Value<String>? sex,
    Value<String>? neutered,
    Value<String?>? earType,
    Value<String>? coatColors,
    Value<String>? chronicConditions,
    Value<String?>? allergies,
    Value<String?>? usualClinicId,
    Value<bool>? archived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      subspeciesOrBreed: subspeciesOrBreed ?? this.subspeciesOrBreed,
      sizeClass: sizeClass ?? this.sizeClass,
      birthDate: birthDate ?? this.birthDate,
      birthDateEstimated: birthDateEstimated ?? this.birthDateEstimated,
      sex: sex ?? this.sex,
      neutered: neutered ?? this.neutered,
      earType: earType ?? this.earType,
      coatColors: coatColors ?? this.coatColors,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      allergies: allergies ?? this.allergies,
      usualClinicId: usualClinicId ?? this.usualClinicId,
      archived: archived ?? this.archived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (species.present) {
      map['species'] = Variable<String>(species.value);
    }
    if (subspeciesOrBreed.present) {
      map['subspecies_or_breed'] = Variable<String>(subspeciesOrBreed.value);
    }
    if (sizeClass.present) {
      map['size_class'] = Variable<String>(sizeClass.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<DateTime>(birthDate.value);
    }
    if (birthDateEstimated.present) {
      map['birth_date_estimated'] = Variable<bool>(birthDateEstimated.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (neutered.present) {
      map['neutered'] = Variable<String>(neutered.value);
    }
    if (earType.present) {
      map['ear_type'] = Variable<String>(earType.value);
    }
    if (coatColors.present) {
      map['coat_colors'] = Variable<String>(coatColors.value);
    }
    if (chronicConditions.present) {
      map['chronic_conditions'] = Variable<String>(chronicConditions.value);
    }
    if (allergies.present) {
      map['allergies'] = Variable<String>(allergies.value);
    }
    if (usualClinicId.present) {
      map['usual_clinic_id'] = Variable<String>(usualClinicId.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('PetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('species: $species, ')
          ..write('subspeciesOrBreed: $subspeciesOrBreed, ')
          ..write('sizeClass: $sizeClass, ')
          ..write('birthDate: $birthDate, ')
          ..write('birthDateEstimated: $birthDateEstimated, ')
          ..write('sex: $sex, ')
          ..write('neutered: $neutered, ')
          ..write('earType: $earType, ')
          ..write('coatColors: $coatColors, ')
          ..write('chronicConditions: $chronicConditions, ')
          ..write('allergies: $allergies, ')
          ..write('usualClinicId: $usualClinicId, ')
          ..write('archived: $archived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentRecordsTable extends ConsentRecords
    with TableInfo<$ConsentRecordsTable, ConsentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purposeMeta = const VerificationMeta(
    'purpose',
  );
  @override
  late final GeneratedColumn<String> purpose = GeneratedColumn<String>(
    'purpose',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grantedMeta = const VerificationMeta(
    'granted',
  );
  @override
  late final GeneratedColumn<bool> granted = GeneratedColumn<bool>(
    'granted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("granted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _grantedAtMeta = const VerificationMeta(
    'grantedAt',
  );
  @override
  late final GeneratedColumn<DateTime> grantedAt = GeneratedColumn<DateTime>(
    'granted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revokedAtMeta = const VerificationMeta(
    'revokedAt',
  );
  @override
  late final GeneratedColumn<DateTime> revokedAt = GeneratedColumn<DateTime>(
    'revoked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _policyVersionMeta = const VerificationMeta(
    'policyVersion',
  );
  @override
  late final GeneratedColumn<String> policyVersion = GeneratedColumn<String>(
    'policy_version',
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purpose,
    granted,
    grantedAt,
    revokedAt,
    policyVersion,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('purpose')) {
      context.handle(
        _purposeMeta,
        purpose.isAcceptableOrUnknown(data['purpose']!, _purposeMeta),
      );
    } else if (isInserting) {
      context.missing(_purposeMeta);
    }
    if (data.containsKey('granted')) {
      context.handle(
        _grantedMeta,
        granted.isAcceptableOrUnknown(data['granted']!, _grantedMeta),
      );
    } else if (isInserting) {
      context.missing(_grantedMeta);
    }
    if (data.containsKey('granted_at')) {
      context.handle(
        _grantedAtMeta,
        grantedAt.isAcceptableOrUnknown(data['granted_at']!, _grantedAtMeta),
      );
    }
    if (data.containsKey('revoked_at')) {
      context.handle(
        _revokedAtMeta,
        revokedAt.isAcceptableOrUnknown(data['revoked_at']!, _revokedAtMeta),
      );
    }
    if (data.containsKey('policy_version')) {
      context.handle(
        _policyVersionMeta,
        policyVersion.isAcceptableOrUnknown(
          data['policy_version']!,
          _policyVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_policyVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConsentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      purpose: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purpose'],
      )!,
      granted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}granted'],
      )!,
      grantedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}granted_at'],
      ),
      revokedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}revoked_at'],
      ),
      policyVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}policy_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ConsentRecordsTable createAlias(String alias) {
    return $ConsentRecordsTable(attachedDatabase, alias);
  }
}

class ConsentRow extends DataClass implements Insertable<ConsentRow> {
  /// UUID v7.
  final String id;

  /// Purpose code, e.g. `photo_donation` (PRIVACY section 2).
  final String purpose;

  /// Whether consent was granted.
  final bool granted;

  /// When consent was granted (UTC).
  final DateTime? grantedAt;

  /// When consent was revoked (UTC).
  final DateTime? revokedAt;

  /// Version of the privacy text the user saw.
  final String policyVersion;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const ConsentRow({
    required this.id,
    required this.purpose,
    required this.granted,
    this.grantedAt,
    this.revokedAt,
    required this.policyVersion,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['purpose'] = Variable<String>(purpose);
    map['granted'] = Variable<bool>(granted);
    if (!nullToAbsent || grantedAt != null) {
      map['granted_at'] = Variable<DateTime>(grantedAt);
    }
    if (!nullToAbsent || revokedAt != null) {
      map['revoked_at'] = Variable<DateTime>(revokedAt);
    }
    map['policy_version'] = Variable<String>(policyVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConsentRecordsCompanion toCompanion(bool nullToAbsent) {
    return ConsentRecordsCompanion(
      id: Value(id),
      purpose: Value(purpose),
      granted: Value(granted),
      grantedAt: grantedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(grantedAt),
      revokedAt: revokedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(revokedAt),
      policyVersion: Value(policyVersion),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ConsentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentRow(
      id: serializer.fromJson<String>(json['id']),
      purpose: serializer.fromJson<String>(json['purpose']),
      granted: serializer.fromJson<bool>(json['granted']),
      grantedAt: serializer.fromJson<DateTime?>(json['grantedAt']),
      revokedAt: serializer.fromJson<DateTime?>(json['revokedAt']),
      policyVersion: serializer.fromJson<String>(json['policyVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'purpose': serializer.toJson<String>(purpose),
      'granted': serializer.toJson<bool>(granted),
      'grantedAt': serializer.toJson<DateTime?>(grantedAt),
      'revokedAt': serializer.toJson<DateTime?>(revokedAt),
      'policyVersion': serializer.toJson<String>(policyVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ConsentRow copyWith({
    String? id,
    String? purpose,
    bool? granted,
    Value<DateTime?> grantedAt = const Value.absent(),
    Value<DateTime?> revokedAt = const Value.absent(),
    String? policyVersion,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ConsentRow(
    id: id ?? this.id,
    purpose: purpose ?? this.purpose,
    granted: granted ?? this.granted,
    grantedAt: grantedAt.present ? grantedAt.value : this.grantedAt,
    revokedAt: revokedAt.present ? revokedAt.value : this.revokedAt,
    policyVersion: policyVersion ?? this.policyVersion,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ConsentRow copyWithCompanion(ConsentRecordsCompanion data) {
    return ConsentRow(
      id: data.id.present ? data.id.value : this.id,
      purpose: data.purpose.present ? data.purpose.value : this.purpose,
      granted: data.granted.present ? data.granted.value : this.granted,
      grantedAt: data.grantedAt.present ? data.grantedAt.value : this.grantedAt,
      revokedAt: data.revokedAt.present ? data.revokedAt.value : this.revokedAt,
      policyVersion: data.policyVersion.present
          ? data.policyVersion.value
          : this.policyVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentRow(')
          ..write('id: $id, ')
          ..write('purpose: $purpose, ')
          ..write('granted: $granted, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('policyVersion: $policyVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    purpose,
    granted,
    grantedAt,
    revokedAt,
    policyVersion,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentRow &&
          other.id == this.id &&
          other.purpose == this.purpose &&
          other.granted == this.granted &&
          other.grantedAt == this.grantedAt &&
          other.revokedAt == this.revokedAt &&
          other.policyVersion == this.policyVersion &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConsentRecordsCompanion extends UpdateCompanion<ConsentRow> {
  final Value<String> id;
  final Value<String> purpose;
  final Value<bool> granted;
  final Value<DateTime?> grantedAt;
  final Value<DateTime?> revokedAt;
  final Value<String> policyVersion;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ConsentRecordsCompanion({
    this.id = const Value.absent(),
    this.purpose = const Value.absent(),
    this.granted = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.policyVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentRecordsCompanion.insert({
    required String id,
    required String purpose,
    required bool granted,
    this.grantedAt = const Value.absent(),
    this.revokedAt = const Value.absent(),
    required String policyVersion,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       purpose = Value(purpose),
       granted = Value(granted),
       policyVersion = Value(policyVersion),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ConsentRow> custom({
    Expression<String>? id,
    Expression<String>? purpose,
    Expression<bool>? granted,
    Expression<DateTime>? grantedAt,
    Expression<DateTime>? revokedAt,
    Expression<String>? policyVersion,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purpose != null) 'purpose': purpose,
      if (granted != null) 'granted': granted,
      if (grantedAt != null) 'granted_at': grantedAt,
      if (revokedAt != null) 'revoked_at': revokedAt,
      if (policyVersion != null) 'policy_version': policyVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? purpose,
    Value<bool>? granted,
    Value<DateTime?>? grantedAt,
    Value<DateTime?>? revokedAt,
    Value<String>? policyVersion,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ConsentRecordsCompanion(
      id: id ?? this.id,
      purpose: purpose ?? this.purpose,
      granted: granted ?? this.granted,
      grantedAt: grantedAt ?? this.grantedAt,
      revokedAt: revokedAt ?? this.revokedAt,
      policyVersion: policyVersion ?? this.policyVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (purpose.present) {
      map['purpose'] = Variable<String>(purpose.value);
    }
    if (granted.present) {
      map['granted'] = Variable<bool>(granted.value);
    }
    if (grantedAt.present) {
      map['granted_at'] = Variable<DateTime>(grantedAt.value);
    }
    if (revokedAt.present) {
      map['revoked_at'] = Variable<DateTime>(revokedAt.value);
    }
    if (policyVersion.present) {
      map['policy_version'] = Variable<String>(policyVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('ConsentRecordsCompanion(')
          ..write('id: $id, ')
          ..write('purpose: $purpose, ')
          ..write('granted: $granted, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('policyVersion: $policyVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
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
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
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
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  /// Setting key.
  final String key;

  /// Setting value.
  final String value;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const SettingRow({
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

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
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

  SettingRow copyWith({String? key, String? value, DateTime? updatedAt}) =>
      SettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SettingRow copyWithCompanion(AppSettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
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
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<SettingRow> custom({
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

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CheckInsTable extends CheckIns
    with TableInfo<$CheckInsTable, CheckInRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckInsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _observedAtMeta = const VerificationMeta(
    'observedAt',
  );
  @override
  late final GeneratedColumn<DateTime> observedAt = GeneratedColumn<DateTime>(
    'observed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBackfilledMeta = const VerificationMeta(
    'isBackfilled',
  );
  @override
  late final GeneratedColumn<bool> isBackfilled = GeneratedColumn<bool>(
    'is_backfilled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_backfilled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    observedAt,
    isBackfilled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_ins';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckInRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('observed_at')) {
      context.handle(
        _observedAtMeta,
        observedAt.isAcceptableOrUnknown(data['observed_at']!, _observedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_observedAtMeta);
    }
    if (data.containsKey('is_backfilled')) {
      context.handle(
        _isBackfilledMeta,
        isBackfilled.isAcceptableOrUnknown(
          data['is_backfilled']!,
          _isBackfilledMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CheckInRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckInRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      observedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}observed_at'],
      )!,
      isBackfilled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_backfilled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CheckInsTable createAlias(String alias) {
    return $CheckInsTable(attachedDatabase, alias);
  }
}

class CheckInRow extends DataClass implements Insertable<CheckInRow> {
  /// UUID v7.
  final String id;

  /// The pet.
  final String petId;

  /// When the owner observed it (UTC).
  final DateTime observedAt;

  /// Entered later for a past time (F0.2 AC3). Never raises alerts (W4).
  final bool isBackfilled;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const CheckInRow({
    required this.id,
    required this.petId,
    required this.observedAt,
    required this.isBackfilled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['observed_at'] = Variable<DateTime>(observedAt);
    map['is_backfilled'] = Variable<bool>(isBackfilled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CheckInsCompanion toCompanion(bool nullToAbsent) {
    return CheckInsCompanion(
      id: Value(id),
      petId: Value(petId),
      observedAt: Value(observedAt),
      isBackfilled: Value(isBackfilled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CheckInRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckInRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      observedAt: serializer.fromJson<DateTime>(json['observedAt']),
      isBackfilled: serializer.fromJson<bool>(json['isBackfilled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'observedAt': serializer.toJson<DateTime>(observedAt),
      'isBackfilled': serializer.toJson<bool>(isBackfilled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CheckInRow copyWith({
    String? id,
    String? petId,
    DateTime? observedAt,
    bool? isBackfilled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CheckInRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    observedAt: observedAt ?? this.observedAt,
    isBackfilled: isBackfilled ?? this.isBackfilled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CheckInRow copyWithCompanion(CheckInsCompanion data) {
    return CheckInRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      observedAt: data.observedAt.present
          ? data.observedAt.value
          : this.observedAt,
      isBackfilled: data.isBackfilled.present
          ? data.isBackfilled.value
          : this.isBackfilled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckInRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('observedAt: $observedAt, ')
          ..write('isBackfilled: $isBackfilled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, petId, observedAt, isBackfilled, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckInRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.observedAt == this.observedAt &&
          other.isBackfilled == this.isBackfilled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CheckInsCompanion extends UpdateCompanion<CheckInRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<DateTime> observedAt;
  final Value<bool> isBackfilled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CheckInsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.observedAt = const Value.absent(),
    this.isBackfilled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckInsCompanion.insert({
    required String id,
    required String petId,
    required DateTime observedAt,
    this.isBackfilled = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       observedAt = Value(observedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CheckInRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<DateTime>? observedAt,
    Expression<bool>? isBackfilled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (observedAt != null) 'observed_at': observedAt,
      if (isBackfilled != null) 'is_backfilled': isBackfilled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckInsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<DateTime>? observedAt,
    Value<bool>? isBackfilled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CheckInsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      observedAt: observedAt ?? this.observedAt,
      isBackfilled: isBackfilled ?? this.isBackfilled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (observedAt.present) {
      map['observed_at'] = Variable<DateTime>(observedAt.value);
    }
    if (isBackfilled.present) {
      map['is_backfilled'] = Variable<bool>(isBackfilled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('CheckInsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('observedAt: $observedAt, ')
          ..write('isBackfilled: $isBackfilled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObservationsTable extends Observations
    with TableInfo<$ObservationsTable, ObservationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkinIdMeta = const VerificationMeta(
    'checkinId',
  );
  @override
  late final GeneratedColumn<String> checkinId = GeneratedColumn<String>(
    'checkin_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES check_ins (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _valueNumMeta = const VerificationMeta(
    'valueNum',
  );
  @override
  late final GeneratedColumn<double> valueNum = GeneratedColumn<double>(
    'value_num',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueCodeMeta = const VerificationMeta(
    'valueCode',
  );
  @override
  late final GeneratedColumn<String> valueCode = GeneratedColumn<String>(
    'value_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    checkinId,
    petId,
    kind,
    valueNum,
    valueCode,
    unit,
    photoId,
    note,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObservationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('checkin_id')) {
      context.handle(
        _checkinIdMeta,
        checkinId.isAcceptableOrUnknown(data['checkin_id']!, _checkinIdMeta),
      );
    } else if (isInserting) {
      context.missing(_checkinIdMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('value_num')) {
      context.handle(
        _valueNumMeta,
        valueNum.isAcceptableOrUnknown(data['value_num']!, _valueNumMeta),
      );
    }
    if (data.containsKey('value_code')) {
      context.handle(
        _valueCodeMeta,
        valueCode.isAcceptableOrUnknown(data['value_code']!, _valueCodeMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObservationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObservationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      checkinId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checkin_id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      valueNum: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value_num'],
      ),
      valueCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_code'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ObservationsTable createAlias(String alias) {
    return $ObservationsTable(attachedDatabase, alias);
  }
}

class ObservationRow extends DataClass implements Insertable<ObservationRow> {
  /// UUID v7.
  final String id;

  /// The check-in it belongs to.
  final String checkinId;

  /// The pet (denormalised for queries).
  final String petId;

  /// `food_intake`, `feces_count`, `feces_form`, `activity`, `weight_g`, ...
  final String kind;

  /// Numeric value, in [unit].
  final double? valueNum;

  /// Reference-picture code, e.g. `rabbit_feces.small_dry`.
  final String? valueCode;

  /// `scale3` (0 none, 1 less than usual, 2 usual), `yes_no` or `g`.
  final String? unit;

  /// Photo (later milestones).
  final String? photoId;

  /// Free text.
  final String? note;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const ObservationRow({
    required this.id,
    required this.checkinId,
    required this.petId,
    required this.kind,
    this.valueNum,
    this.valueCode,
    this.unit,
    this.photoId,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['checkin_id'] = Variable<String>(checkinId);
    map['pet_id'] = Variable<String>(petId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || valueNum != null) {
      map['value_num'] = Variable<double>(valueNum);
    }
    if (!nullToAbsent || valueCode != null) {
      map['value_code'] = Variable<String>(valueCode);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || photoId != null) {
      map['photo_id'] = Variable<String>(photoId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ObservationsCompanion toCompanion(bool nullToAbsent) {
    return ObservationsCompanion(
      id: Value(id),
      checkinId: Value(checkinId),
      petId: Value(petId),
      kind: Value(kind),
      valueNum: valueNum == null && nullToAbsent
          ? const Value.absent()
          : Value(valueNum),
      valueCode: valueCode == null && nullToAbsent
          ? const Value.absent()
          : Value(valueCode),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      photoId: photoId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ObservationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObservationRow(
      id: serializer.fromJson<String>(json['id']),
      checkinId: serializer.fromJson<String>(json['checkinId']),
      petId: serializer.fromJson<String>(json['petId']),
      kind: serializer.fromJson<String>(json['kind']),
      valueNum: serializer.fromJson<double?>(json['valueNum']),
      valueCode: serializer.fromJson<String?>(json['valueCode']),
      unit: serializer.fromJson<String?>(json['unit']),
      photoId: serializer.fromJson<String?>(json['photoId']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'checkinId': serializer.toJson<String>(checkinId),
      'petId': serializer.toJson<String>(petId),
      'kind': serializer.toJson<String>(kind),
      'valueNum': serializer.toJson<double?>(valueNum),
      'valueCode': serializer.toJson<String?>(valueCode),
      'unit': serializer.toJson<String?>(unit),
      'photoId': serializer.toJson<String?>(photoId),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ObservationRow copyWith({
    String? id,
    String? checkinId,
    String? petId,
    String? kind,
    Value<double?> valueNum = const Value.absent(),
    Value<String?> valueCode = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    Value<String?> photoId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ObservationRow(
    id: id ?? this.id,
    checkinId: checkinId ?? this.checkinId,
    petId: petId ?? this.petId,
    kind: kind ?? this.kind,
    valueNum: valueNum.present ? valueNum.value : this.valueNum,
    valueCode: valueCode.present ? valueCode.value : this.valueCode,
    unit: unit.present ? unit.value : this.unit,
    photoId: photoId.present ? photoId.value : this.photoId,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ObservationRow copyWithCompanion(ObservationsCompanion data) {
    return ObservationRow(
      id: data.id.present ? data.id.value : this.id,
      checkinId: data.checkinId.present ? data.checkinId.value : this.checkinId,
      petId: data.petId.present ? data.petId.value : this.petId,
      kind: data.kind.present ? data.kind.value : this.kind,
      valueNum: data.valueNum.present ? data.valueNum.value : this.valueNum,
      valueCode: data.valueCode.present ? data.valueCode.value : this.valueCode,
      unit: data.unit.present ? data.unit.value : this.unit,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObservationRow(')
          ..write('id: $id, ')
          ..write('checkinId: $checkinId, ')
          ..write('petId: $petId, ')
          ..write('kind: $kind, ')
          ..write('valueNum: $valueNum, ')
          ..write('valueCode: $valueCode, ')
          ..write('unit: $unit, ')
          ..write('photoId: $photoId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    checkinId,
    petId,
    kind,
    valueNum,
    valueCode,
    unit,
    photoId,
    note,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObservationRow &&
          other.id == this.id &&
          other.checkinId == this.checkinId &&
          other.petId == this.petId &&
          other.kind == this.kind &&
          other.valueNum == this.valueNum &&
          other.valueCode == this.valueCode &&
          other.unit == this.unit &&
          other.photoId == this.photoId &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ObservationsCompanion extends UpdateCompanion<ObservationRow> {
  final Value<String> id;
  final Value<String> checkinId;
  final Value<String> petId;
  final Value<String> kind;
  final Value<double?> valueNum;
  final Value<String?> valueCode;
  final Value<String?> unit;
  final Value<String?> photoId;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ObservationsCompanion({
    this.id = const Value.absent(),
    this.checkinId = const Value.absent(),
    this.petId = const Value.absent(),
    this.kind = const Value.absent(),
    this.valueNum = const Value.absent(),
    this.valueCode = const Value.absent(),
    this.unit = const Value.absent(),
    this.photoId = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObservationsCompanion.insert({
    required String id,
    required String checkinId,
    required String petId,
    required String kind,
    this.valueNum = const Value.absent(),
    this.valueCode = const Value.absent(),
    this.unit = const Value.absent(),
    this.photoId = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       checkinId = Value(checkinId),
       petId = Value(petId),
       kind = Value(kind),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ObservationRow> custom({
    Expression<String>? id,
    Expression<String>? checkinId,
    Expression<String>? petId,
    Expression<String>? kind,
    Expression<double>? valueNum,
    Expression<String>? valueCode,
    Expression<String>? unit,
    Expression<String>? photoId,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (checkinId != null) 'checkin_id': checkinId,
      if (petId != null) 'pet_id': petId,
      if (kind != null) 'kind': kind,
      if (valueNum != null) 'value_num': valueNum,
      if (valueCode != null) 'value_code': valueCode,
      if (unit != null) 'unit': unit,
      if (photoId != null) 'photo_id': photoId,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? checkinId,
    Value<String>? petId,
    Value<String>? kind,
    Value<double?>? valueNum,
    Value<String?>? valueCode,
    Value<String?>? unit,
    Value<String?>? photoId,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ObservationsCompanion(
      id: id ?? this.id,
      checkinId: checkinId ?? this.checkinId,
      petId: petId ?? this.petId,
      kind: kind ?? this.kind,
      valueNum: valueNum ?? this.valueNum,
      valueCode: valueCode ?? this.valueCode,
      unit: unit ?? this.unit,
      photoId: photoId ?? this.photoId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (checkinId.present) {
      map['checkin_id'] = Variable<String>(checkinId.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (valueNum.present) {
      map['value_num'] = Variable<double>(valueNum.value);
    }
    if (valueCode.present) {
      map['value_code'] = Variable<String>(valueCode.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('ObservationsCompanion(')
          ..write('id: $id, ')
          ..write('checkinId: $checkinId, ')
          ..write('petId: $petId, ')
          ..write('kind: $kind, ')
          ..write('valueNum: $valueNum, ')
          ..write('valueCode: $valueCode, ')
          ..write('unit: $unit, ')
          ..write('photoId: $photoId, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BaselinesTable extends Baselines
    with TableInfo<$BaselinesTable, BaselineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BaselinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medianMeta = const VerificationMeta('median');
  @override
  late final GeneratedColumn<double> median = GeneratedColumn<double>(
    'median',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lowMeta = const VerificationMeta('low');
  @override
  late final GeneratedColumn<double> low = GeneratedColumn<double>(
    'low',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _highMeta = const VerificationMeta('high');
  @override
  late final GeneratedColumn<double> high = GeneratedColumn<double>(
    'high',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _windowDaysMeta = const VerificationMeta(
    'windowDays',
  );
  @override
  late final GeneratedColumn<int> windowDays = GeneratedColumn<int>(
    'window_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sampleCountMeta = const VerificationMeta(
    'sampleCount',
  );
  @override
  late final GeneratedColumn<int> sampleCount = GeneratedColumn<int>(
    'sample_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latestSampleAtMeta = const VerificationMeta(
    'latestSampleAt',
  );
  @override
  late final GeneratedColumn<DateTime> latestSampleAt =
      GeneratedColumn<DateTime>(
        'latest_sample_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _computedAtMeta = const VerificationMeta(
    'computedAt',
  );
  @override
  late final GeneratedColumn<DateTime> computedAt = GeneratedColumn<DateTime>(
    'computed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _algorithmVersionMeta = const VerificationMeta(
    'algorithmVersion',
  );
  @override
  late final GeneratedColumn<String> algorithmVersion = GeneratedColumn<String>(
    'algorithm_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    petId,
    kind,
    unit,
    status,
    median,
    low,
    high,
    windowDays,
    sampleCount,
    latestSampleAt,
    computedAt,
    algorithmVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'baselines';
  @override
  VerificationContext validateIntegrity(
    Insertable<BaselineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('median')) {
      context.handle(
        _medianMeta,
        median.isAcceptableOrUnknown(data['median']!, _medianMeta),
      );
    }
    if (data.containsKey('low')) {
      context.handle(
        _lowMeta,
        low.isAcceptableOrUnknown(data['low']!, _lowMeta),
      );
    }
    if (data.containsKey('high')) {
      context.handle(
        _highMeta,
        high.isAcceptableOrUnknown(data['high']!, _highMeta),
      );
    }
    if (data.containsKey('window_days')) {
      context.handle(
        _windowDaysMeta,
        windowDays.isAcceptableOrUnknown(data['window_days']!, _windowDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_windowDaysMeta);
    }
    if (data.containsKey('sample_count')) {
      context.handle(
        _sampleCountMeta,
        sampleCount.isAcceptableOrUnknown(
          data['sample_count']!,
          _sampleCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sampleCountMeta);
    }
    if (data.containsKey('latest_sample_at')) {
      context.handle(
        _latestSampleAtMeta,
        latestSampleAt.isAcceptableOrUnknown(
          data['latest_sample_at']!,
          _latestSampleAtMeta,
        ),
      );
    }
    if (data.containsKey('computed_at')) {
      context.handle(
        _computedAtMeta,
        computedAt.isAcceptableOrUnknown(data['computed_at']!, _computedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_computedAtMeta);
    }
    if (data.containsKey('algorithm_version')) {
      context.handle(
        _algorithmVersionMeta,
        algorithmVersion.isAcceptableOrUnknown(
          data['algorithm_version']!,
          _algorithmVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_algorithmVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {petId, kind, unit};
  @override
  BaselineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BaselineRow(
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      median: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}median'],
      ),
      low: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}low'],
      ),
      high: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}high'],
      ),
      windowDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}window_days'],
      )!,
      sampleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_count'],
      )!,
      latestSampleAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}latest_sample_at'],
      ),
      computedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}computed_at'],
      )!,
      algorithmVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}algorithm_version'],
      )!,
    );
  }

  @override
  $BaselinesTable createAlias(String alias) {
    return $BaselinesTable(attachedDatabase, alias);
  }
}

class BaselineRow extends DataClass implements Insertable<BaselineRow> {
  /// The pet.
  final String petId;

  /// Metric code.
  final String kind;

  /// Unit or scale; empty when none. Part of the key because values in
  /// different units are never mixed.
  final String unit;

  /// `building` or `ready`.
  final String status;

  /// Median of the daily values; null while building.
  final double? median;

  /// Low end of the usual range; null while building.
  final double? low;

  /// High end of the usual range; null while building.
  final double? high;

  /// Window length in days.
  final int windowDays;

  /// Days with data in the window.
  final int sampleCount;

  /// Newest data point used (UTC).
  final DateTime? latestSampleAt;

  /// When it was computed (UTC).
  final DateTime computedAt;

  /// Baseline algorithm version.
  final String algorithmVersion;
  const BaselineRow({
    required this.petId,
    required this.kind,
    required this.unit,
    required this.status,
    this.median,
    this.low,
    this.high,
    required this.windowDays,
    required this.sampleCount,
    this.latestSampleAt,
    required this.computedAt,
    required this.algorithmVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pet_id'] = Variable<String>(petId);
    map['kind'] = Variable<String>(kind);
    map['unit'] = Variable<String>(unit);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || median != null) {
      map['median'] = Variable<double>(median);
    }
    if (!nullToAbsent || low != null) {
      map['low'] = Variable<double>(low);
    }
    if (!nullToAbsent || high != null) {
      map['high'] = Variable<double>(high);
    }
    map['window_days'] = Variable<int>(windowDays);
    map['sample_count'] = Variable<int>(sampleCount);
    if (!nullToAbsent || latestSampleAt != null) {
      map['latest_sample_at'] = Variable<DateTime>(latestSampleAt);
    }
    map['computed_at'] = Variable<DateTime>(computedAt);
    map['algorithm_version'] = Variable<String>(algorithmVersion);
    return map;
  }

  BaselinesCompanion toCompanion(bool nullToAbsent) {
    return BaselinesCompanion(
      petId: Value(petId),
      kind: Value(kind),
      unit: Value(unit),
      status: Value(status),
      median: median == null && nullToAbsent
          ? const Value.absent()
          : Value(median),
      low: low == null && nullToAbsent ? const Value.absent() : Value(low),
      high: high == null && nullToAbsent ? const Value.absent() : Value(high),
      windowDays: Value(windowDays),
      sampleCount: Value(sampleCount),
      latestSampleAt: latestSampleAt == null && nullToAbsent
          ? const Value.absent()
          : Value(latestSampleAt),
      computedAt: Value(computedAt),
      algorithmVersion: Value(algorithmVersion),
    );
  }

  factory BaselineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BaselineRow(
      petId: serializer.fromJson<String>(json['petId']),
      kind: serializer.fromJson<String>(json['kind']),
      unit: serializer.fromJson<String>(json['unit']),
      status: serializer.fromJson<String>(json['status']),
      median: serializer.fromJson<double?>(json['median']),
      low: serializer.fromJson<double?>(json['low']),
      high: serializer.fromJson<double?>(json['high']),
      windowDays: serializer.fromJson<int>(json['windowDays']),
      sampleCount: serializer.fromJson<int>(json['sampleCount']),
      latestSampleAt: serializer.fromJson<DateTime?>(json['latestSampleAt']),
      computedAt: serializer.fromJson<DateTime>(json['computedAt']),
      algorithmVersion: serializer.fromJson<String>(json['algorithmVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'petId': serializer.toJson<String>(petId),
      'kind': serializer.toJson<String>(kind),
      'unit': serializer.toJson<String>(unit),
      'status': serializer.toJson<String>(status),
      'median': serializer.toJson<double?>(median),
      'low': serializer.toJson<double?>(low),
      'high': serializer.toJson<double?>(high),
      'windowDays': serializer.toJson<int>(windowDays),
      'sampleCount': serializer.toJson<int>(sampleCount),
      'latestSampleAt': serializer.toJson<DateTime?>(latestSampleAt),
      'computedAt': serializer.toJson<DateTime>(computedAt),
      'algorithmVersion': serializer.toJson<String>(algorithmVersion),
    };
  }

  BaselineRow copyWith({
    String? petId,
    String? kind,
    String? unit,
    String? status,
    Value<double?> median = const Value.absent(),
    Value<double?> low = const Value.absent(),
    Value<double?> high = const Value.absent(),
    int? windowDays,
    int? sampleCount,
    Value<DateTime?> latestSampleAt = const Value.absent(),
    DateTime? computedAt,
    String? algorithmVersion,
  }) => BaselineRow(
    petId: petId ?? this.petId,
    kind: kind ?? this.kind,
    unit: unit ?? this.unit,
    status: status ?? this.status,
    median: median.present ? median.value : this.median,
    low: low.present ? low.value : this.low,
    high: high.present ? high.value : this.high,
    windowDays: windowDays ?? this.windowDays,
    sampleCount: sampleCount ?? this.sampleCount,
    latestSampleAt: latestSampleAt.present
        ? latestSampleAt.value
        : this.latestSampleAt,
    computedAt: computedAt ?? this.computedAt,
    algorithmVersion: algorithmVersion ?? this.algorithmVersion,
  );
  BaselineRow copyWithCompanion(BaselinesCompanion data) {
    return BaselineRow(
      petId: data.petId.present ? data.petId.value : this.petId,
      kind: data.kind.present ? data.kind.value : this.kind,
      unit: data.unit.present ? data.unit.value : this.unit,
      status: data.status.present ? data.status.value : this.status,
      median: data.median.present ? data.median.value : this.median,
      low: data.low.present ? data.low.value : this.low,
      high: data.high.present ? data.high.value : this.high,
      windowDays: data.windowDays.present
          ? data.windowDays.value
          : this.windowDays,
      sampleCount: data.sampleCount.present
          ? data.sampleCount.value
          : this.sampleCount,
      latestSampleAt: data.latestSampleAt.present
          ? data.latestSampleAt.value
          : this.latestSampleAt,
      computedAt: data.computedAt.present
          ? data.computedAt.value
          : this.computedAt,
      algorithmVersion: data.algorithmVersion.present
          ? data.algorithmVersion.value
          : this.algorithmVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BaselineRow(')
          ..write('petId: $petId, ')
          ..write('kind: $kind, ')
          ..write('unit: $unit, ')
          ..write('status: $status, ')
          ..write('median: $median, ')
          ..write('low: $low, ')
          ..write('high: $high, ')
          ..write('windowDays: $windowDays, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('latestSampleAt: $latestSampleAt, ')
          ..write('computedAt: $computedAt, ')
          ..write('algorithmVersion: $algorithmVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    petId,
    kind,
    unit,
    status,
    median,
    low,
    high,
    windowDays,
    sampleCount,
    latestSampleAt,
    computedAt,
    algorithmVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BaselineRow &&
          other.petId == this.petId &&
          other.kind == this.kind &&
          other.unit == this.unit &&
          other.status == this.status &&
          other.median == this.median &&
          other.low == this.low &&
          other.high == this.high &&
          other.windowDays == this.windowDays &&
          other.sampleCount == this.sampleCount &&
          other.latestSampleAt == this.latestSampleAt &&
          other.computedAt == this.computedAt &&
          other.algorithmVersion == this.algorithmVersion);
}

class BaselinesCompanion extends UpdateCompanion<BaselineRow> {
  final Value<String> petId;
  final Value<String> kind;
  final Value<String> unit;
  final Value<String> status;
  final Value<double?> median;
  final Value<double?> low;
  final Value<double?> high;
  final Value<int> windowDays;
  final Value<int> sampleCount;
  final Value<DateTime?> latestSampleAt;
  final Value<DateTime> computedAt;
  final Value<String> algorithmVersion;
  final Value<int> rowid;
  const BaselinesCompanion({
    this.petId = const Value.absent(),
    this.kind = const Value.absent(),
    this.unit = const Value.absent(),
    this.status = const Value.absent(),
    this.median = const Value.absent(),
    this.low = const Value.absent(),
    this.high = const Value.absent(),
    this.windowDays = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.latestSampleAt = const Value.absent(),
    this.computedAt = const Value.absent(),
    this.algorithmVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BaselinesCompanion.insert({
    required String petId,
    required String kind,
    this.unit = const Value.absent(),
    required String status,
    this.median = const Value.absent(),
    this.low = const Value.absent(),
    this.high = const Value.absent(),
    required int windowDays,
    required int sampleCount,
    this.latestSampleAt = const Value.absent(),
    required DateTime computedAt,
    required String algorithmVersion,
    this.rowid = const Value.absent(),
  }) : petId = Value(petId),
       kind = Value(kind),
       status = Value(status),
       windowDays = Value(windowDays),
       sampleCount = Value(sampleCount),
       computedAt = Value(computedAt),
       algorithmVersion = Value(algorithmVersion);
  static Insertable<BaselineRow> custom({
    Expression<String>? petId,
    Expression<String>? kind,
    Expression<String>? unit,
    Expression<String>? status,
    Expression<double>? median,
    Expression<double>? low,
    Expression<double>? high,
    Expression<int>? windowDays,
    Expression<int>? sampleCount,
    Expression<DateTime>? latestSampleAt,
    Expression<DateTime>? computedAt,
    Expression<String>? algorithmVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (petId != null) 'pet_id': petId,
      if (kind != null) 'kind': kind,
      if (unit != null) 'unit': unit,
      if (status != null) 'status': status,
      if (median != null) 'median': median,
      if (low != null) 'low': low,
      if (high != null) 'high': high,
      if (windowDays != null) 'window_days': windowDays,
      if (sampleCount != null) 'sample_count': sampleCount,
      if (latestSampleAt != null) 'latest_sample_at': latestSampleAt,
      if (computedAt != null) 'computed_at': computedAt,
      if (algorithmVersion != null) 'algorithm_version': algorithmVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BaselinesCompanion copyWith({
    Value<String>? petId,
    Value<String>? kind,
    Value<String>? unit,
    Value<String>? status,
    Value<double?>? median,
    Value<double?>? low,
    Value<double?>? high,
    Value<int>? windowDays,
    Value<int>? sampleCount,
    Value<DateTime?>? latestSampleAt,
    Value<DateTime>? computedAt,
    Value<String>? algorithmVersion,
    Value<int>? rowid,
  }) {
    return BaselinesCompanion(
      petId: petId ?? this.petId,
      kind: kind ?? this.kind,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      median: median ?? this.median,
      low: low ?? this.low,
      high: high ?? this.high,
      windowDays: windowDays ?? this.windowDays,
      sampleCount: sampleCount ?? this.sampleCount,
      latestSampleAt: latestSampleAt ?? this.latestSampleAt,
      computedAt: computedAt ?? this.computedAt,
      algorithmVersion: algorithmVersion ?? this.algorithmVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (median.present) {
      map['median'] = Variable<double>(median.value);
    }
    if (low.present) {
      map['low'] = Variable<double>(low.value);
    }
    if (high.present) {
      map['high'] = Variable<double>(high.value);
    }
    if (windowDays.present) {
      map['window_days'] = Variable<int>(windowDays.value);
    }
    if (sampleCount.present) {
      map['sample_count'] = Variable<int>(sampleCount.value);
    }
    if (latestSampleAt.present) {
      map['latest_sample_at'] = Variable<DateTime>(latestSampleAt.value);
    }
    if (computedAt.present) {
      map['computed_at'] = Variable<DateTime>(computedAt.value);
    }
    if (algorithmVersion.present) {
      map['algorithm_version'] = Variable<String>(algorithmVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BaselinesCompanion(')
          ..write('petId: $petId, ')
          ..write('kind: $kind, ')
          ..write('unit: $unit, ')
          ..write('status: $status, ')
          ..write('median: $median, ')
          ..write('low: $low, ')
          ..write('high: $high, ')
          ..write('windowDays: $windowDays, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('latestSampleAt: $latestSampleAt, ')
          ..write('computedAt: $computedAt, ')
          ..write('algorithmVersion: $algorithmVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlertsTable extends Alerts with TableInfo<$AlertsTable, AlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  @override
  late final GeneratedColumn<String> ruleId = GeneratedColumn<String>(
    'rule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ruleVersionMeta = const VerificationMeta(
    'ruleVersion',
  );
  @override
  late final GeneratedColumn<String> ruleVersion = GeneratedColumn<String>(
    'rule_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<String> engineVersion = GeneratedColumn<String>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggeredAtMeta = const VerificationMeta(
    'triggeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> triggeredAt = GeneratedColumn<DateTime>(
    'triggered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acknowledgedAtMeta = const VerificationMeta(
    'acknowledgedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acknowledgedAt =
      GeneratedColumn<DateTime>(
        'acknowledged_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _triageSessionIdMeta = const VerificationMeta(
    'triageSessionId',
  );
  @override
  late final GeneratedColumn<String> triageSessionId = GeneratedColumn<String>(
    'triage_session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    ruleId,
    ruleVersion,
    engineVersion,
    level,
    triggeredAt,
    acknowledgedAt,
    triageSessionId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('rule_id')) {
      context.handle(
        _ruleIdMeta,
        ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleIdMeta);
    }
    if (data.containsKey('rule_version')) {
      context.handle(
        _ruleVersionMeta,
        ruleVersion.isAcceptableOrUnknown(
          data['rule_version']!,
          _ruleVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ruleVersionMeta);
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('triggered_at')) {
      context.handle(
        _triggeredAtMeta,
        triggeredAt.isAcceptableOrUnknown(
          data['triggered_at']!,
          _triggeredAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggeredAtMeta);
    }
    if (data.containsKey('acknowledged_at')) {
      context.handle(
        _acknowledgedAtMeta,
        acknowledgedAt.isAcceptableOrUnknown(
          data['acknowledged_at']!,
          _acknowledgedAtMeta,
        ),
      );
    }
    if (data.containsKey('triage_session_id')) {
      context.handle(
        _triageSessionIdMeta,
        triageSessionId.isAcceptableOrUnknown(
          data['triage_session_id']!,
          _triageSessionIdMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      ruleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_id'],
      )!,
      ruleVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_version'],
      )!,
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_version'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      triggeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}triggered_at'],
      )!,
      acknowledgedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}acknowledged_at'],
      ),
      triageSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}triage_session_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AlertsTable createAlias(String alias) {
    return $AlertsTable(attachedDatabase, alias);
  }
}

class AlertRow extends DataClass implements Insertable<AlertRow> {
  /// UUID v7.
  final String id;

  /// The pet.
  final String petId;

  /// Rule ID (S7).
  final String ruleId;

  /// Rule version (S7).
  final String ruleVersion;

  /// Engine version that evaluated the rule (S7).
  final String engineVersion;

  /// `emergency`, `urgent` or `monitor`.
  final String level;

  /// When it was raised (UTC).
  final DateTime triggeredAt;

  /// When the owner acknowledged it (UTC).
  final DateTime? acknowledgedAt;

  /// Triage session started from it (M0.6).
  final String? triageSessionId;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const AlertRow({
    required this.id,
    required this.petId,
    required this.ruleId,
    required this.ruleVersion,
    required this.engineVersion,
    required this.level,
    required this.triggeredAt,
    this.acknowledgedAt,
    this.triageSessionId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['rule_id'] = Variable<String>(ruleId);
    map['rule_version'] = Variable<String>(ruleVersion);
    map['engine_version'] = Variable<String>(engineVersion);
    map['level'] = Variable<String>(level);
    map['triggered_at'] = Variable<DateTime>(triggeredAt);
    if (!nullToAbsent || acknowledgedAt != null) {
      map['acknowledged_at'] = Variable<DateTime>(acknowledgedAt);
    }
    if (!nullToAbsent || triageSessionId != null) {
      map['triage_session_id'] = Variable<String>(triageSessionId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AlertsCompanion toCompanion(bool nullToAbsent) {
    return AlertsCompanion(
      id: Value(id),
      petId: Value(petId),
      ruleId: Value(ruleId),
      ruleVersion: Value(ruleVersion),
      engineVersion: Value(engineVersion),
      level: Value(level),
      triggeredAt: Value(triggeredAt),
      acknowledgedAt: acknowledgedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(acknowledgedAt),
      triageSessionId: triageSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(triageSessionId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AlertRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      ruleId: serializer.fromJson<String>(json['ruleId']),
      ruleVersion: serializer.fromJson<String>(json['ruleVersion']),
      engineVersion: serializer.fromJson<String>(json['engineVersion']),
      level: serializer.fromJson<String>(json['level']),
      triggeredAt: serializer.fromJson<DateTime>(json['triggeredAt']),
      acknowledgedAt: serializer.fromJson<DateTime?>(json['acknowledgedAt']),
      triageSessionId: serializer.fromJson<String?>(json['triageSessionId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'ruleId': serializer.toJson<String>(ruleId),
      'ruleVersion': serializer.toJson<String>(ruleVersion),
      'engineVersion': serializer.toJson<String>(engineVersion),
      'level': serializer.toJson<String>(level),
      'triggeredAt': serializer.toJson<DateTime>(triggeredAt),
      'acknowledgedAt': serializer.toJson<DateTime?>(acknowledgedAt),
      'triageSessionId': serializer.toJson<String?>(triageSessionId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AlertRow copyWith({
    String? id,
    String? petId,
    String? ruleId,
    String? ruleVersion,
    String? engineVersion,
    String? level,
    DateTime? triggeredAt,
    Value<DateTime?> acknowledgedAt = const Value.absent(),
    Value<String?> triageSessionId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => AlertRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    ruleId: ruleId ?? this.ruleId,
    ruleVersion: ruleVersion ?? this.ruleVersion,
    engineVersion: engineVersion ?? this.engineVersion,
    level: level ?? this.level,
    triggeredAt: triggeredAt ?? this.triggeredAt,
    acknowledgedAt: acknowledgedAt.present
        ? acknowledgedAt.value
        : this.acknowledgedAt,
    triageSessionId: triageSessionId.present
        ? triageSessionId.value
        : this.triageSessionId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AlertRow copyWithCompanion(AlertsCompanion data) {
    return AlertRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      ruleId: data.ruleId.present ? data.ruleId.value : this.ruleId,
      ruleVersion: data.ruleVersion.present
          ? data.ruleVersion.value
          : this.ruleVersion,
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
      level: data.level.present ? data.level.value : this.level,
      triggeredAt: data.triggeredAt.present
          ? data.triggeredAt.value
          : this.triggeredAt,
      acknowledgedAt: data.acknowledgedAt.present
          ? data.acknowledgedAt.value
          : this.acknowledgedAt,
      triageSessionId: data.triageSessionId.present
          ? data.triageSessionId.value
          : this.triageSessionId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('ruleId: $ruleId, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('level: $level, ')
          ..write('triggeredAt: $triggeredAt, ')
          ..write('acknowledgedAt: $acknowledgedAt, ')
          ..write('triageSessionId: $triageSessionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    ruleId,
    ruleVersion,
    engineVersion,
    level,
    triggeredAt,
    acknowledgedAt,
    triageSessionId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.ruleId == this.ruleId &&
          other.ruleVersion == this.ruleVersion &&
          other.engineVersion == this.engineVersion &&
          other.level == this.level &&
          other.triggeredAt == this.triggeredAt &&
          other.acknowledgedAt == this.acknowledgedAt &&
          other.triageSessionId == this.triageSessionId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AlertsCompanion extends UpdateCompanion<AlertRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> ruleId;
  final Value<String> ruleVersion;
  final Value<String> engineVersion;
  final Value<String> level;
  final Value<DateTime> triggeredAt;
  final Value<DateTime?> acknowledgedAt;
  final Value<String?> triageSessionId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AlertsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.ruleId = const Value.absent(),
    this.ruleVersion = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.level = const Value.absent(),
    this.triggeredAt = const Value.absent(),
    this.acknowledgedAt = const Value.absent(),
    this.triageSessionId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlertsCompanion.insert({
    required String id,
    required String petId,
    required String ruleId,
    required String ruleVersion,
    required String engineVersion,
    required String level,
    required DateTime triggeredAt,
    this.acknowledgedAt = const Value.absent(),
    this.triageSessionId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       ruleId = Value(ruleId),
       ruleVersion = Value(ruleVersion),
       engineVersion = Value(engineVersion),
       level = Value(level),
       triggeredAt = Value(triggeredAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AlertRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? ruleId,
    Expression<String>? ruleVersion,
    Expression<String>? engineVersion,
    Expression<String>? level,
    Expression<DateTime>? triggeredAt,
    Expression<DateTime>? acknowledgedAt,
    Expression<String>? triageSessionId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (ruleId != null) 'rule_id': ruleId,
      if (ruleVersion != null) 'rule_version': ruleVersion,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (level != null) 'level': level,
      if (triggeredAt != null) 'triggered_at': triggeredAt,
      if (acknowledgedAt != null) 'acknowledged_at': acknowledgedAt,
      if (triageSessionId != null) 'triage_session_id': triageSessionId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlertsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? ruleId,
    Value<String>? ruleVersion,
    Value<String>? engineVersion,
    Value<String>? level,
    Value<DateTime>? triggeredAt,
    Value<DateTime?>? acknowledgedAt,
    Value<String?>? triageSessionId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AlertsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      ruleId: ruleId ?? this.ruleId,
      ruleVersion: ruleVersion ?? this.ruleVersion,
      engineVersion: engineVersion ?? this.engineVersion,
      level: level ?? this.level,
      triggeredAt: triggeredAt ?? this.triggeredAt,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      triageSessionId: triageSessionId ?? this.triageSessionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (ruleId.present) {
      map['rule_id'] = Variable<String>(ruleId.value);
    }
    if (ruleVersion.present) {
      map['rule_version'] = Variable<String>(ruleVersion.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<String>(engineVersion.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (triggeredAt.present) {
      map['triggered_at'] = Variable<DateTime>(triggeredAt.value);
    }
    if (acknowledgedAt.present) {
      map['acknowledged_at'] = Variable<DateTime>(acknowledgedAt.value);
    }
    if (triageSessionId.present) {
      map['triage_session_id'] = Variable<String>(triageSessionId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('AlertsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('ruleId: $ruleId, ')
          ..write('ruleVersion: $ruleVersion, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('level: $level, ')
          ..write('triggeredAt: $triggeredAt, ')
          ..write('acknowledgedAt: $acknowledgedAt, ')
          ..write('triageSessionId: $triageSessionId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TriageSessionsTable extends TriageSessions
    with TableInfo<$TriageSessionsTable, TriageSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TriageSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _workflowVersionMeta = const VerificationMeta(
    'workflowVersion',
  );
  @override
  late final GeneratedColumn<String> workflowVersion = GeneratedColumn<String>(
    'workflow_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<String> engineVersion = GeneratedColumn<String>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryMeta = const VerificationMeta('entry');
  @override
  late final GeneratedColumn<String> entry = GeneratedColumn<String>(
    'entry',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<String> steps = GeneratedColumn<String>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultLevelMeta = const VerificationMeta(
    'resultLevel',
  );
  @override
  late final GeneratedColumn<String> resultLevel = GeneratedColumn<String>(
    'result_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _candidatesMeta = const VerificationMeta(
    'candidates',
  );
  @override
  late final GeneratedColumn<String> candidates = GeneratedColumn<String>(
    'candidates',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _ruleRefsMeta = const VerificationMeta(
    'ruleRefs',
  );
  @override
  late final GeneratedColumn<String> ruleRefs = GeneratedColumn<String>(
    'rule_refs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moduleRefsMeta = const VerificationMeta(
    'moduleRefs',
  );
  @override
  late final GeneratedColumn<String> moduleRefs = GeneratedColumn<String>(
    'module_refs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _followUpAtMeta = const VerificationMeta(
    'followUpAt',
  );
  @override
  late final GeneratedColumn<DateTime> followUpAt = GeneratedColumn<DateTime>(
    'follow_up_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _followUpProvisionalMeta =
      const VerificationMeta('followUpProvisional');
  @override
  late final GeneratedColumn<bool> followUpProvisional = GeneratedColumn<bool>(
    'follow_up_provisional',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("follow_up_provisional" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    workflowVersion,
    engineVersion,
    entry,
    steps,
    resultLevel,
    candidates,
    ruleRefs,
    moduleRefs,
    followUpAt,
    followUpProvisional,
    outcome,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'triage_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TriageSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('workflow_version')) {
      context.handle(
        _workflowVersionMeta,
        workflowVersion.isAcceptableOrUnknown(
          data['workflow_version']!,
          _workflowVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workflowVersionMeta);
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    if (data.containsKey('entry')) {
      context.handle(
        _entryMeta,
        entry.isAcceptableOrUnknown(data['entry']!, _entryMeta),
      );
    } else if (isInserting) {
      context.missing(_entryMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    if (data.containsKey('result_level')) {
      context.handle(
        _resultLevelMeta,
        resultLevel.isAcceptableOrUnknown(
          data['result_level']!,
          _resultLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resultLevelMeta);
    }
    if (data.containsKey('candidates')) {
      context.handle(
        _candidatesMeta,
        candidates.isAcceptableOrUnknown(data['candidates']!, _candidatesMeta),
      );
    }
    if (data.containsKey('rule_refs')) {
      context.handle(
        _ruleRefsMeta,
        ruleRefs.isAcceptableOrUnknown(data['rule_refs']!, _ruleRefsMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleRefsMeta);
    }
    if (data.containsKey('module_refs')) {
      context.handle(
        _moduleRefsMeta,
        moduleRefs.isAcceptableOrUnknown(data['module_refs']!, _moduleRefsMeta),
      );
    }
    if (data.containsKey('follow_up_at')) {
      context.handle(
        _followUpAtMeta,
        followUpAt.isAcceptableOrUnknown(
          data['follow_up_at']!,
          _followUpAtMeta,
        ),
      );
    }
    if (data.containsKey('follow_up_provisional')) {
      context.handle(
        _followUpProvisionalMeta,
        followUpProvisional.isAcceptableOrUnknown(
          data['follow_up_provisional']!,
          _followUpProvisionalMeta,
        ),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TriageSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TriageSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      workflowVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workflow_version'],
      )!,
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_version'],
      )!,
      entry: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}steps'],
      )!,
      resultLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_level'],
      )!,
      candidates: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}candidates'],
      )!,
      ruleRefs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_refs'],
      )!,
      moduleRefs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}module_refs'],
      )!,
      followUpAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}follow_up_at'],
      ),
      followUpProvisional: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}follow_up_provisional'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TriageSessionsTable createAlias(String alias) {
    return $TriageSessionsTable(attachedDatabase, alias);
  }
}

class TriageSessionRow extends DataClass
    implements Insertable<TriageSessionRow> {
  /// UUID v7.
  final String id;

  /// The pet.
  final String petId;

  /// Workflow name and version, e.g. `w1.red_flags@0.1.0`.
  final String workflowVersion;

  /// Engine version (S7).
  final String engineVersion;

  /// `red_flag`, `alert`, `manual` or `follow_up`.
  final String entry;

  /// JSON: each step's inputs and outputs (answers, reasons).
  final String steps;

  /// `emergency`, `urgent`, `unable` or `monitor`.
  final String resultLevel;

  /// JSON list of candidates; empty until validated modules exist (S4).
  final String candidates;

  /// JSON list of `{id, version}` for every rule consulted (S7).
  final String ruleRefs;

  /// JSON list of `{id, version}` for every module consulted (S7).
  final String moduleRefs;

  /// When to check again (UTC). Required for `monitor`.
  final DateTime? followUpAt;

  /// Whether [followUpAt] is provisional (interval not yet reviewed).
  final bool followUpProvisional;

  /// JSON outcome reported later, e.g. `{"follow_up": "improved"}`.
  final String? outcome;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const TriageSessionRow({
    required this.id,
    required this.petId,
    required this.workflowVersion,
    required this.engineVersion,
    required this.entry,
    required this.steps,
    required this.resultLevel,
    required this.candidates,
    required this.ruleRefs,
    required this.moduleRefs,
    this.followUpAt,
    required this.followUpProvisional,
    this.outcome,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['workflow_version'] = Variable<String>(workflowVersion);
    map['engine_version'] = Variable<String>(engineVersion);
    map['entry'] = Variable<String>(entry);
    map['steps'] = Variable<String>(steps);
    map['result_level'] = Variable<String>(resultLevel);
    map['candidates'] = Variable<String>(candidates);
    map['rule_refs'] = Variable<String>(ruleRefs);
    map['module_refs'] = Variable<String>(moduleRefs);
    if (!nullToAbsent || followUpAt != null) {
      map['follow_up_at'] = Variable<DateTime>(followUpAt);
    }
    map['follow_up_provisional'] = Variable<bool>(followUpProvisional);
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TriageSessionsCompanion toCompanion(bool nullToAbsent) {
    return TriageSessionsCompanion(
      id: Value(id),
      petId: Value(petId),
      workflowVersion: Value(workflowVersion),
      engineVersion: Value(engineVersion),
      entry: Value(entry),
      steps: Value(steps),
      resultLevel: Value(resultLevel),
      candidates: Value(candidates),
      ruleRefs: Value(ruleRefs),
      moduleRefs: Value(moduleRefs),
      followUpAt: followUpAt == null && nullToAbsent
          ? const Value.absent()
          : Value(followUpAt),
      followUpProvisional: Value(followUpProvisional),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TriageSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TriageSessionRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      workflowVersion: serializer.fromJson<String>(json['workflowVersion']),
      engineVersion: serializer.fromJson<String>(json['engineVersion']),
      entry: serializer.fromJson<String>(json['entry']),
      steps: serializer.fromJson<String>(json['steps']),
      resultLevel: serializer.fromJson<String>(json['resultLevel']),
      candidates: serializer.fromJson<String>(json['candidates']),
      ruleRefs: serializer.fromJson<String>(json['ruleRefs']),
      moduleRefs: serializer.fromJson<String>(json['moduleRefs']),
      followUpAt: serializer.fromJson<DateTime?>(json['followUpAt']),
      followUpProvisional: serializer.fromJson<bool>(
        json['followUpProvisional'],
      ),
      outcome: serializer.fromJson<String?>(json['outcome']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'workflowVersion': serializer.toJson<String>(workflowVersion),
      'engineVersion': serializer.toJson<String>(engineVersion),
      'entry': serializer.toJson<String>(entry),
      'steps': serializer.toJson<String>(steps),
      'resultLevel': serializer.toJson<String>(resultLevel),
      'candidates': serializer.toJson<String>(candidates),
      'ruleRefs': serializer.toJson<String>(ruleRefs),
      'moduleRefs': serializer.toJson<String>(moduleRefs),
      'followUpAt': serializer.toJson<DateTime?>(followUpAt),
      'followUpProvisional': serializer.toJson<bool>(followUpProvisional),
      'outcome': serializer.toJson<String?>(outcome),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TriageSessionRow copyWith({
    String? id,
    String? petId,
    String? workflowVersion,
    String? engineVersion,
    String? entry,
    String? steps,
    String? resultLevel,
    String? candidates,
    String? ruleRefs,
    String? moduleRefs,
    Value<DateTime?> followUpAt = const Value.absent(),
    bool? followUpProvisional,
    Value<String?> outcome = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TriageSessionRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    workflowVersion: workflowVersion ?? this.workflowVersion,
    engineVersion: engineVersion ?? this.engineVersion,
    entry: entry ?? this.entry,
    steps: steps ?? this.steps,
    resultLevel: resultLevel ?? this.resultLevel,
    candidates: candidates ?? this.candidates,
    ruleRefs: ruleRefs ?? this.ruleRefs,
    moduleRefs: moduleRefs ?? this.moduleRefs,
    followUpAt: followUpAt.present ? followUpAt.value : this.followUpAt,
    followUpProvisional: followUpProvisional ?? this.followUpProvisional,
    outcome: outcome.present ? outcome.value : this.outcome,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TriageSessionRow copyWithCompanion(TriageSessionsCompanion data) {
    return TriageSessionRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      workflowVersion: data.workflowVersion.present
          ? data.workflowVersion.value
          : this.workflowVersion,
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
      entry: data.entry.present ? data.entry.value : this.entry,
      steps: data.steps.present ? data.steps.value : this.steps,
      resultLevel: data.resultLevel.present
          ? data.resultLevel.value
          : this.resultLevel,
      candidates: data.candidates.present
          ? data.candidates.value
          : this.candidates,
      ruleRefs: data.ruleRefs.present ? data.ruleRefs.value : this.ruleRefs,
      moduleRefs: data.moduleRefs.present
          ? data.moduleRefs.value
          : this.moduleRefs,
      followUpAt: data.followUpAt.present
          ? data.followUpAt.value
          : this.followUpAt,
      followUpProvisional: data.followUpProvisional.present
          ? data.followUpProvisional.value
          : this.followUpProvisional,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TriageSessionRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('workflowVersion: $workflowVersion, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('entry: $entry, ')
          ..write('steps: $steps, ')
          ..write('resultLevel: $resultLevel, ')
          ..write('candidates: $candidates, ')
          ..write('ruleRefs: $ruleRefs, ')
          ..write('moduleRefs: $moduleRefs, ')
          ..write('followUpAt: $followUpAt, ')
          ..write('followUpProvisional: $followUpProvisional, ')
          ..write('outcome: $outcome, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    workflowVersion,
    engineVersion,
    entry,
    steps,
    resultLevel,
    candidates,
    ruleRefs,
    moduleRefs,
    followUpAt,
    followUpProvisional,
    outcome,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TriageSessionRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.workflowVersion == this.workflowVersion &&
          other.engineVersion == this.engineVersion &&
          other.entry == this.entry &&
          other.steps == this.steps &&
          other.resultLevel == this.resultLevel &&
          other.candidates == this.candidates &&
          other.ruleRefs == this.ruleRefs &&
          other.moduleRefs == this.moduleRefs &&
          other.followUpAt == this.followUpAt &&
          other.followUpProvisional == this.followUpProvisional &&
          other.outcome == this.outcome &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TriageSessionsCompanion extends UpdateCompanion<TriageSessionRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> workflowVersion;
  final Value<String> engineVersion;
  final Value<String> entry;
  final Value<String> steps;
  final Value<String> resultLevel;
  final Value<String> candidates;
  final Value<String> ruleRefs;
  final Value<String> moduleRefs;
  final Value<DateTime?> followUpAt;
  final Value<bool> followUpProvisional;
  final Value<String?> outcome;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TriageSessionsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.workflowVersion = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.entry = const Value.absent(),
    this.steps = const Value.absent(),
    this.resultLevel = const Value.absent(),
    this.candidates = const Value.absent(),
    this.ruleRefs = const Value.absent(),
    this.moduleRefs = const Value.absent(),
    this.followUpAt = const Value.absent(),
    this.followUpProvisional = const Value.absent(),
    this.outcome = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TriageSessionsCompanion.insert({
    required String id,
    required String petId,
    required String workflowVersion,
    required String engineVersion,
    required String entry,
    required String steps,
    required String resultLevel,
    this.candidates = const Value.absent(),
    required String ruleRefs,
    this.moduleRefs = const Value.absent(),
    this.followUpAt = const Value.absent(),
    this.followUpProvisional = const Value.absent(),
    this.outcome = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       workflowVersion = Value(workflowVersion),
       engineVersion = Value(engineVersion),
       entry = Value(entry),
       steps = Value(steps),
       resultLevel = Value(resultLevel),
       ruleRefs = Value(ruleRefs),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TriageSessionRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? workflowVersion,
    Expression<String>? engineVersion,
    Expression<String>? entry,
    Expression<String>? steps,
    Expression<String>? resultLevel,
    Expression<String>? candidates,
    Expression<String>? ruleRefs,
    Expression<String>? moduleRefs,
    Expression<DateTime>? followUpAt,
    Expression<bool>? followUpProvisional,
    Expression<String>? outcome,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (workflowVersion != null) 'workflow_version': workflowVersion,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (entry != null) 'entry': entry,
      if (steps != null) 'steps': steps,
      if (resultLevel != null) 'result_level': resultLevel,
      if (candidates != null) 'candidates': candidates,
      if (ruleRefs != null) 'rule_refs': ruleRefs,
      if (moduleRefs != null) 'module_refs': moduleRefs,
      if (followUpAt != null) 'follow_up_at': followUpAt,
      if (followUpProvisional != null)
        'follow_up_provisional': followUpProvisional,
      if (outcome != null) 'outcome': outcome,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TriageSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? workflowVersion,
    Value<String>? engineVersion,
    Value<String>? entry,
    Value<String>? steps,
    Value<String>? resultLevel,
    Value<String>? candidates,
    Value<String>? ruleRefs,
    Value<String>? moduleRefs,
    Value<DateTime?>? followUpAt,
    Value<bool>? followUpProvisional,
    Value<String?>? outcome,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TriageSessionsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      workflowVersion: workflowVersion ?? this.workflowVersion,
      engineVersion: engineVersion ?? this.engineVersion,
      entry: entry ?? this.entry,
      steps: steps ?? this.steps,
      resultLevel: resultLevel ?? this.resultLevel,
      candidates: candidates ?? this.candidates,
      ruleRefs: ruleRefs ?? this.ruleRefs,
      moduleRefs: moduleRefs ?? this.moduleRefs,
      followUpAt: followUpAt ?? this.followUpAt,
      followUpProvisional: followUpProvisional ?? this.followUpProvisional,
      outcome: outcome ?? this.outcome,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (workflowVersion.present) {
      map['workflow_version'] = Variable<String>(workflowVersion.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<String>(engineVersion.value);
    }
    if (entry.present) {
      map['entry'] = Variable<String>(entry.value);
    }
    if (steps.present) {
      map['steps'] = Variable<String>(steps.value);
    }
    if (resultLevel.present) {
      map['result_level'] = Variable<String>(resultLevel.value);
    }
    if (candidates.present) {
      map['candidates'] = Variable<String>(candidates.value);
    }
    if (ruleRefs.present) {
      map['rule_refs'] = Variable<String>(ruleRefs.value);
    }
    if (moduleRefs.present) {
      map['module_refs'] = Variable<String>(moduleRefs.value);
    }
    if (followUpAt.present) {
      map['follow_up_at'] = Variable<DateTime>(followUpAt.value);
    }
    if (followUpProvisional.present) {
      map['follow_up_provisional'] = Variable<bool>(followUpProvisional.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('TriageSessionsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('workflowVersion: $workflowVersion, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('entry: $entry, ')
          ..write('steps: $steps, ')
          ..write('resultLevel: $resultLevel, ')
          ..write('candidates: $candidates, ')
          ..write('ruleRefs: $ruleRefs, ')
          ..write('moduleRefs: $moduleRefs, ')
          ..write('followUpAt: $followUpAt, ')
          ..write('followUpProvisional: $followUpProvisional, ')
          ..write('outcome: $outcome, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClinicVisitsTable extends ClinicVisits
    with TableInfo<$ClinicVisitsTable, ClinicVisitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClinicVisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _visitedAtMeta = const VerificationMeta(
    'visitedAt',
  );
  @override
  late final GeneratedColumn<DateTime> visitedAt = GeneratedColumn<DateTime>(
    'visited_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clinicIdMeta = const VerificationMeta(
    'clinicId',
  );
  @override
  late final GeneratedColumn<String> clinicId = GeneratedColumn<String>(
    'clinic_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clinicNameMeta = const VerificationMeta(
    'clinicName',
  );
  @override
  late final GeneratedColumn<String> clinicName = GeneratedColumn<String>(
    'clinic_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vetNameMeta = const VerificationMeta(
    'vetName',
  );
  @override
  late final GeneratedColumn<String> vetName = GeneratedColumn<String>(
    'vet_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vetExplanationMeta = const VerificationMeta(
    'vetExplanation',
  );
  @override
  late final GeneratedColumn<String> vetExplanation = GeneratedColumn<String>(
    'vet_explanation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerReportedDiagnosisMeta =
      const VerificationMeta('ownerReportedDiagnosis');
  @override
  late final GeneratedColumn<String> ownerReportedDiagnosis =
      GeneratedColumn<String>(
        'owner_reported_diagnosis',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _vetConfirmedMeta = const VerificationMeta(
    'vetConfirmed',
  );
  @override
  late final GeneratedColumn<bool> vetConfirmed = GeneratedColumn<bool>(
    'vet_confirmed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vet_confirmed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    visitedAt,
    clinicId,
    clinicName,
    vetName,
    reason,
    vetExplanation,
    ownerReportedDiagnosis,
    vetConfirmed,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clinic_visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClinicVisitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('visited_at')) {
      context.handle(
        _visitedAtMeta,
        visitedAt.isAcceptableOrUnknown(data['visited_at']!, _visitedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_visitedAtMeta);
    }
    if (data.containsKey('clinic_id')) {
      context.handle(
        _clinicIdMeta,
        clinicId.isAcceptableOrUnknown(data['clinic_id']!, _clinicIdMeta),
      );
    }
    if (data.containsKey('clinic_name')) {
      context.handle(
        _clinicNameMeta,
        clinicName.isAcceptableOrUnknown(data['clinic_name']!, _clinicNameMeta),
      );
    }
    if (data.containsKey('vet_name')) {
      context.handle(
        _vetNameMeta,
        vetName.isAcceptableOrUnknown(data['vet_name']!, _vetNameMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('vet_explanation')) {
      context.handle(
        _vetExplanationMeta,
        vetExplanation.isAcceptableOrUnknown(
          data['vet_explanation']!,
          _vetExplanationMeta,
        ),
      );
    }
    if (data.containsKey('owner_reported_diagnosis')) {
      context.handle(
        _ownerReportedDiagnosisMeta,
        ownerReportedDiagnosis.isAcceptableOrUnknown(
          data['owner_reported_diagnosis']!,
          _ownerReportedDiagnosisMeta,
        ),
      );
    }
    if (data.containsKey('vet_confirmed')) {
      context.handle(
        _vetConfirmedMeta,
        vetConfirmed.isAcceptableOrUnknown(
          data['vet_confirmed']!,
          _vetConfirmedMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClinicVisitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClinicVisitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      visitedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}visited_at'],
      )!,
      clinicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clinic_id'],
      ),
      clinicName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clinic_name'],
      ),
      vetName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vet_name'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      vetExplanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vet_explanation'],
      ),
      ownerReportedDiagnosis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_reported_diagnosis'],
      ),
      vetConfirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vet_confirmed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ClinicVisitsTable createAlias(String alias) {
    return $ClinicVisitsTable(attachedDatabase, alias);
  }
}

class ClinicVisitRow extends DataClass implements Insertable<ClinicVisitRow> {
  /// UUID v7.
  final String id;

  /// The pet.
  final String petId;

  /// When the visit was (UTC).
  final DateTime visitedAt;

  /// Bundled clinic id, when picked from the clinic list (F0.6).
  final String? clinicId;

  /// Clinic name as picked or typed.
  final String? clinicName;

  /// Vet's name.
  final String? vetName;

  /// Why the owner went.
  final String? reason;

  /// What the vet explained, in the owner's words.
  final String? vetExplanation;

  /// What the vet said the problem is, in the owner's words.
  final String? ownerReportedDiagnosis;

  /// Confirmed by the vet through the platform (Phase 2); always false now.
  final bool vetConfirmed;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const ClinicVisitRow({
    required this.id,
    required this.petId,
    required this.visitedAt,
    this.clinicId,
    this.clinicName,
    this.vetName,
    this.reason,
    this.vetExplanation,
    this.ownerReportedDiagnosis,
    required this.vetConfirmed,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['visited_at'] = Variable<DateTime>(visitedAt);
    if (!nullToAbsent || clinicId != null) {
      map['clinic_id'] = Variable<String>(clinicId);
    }
    if (!nullToAbsent || clinicName != null) {
      map['clinic_name'] = Variable<String>(clinicName);
    }
    if (!nullToAbsent || vetName != null) {
      map['vet_name'] = Variable<String>(vetName);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || vetExplanation != null) {
      map['vet_explanation'] = Variable<String>(vetExplanation);
    }
    if (!nullToAbsent || ownerReportedDiagnosis != null) {
      map['owner_reported_diagnosis'] = Variable<String>(
        ownerReportedDiagnosis,
      );
    }
    map['vet_confirmed'] = Variable<bool>(vetConfirmed);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ClinicVisitsCompanion toCompanion(bool nullToAbsent) {
    return ClinicVisitsCompanion(
      id: Value(id),
      petId: Value(petId),
      visitedAt: Value(visitedAt),
      clinicId: clinicId == null && nullToAbsent
          ? const Value.absent()
          : Value(clinicId),
      clinicName: clinicName == null && nullToAbsent
          ? const Value.absent()
          : Value(clinicName),
      vetName: vetName == null && nullToAbsent
          ? const Value.absent()
          : Value(vetName),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      vetExplanation: vetExplanation == null && nullToAbsent
          ? const Value.absent()
          : Value(vetExplanation),
      ownerReportedDiagnosis: ownerReportedDiagnosis == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerReportedDiagnosis),
      vetConfirmed: Value(vetConfirmed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ClinicVisitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClinicVisitRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      visitedAt: serializer.fromJson<DateTime>(json['visitedAt']),
      clinicId: serializer.fromJson<String?>(json['clinicId']),
      clinicName: serializer.fromJson<String?>(json['clinicName']),
      vetName: serializer.fromJson<String?>(json['vetName']),
      reason: serializer.fromJson<String?>(json['reason']),
      vetExplanation: serializer.fromJson<String?>(json['vetExplanation']),
      ownerReportedDiagnosis: serializer.fromJson<String?>(
        json['ownerReportedDiagnosis'],
      ),
      vetConfirmed: serializer.fromJson<bool>(json['vetConfirmed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'visitedAt': serializer.toJson<DateTime>(visitedAt),
      'clinicId': serializer.toJson<String?>(clinicId),
      'clinicName': serializer.toJson<String?>(clinicName),
      'vetName': serializer.toJson<String?>(vetName),
      'reason': serializer.toJson<String?>(reason),
      'vetExplanation': serializer.toJson<String?>(vetExplanation),
      'ownerReportedDiagnosis': serializer.toJson<String?>(
        ownerReportedDiagnosis,
      ),
      'vetConfirmed': serializer.toJson<bool>(vetConfirmed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ClinicVisitRow copyWith({
    String? id,
    String? petId,
    DateTime? visitedAt,
    Value<String?> clinicId = const Value.absent(),
    Value<String?> clinicName = const Value.absent(),
    Value<String?> vetName = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> vetExplanation = const Value.absent(),
    Value<String?> ownerReportedDiagnosis = const Value.absent(),
    bool? vetConfirmed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ClinicVisitRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    visitedAt: visitedAt ?? this.visitedAt,
    clinicId: clinicId.present ? clinicId.value : this.clinicId,
    clinicName: clinicName.present ? clinicName.value : this.clinicName,
    vetName: vetName.present ? vetName.value : this.vetName,
    reason: reason.present ? reason.value : this.reason,
    vetExplanation: vetExplanation.present
        ? vetExplanation.value
        : this.vetExplanation,
    ownerReportedDiagnosis: ownerReportedDiagnosis.present
        ? ownerReportedDiagnosis.value
        : this.ownerReportedDiagnosis,
    vetConfirmed: vetConfirmed ?? this.vetConfirmed,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ClinicVisitRow copyWithCompanion(ClinicVisitsCompanion data) {
    return ClinicVisitRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      visitedAt: data.visitedAt.present ? data.visitedAt.value : this.visitedAt,
      clinicId: data.clinicId.present ? data.clinicId.value : this.clinicId,
      clinicName: data.clinicName.present
          ? data.clinicName.value
          : this.clinicName,
      vetName: data.vetName.present ? data.vetName.value : this.vetName,
      reason: data.reason.present ? data.reason.value : this.reason,
      vetExplanation: data.vetExplanation.present
          ? data.vetExplanation.value
          : this.vetExplanation,
      ownerReportedDiagnosis: data.ownerReportedDiagnosis.present
          ? data.ownerReportedDiagnosis.value
          : this.ownerReportedDiagnosis,
      vetConfirmed: data.vetConfirmed.present
          ? data.vetConfirmed.value
          : this.vetConfirmed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClinicVisitRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('visitedAt: $visitedAt, ')
          ..write('clinicId: $clinicId, ')
          ..write('clinicName: $clinicName, ')
          ..write('vetName: $vetName, ')
          ..write('reason: $reason, ')
          ..write('vetExplanation: $vetExplanation, ')
          ..write('ownerReportedDiagnosis: $ownerReportedDiagnosis, ')
          ..write('vetConfirmed: $vetConfirmed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    visitedAt,
    clinicId,
    clinicName,
    vetName,
    reason,
    vetExplanation,
    ownerReportedDiagnosis,
    vetConfirmed,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClinicVisitRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.visitedAt == this.visitedAt &&
          other.clinicId == this.clinicId &&
          other.clinicName == this.clinicName &&
          other.vetName == this.vetName &&
          other.reason == this.reason &&
          other.vetExplanation == this.vetExplanation &&
          other.ownerReportedDiagnosis == this.ownerReportedDiagnosis &&
          other.vetConfirmed == this.vetConfirmed &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ClinicVisitsCompanion extends UpdateCompanion<ClinicVisitRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<DateTime> visitedAt;
  final Value<String?> clinicId;
  final Value<String?> clinicName;
  final Value<String?> vetName;
  final Value<String?> reason;
  final Value<String?> vetExplanation;
  final Value<String?> ownerReportedDiagnosis;
  final Value<bool> vetConfirmed;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ClinicVisitsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.visitedAt = const Value.absent(),
    this.clinicId = const Value.absent(),
    this.clinicName = const Value.absent(),
    this.vetName = const Value.absent(),
    this.reason = const Value.absent(),
    this.vetExplanation = const Value.absent(),
    this.ownerReportedDiagnosis = const Value.absent(),
    this.vetConfirmed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClinicVisitsCompanion.insert({
    required String id,
    required String petId,
    required DateTime visitedAt,
    this.clinicId = const Value.absent(),
    this.clinicName = const Value.absent(),
    this.vetName = const Value.absent(),
    this.reason = const Value.absent(),
    this.vetExplanation = const Value.absent(),
    this.ownerReportedDiagnosis = const Value.absent(),
    this.vetConfirmed = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       visitedAt = Value(visitedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ClinicVisitRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<DateTime>? visitedAt,
    Expression<String>? clinicId,
    Expression<String>? clinicName,
    Expression<String>? vetName,
    Expression<String>? reason,
    Expression<String>? vetExplanation,
    Expression<String>? ownerReportedDiagnosis,
    Expression<bool>? vetConfirmed,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (visitedAt != null) 'visited_at': visitedAt,
      if (clinicId != null) 'clinic_id': clinicId,
      if (clinicName != null) 'clinic_name': clinicName,
      if (vetName != null) 'vet_name': vetName,
      if (reason != null) 'reason': reason,
      if (vetExplanation != null) 'vet_explanation': vetExplanation,
      if (ownerReportedDiagnosis != null)
        'owner_reported_diagnosis': ownerReportedDiagnosis,
      if (vetConfirmed != null) 'vet_confirmed': vetConfirmed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClinicVisitsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<DateTime>? visitedAt,
    Value<String?>? clinicId,
    Value<String?>? clinicName,
    Value<String?>? vetName,
    Value<String?>? reason,
    Value<String?>? vetExplanation,
    Value<String?>? ownerReportedDiagnosis,
    Value<bool>? vetConfirmed,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ClinicVisitsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      visitedAt: visitedAt ?? this.visitedAt,
      clinicId: clinicId ?? this.clinicId,
      clinicName: clinicName ?? this.clinicName,
      vetName: vetName ?? this.vetName,
      reason: reason ?? this.reason,
      vetExplanation: vetExplanation ?? this.vetExplanation,
      ownerReportedDiagnosis:
          ownerReportedDiagnosis ?? this.ownerReportedDiagnosis,
      vetConfirmed: vetConfirmed ?? this.vetConfirmed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (visitedAt.present) {
      map['visited_at'] = Variable<DateTime>(visitedAt.value);
    }
    if (clinicId.present) {
      map['clinic_id'] = Variable<String>(clinicId.value);
    }
    if (clinicName.present) {
      map['clinic_name'] = Variable<String>(clinicName.value);
    }
    if (vetName.present) {
      map['vet_name'] = Variable<String>(vetName.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (vetExplanation.present) {
      map['vet_explanation'] = Variable<String>(vetExplanation.value);
    }
    if (ownerReportedDiagnosis.present) {
      map['owner_reported_diagnosis'] = Variable<String>(
        ownerReportedDiagnosis.value,
      );
    }
    if (vetConfirmed.present) {
      map['vet_confirmed'] = Variable<bool>(vetConfirmed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('ClinicVisitsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('visitedAt: $visitedAt, ')
          ..write('clinicId: $clinicId, ')
          ..write('clinicName: $clinicName, ')
          ..write('vetName: $vetName, ')
          ..write('reason: $reason, ')
          ..write('vetExplanation: $vetExplanation, ')
          ..write('ownerReportedDiagnosis: $ownerReportedDiagnosis, ')
          ..write('vetConfirmed: $vetConfirmed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicationRecordsTable extends MedicationRecords
    with TableInfo<$MedicationRecordsTable, MedicationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicationRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clinic_visits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameAsPrescribedMeta = const VerificationMeta(
    'nameAsPrescribed',
  );
  @override
  late final GeneratedColumn<String> nameAsPrescribed = GeneratedColumn<String>(
    'name_as_prescribed',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionsAsGivenMeta =
      const VerificationMeta('instructionsAsGiven');
  @override
  late final GeneratedColumn<String> instructionsAsGiven =
      GeneratedColumn<String>(
        'instructions_as_given',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
    'start',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<DateTime> end = GeneratedColumn<DateTime>(
    'end',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    visitId,
    nameAsPrescribed,
    instructionsAsGiven,
    position,
    start,
    end,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medication_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<MedicationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    }
    if (data.containsKey('name_as_prescribed')) {
      context.handle(
        _nameAsPrescribedMeta,
        nameAsPrescribed.isAcceptableOrUnknown(
          data['name_as_prescribed']!,
          _nameAsPrescribedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameAsPrescribedMeta);
    }
    if (data.containsKey('instructions_as_given')) {
      context.handle(
        _instructionsAsGivenMeta,
        instructionsAsGiven.isAcceptableOrUnknown(
          data['instructions_as_given']!,
          _instructionsAsGivenMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    }
    if (data.containsKey('end')) {
      context.handle(
        _endMeta,
        end.isAcceptableOrUnknown(data['end']!, _endMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MedicationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MedicationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      ),
      nameAsPrescribed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_as_prescribed'],
      )!,
      instructionsAsGiven: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions_as_given'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start'],
      ),
      end: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MedicationRecordsTable createAlias(String alias) {
    return $MedicationRecordsTable(attachedDatabase, alias);
  }
}

class MedicationRow extends DataClass implements Insertable<MedicationRow> {
  /// UUID v7.
  final String id;

  /// The pet.
  final String petId;

  /// The visit it came from.
  final String? visitId;

  /// Name exactly as on the prescription.
  final String nameAsPrescribed;

  /// Instructions exactly as given.
  final String? instructionsAsGiven;

  /// Order within the visit, from 0.
  final int position;

  /// First day (UTC).
  final DateTime? start;

  /// Last day (UTC).
  final DateTime? end;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const MedicationRow({
    required this.id,
    required this.petId,
    this.visitId,
    required this.nameAsPrescribed,
    this.instructionsAsGiven,
    required this.position,
    this.start,
    this.end,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    if (!nullToAbsent || visitId != null) {
      map['visit_id'] = Variable<String>(visitId);
    }
    map['name_as_prescribed'] = Variable<String>(nameAsPrescribed);
    if (!nullToAbsent || instructionsAsGiven != null) {
      map['instructions_as_given'] = Variable<String>(instructionsAsGiven);
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || start != null) {
      map['start'] = Variable<DateTime>(start);
    }
    if (!nullToAbsent || end != null) {
      map['end'] = Variable<DateTime>(end);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MedicationRecordsCompanion toCompanion(bool nullToAbsent) {
    return MedicationRecordsCompanion(
      id: Value(id),
      petId: Value(petId),
      visitId: visitId == null && nullToAbsent
          ? const Value.absent()
          : Value(visitId),
      nameAsPrescribed: Value(nameAsPrescribed),
      instructionsAsGiven: instructionsAsGiven == null && nullToAbsent
          ? const Value.absent()
          : Value(instructionsAsGiven),
      position: Value(position),
      start: start == null && nullToAbsent
          ? const Value.absent()
          : Value(start),
      end: end == null && nullToAbsent ? const Value.absent() : Value(end),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MedicationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MedicationRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      visitId: serializer.fromJson<String?>(json['visitId']),
      nameAsPrescribed: serializer.fromJson<String>(json['nameAsPrescribed']),
      instructionsAsGiven: serializer.fromJson<String?>(
        json['instructionsAsGiven'],
      ),
      position: serializer.fromJson<int>(json['position']),
      start: serializer.fromJson<DateTime?>(json['start']),
      end: serializer.fromJson<DateTime?>(json['end']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'visitId': serializer.toJson<String?>(visitId),
      'nameAsPrescribed': serializer.toJson<String>(nameAsPrescribed),
      'instructionsAsGiven': serializer.toJson<String?>(instructionsAsGiven),
      'position': serializer.toJson<int>(position),
      'start': serializer.toJson<DateTime?>(start),
      'end': serializer.toJson<DateTime?>(end),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MedicationRow copyWith({
    String? id,
    String? petId,
    Value<String?> visitId = const Value.absent(),
    String? nameAsPrescribed,
    Value<String?> instructionsAsGiven = const Value.absent(),
    int? position,
    Value<DateTime?> start = const Value.absent(),
    Value<DateTime?> end = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MedicationRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    visitId: visitId.present ? visitId.value : this.visitId,
    nameAsPrescribed: nameAsPrescribed ?? this.nameAsPrescribed,
    instructionsAsGiven: instructionsAsGiven.present
        ? instructionsAsGiven.value
        : this.instructionsAsGiven,
    position: position ?? this.position,
    start: start.present ? start.value : this.start,
    end: end.present ? end.value : this.end,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MedicationRow copyWithCompanion(MedicationRecordsCompanion data) {
    return MedicationRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      nameAsPrescribed: data.nameAsPrescribed.present
          ? data.nameAsPrescribed.value
          : this.nameAsPrescribed,
      instructionsAsGiven: data.instructionsAsGiven.present
          ? data.instructionsAsGiven.value
          : this.instructionsAsGiven,
      position: data.position.present ? data.position.value : this.position,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MedicationRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('visitId: $visitId, ')
          ..write('nameAsPrescribed: $nameAsPrescribed, ')
          ..write('instructionsAsGiven: $instructionsAsGiven, ')
          ..write('position: $position, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    visitId,
    nameAsPrescribed,
    instructionsAsGiven,
    position,
    start,
    end,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MedicationRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.visitId == this.visitId &&
          other.nameAsPrescribed == this.nameAsPrescribed &&
          other.instructionsAsGiven == this.instructionsAsGiven &&
          other.position == this.position &&
          other.start == this.start &&
          other.end == this.end &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MedicationRecordsCompanion extends UpdateCompanion<MedicationRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String?> visitId;
  final Value<String> nameAsPrescribed;
  final Value<String?> instructionsAsGiven;
  final Value<int> position;
  final Value<DateTime?> start;
  final Value<DateTime?> end;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MedicationRecordsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.nameAsPrescribed = const Value.absent(),
    this.instructionsAsGiven = const Value.absent(),
    this.position = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicationRecordsCompanion.insert({
    required String id,
    required String petId,
    this.visitId = const Value.absent(),
    required String nameAsPrescribed,
    this.instructionsAsGiven = const Value.absent(),
    this.position = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       nameAsPrescribed = Value(nameAsPrescribed),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MedicationRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? visitId,
    Expression<String>? nameAsPrescribed,
    Expression<String>? instructionsAsGiven,
    Expression<int>? position,
    Expression<DateTime>? start,
    Expression<DateTime>? end,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (visitId != null) 'visit_id': visitId,
      if (nameAsPrescribed != null) 'name_as_prescribed': nameAsPrescribed,
      if (instructionsAsGiven != null)
        'instructions_as_given': instructionsAsGiven,
      if (position != null) 'position': position,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicationRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String?>? visitId,
    Value<String>? nameAsPrescribed,
    Value<String?>? instructionsAsGiven,
    Value<int>? position,
    Value<DateTime?>? start,
    Value<DateTime?>? end,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MedicationRecordsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      visitId: visitId ?? this.visitId,
      nameAsPrescribed: nameAsPrescribed ?? this.nameAsPrescribed,
      instructionsAsGiven: instructionsAsGiven ?? this.instructionsAsGiven,
      position: position ?? this.position,
      start: start ?? this.start,
      end: end ?? this.end,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (nameAsPrescribed.present) {
      map['name_as_prescribed'] = Variable<String>(nameAsPrescribed.value);
    }
    if (instructionsAsGiven.present) {
      map['instructions_as_given'] = Variable<String>(
        instructionsAsGiven.value,
      );
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<DateTime>(end.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('MedicationRecordsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('visitId: $visitId, ')
          ..write('nameAsPrescribed: $nameAsPrescribed, ')
          ..write('instructionsAsGiven: $instructionsAsGiven, ')
          ..write('position: $position, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotosTable extends Photos with TableInfo<$PhotosTable, PhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clinic_visits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    visitId,
    takenAt,
    bytes,
    mimeType,
    caption,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      ),
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PhotosTable createAlias(String alias) {
    return $PhotosTable(attachedDatabase, alias);
  }
}

class PhotoRow extends DataClass implements Insertable<PhotoRow> {
  /// UUID v7.
  final String id;

  /// The pet.
  final String petId;

  /// The visit it is attached to, if any.
  final String? visitId;

  /// When it was taken or added (UTC).
  final DateTime takenAt;

  /// Image bytes (JPEG, resized when picked).
  final Uint8List bytes;

  /// MIME type, e.g. `image/jpeg`.
  final String mimeType;

  /// Owner's caption.
  final String? caption;

  /// Creation time (UTC).
  final DateTime createdAt;
  const PhotoRow({
    required this.id,
    required this.petId,
    this.visitId,
    required this.takenAt,
    required this.bytes,
    required this.mimeType,
    this.caption,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    if (!nullToAbsent || visitId != null) {
      map['visit_id'] = Variable<String>(visitId);
    }
    map['taken_at'] = Variable<DateTime>(takenAt);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['mime_type'] = Variable<String>(mimeType);
    if (!nullToAbsent || caption != null) {
      map['caption'] = Variable<String>(caption);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PhotosCompanion toCompanion(bool nullToAbsent) {
    return PhotosCompanion(
      id: Value(id),
      petId: Value(petId),
      visitId: visitId == null && nullToAbsent
          ? const Value.absent()
          : Value(visitId),
      takenAt: Value(takenAt),
      bytes: Value(bytes),
      mimeType: Value(mimeType),
      caption: caption == null && nullToAbsent
          ? const Value.absent()
          : Value(caption),
      createdAt: Value(createdAt),
    );
  }

  factory PhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      visitId: serializer.fromJson<String?>(json['visitId']),
      takenAt: serializer.fromJson<DateTime>(json['takenAt']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      caption: serializer.fromJson<String?>(json['caption']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'visitId': serializer.toJson<String?>(visitId),
      'takenAt': serializer.toJson<DateTime>(takenAt),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'mimeType': serializer.toJson<String>(mimeType),
      'caption': serializer.toJson<String?>(caption),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PhotoRow copyWith({
    String? id,
    String? petId,
    Value<String?> visitId = const Value.absent(),
    DateTime? takenAt,
    Uint8List? bytes,
    String? mimeType,
    Value<String?> caption = const Value.absent(),
    DateTime? createdAt,
  }) => PhotoRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    visitId: visitId.present ? visitId.value : this.visitId,
    takenAt: takenAt ?? this.takenAt,
    bytes: bytes ?? this.bytes,
    mimeType: mimeType ?? this.mimeType,
    caption: caption.present ? caption.value : this.caption,
    createdAt: createdAt ?? this.createdAt,
  );
  PhotoRow copyWithCompanion(PhotosCompanion data) {
    return PhotoRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      caption: data.caption.present ? data.caption.value : this.caption,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('visitId: $visitId, ')
          ..write('takenAt: $takenAt, ')
          ..write('bytes: $bytes, ')
          ..write('mimeType: $mimeType, ')
          ..write('caption: $caption, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    visitId,
    takenAt,
    $driftBlobEquality.hash(bytes),
    mimeType,
    caption,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.visitId == this.visitId &&
          other.takenAt == this.takenAt &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.mimeType == this.mimeType &&
          other.caption == this.caption &&
          other.createdAt == this.createdAt);
}

class PhotosCompanion extends UpdateCompanion<PhotoRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String?> visitId;
  final Value<DateTime> takenAt;
  final Value<Uint8List> bytes;
  final Value<String> mimeType;
  final Value<String?> caption;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PhotosCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.bytes = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.caption = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotosCompanion.insert({
    required String id,
    required String petId,
    this.visitId = const Value.absent(),
    required DateTime takenAt,
    required Uint8List bytes,
    required String mimeType,
    this.caption = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       takenAt = Value(takenAt),
       bytes = Value(bytes),
       mimeType = Value(mimeType),
       createdAt = Value(createdAt);
  static Insertable<PhotoRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? visitId,
    Expression<DateTime>? takenAt,
    Expression<Uint8List>? bytes,
    Expression<String>? mimeType,
    Expression<String>? caption,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (visitId != null) 'visit_id': visitId,
      if (takenAt != null) 'taken_at': takenAt,
      if (bytes != null) 'bytes': bytes,
      if (mimeType != null) 'mime_type': mimeType,
      if (caption != null) 'caption': caption,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String?>? visitId,
    Value<DateTime>? takenAt,
    Value<Uint8List>? bytes,
    Value<String>? mimeType,
    Value<String?>? caption,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PhotosCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      visitId: visitId ?? this.visitId,
      takenAt: takenAt ?? this.takenAt,
      bytes: bytes ?? this.bytes,
      mimeType: mimeType ?? this.mimeType,
      caption: caption ?? this.caption,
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
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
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
    return (StringBuffer('PhotosCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('visitId: $visitId, ')
          ..write('takenAt: $takenAt, ')
          ..write('bytes: $bytes, ')
          ..write('mimeType: $mimeType, ')
          ..write('caption: $caption, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhotoContributionsTable extends PhotoContributions
    with TableInfo<$PhotoContributionsTable, PhotoContributionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhotoContributionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoIdMeta = const VerificationMeta(
    'photoId',
  );
  @override
  late final GeneratedColumn<String> photoId = GeneratedColumn<String>(
    'photo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES photos (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES clinic_visits (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _vetSaidMeta = const VerificationMeta(
    'vetSaid',
  );
  @override
  late final GeneratedColumn<String> vetSaid = GeneratedColumn<String>(
    'vet_said',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _labelQualityMeta = const VerificationMeta(
    'labelQuality',
  );
  @override
  late final GeneratedColumn<String> labelQuality = GeneratedColumn<String>(
    'label_quality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('weak_label'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('queued'),
  );
  static const VerificationMeta _packageIdMeta = const VerificationMeta(
    'packageId',
  );
  @override
  late final GeneratedColumn<String> packageId = GeneratedColumn<String>(
    'package_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<DateTime> sentAt = GeneratedColumn<DateTime>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    photoId,
    petId,
    visitId,
    vetSaid,
    labelQuality,
    status,
    packageId,
    sentAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'photo_contributions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhotoContributionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('photo_id')) {
      context.handle(
        _photoIdMeta,
        photoId.isAcceptableOrUnknown(data['photo_id']!, _photoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_photoIdMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    }
    if (data.containsKey('vet_said')) {
      context.handle(
        _vetSaidMeta,
        vetSaid.isAcceptableOrUnknown(data['vet_said']!, _vetSaidMeta),
      );
    }
    if (data.containsKey('label_quality')) {
      context.handle(
        _labelQualityMeta,
        labelQuality.isAcceptableOrUnknown(
          data['label_quality']!,
          _labelQualityMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('package_id')) {
      context.handle(
        _packageIdMeta,
        packageId.isAcceptableOrUnknown(data['package_id']!, _packageIdMeta),
      );
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhotoContributionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhotoContributionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      photoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      ),
      vetSaid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vet_said'],
      ),
      labelQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_quality'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      packageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_id'],
      ),
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sent_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PhotoContributionsTable createAlias(String alias) {
    return $PhotoContributionsTable(attachedDatabase, alias);
  }
}

class PhotoContributionRow extends DataClass
    implements Insertable<PhotoContributionRow> {
  /// UUID v7. Also the photo's file name inside the package.
  final String id;

  /// The photo. Deleting the photo removes the contribution.
  final String photoId;

  /// The pet.
  final String petId;

  /// The visit the vet statement comes from, if any.
  final String? visitId;

  /// What the owner says the vet said, with contact details removed.
  final String? vetSaid;

  /// Always `weak_label` in this version (ADR 0010).
  final String labelQuality;

  /// `queued` or `sent`.
  final String status;

  /// The package it was sent in.
  final String? packageId;

  /// When it was packed and shared (UTC).
  final DateTime? sentAt;

  /// Creation time (UTC).
  final DateTime createdAt;

  /// Last update time (UTC).
  final DateTime updatedAt;
  const PhotoContributionRow({
    required this.id,
    required this.photoId,
    required this.petId,
    this.visitId,
    this.vetSaid,
    required this.labelQuality,
    required this.status,
    this.packageId,
    this.sentAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['photo_id'] = Variable<String>(photoId);
    map['pet_id'] = Variable<String>(petId);
    if (!nullToAbsent || visitId != null) {
      map['visit_id'] = Variable<String>(visitId);
    }
    if (!nullToAbsent || vetSaid != null) {
      map['vet_said'] = Variable<String>(vetSaid);
    }
    map['label_quality'] = Variable<String>(labelQuality);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || packageId != null) {
      map['package_id'] = Variable<String>(packageId);
    }
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<DateTime>(sentAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PhotoContributionsCompanion toCompanion(bool nullToAbsent) {
    return PhotoContributionsCompanion(
      id: Value(id),
      photoId: Value(photoId),
      petId: Value(petId),
      visitId: visitId == null && nullToAbsent
          ? const Value.absent()
          : Value(visitId),
      vetSaid: vetSaid == null && nullToAbsent
          ? const Value.absent()
          : Value(vetSaid),
      labelQuality: Value(labelQuality),
      status: Value(status),
      packageId: packageId == null && nullToAbsent
          ? const Value.absent()
          : Value(packageId),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PhotoContributionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhotoContributionRow(
      id: serializer.fromJson<String>(json['id']),
      photoId: serializer.fromJson<String>(json['photoId']),
      petId: serializer.fromJson<String>(json['petId']),
      visitId: serializer.fromJson<String?>(json['visitId']),
      vetSaid: serializer.fromJson<String?>(json['vetSaid']),
      labelQuality: serializer.fromJson<String>(json['labelQuality']),
      status: serializer.fromJson<String>(json['status']),
      packageId: serializer.fromJson<String?>(json['packageId']),
      sentAt: serializer.fromJson<DateTime?>(json['sentAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'photoId': serializer.toJson<String>(photoId),
      'petId': serializer.toJson<String>(petId),
      'visitId': serializer.toJson<String?>(visitId),
      'vetSaid': serializer.toJson<String?>(vetSaid),
      'labelQuality': serializer.toJson<String>(labelQuality),
      'status': serializer.toJson<String>(status),
      'packageId': serializer.toJson<String?>(packageId),
      'sentAt': serializer.toJson<DateTime?>(sentAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PhotoContributionRow copyWith({
    String? id,
    String? photoId,
    String? petId,
    Value<String?> visitId = const Value.absent(),
    Value<String?> vetSaid = const Value.absent(),
    String? labelQuality,
    String? status,
    Value<String?> packageId = const Value.absent(),
    Value<DateTime?> sentAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PhotoContributionRow(
    id: id ?? this.id,
    photoId: photoId ?? this.photoId,
    petId: petId ?? this.petId,
    visitId: visitId.present ? visitId.value : this.visitId,
    vetSaid: vetSaid.present ? vetSaid.value : this.vetSaid,
    labelQuality: labelQuality ?? this.labelQuality,
    status: status ?? this.status,
    packageId: packageId.present ? packageId.value : this.packageId,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PhotoContributionRow copyWithCompanion(PhotoContributionsCompanion data) {
    return PhotoContributionRow(
      id: data.id.present ? data.id.value : this.id,
      photoId: data.photoId.present ? data.photoId.value : this.photoId,
      petId: data.petId.present ? data.petId.value : this.petId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      vetSaid: data.vetSaid.present ? data.vetSaid.value : this.vetSaid,
      labelQuality: data.labelQuality.present
          ? data.labelQuality.value
          : this.labelQuality,
      status: data.status.present ? data.status.value : this.status,
      packageId: data.packageId.present ? data.packageId.value : this.packageId,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhotoContributionRow(')
          ..write('id: $id, ')
          ..write('photoId: $photoId, ')
          ..write('petId: $petId, ')
          ..write('visitId: $visitId, ')
          ..write('vetSaid: $vetSaid, ')
          ..write('labelQuality: $labelQuality, ')
          ..write('status: $status, ')
          ..write('packageId: $packageId, ')
          ..write('sentAt: $sentAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    photoId,
    petId,
    visitId,
    vetSaid,
    labelQuality,
    status,
    packageId,
    sentAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhotoContributionRow &&
          other.id == this.id &&
          other.photoId == this.photoId &&
          other.petId == this.petId &&
          other.visitId == this.visitId &&
          other.vetSaid == this.vetSaid &&
          other.labelQuality == this.labelQuality &&
          other.status == this.status &&
          other.packageId == this.packageId &&
          other.sentAt == this.sentAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PhotoContributionsCompanion
    extends UpdateCompanion<PhotoContributionRow> {
  final Value<String> id;
  final Value<String> photoId;
  final Value<String> petId;
  final Value<String?> visitId;
  final Value<String?> vetSaid;
  final Value<String> labelQuality;
  final Value<String> status;
  final Value<String?> packageId;
  final Value<DateTime?> sentAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PhotoContributionsCompanion({
    this.id = const Value.absent(),
    this.photoId = const Value.absent(),
    this.petId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.vetSaid = const Value.absent(),
    this.labelQuality = const Value.absent(),
    this.status = const Value.absent(),
    this.packageId = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhotoContributionsCompanion.insert({
    required String id,
    required String photoId,
    required String petId,
    this.visitId = const Value.absent(),
    this.vetSaid = const Value.absent(),
    this.labelQuality = const Value.absent(),
    this.status = const Value.absent(),
    this.packageId = const Value.absent(),
    this.sentAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       photoId = Value(photoId),
       petId = Value(petId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PhotoContributionRow> custom({
    Expression<String>? id,
    Expression<String>? photoId,
    Expression<String>? petId,
    Expression<String>? visitId,
    Expression<String>? vetSaid,
    Expression<String>? labelQuality,
    Expression<String>? status,
    Expression<String>? packageId,
    Expression<DateTime>? sentAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (photoId != null) 'photo_id': photoId,
      if (petId != null) 'pet_id': petId,
      if (visitId != null) 'visit_id': visitId,
      if (vetSaid != null) 'vet_said': vetSaid,
      if (labelQuality != null) 'label_quality': labelQuality,
      if (status != null) 'status': status,
      if (packageId != null) 'package_id': packageId,
      if (sentAt != null) 'sent_at': sentAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhotoContributionsCompanion copyWith({
    Value<String>? id,
    Value<String>? photoId,
    Value<String>? petId,
    Value<String?>? visitId,
    Value<String?>? vetSaid,
    Value<String>? labelQuality,
    Value<String>? status,
    Value<String?>? packageId,
    Value<DateTime?>? sentAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PhotoContributionsCompanion(
      id: id ?? this.id,
      photoId: photoId ?? this.photoId,
      petId: petId ?? this.petId,
      visitId: visitId ?? this.visitId,
      vetSaid: vetSaid ?? this.vetSaid,
      labelQuality: labelQuality ?? this.labelQuality,
      status: status ?? this.status,
      packageId: packageId ?? this.packageId,
      sentAt: sentAt ?? this.sentAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (photoId.present) {
      map['photo_id'] = Variable<String>(photoId.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (vetSaid.present) {
      map['vet_said'] = Variable<String>(vetSaid.value);
    }
    if (labelQuality.present) {
      map['label_quality'] = Variable<String>(labelQuality.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (packageId.present) {
      map['package_id'] = Variable<String>(packageId.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<DateTime>(sentAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('PhotoContributionsCompanion(')
          ..write('id: $id, ')
          ..write('photoId: $photoId, ')
          ..write('petId: $petId, ')
          ..write('visitId: $visitId, ')
          ..write('vetSaid: $vetSaid, ')
          ..write('labelQuality: $labelQuality, ')
          ..write('status: $status, ')
          ..write('packageId: $packageId, ')
          ..write('sentAt: $sentAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PetsTable pets = $PetsTable(this);
  late final $ConsentRecordsTable consentRecords = $ConsentRecordsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $CheckInsTable checkIns = $CheckInsTable(this);
  late final $ObservationsTable observations = $ObservationsTable(this);
  late final $BaselinesTable baselines = $BaselinesTable(this);
  late final $AlertsTable alerts = $AlertsTable(this);
  late final $TriageSessionsTable triageSessions = $TriageSessionsTable(this);
  late final $ClinicVisitsTable clinicVisits = $ClinicVisitsTable(this);
  late final $MedicationRecordsTable medicationRecords =
      $MedicationRecordsTable(this);
  late final $PhotosTable photos = $PhotosTable(this);
  late final $PhotoContributionsTable photoContributions =
      $PhotoContributionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    pets,
    consentRecords,
    appSettings,
    checkIns,
    observations,
    baselines,
    alerts,
    triageSessions,
    clinicVisits,
    medicationRecords,
    photos,
    photoContributions,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('check_ins', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'check_ins',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('observations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('observations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('baselines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('alerts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('triage_sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('clinic_visits', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'clinic_visits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('medication_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'clinic_visits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'photos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('photo_contributions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('photo_contributions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'clinic_visits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('photo_contributions', kind: UpdateKind.update)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$PetsTableCreateCompanionBuilder = PetsCompanion Function({
  required String id,
  required String name,
  required String species,
  Value<String?> subspeciesOrBreed,
  Value<String?> sizeClass,
  Value<DateTime?> birthDate,
  Value<bool> birthDateEstimated,
  Value<String> sex,
  Value<String> neutered,
  Value<String?> earType,
  Value<String> coatColors,
  Value<String> chronicConditions,
  Value<String?> allergies,
  Value<String?> usualClinicId,
  Value<bool> archived,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$PetsTableUpdateCompanionBuilder = PetsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> species,
  Value<String?> subspeciesOrBreed,
  Value<String?> sizeClass,
  Value<DateTime?> birthDate,
  Value<bool> birthDateEstimated,
  Value<String> sex,
  Value<String> neutered,
  Value<String?> earType,
  Value<String> coatColors,
  Value<String> chronicConditions,
  Value<String?> allergies,
  Value<String?> usualClinicId,
  Value<bool> archived,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$PetsTableReferences
    extends BaseReferences<_$AppDatabase, $PetsTable, PetRow> {
  $$PetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CheckInsTable, List<CheckInRow>>
  _checkInsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.checkIns,
    aliasName: 'pets__id__check_ins__pet_id',
  );

  $$CheckInsTableProcessedTableManager get checkInsRefs {
    final manager = $$CheckInsTableTableManager(
      $_db,
      $_db.checkIns,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_checkInsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ObservationsTable, List<ObservationRow>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: 'pets__id__observations__pet_id',
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BaselinesTable, List<BaselineRow>>
  _baselinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.baselines,
    aliasName: 'pets__id__baselines__pet_id',
  );

  $$BaselinesTableProcessedTableManager get baselinesRefs {
    final manager = $$BaselinesTableTableManager(
      $_db,
      $_db.baselines,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_baselinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlertsTable, List<AlertRow>> _alertsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.alerts,
    aliasName: 'pets__id__alerts__pet_id',
  );

  $$AlertsTableProcessedTableManager get alertsRefs {
    final manager = $$AlertsTableTableManager(
      $_db,
      $_db.alerts,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_alertsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TriageSessionsTable, List<TriageSessionRow>>
  _triageSessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.triageSessions,
    aliasName: 'pets__id__triage_sessions__pet_id',
  );

  $$TriageSessionsTableProcessedTableManager get triageSessionsRefs {
    final manager = $$TriageSessionsTableTableManager(
      $_db,
      $_db.triageSessions,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_triageSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ClinicVisitsTable, List<ClinicVisitRow>>
  _clinicVisitsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.clinicVisits,
    aliasName: 'pets__id__clinic_visits__pet_id',
  );

  $$ClinicVisitsTableProcessedTableManager get clinicVisitsRefs {
    final manager = $$ClinicVisitsTableTableManager(
      $_db,
      $_db.clinicVisits,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_clinicVisitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MedicationRecordsTable, List<MedicationRow>>
  _medicationRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationRecords,
        aliasName: 'pets__id__medication_records__pet_id',
      );

  $$MedicationRecordsTableProcessedTableManager get medicationRecordsRefs {
    final manager = $$MedicationRecordsTableTableManager(
      $_db,
      $_db.medicationRecords,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PhotosTable, List<PhotoRow>> _photosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.photos,
    aliasName: 'pets__id__photos__pet_id',
  );

  $$PhotosTableProcessedTableManager get photosRefs {
    final manager = $$PhotosTableTableManager(
      $_db,
      $_db.photos,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_photosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PhotoContributionsTable,
    List<PhotoContributionRow>
  >
  _photoContributionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.photoContributions,
        aliasName: 'pets__id__photo_contributions__pet_id',
      );

  $$PhotoContributionsTableProcessedTableManager get photoContributionsRefs {
    final manager = $$PhotoContributionsTableTableManager(
      $_db,
      $_db.photoContributions,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _photoContributionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PetsTableFilterComposer extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableFilterComposer({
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

  ColumnFilters<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subspeciesOrBreed => $composableBuilder(
    column: $table.subspeciesOrBreed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sizeClass => $composableBuilder(
    column: $table.sizeClass,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get birthDateEstimated => $composableBuilder(
    column: $table.birthDateEstimated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get neutered => $composableBuilder(
    column: $table.neutered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get earType => $composableBuilder(
    column: $table.earType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coatColors => $composableBuilder(
    column: $table.coatColors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chronicConditions => $composableBuilder(
    column: $table.chronicConditions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allergies => $composableBuilder(
    column: $table.allergies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usualClinicId => $composableBuilder(
    column: $table.usualClinicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> checkInsRefs(
    Expression<bool> Function($$CheckInsTableFilterComposer f) f,
  ) {
    final $$CheckInsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checkIns,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckInsTableFilterComposer(
            $db: $db,
            $table: $db.checkIns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> baselinesRefs(
    Expression<bool> Function($$BaselinesTableFilterComposer f) f,
  ) {
    final $$BaselinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.baselines,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BaselinesTableFilterComposer(
            $db: $db,
            $table: $db.baselines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alertsRefs(
    Expression<bool> Function($$AlertsTableFilterComposer f) f,
  ) {
    final $$AlertsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alerts,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertsTableFilterComposer(
            $db: $db,
            $table: $db.alerts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> triageSessionsRefs(
    Expression<bool> Function($$TriageSessionsTableFilterComposer f) f,
  ) {
    final $$TriageSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.triageSessions,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TriageSessionsTableFilterComposer(
            $db: $db,
            $table: $db.triageSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> clinicVisitsRefs(
    Expression<bool> Function($$ClinicVisitsTableFilterComposer f) f,
  ) {
    final $$ClinicVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableFilterComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> medicationRecordsRefs(
    Expression<bool> Function($$MedicationRecordsTableFilterComposer f) f,
  ) {
    final $$MedicationRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationRecords,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationRecordsTableFilterComposer(
            $db: $db,
            $table: $db.medicationRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> photosRefs(
    Expression<bool> Function($$PhotosTableFilterComposer f) f,
  ) {
    final $$PhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableFilterComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> photoContributionsRefs(
    Expression<bool> Function($$PhotoContributionsTableFilterComposer f) f,
  ) {
    final $$PhotoContributionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photoContributions,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotoContributionsTableFilterComposer(
            $db: $db,
            $table: $db.photoContributions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PetsTableOrderingComposer extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableOrderingComposer({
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

  ColumnOrderings<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subspeciesOrBreed => $composableBuilder(
    column: $table.subspeciesOrBreed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sizeClass => $composableBuilder(
    column: $table.sizeClass,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get birthDateEstimated => $composableBuilder(
    column: $table.birthDateEstimated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get neutered => $composableBuilder(
    column: $table.neutered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get earType => $composableBuilder(
    column: $table.earType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coatColors => $composableBuilder(
    column: $table.coatColors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chronicConditions => $composableBuilder(
    column: $table.chronicConditions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allergies => $composableBuilder(
    column: $table.allergies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usualClinicId => $composableBuilder(
    column: $table.usualClinicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableAnnotationComposer({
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

  GeneratedColumn<String> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<String> get subspeciesOrBreed => $composableBuilder(
    column: $table.subspeciesOrBreed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sizeClass =>
      $composableBuilder(column: $table.sizeClass, builder: (column) => column);

  GeneratedColumn<DateTime> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<bool> get birthDateEstimated => $composableBuilder(
    column: $table.birthDateEstimated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<String> get neutered =>
      $composableBuilder(column: $table.neutered, builder: (column) => column);

  GeneratedColumn<String> get earType =>
      $composableBuilder(column: $table.earType, builder: (column) => column);

  GeneratedColumn<String> get coatColors => $composableBuilder(
    column: $table.coatColors,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chronicConditions => $composableBuilder(
    column: $table.chronicConditions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get allergies =>
      $composableBuilder(column: $table.allergies, builder: (column) => column);

  GeneratedColumn<String> get usualClinicId => $composableBuilder(
    column: $table.usualClinicId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> checkInsRefs<T extends Object>(
    Expression<T> Function($$CheckInsTableAnnotationComposer a) f,
  ) {
    final $$CheckInsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checkIns,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckInsTableAnnotationComposer(
            $db: $db,
            $table: $db.checkIns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> baselinesRefs<T extends Object>(
    Expression<T> Function($$BaselinesTableAnnotationComposer a) f,
  ) {
    final $$BaselinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.baselines,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BaselinesTableAnnotationComposer(
            $db: $db,
            $table: $db.baselines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alertsRefs<T extends Object>(
    Expression<T> Function($$AlertsTableAnnotationComposer a) f,
  ) {
    final $$AlertsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alerts,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertsTableAnnotationComposer(
            $db: $db,
            $table: $db.alerts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> triageSessionsRefs<T extends Object>(
    Expression<T> Function($$TriageSessionsTableAnnotationComposer a) f,
  ) {
    final $$TriageSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.triageSessions,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TriageSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.triageSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> clinicVisitsRefs<T extends Object>(
    Expression<T> Function($$ClinicVisitsTableAnnotationComposer a) f,
  ) {
    final $$ClinicVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> medicationRecordsRefs<T extends Object>(
    Expression<T> Function($$MedicationRecordsTableAnnotationComposer a) f,
  ) {
    final $$MedicationRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicationRecords,
          getReferencedColumn: (t) => t.petId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.medicationRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> photosRefs<T extends Object>(
    Expression<T> Function($$PhotosTableAnnotationComposer a) f,
  ) {
    final $$PhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> photoContributionsRefs<T extends Object>(
    Expression<T> Function($$PhotoContributionsTableAnnotationComposer a) f,
  ) {
    final $$PhotoContributionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.photoContributions,
          getReferencedColumn: (t) => t.petId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PhotoContributionsTableAnnotationComposer(
                $db: $db,
                $table: $db.photoContributions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PetsTable,
          PetRow,
          $$PetsTableFilterComposer,
          $$PetsTableOrderingComposer,
          $$PetsTableAnnotationComposer,
          $$PetsTableCreateCompanionBuilder,
          $$PetsTableUpdateCompanionBuilder,
          (PetRow, $$PetsTableReferences),
          PetRow,
          PrefetchHooks Function({
            bool checkInsRefs,
            bool observationsRefs,
            bool baselinesRefs,
            bool alertsRefs,
            bool triageSessionsRefs,
            bool clinicVisitsRefs,
            bool medicationRecordsRefs,
            bool photosRefs,
            bool photoContributionsRefs,
          })
        > {
  $$PetsTableTableManager(_$AppDatabase db, $PetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> species = const Value.absent(),
                Value<String?> subspeciesOrBreed = const Value.absent(),
                Value<String?> sizeClass = const Value.absent(),
                Value<DateTime?> birthDate = const Value.absent(),
                Value<bool> birthDateEstimated = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<String> neutered = const Value.absent(),
                Value<String?> earType = const Value.absent(),
                Value<String> coatColors = const Value.absent(),
                Value<String> chronicConditions = const Value.absent(),
                Value<String?> allergies = const Value.absent(),
                Value<String?> usualClinicId = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PetsCompanion(
                id: id,
                name: name,
                species: species,
                subspeciesOrBreed: subspeciesOrBreed,
                sizeClass: sizeClass,
                birthDate: birthDate,
                birthDateEstimated: birthDateEstimated,
                sex: sex,
                neutered: neutered,
                earType: earType,
                coatColors: coatColors,
                chronicConditions: chronicConditions,
                allergies: allergies,
                usualClinicId: usualClinicId,
                archived: archived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String species,
                Value<String?> subspeciesOrBreed = const Value.absent(),
                Value<String?> sizeClass = const Value.absent(),
                Value<DateTime?> birthDate = const Value.absent(),
                Value<bool> birthDateEstimated = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<String> neutered = const Value.absent(),
                Value<String?> earType = const Value.absent(),
                Value<String> coatColors = const Value.absent(),
                Value<String> chronicConditions = const Value.absent(),
                Value<String?> allergies = const Value.absent(),
                Value<String?> usualClinicId = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PetsCompanion.insert(
                id: id,
                name: name,
                species: species,
                subspeciesOrBreed: subspeciesOrBreed,
                sizeClass: sizeClass,
                birthDate: birthDate,
                birthDateEstimated: birthDateEstimated,
                sex: sex,
                neutered: neutered,
                earType: earType,
                coatColors: coatColors,
                chronicConditions: chronicConditions,
                allergies: allergies,
                usualClinicId: usualClinicId,
                archived: archived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PetsTable, PetRow>(table),
                  $$PetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                checkInsRefs = false,
                observationsRefs = false,
                baselinesRefs = false,
                alertsRefs = false,
                triageSessionsRefs = false,
                clinicVisitsRefs = false,
                medicationRecordsRefs = false,
                photosRefs = false,
                photoContributionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (checkInsRefs) db.checkIns,
                    if (observationsRefs) db.observations,
                    if (baselinesRefs) db.baselines,
                    if (alertsRefs) db.alerts,
                    if (triageSessionsRefs) db.triageSessions,
                    if (clinicVisitsRefs) db.clinicVisits,
                    if (medicationRecordsRefs) db.medicationRecords,
                    if (photosRefs) db.photos,
                    if (photoContributionsRefs) db.photoContributions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (checkInsRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          CheckInRow,
                          $CheckInsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._checkInsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PetsTableReferences(db, table, p0).checkInsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (observationsRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          ObservationRow,
                          $ObservationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._observationsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).observationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (baselinesRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          BaselineRow,
                          $BaselinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._baselinesRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).baselinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (alertsRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          AlertRow,
                          $AlertsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._alertsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PetsTableReferences(db, table, p0).alertsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (triageSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          TriageSessionRow,
                          $TriageSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._triageSessionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).triageSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (clinicVisitsRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          ClinicVisitRow,
                          $ClinicVisitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._clinicVisitsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).clinicVisitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (medicationRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          MedicationRow,
                          $MedicationRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._medicationRecordsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).medicationRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (photosRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          PhotoRow,
                          $PhotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._photosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PetsTableReferences(db, table, p0).photosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                      if (photoContributionsRefs)
                        await $_getPrefetchedDataByColumns<
                          PetRow,
                          $PetsTable,
                          PhotoContributionRow,
                          $PhotoContributionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._photoContributionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).photoContributionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pet_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PetsTable,
      PetRow,
      $$PetsTableFilterComposer,
      $$PetsTableOrderingComposer,
      $$PetsTableAnnotationComposer,
      $$PetsTableCreateCompanionBuilder,
      $$PetsTableUpdateCompanionBuilder,
      (PetRow, $$PetsTableReferences),
      PetRow,
      PrefetchHooks Function({
        bool checkInsRefs,
        bool observationsRefs,
        bool baselinesRefs,
        bool alertsRefs,
        bool triageSessionsRefs,
        bool clinicVisitsRefs,
        bool medicationRecordsRefs,
        bool photosRefs,
        bool photoContributionsRefs,
      })
    >;
typedef $$ConsentRecordsTableCreateCompanionBuilder =
    ConsentRecordsCompanion Function({
      required String id,
      required String purpose,
      required bool granted,
      Value<DateTime?> grantedAt,
      Value<DateTime?> revokedAt,
      required String policyVersion,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ConsentRecordsTableUpdateCompanionBuilder =
    ConsentRecordsCompanion Function({
      Value<String> id,
      Value<String> purpose,
      Value<bool> granted,
      Value<DateTime?> grantedAt,
      Value<DateTime?> revokedAt,
      Value<String> policyVersion,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ConsentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableFilterComposer({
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

  ColumnFilters<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get granted => $composableBuilder(
    column: $table.granted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get purpose => $composableBuilder(
    column: $table.purpose,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get granted => $composableBuilder(
    column: $table.granted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get purpose =>
      $composableBuilder(column: $table.purpose, builder: (column) => column);

  GeneratedColumn<bool> get granted =>
      $composableBuilder(column: $table.granted, builder: (column) => column);

  GeneratedColumn<DateTime> get grantedAt =>
      $composableBuilder(column: $table.grantedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get revokedAt =>
      $composableBuilder(column: $table.revokedAt, builder: (column) => column);

  GeneratedColumn<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ConsentRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConsentRecordsTable,
          ConsentRow,
          $$ConsentRecordsTableFilterComposer,
          $$ConsentRecordsTableOrderingComposer,
          $$ConsentRecordsTableAnnotationComposer,
          $$ConsentRecordsTableCreateCompanionBuilder,
          $$ConsentRecordsTableUpdateCompanionBuilder,
          (
            ConsentRow,
            BaseReferences<_$AppDatabase, $ConsentRecordsTable, ConsentRow>,
          ),
          ConsentRow,
          PrefetchHooks Function()
        > {
  $$ConsentRecordsTableTableManager(
    _$AppDatabase db,
    $ConsentRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> purpose = const Value.absent(),
                Value<bool> granted = const Value.absent(),
                Value<DateTime?> grantedAt = const Value.absent(),
                Value<DateTime?> revokedAt = const Value.absent(),
                Value<String> policyVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentRecordsCompanion(
                id: id,
                purpose: purpose,
                granted: granted,
                grantedAt: grantedAt,
                revokedAt: revokedAt,
                policyVersion: policyVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String purpose,
                required bool granted,
                Value<DateTime?> grantedAt = const Value.absent(),
                Value<DateTime?> revokedAt = const Value.absent(),
                required String policyVersion,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ConsentRecordsCompanion.insert(
                id: id,
                purpose: purpose,
                granted: granted,
                grantedAt: grantedAt,
                revokedAt: revokedAt,
                policyVersion: policyVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConsentRecordsTable, ConsentRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ConsentRecordsTable,
                    ConsentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConsentRecordsTable,
      ConsentRow,
      $$ConsentRecordsTableFilterComposer,
      $$ConsentRecordsTableOrderingComposer,
      $$ConsentRecordsTableAnnotationComposer,
      $$ConsentRecordsTableCreateCompanionBuilder,
      $$ConsentRecordsTableUpdateCompanionBuilder,
      (
        ConsentRow,
        BaseReferences<_$AppDatabase, $ConsentRecordsTable, ConsentRow>,
      ),
      ConsentRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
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

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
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

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          SettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
          ),
          SettingRow,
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
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>(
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
      SettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$CheckInsTableCreateCompanionBuilder = CheckInsCompanion Function({
  required String id,
  required String petId,
  required DateTime observedAt,
  Value<bool> isBackfilled,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CheckInsTableUpdateCompanionBuilder = CheckInsCompanion Function({
  Value<String> id,
  Value<String> petId,
  Value<DateTime> observedAt,
  Value<bool> isBackfilled,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$CheckInsTableReferences
    extends BaseReferences<_$AppDatabase, $CheckInsTable, CheckInRow> {
  $$CheckInsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('check_ins__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ObservationsTable, List<ObservationRow>>
  _observationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.observations,
    aliasName: 'check_ins__id__observations__checkin_id',
  );

  $$ObservationsTableProcessedTableManager get observationsRefs {
    final manager = $$ObservationsTableTableManager(
      $_db,
      $_db.observations,
    ).filter((f) => f.checkinId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_observationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CheckInsTableFilterComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableFilterComposer({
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

  ColumnFilters<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBackfilled => $composableBuilder(
    column: $table.isBackfilled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> observationsRefs(
    Expression<bool> Function($$ObservationsTableFilterComposer f) f,
  ) {
    final $$ObservationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.checkinId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableFilterComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CheckInsTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBackfilled => $composableBuilder(
    column: $table.isBackfilled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CheckInsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get observedAt => $composableBuilder(
    column: $table.observedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBackfilled => $composableBuilder(
    column: $table.isBackfilled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> observationsRefs<T extends Object>(
    Expression<T> Function($$ObservationsTableAnnotationComposer a) f,
  ) {
    final $$ObservationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.observations,
      getReferencedColumn: (t) => t.checkinId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObservationsTableAnnotationComposer(
            $db: $db,
            $table: $db.observations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CheckInsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckInsTable,
          CheckInRow,
          $$CheckInsTableFilterComposer,
          $$CheckInsTableOrderingComposer,
          $$CheckInsTableAnnotationComposer,
          $$CheckInsTableCreateCompanionBuilder,
          $$CheckInsTableUpdateCompanionBuilder,
          (CheckInRow, $$CheckInsTableReferences),
          CheckInRow,
          PrefetchHooks Function({bool petId, bool observationsRefs})
        > {
  $$CheckInsTableTableManager(_$AppDatabase db, $CheckInsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckInsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckInsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckInsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<DateTime> observedAt = const Value.absent(),
                Value<bool> isBackfilled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion(
                id: id,
                petId: petId,
                observedAt: observedAt,
                isBackfilled: isBackfilled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required DateTime observedAt,
                Value<bool> isBackfilled = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion.insert(
                id: id,
                petId: petId,
                observedAt: observedAt,
                isBackfilled: isBackfilled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CheckInsTable, CheckInRow>(table),
                  $$CheckInsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false, observationsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (observationsRefs) db.observations],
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$CheckInsTableReferences._petIdTable(
                          db,
                        ),
                        referencedColumn: $$CheckInsTableReferences
                            ._petIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (observationsRefs)
                    await $_getPrefetchedDataByColumns<
                      CheckInRow,
                      $CheckInsTable,
                      ObservationRow,
                      $ObservationsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CheckInsTableReferences
                          ._observationsRefsTable(db),
                      managerFromTypedResult: (p0) => $$CheckInsTableReferences(
                        db,
                        table,
                        p0,
                      ).observationsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'checkin_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CheckInsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckInsTable,
      CheckInRow,
      $$CheckInsTableFilterComposer,
      $$CheckInsTableOrderingComposer,
      $$CheckInsTableAnnotationComposer,
      $$CheckInsTableCreateCompanionBuilder,
      $$CheckInsTableUpdateCompanionBuilder,
      (CheckInRow, $$CheckInsTableReferences),
      CheckInRow,
      PrefetchHooks Function({bool petId, bool observationsRefs})
    >;
typedef $$ObservationsTableCreateCompanionBuilder =
    ObservationsCompanion Function({
      required String id,
      required String checkinId,
      required String petId,
      required String kind,
      Value<double?> valueNum,
      Value<String?> valueCode,
      Value<String?> unit,
      Value<String?> photoId,
      Value<String?> note,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ObservationsTableUpdateCompanionBuilder =
    ObservationsCompanion Function({
      Value<String> id,
      Value<String> checkinId,
      Value<String> petId,
      Value<String> kind,
      Value<double?> valueNum,
      Value<String?> valueCode,
      Value<String?> unit,
      Value<String?> photoId,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ObservationsTableReferences
    extends BaseReferences<_$AppDatabase, $ObservationsTable, ObservationRow> {
  $$ObservationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CheckInsTable _checkinIdTable(_$AppDatabase db) =>
      db.checkIns.createAlias('observations__checkin_id__check_ins__id');

  $$CheckInsTableProcessedTableManager get checkinId {
    final $_column = $_itemColumn<String>('checkin_id')!;

    final manager = $$CheckInsTableTableManager(
      $_db,
      $_db.checkIns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_checkinIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('observations__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableFilterComposer({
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

  ColumnFilters<double> get valueNum => $composableBuilder(
    column: $table.valueNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueCode => $composableBuilder(
    column: $table.valueCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CheckInsTableFilterComposer get checkinId {
    final $$CheckInsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkinId,
      referencedTable: $db.checkIns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckInsTableFilterComposer(
            $db: $db,
            $table: $db.checkIns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableOrderingComposer({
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

  ColumnOrderings<double> get valueNum => $composableBuilder(
    column: $table.valueNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueCode => $composableBuilder(
    column: $table.valueCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoId => $composableBuilder(
    column: $table.photoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CheckInsTableOrderingComposer get checkinId {
    final $$CheckInsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkinId,
      referencedTable: $db.checkIns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckInsTableOrderingComposer(
            $db: $db,
            $table: $db.checkIns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObservationsTable> {
  $$ObservationsTableAnnotationComposer({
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

  GeneratedColumn<double> get valueNum =>
      $composableBuilder(column: $table.valueNum, builder: (column) => column);

  GeneratedColumn<String> get valueCode =>
      $composableBuilder(column: $table.valueCode, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get photoId =>
      $composableBuilder(column: $table.photoId, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CheckInsTableAnnotationComposer get checkinId {
    final $$CheckInsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.checkinId,
      referencedTable: $db.checkIns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckInsTableAnnotationComposer(
            $db: $db,
            $table: $db.checkIns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObservationsTable,
          ObservationRow,
          $$ObservationsTableFilterComposer,
          $$ObservationsTableOrderingComposer,
          $$ObservationsTableAnnotationComposer,
          $$ObservationsTableCreateCompanionBuilder,
          $$ObservationsTableUpdateCompanionBuilder,
          (ObservationRow, $$ObservationsTableReferences),
          ObservationRow,
          PrefetchHooks Function({bool checkinId, bool petId})
        > {
  $$ObservationsTableTableManager(_$AppDatabase db, $ObservationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> checkinId = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double?> valueNum = const Value.absent(),
                Value<String?> valueCode = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObservationsCompanion(
                id: id,
                checkinId: checkinId,
                petId: petId,
                kind: kind,
                valueNum: valueNum,
                valueCode: valueCode,
                unit: unit,
                photoId: photoId,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String checkinId,
                required String petId,
                required String kind,
                Value<double?> valueNum = const Value.absent(),
                Value<String?> valueCode = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> photoId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ObservationsCompanion.insert(
                id: id,
                checkinId: checkinId,
                petId: petId,
                kind: kind,
                valueNum: valueNum,
                valueCode: valueCode,
                unit: unit,
                photoId: photoId,
                note: note,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ObservationsTable, ObservationRow>(table),
                  $$ObservationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({checkinId = false, petId = false}) {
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
                    if (checkinId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.checkinId,
                        referencedTable: $$ObservationsTableReferences
                            ._checkinIdTable(db),
                        referencedColumn: $$ObservationsTableReferences
                            ._checkinIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$ObservationsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$ObservationsTableReferences
                            ._petIdTable(db)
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

typedef $$ObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObservationsTable,
      ObservationRow,
      $$ObservationsTableFilterComposer,
      $$ObservationsTableOrderingComposer,
      $$ObservationsTableAnnotationComposer,
      $$ObservationsTableCreateCompanionBuilder,
      $$ObservationsTableUpdateCompanionBuilder,
      (ObservationRow, $$ObservationsTableReferences),
      ObservationRow,
      PrefetchHooks Function({bool checkinId, bool petId})
    >;
typedef $$BaselinesTableCreateCompanionBuilder = BaselinesCompanion Function({
  required String petId,
  required String kind,
  Value<String> unit,
  required String status,
  Value<double?> median,
  Value<double?> low,
  Value<double?> high,
  required int windowDays,
  required int sampleCount,
  Value<DateTime?> latestSampleAt,
  required DateTime computedAt,
  required String algorithmVersion,
  Value<int> rowid,
});
typedef $$BaselinesTableUpdateCompanionBuilder = BaselinesCompanion Function({
  Value<String> petId,
  Value<String> kind,
  Value<String> unit,
  Value<String> status,
  Value<double?> median,
  Value<double?> low,
  Value<double?> high,
  Value<int> windowDays,
  Value<int> sampleCount,
  Value<DateTime?> latestSampleAt,
  Value<DateTime> computedAt,
  Value<String> algorithmVersion,
  Value<int> rowid,
});

final class $$BaselinesTableReferences
    extends BaseReferences<_$AppDatabase, $BaselinesTable, BaselineRow> {
  $$BaselinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('baselines__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BaselinesTableFilterComposer
    extends Composer<_$AppDatabase, $BaselinesTable> {
  $$BaselinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get median => $composableBuilder(
    column: $table.median,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get low => $composableBuilder(
    column: $table.low,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get high => $composableBuilder(
    column: $table.high,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get latestSampleAt => $composableBuilder(
    column: $table.latestSampleAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BaselinesTableOrderingComposer
    extends Composer<_$AppDatabase, $BaselinesTable> {
  $$BaselinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get median => $composableBuilder(
    column: $table.median,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get low => $composableBuilder(
    column: $table.low,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get high => $composableBuilder(
    column: $table.high,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get latestSampleAt => $composableBuilder(
    column: $table.latestSampleAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BaselinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BaselinesTable> {
  $$BaselinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get median =>
      $composableBuilder(column: $table.median, builder: (column) => column);

  GeneratedColumn<double> get low =>
      $composableBuilder(column: $table.low, builder: (column) => column);

  GeneratedColumn<double> get high =>
      $composableBuilder(column: $table.high, builder: (column) => column);

  GeneratedColumn<int> get windowDays => $composableBuilder(
    column: $table.windowDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get latestSampleAt => $composableBuilder(
    column: $table.latestSampleAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get computedAt => $composableBuilder(
    column: $table.computedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => column,
  );

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BaselinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BaselinesTable,
          BaselineRow,
          $$BaselinesTableFilterComposer,
          $$BaselinesTableOrderingComposer,
          $$BaselinesTableAnnotationComposer,
          $$BaselinesTableCreateCompanionBuilder,
          $$BaselinesTableUpdateCompanionBuilder,
          (BaselineRow, $$BaselinesTableReferences),
          BaselineRow,
          PrefetchHooks Function({bool petId})
        > {
  $$BaselinesTableTableManager(_$AppDatabase db, $BaselinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BaselinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BaselinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BaselinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> petId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double?> median = const Value.absent(),
                Value<double?> low = const Value.absent(),
                Value<double?> high = const Value.absent(),
                Value<int> windowDays = const Value.absent(),
                Value<int> sampleCount = const Value.absent(),
                Value<DateTime?> latestSampleAt = const Value.absent(),
                Value<DateTime> computedAt = const Value.absent(),
                Value<String> algorithmVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BaselinesCompanion(
                petId: petId,
                kind: kind,
                unit: unit,
                status: status,
                median: median,
                low: low,
                high: high,
                windowDays: windowDays,
                sampleCount: sampleCount,
                latestSampleAt: latestSampleAt,
                computedAt: computedAt,
                algorithmVersion: algorithmVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String petId,
                required String kind,
                Value<String> unit = const Value.absent(),
                required String status,
                Value<double?> median = const Value.absent(),
                Value<double?> low = const Value.absent(),
                Value<double?> high = const Value.absent(),
                required int windowDays,
                required int sampleCount,
                Value<DateTime?> latestSampleAt = const Value.absent(),
                required DateTime computedAt,
                required String algorithmVersion,
                Value<int> rowid = const Value.absent(),
              }) => BaselinesCompanion.insert(
                petId: petId,
                kind: kind,
                unit: unit,
                status: status,
                median: median,
                low: low,
                high: high,
                windowDays: windowDays,
                sampleCount: sampleCount,
                latestSampleAt: latestSampleAt,
                computedAt: computedAt,
                algorithmVersion: algorithmVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BaselinesTable, BaselineRow>(table),
                  $$BaselinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$BaselinesTableReferences._petIdTable(
                          db,
                        ),
                        referencedColumn: $$BaselinesTableReferences
                            ._petIdTable(db)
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

typedef $$BaselinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BaselinesTable,
      BaselineRow,
      $$BaselinesTableFilterComposer,
      $$BaselinesTableOrderingComposer,
      $$BaselinesTableAnnotationComposer,
      $$BaselinesTableCreateCompanionBuilder,
      $$BaselinesTableUpdateCompanionBuilder,
      (BaselineRow, $$BaselinesTableReferences),
      BaselineRow,
      PrefetchHooks Function({bool petId})
    >;
typedef $$AlertsTableCreateCompanionBuilder = AlertsCompanion Function({
  required String id,
  required String petId,
  required String ruleId,
  required String ruleVersion,
  required String engineVersion,
  required String level,
  required DateTime triggeredAt,
  Value<DateTime?> acknowledgedAt,
  Value<String?> triageSessionId,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$AlertsTableUpdateCompanionBuilder = AlertsCompanion Function({
  Value<String> id,
  Value<String> petId,
  Value<String> ruleId,
  Value<String> ruleVersion,
  Value<String> engineVersion,
  Value<String> level,
  Value<DateTime> triggeredAt,
  Value<DateTime?> acknowledgedAt,
  Value<String?> triageSessionId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$AlertsTableReferences
    extends BaseReferences<_$AppDatabase, $AlertsTable, AlertRow> {
  $$AlertsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('alerts__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlertsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableFilterComposer({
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

  ColumnFilters<String> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get triggeredAt => $composableBuilder(
    column: $table.triggeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triageSessionId => $composableBuilder(
    column: $table.triageSessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableOrderingComposer({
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

  ColumnOrderings<String> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get triggeredAt => $composableBuilder(
    column: $table.triggeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triageSessionId => $composableBuilder(
    column: $table.triageSessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertsTable> {
  $$AlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ruleId =>
      $composableBuilder(column: $table.ruleId, builder: (column) => column);

  GeneratedColumn<String> get ruleVersion => $composableBuilder(
    column: $table.ruleVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<DateTime> get triggeredAt => $composableBuilder(
    column: $table.triggeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get acknowledgedAt => $composableBuilder(
    column: $table.acknowledgedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triageSessionId => $composableBuilder(
    column: $table.triageSessionId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertsTable,
          AlertRow,
          $$AlertsTableFilterComposer,
          $$AlertsTableOrderingComposer,
          $$AlertsTableAnnotationComposer,
          $$AlertsTableCreateCompanionBuilder,
          $$AlertsTableUpdateCompanionBuilder,
          (AlertRow, $$AlertsTableReferences),
          AlertRow,
          PrefetchHooks Function({bool petId})
        > {
  $$AlertsTableTableManager(_$AppDatabase db, $AlertsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> ruleId = const Value.absent(),
                Value<String> ruleVersion = const Value.absent(),
                Value<String> engineVersion = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<DateTime> triggeredAt = const Value.absent(),
                Value<DateTime?> acknowledgedAt = const Value.absent(),
                Value<String?> triageSessionId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlertsCompanion(
                id: id,
                petId: petId,
                ruleId: ruleId,
                ruleVersion: ruleVersion,
                engineVersion: engineVersion,
                level: level,
                triggeredAt: triggeredAt,
                acknowledgedAt: acknowledgedAt,
                triageSessionId: triageSessionId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String ruleId,
                required String ruleVersion,
                required String engineVersion,
                required String level,
                required DateTime triggeredAt,
                Value<DateTime?> acknowledgedAt = const Value.absent(),
                Value<String?> triageSessionId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AlertsCompanion.insert(
                id: id,
                petId: petId,
                ruleId: ruleId,
                ruleVersion: ruleVersion,
                engineVersion: engineVersion,
                level: level,
                triggeredAt: triggeredAt,
                acknowledgedAt: acknowledgedAt,
                triageSessionId: triageSessionId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertsTable, AlertRow>(table),
                  $$AlertsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$AlertsTableReferences._petIdTable(
                          db,
                        ),
                        referencedColumn: $$AlertsTableReferences
                            ._petIdTable(db)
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

typedef $$AlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertsTable,
      AlertRow,
      $$AlertsTableFilterComposer,
      $$AlertsTableOrderingComposer,
      $$AlertsTableAnnotationComposer,
      $$AlertsTableCreateCompanionBuilder,
      $$AlertsTableUpdateCompanionBuilder,
      (AlertRow, $$AlertsTableReferences),
      AlertRow,
      PrefetchHooks Function({bool petId})
    >;
typedef $$TriageSessionsTableCreateCompanionBuilder =
    TriageSessionsCompanion Function({
      required String id,
      required String petId,
      required String workflowVersion,
      required String engineVersion,
      required String entry,
      required String steps,
      required String resultLevel,
      Value<String> candidates,
      required String ruleRefs,
      Value<String> moduleRefs,
      Value<DateTime?> followUpAt,
      Value<bool> followUpProvisional,
      Value<String?> outcome,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$TriageSessionsTableUpdateCompanionBuilder =
    TriageSessionsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> workflowVersion,
      Value<String> engineVersion,
      Value<String> entry,
      Value<String> steps,
      Value<String> resultLevel,
      Value<String> candidates,
      Value<String> ruleRefs,
      Value<String> moduleRefs,
      Value<DateTime?> followUpAt,
      Value<bool> followUpProvisional,
      Value<String?> outcome,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$TriageSessionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $TriageSessionsTable, TriageSessionRow> {
  $$TriageSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('triage_sessions__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TriageSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $TriageSessionsTable> {
  $$TriageSessionsTableFilterComposer({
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

  ColumnFilters<String> get workflowVersion => $composableBuilder(
    column: $table.workflowVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entry => $composableBuilder(
    column: $table.entry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultLevel => $composableBuilder(
    column: $table.resultLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get candidates => $composableBuilder(
    column: $table.candidates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleRefs => $composableBuilder(
    column: $table.ruleRefs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moduleRefs => $composableBuilder(
    column: $table.moduleRefs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get followUpProvisional => $composableBuilder(
    column: $table.followUpProvisional,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TriageSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TriageSessionsTable> {
  $$TriageSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get workflowVersion => $composableBuilder(
    column: $table.workflowVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entry => $composableBuilder(
    column: $table.entry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultLevel => $composableBuilder(
    column: $table.resultLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get candidates => $composableBuilder(
    column: $table.candidates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleRefs => $composableBuilder(
    column: $table.ruleRefs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moduleRefs => $composableBuilder(
    column: $table.moduleRefs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get followUpProvisional => $composableBuilder(
    column: $table.followUpProvisional,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TriageSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TriageSessionsTable> {
  $$TriageSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workflowVersion => $composableBuilder(
    column: $table.workflowVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entry =>
      $composableBuilder(column: $table.entry, builder: (column) => column);

  GeneratedColumn<String> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<String> get resultLevel => $composableBuilder(
    column: $table.resultLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get candidates => $composableBuilder(
    column: $table.candidates,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleRefs =>
      $composableBuilder(column: $table.ruleRefs, builder: (column) => column);

  GeneratedColumn<String> get moduleRefs => $composableBuilder(
    column: $table.moduleRefs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get followUpAt => $composableBuilder(
    column: $table.followUpAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get followUpProvisional => $composableBuilder(
    column: $table.followUpProvisional,
    builder: (column) => column,
  );

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TriageSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TriageSessionsTable,
          TriageSessionRow,
          $$TriageSessionsTableFilterComposer,
          $$TriageSessionsTableOrderingComposer,
          $$TriageSessionsTableAnnotationComposer,
          $$TriageSessionsTableCreateCompanionBuilder,
          $$TriageSessionsTableUpdateCompanionBuilder,
          (TriageSessionRow, $$TriageSessionsTableReferences),
          TriageSessionRow,
          PrefetchHooks Function({bool petId})
        > {
  $$TriageSessionsTableTableManager(
    _$AppDatabase db,
    $TriageSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TriageSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TriageSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TriageSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> workflowVersion = const Value.absent(),
                Value<String> engineVersion = const Value.absent(),
                Value<String> entry = const Value.absent(),
                Value<String> steps = const Value.absent(),
                Value<String> resultLevel = const Value.absent(),
                Value<String> candidates = const Value.absent(),
                Value<String> ruleRefs = const Value.absent(),
                Value<String> moduleRefs = const Value.absent(),
                Value<DateTime?> followUpAt = const Value.absent(),
                Value<bool> followUpProvisional = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TriageSessionsCompanion(
                id: id,
                petId: petId,
                workflowVersion: workflowVersion,
                engineVersion: engineVersion,
                entry: entry,
                steps: steps,
                resultLevel: resultLevel,
                candidates: candidates,
                ruleRefs: ruleRefs,
                moduleRefs: moduleRefs,
                followUpAt: followUpAt,
                followUpProvisional: followUpProvisional,
                outcome: outcome,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String workflowVersion,
                required String engineVersion,
                required String entry,
                required String steps,
                required String resultLevel,
                Value<String> candidates = const Value.absent(),
                required String ruleRefs,
                Value<String> moduleRefs = const Value.absent(),
                Value<DateTime?> followUpAt = const Value.absent(),
                Value<bool> followUpProvisional = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TriageSessionsCompanion.insert(
                id: id,
                petId: petId,
                workflowVersion: workflowVersion,
                engineVersion: engineVersion,
                entry: entry,
                steps: steps,
                resultLevel: resultLevel,
                candidates: candidates,
                ruleRefs: ruleRefs,
                moduleRefs: moduleRefs,
                followUpAt: followUpAt,
                followUpProvisional: followUpProvisional,
                outcome: outcome,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TriageSessionsTable, TriageSessionRow>(table),
                  $$TriageSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$TriageSessionsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$TriageSessionsTableReferences
                            ._petIdTable(db)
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

typedef $$TriageSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TriageSessionsTable,
      TriageSessionRow,
      $$TriageSessionsTableFilterComposer,
      $$TriageSessionsTableOrderingComposer,
      $$TriageSessionsTableAnnotationComposer,
      $$TriageSessionsTableCreateCompanionBuilder,
      $$TriageSessionsTableUpdateCompanionBuilder,
      (TriageSessionRow, $$TriageSessionsTableReferences),
      TriageSessionRow,
      PrefetchHooks Function({bool petId})
    >;
typedef $$ClinicVisitsTableCreateCompanionBuilder =
    ClinicVisitsCompanion Function({
      required String id,
      required String petId,
      required DateTime visitedAt,
      Value<String?> clinicId,
      Value<String?> clinicName,
      Value<String?> vetName,
      Value<String?> reason,
      Value<String?> vetExplanation,
      Value<String?> ownerReportedDiagnosis,
      Value<bool> vetConfirmed,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ClinicVisitsTableUpdateCompanionBuilder =
    ClinicVisitsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<DateTime> visitedAt,
      Value<String?> clinicId,
      Value<String?> clinicName,
      Value<String?> vetName,
      Value<String?> reason,
      Value<String?> vetExplanation,
      Value<String?> ownerReportedDiagnosis,
      Value<bool> vetConfirmed,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ClinicVisitsTableReferences
    extends BaseReferences<_$AppDatabase, $ClinicVisitsTable, ClinicVisitRow> {
  $$ClinicVisitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('clinic_visits__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MedicationRecordsTable, List<MedicationRow>>
  _medicationRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.medicationRecords,
        aliasName: 'clinic_visits__id__medication_records__visit_id',
      );

  $$MedicationRecordsTableProcessedTableManager get medicationRecordsRefs {
    final manager = $$MedicationRecordsTableTableManager(
      $_db,
      $_db.medicationRecords,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _medicationRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PhotosTable, List<PhotoRow>> _photosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.photos,
    aliasName: 'clinic_visits__id__photos__visit_id',
  );

  $$PhotosTableProcessedTableManager get photosRefs {
    final manager = $$PhotosTableTableManager(
      $_db,
      $_db.photos,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_photosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PhotoContributionsTable,
    List<PhotoContributionRow>
  >
  _photoContributionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.photoContributions,
        aliasName: 'clinic_visits__id__photo_contributions__visit_id',
      );

  $$PhotoContributionsTableProcessedTableManager get photoContributionsRefs {
    final manager = $$PhotoContributionsTableTableManager(
      $_db,
      $_db.photoContributions,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _photoContributionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClinicVisitsTableFilterComposer
    extends Composer<_$AppDatabase, $ClinicVisitsTable> {
  $$ClinicVisitsTableFilterComposer({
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

  ColumnFilters<DateTime> get visitedAt => $composableBuilder(
    column: $table.visitedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clinicId => $composableBuilder(
    column: $table.clinicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clinicName => $composableBuilder(
    column: $table.clinicName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vetName => $composableBuilder(
    column: $table.vetName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vetExplanation => $composableBuilder(
    column: $table.vetExplanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerReportedDiagnosis => $composableBuilder(
    column: $table.ownerReportedDiagnosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vetConfirmed => $composableBuilder(
    column: $table.vetConfirmed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> medicationRecordsRefs(
    Expression<bool> Function($$MedicationRecordsTableFilterComposer f) f,
  ) {
    final $$MedicationRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicationRecords,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicationRecordsTableFilterComposer(
            $db: $db,
            $table: $db.medicationRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> photosRefs(
    Expression<bool> Function($$PhotosTableFilterComposer f) f,
  ) {
    final $$PhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableFilterComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> photoContributionsRefs(
    Expression<bool> Function($$PhotoContributionsTableFilterComposer f) f,
  ) {
    final $$PhotoContributionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photoContributions,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotoContributionsTableFilterComposer(
            $db: $db,
            $table: $db.photoContributions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClinicVisitsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClinicVisitsTable> {
  $$ClinicVisitsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get visitedAt => $composableBuilder(
    column: $table.visitedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clinicId => $composableBuilder(
    column: $table.clinicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clinicName => $composableBuilder(
    column: $table.clinicName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vetName => $composableBuilder(
    column: $table.vetName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vetExplanation => $composableBuilder(
    column: $table.vetExplanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerReportedDiagnosis => $composableBuilder(
    column: $table.ownerReportedDiagnosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vetConfirmed => $composableBuilder(
    column: $table.vetConfirmed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClinicVisitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClinicVisitsTable> {
  $$ClinicVisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get visitedAt =>
      $composableBuilder(column: $table.visitedAt, builder: (column) => column);

  GeneratedColumn<String> get clinicId =>
      $composableBuilder(column: $table.clinicId, builder: (column) => column);

  GeneratedColumn<String> get clinicName => $composableBuilder(
    column: $table.clinicName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vetName =>
      $composableBuilder(column: $table.vetName, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get vetExplanation => $composableBuilder(
    column: $table.vetExplanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerReportedDiagnosis => $composableBuilder(
    column: $table.ownerReportedDiagnosis,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get vetConfirmed => $composableBuilder(
    column: $table.vetConfirmed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> medicationRecordsRefs<T extends Object>(
    Expression<T> Function($$MedicationRecordsTableAnnotationComposer a) f,
  ) {
    final $$MedicationRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.medicationRecords,
          getReferencedColumn: (t) => t.visitId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MedicationRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.medicationRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> photosRefs<T extends Object>(
    Expression<T> Function($$PhotosTableAnnotationComposer a) f,
  ) {
    final $$PhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> photoContributionsRefs<T extends Object>(
    Expression<T> Function($$PhotoContributionsTableAnnotationComposer a) f,
  ) {
    final $$PhotoContributionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.photoContributions,
          getReferencedColumn: (t) => t.visitId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PhotoContributionsTableAnnotationComposer(
                $db: $db,
                $table: $db.photoContributions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ClinicVisitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClinicVisitsTable,
          ClinicVisitRow,
          $$ClinicVisitsTableFilterComposer,
          $$ClinicVisitsTableOrderingComposer,
          $$ClinicVisitsTableAnnotationComposer,
          $$ClinicVisitsTableCreateCompanionBuilder,
          $$ClinicVisitsTableUpdateCompanionBuilder,
          (ClinicVisitRow, $$ClinicVisitsTableReferences),
          ClinicVisitRow,
          PrefetchHooks Function({
            bool petId,
            bool medicationRecordsRefs,
            bool photosRefs,
            bool photoContributionsRefs,
          })
        > {
  $$ClinicVisitsTableTableManager(_$AppDatabase db, $ClinicVisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClinicVisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClinicVisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClinicVisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<DateTime> visitedAt = const Value.absent(),
                Value<String?> clinicId = const Value.absent(),
                Value<String?> clinicName = const Value.absent(),
                Value<String?> vetName = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> vetExplanation = const Value.absent(),
                Value<String?> ownerReportedDiagnosis = const Value.absent(),
                Value<bool> vetConfirmed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClinicVisitsCompanion(
                id: id,
                petId: petId,
                visitedAt: visitedAt,
                clinicId: clinicId,
                clinicName: clinicName,
                vetName: vetName,
                reason: reason,
                vetExplanation: vetExplanation,
                ownerReportedDiagnosis: ownerReportedDiagnosis,
                vetConfirmed: vetConfirmed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required DateTime visitedAt,
                Value<String?> clinicId = const Value.absent(),
                Value<String?> clinicName = const Value.absent(),
                Value<String?> vetName = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> vetExplanation = const Value.absent(),
                Value<String?> ownerReportedDiagnosis = const Value.absent(),
                Value<bool> vetConfirmed = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ClinicVisitsCompanion.insert(
                id: id,
                petId: petId,
                visitedAt: visitedAt,
                clinicId: clinicId,
                clinicName: clinicName,
                vetName: vetName,
                reason: reason,
                vetExplanation: vetExplanation,
                ownerReportedDiagnosis: ownerReportedDiagnosis,
                vetConfirmed: vetConfirmed,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClinicVisitsTable, ClinicVisitRow>(table),
                  $$ClinicVisitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                petId = false,
                medicationRecordsRefs = false,
                photosRefs = false,
                photoContributionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicationRecordsRefs) db.medicationRecords,
                    if (photosRefs) db.photos,
                    if (photoContributionsRefs) db.photoContributions,
                  ],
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
                        if (petId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.petId,
                            referencedTable: $$ClinicVisitsTableReferences
                                ._petIdTable(db),
                            referencedColumn: $$ClinicVisitsTableReferences
                                ._petIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicationRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          ClinicVisitRow,
                          $ClinicVisitsTable,
                          MedicationRow,
                          $MedicationRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClinicVisitsTableReferences
                              ._medicationRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClinicVisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).medicationRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                      if (photosRefs)
                        await $_getPrefetchedDataByColumns<
                          ClinicVisitRow,
                          $ClinicVisitsTable,
                          PhotoRow,
                          $PhotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClinicVisitsTableReferences
                              ._photosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClinicVisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).photosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                      if (photoContributionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ClinicVisitRow,
                          $ClinicVisitsTable,
                          PhotoContributionRow,
                          $PhotoContributionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ClinicVisitsTableReferences
                              ._photoContributionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClinicVisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).photoContributionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ClinicVisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClinicVisitsTable,
      ClinicVisitRow,
      $$ClinicVisitsTableFilterComposer,
      $$ClinicVisitsTableOrderingComposer,
      $$ClinicVisitsTableAnnotationComposer,
      $$ClinicVisitsTableCreateCompanionBuilder,
      $$ClinicVisitsTableUpdateCompanionBuilder,
      (ClinicVisitRow, $$ClinicVisitsTableReferences),
      ClinicVisitRow,
      PrefetchHooks Function({
        bool petId,
        bool medicationRecordsRefs,
        bool photosRefs,
        bool photoContributionsRefs,
      })
    >;
typedef $$MedicationRecordsTableCreateCompanionBuilder =
    MedicationRecordsCompanion Function({
      required String id,
      required String petId,
      Value<String?> visitId,
      required String nameAsPrescribed,
      Value<String?> instructionsAsGiven,
      Value<int> position,
      Value<DateTime?> start,
      Value<DateTime?> end,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MedicationRecordsTableUpdateCompanionBuilder =
    MedicationRecordsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String?> visitId,
      Value<String> nameAsPrescribed,
      Value<String?> instructionsAsGiven,
      Value<int> position,
      Value<DateTime?> start,
      Value<DateTime?> end,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$MedicationRecordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $MedicationRecordsTable, MedicationRow> {
  $$MedicationRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('medication_records__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ClinicVisitsTable _visitIdTable(_$AppDatabase db) => db.clinicVisits
      .createAlias('medication_records__visit_id__clinic_visits__id');

  $$ClinicVisitsTableProcessedTableManager? get visitId {
    final $_column = $_itemColumn<String>('visit_id');
    if ($_column == null) return null;
    final manager = $$ClinicVisitsTableTableManager(
      $_db,
      $_db.clinicVisits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MedicationRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $MedicationRecordsTable> {
  $$MedicationRecordsTableFilterComposer({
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

  ColumnFilters<String> get nameAsPrescribed => $composableBuilder(
    column: $table.nameAsPrescribed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructionsAsGiven => $composableBuilder(
    column: $table.instructionsAsGiven,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableFilterComposer get visitId {
    final $$ClinicVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableFilterComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicationRecordsTable> {
  $$MedicationRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get nameAsPrescribed => $composableBuilder(
    column: $table.nameAsPrescribed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructionsAsGiven => $composableBuilder(
    column: $table.instructionsAsGiven,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableOrderingComposer get visitId {
    final $$ClinicVisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableOrderingComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicationRecordsTable> {
  $$MedicationRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameAsPrescribed => $composableBuilder(
    column: $table.nameAsPrescribed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instructionsAsGiven => $composableBuilder(
    column: $table.instructionsAsGiven,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<DateTime> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableAnnotationComposer get visitId {
    final $$ClinicVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicationRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicationRecordsTable,
          MedicationRow,
          $$MedicationRecordsTableFilterComposer,
          $$MedicationRecordsTableOrderingComposer,
          $$MedicationRecordsTableAnnotationComposer,
          $$MedicationRecordsTableCreateCompanionBuilder,
          $$MedicationRecordsTableUpdateCompanionBuilder,
          (MedicationRow, $$MedicationRecordsTableReferences),
          MedicationRow,
          PrefetchHooks Function({bool petId, bool visitId})
        > {
  $$MedicationRecordsTableTableManager(
    _$AppDatabase db,
    $MedicationRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicationRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicationRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicationRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String?> visitId = const Value.absent(),
                Value<String> nameAsPrescribed = const Value.absent(),
                Value<String?> instructionsAsGiven = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime?> start = const Value.absent(),
                Value<DateTime?> end = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicationRecordsCompanion(
                id: id,
                petId: petId,
                visitId: visitId,
                nameAsPrescribed: nameAsPrescribed,
                instructionsAsGiven: instructionsAsGiven,
                position: position,
                start: start,
                end: end,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                Value<String?> visitId = const Value.absent(),
                required String nameAsPrescribed,
                Value<String?> instructionsAsGiven = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime?> start = const Value.absent(),
                Value<DateTime?> end = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MedicationRecordsCompanion.insert(
                id: id,
                petId: petId,
                visitId: visitId,
                nameAsPrescribed: nameAsPrescribed,
                instructionsAsGiven: instructionsAsGiven,
                position: position,
                start: start,
                end: end,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicationRecordsTable, MedicationRow>(table),
                  $$MedicationRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false, visitId = false}) {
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
                    if (petId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.petId,
                        referencedTable: $$MedicationRecordsTableReferences
                            ._petIdTable(db),
                        referencedColumn: $$MedicationRecordsTableReferences
                            ._petIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (visitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.visitId,
                        referencedTable: $$MedicationRecordsTableReferences
                            ._visitIdTable(db),
                        referencedColumn: $$MedicationRecordsTableReferences
                            ._visitIdTable(db)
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

typedef $$MedicationRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicationRecordsTable,
      MedicationRow,
      $$MedicationRecordsTableFilterComposer,
      $$MedicationRecordsTableOrderingComposer,
      $$MedicationRecordsTableAnnotationComposer,
      $$MedicationRecordsTableCreateCompanionBuilder,
      $$MedicationRecordsTableUpdateCompanionBuilder,
      (MedicationRow, $$MedicationRecordsTableReferences),
      MedicationRow,
      PrefetchHooks Function({bool petId, bool visitId})
    >;
typedef $$PhotosTableCreateCompanionBuilder = PhotosCompanion Function({
  required String id,
  required String petId,
  Value<String?> visitId,
  required DateTime takenAt,
  required Uint8List bytes,
  required String mimeType,
  Value<String?> caption,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$PhotosTableUpdateCompanionBuilder = PhotosCompanion Function({
  Value<String> id,
  Value<String> petId,
  Value<String?> visitId,
  Value<DateTime> takenAt,
  Value<Uint8List> bytes,
  Value<String> mimeType,
  Value<String?> caption,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$PhotosTableReferences
    extends BaseReferences<_$AppDatabase, $PhotosTable, PhotoRow> {
  $$PhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('photos__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ClinicVisitsTable _visitIdTable(_$AppDatabase db) =>
      db.clinicVisits.createAlias('photos__visit_id__clinic_visits__id');

  $$ClinicVisitsTableProcessedTableManager? get visitId {
    final $_column = $_itemColumn<String>('visit_id');
    if ($_column == null) return null;
    final manager = $$ClinicVisitsTableTableManager(
      $_db,
      $_db.clinicVisits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $PhotoContributionsTable,
    List<PhotoContributionRow>
  >
  _photoContributionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.photoContributions,
        aliasName: 'photos__id__photo_contributions__photo_id',
      );

  $$PhotoContributionsTableProcessedTableManager get photoContributionsRefs {
    final manager = $$PhotoContributionsTableTableManager(
      $_db,
      $_db.photoContributions,
    ).filter((f) => f.photoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _photoContributionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PhotosTableFilterComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableFilterComposer({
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

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableFilterComposer get visitId {
    final $$ClinicVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableFilterComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> photoContributionsRefs(
    Expression<bool> Function($$PhotoContributionsTableFilterComposer f) f,
  ) {
    final $$PhotoContributionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.photoContributions,
      getReferencedColumn: (t) => t.photoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotoContributionsTableFilterComposer(
            $db: $db,
            $table: $db.photoContributions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableOrderingComposer({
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

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableOrderingComposer get visitId {
    final $$ClinicVisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableOrderingComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhotosTable> {
  $$PhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableAnnotationComposer get visitId {
    final $$ClinicVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> photoContributionsRefs<T extends Object>(
    Expression<T> Function($$PhotoContributionsTableAnnotationComposer a) f,
  ) {
    final $$PhotoContributionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.photoContributions,
          getReferencedColumn: (t) => t.photoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PhotoContributionsTableAnnotationComposer(
                $db: $db,
                $table: $db.photoContributions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhotosTable,
          PhotoRow,
          $$PhotosTableFilterComposer,
          $$PhotosTableOrderingComposer,
          $$PhotosTableAnnotationComposer,
          $$PhotosTableCreateCompanionBuilder,
          $$PhotosTableUpdateCompanionBuilder,
          (PhotoRow, $$PhotosTableReferences),
          PhotoRow,
          PrefetchHooks Function({
            bool petId,
            bool visitId,
            bool photoContributionsRefs,
          })
        > {
  $$PhotosTableTableManager(_$AppDatabase db, $PhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String?> visitId = const Value.absent(),
                Value<DateTime> takenAt = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String?> caption = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotosCompanion(
                id: id,
                petId: petId,
                visitId: visitId,
                takenAt: takenAt,
                bytes: bytes,
                mimeType: mimeType,
                caption: caption,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                Value<String?> visitId = const Value.absent(),
                required DateTime takenAt,
                required Uint8List bytes,
                required String mimeType,
                Value<String?> caption = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PhotosCompanion.insert(
                id: id,
                petId: petId,
                visitId: visitId,
                takenAt: takenAt,
                bytes: bytes,
                mimeType: mimeType,
                caption: caption,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhotosTable, PhotoRow>(table),
                  $$PhotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                petId = false,
                visitId = false,
                photoContributionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (photoContributionsRefs) db.photoContributions,
                  ],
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
                        if (petId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.petId,
                            referencedTable: $$PhotosTableReferences
                                ._petIdTable(db),
                            referencedColumn: $$PhotosTableReferences
                                ._petIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (visitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.visitId,
                            referencedTable: $$PhotosTableReferences
                                ._visitIdTable(db),
                            referencedColumn: $$PhotosTableReferences
                                ._visitIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (photoContributionsRefs)
                        await $_getPrefetchedDataByColumns<
                          PhotoRow,
                          $PhotosTable,
                          PhotoContributionRow,
                          $PhotoContributionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PhotosTableReferences
                              ._photoContributionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PhotosTableReferences(
                                db,
                                table,
                                p0,
                              ).photoContributionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'photo_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhotosTable,
      PhotoRow,
      $$PhotosTableFilterComposer,
      $$PhotosTableOrderingComposer,
      $$PhotosTableAnnotationComposer,
      $$PhotosTableCreateCompanionBuilder,
      $$PhotosTableUpdateCompanionBuilder,
      (PhotoRow, $$PhotosTableReferences),
      PhotoRow,
      PrefetchHooks Function({
        bool petId,
        bool visitId,
        bool photoContributionsRefs,
      })
    >;
typedef $$PhotoContributionsTableCreateCompanionBuilder =
    PhotoContributionsCompanion Function({
      required String id,
      required String photoId,
      required String petId,
      Value<String?> visitId,
      Value<String?> vetSaid,
      Value<String> labelQuality,
      Value<String> status,
      Value<String?> packageId,
      Value<DateTime?> sentAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PhotoContributionsTableUpdateCompanionBuilder =
    PhotoContributionsCompanion Function({
      Value<String> id,
      Value<String> photoId,
      Value<String> petId,
      Value<String?> visitId,
      Value<String?> vetSaid,
      Value<String> labelQuality,
      Value<String> status,
      Value<String?> packageId,
      Value<DateTime?> sentAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PhotoContributionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PhotoContributionsTable,
          PhotoContributionRow
        > {
  $$PhotoContributionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PhotosTable _photoIdTable(_$AppDatabase db) =>
      db.photos.createAlias('photo_contributions__photo_id__photos__id');

  $$PhotosTableProcessedTableManager get photoId {
    final $_column = $_itemColumn<String>('photo_id')!;

    final manager = $$PhotosTableTableManager(
      $_db,
      $_db.photos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_photoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('photo_contributions__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ClinicVisitsTable _visitIdTable(_$AppDatabase db) => db.clinicVisits
      .createAlias('photo_contributions__visit_id__clinic_visits__id');

  $$ClinicVisitsTableProcessedTableManager? get visitId {
    final $_column = $_itemColumn<String>('visit_id');
    if ($_column == null) return null;
    final manager = $$ClinicVisitsTableTableManager(
      $_db,
      $_db.clinicVisits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PhotoContributionsTableFilterComposer
    extends Composer<_$AppDatabase, $PhotoContributionsTable> {
  $$PhotoContributionsTableFilterComposer({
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

  ColumnFilters<String> get vetSaid => $composableBuilder(
    column: $table.vetSaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelQuality => $composableBuilder(
    column: $table.labelQuality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageId => $composableBuilder(
    column: $table.packageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PhotosTableFilterComposer get photoId {
    final $$PhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photoId,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableFilterComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableFilterComposer get visitId {
    final $$ClinicVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableFilterComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotoContributionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PhotoContributionsTable> {
  $$PhotoContributionsTableOrderingComposer({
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

  ColumnOrderings<String> get vetSaid => $composableBuilder(
    column: $table.vetSaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelQuality => $composableBuilder(
    column: $table.labelQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageId => $composableBuilder(
    column: $table.packageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PhotosTableOrderingComposer get photoId {
    final $$PhotosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photoId,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableOrderingComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableOrderingComposer get visitId {
    final $$ClinicVisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableOrderingComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotoContributionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhotoContributionsTable> {
  $$PhotoContributionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vetSaid =>
      $composableBuilder(column: $table.vetSaid, builder: (column) => column);

  GeneratedColumn<String> get labelQuality => $composableBuilder(
    column: $table.labelQuality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get packageId =>
      $composableBuilder(column: $table.packageId, builder: (column) => column);

  GeneratedColumn<DateTime> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PhotosTableAnnotationComposer get photoId {
    final $$PhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photoId,
      referencedTable: $db.photos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.photos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ClinicVisitsTableAnnotationComposer get visitId {
    final $$ClinicVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.clinicVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClinicVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.clinicVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhotoContributionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhotoContributionsTable,
          PhotoContributionRow,
          $$PhotoContributionsTableFilterComposer,
          $$PhotoContributionsTableOrderingComposer,
          $$PhotoContributionsTableAnnotationComposer,
          $$PhotoContributionsTableCreateCompanionBuilder,
          $$PhotoContributionsTableUpdateCompanionBuilder,
          (PhotoContributionRow, $$PhotoContributionsTableReferences),
          PhotoContributionRow,
          PrefetchHooks Function({bool photoId, bool petId, bool visitId})
        > {
  $$PhotoContributionsTableTableManager(
    _$AppDatabase db,
    $PhotoContributionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhotoContributionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhotoContributionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhotoContributionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> photoId = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String?> visitId = const Value.absent(),
                Value<String?> vetSaid = const Value.absent(),
                Value<String> labelQuality = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> packageId = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhotoContributionsCompanion(
                id: id,
                photoId: photoId,
                petId: petId,
                visitId: visitId,
                vetSaid: vetSaid,
                labelQuality: labelQuality,
                status: status,
                packageId: packageId,
                sentAt: sentAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String photoId,
                required String petId,
                Value<String?> visitId = const Value.absent(),
                Value<String?> vetSaid = const Value.absent(),
                Value<String> labelQuality = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> packageId = const Value.absent(),
                Value<DateTime?> sentAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PhotoContributionsCompanion.insert(
                id: id,
                photoId: photoId,
                petId: petId,
                visitId: visitId,
                vetSaid: vetSaid,
                labelQuality: labelQuality,
                status: status,
                packageId: packageId,
                sentAt: sentAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhotoContributionsTable, PhotoContributionRow>(
                    table,
                  ),
                  $$PhotoContributionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({photoId = false, petId = false, visitId = false}) {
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
                        if (photoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.photoId,
                            referencedTable: $$PhotoContributionsTableReferences
                                ._photoIdTable(db),
                            referencedColumn:
                                $$PhotoContributionsTableReferences
                                    ._photoIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (petId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.petId,
                            referencedTable: $$PhotoContributionsTableReferences
                                ._petIdTable(db),
                            referencedColumn:
                                $$PhotoContributionsTableReferences
                                    ._petIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (visitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.visitId,
                            referencedTable: $$PhotoContributionsTableReferences
                                ._visitIdTable(db),
                            referencedColumn:
                                $$PhotoContributionsTableReferences
                                    ._visitIdTable(db)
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

typedef $$PhotoContributionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhotoContributionsTable,
      PhotoContributionRow,
      $$PhotoContributionsTableFilterComposer,
      $$PhotoContributionsTableOrderingComposer,
      $$PhotoContributionsTableAnnotationComposer,
      $$PhotoContributionsTableCreateCompanionBuilder,
      $$PhotoContributionsTableUpdateCompanionBuilder,
      (PhotoContributionRow, $$PhotoContributionsTableReferences),
      PhotoContributionRow,
      PrefetchHooks Function({bool photoId, bool petId, bool visitId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PetsTableTableManager get pets => $$PetsTableTableManager(_db, _db.pets);
  $$ConsentRecordsTableTableManager get consentRecords =>
      $$ConsentRecordsTableTableManager(_db, _db.consentRecords);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$CheckInsTableTableManager get checkIns =>
      $$CheckInsTableTableManager(_db, _db.checkIns);
  $$ObservationsTableTableManager get observations =>
      $$ObservationsTableTableManager(_db, _db.observations);
  $$BaselinesTableTableManager get baselines =>
      $$BaselinesTableTableManager(_db, _db.baselines);
  $$AlertsTableTableManager get alerts =>
      $$AlertsTableTableManager(_db, _db.alerts);
  $$TriageSessionsTableTableManager get triageSessions =>
      $$TriageSessionsTableTableManager(_db, _db.triageSessions);
  $$ClinicVisitsTableTableManager get clinicVisits =>
      $$ClinicVisitsTableTableManager(_db, _db.clinicVisits);
  $$MedicationRecordsTableTableManager get medicationRecords =>
      $$MedicationRecordsTableTableManager(_db, _db.medicationRecords);
  $$PhotosTableTableManager get photos =>
      $$PhotosTableTableManager(_db, _db.photos);
  $$PhotoContributionsTableTableManager get photoContributions =>
      $$PhotoContributionsTableTableManager(_db, _db.photoContributions);
}
