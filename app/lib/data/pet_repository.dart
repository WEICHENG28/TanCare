import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';

/// Source of the current time and new IDs, so tests are repeatable.
abstract interface class IdClock {
  /// Current time in UTC.
  DateTime now();

  /// A new UUID v7.
  String newId();
}

/// A pet as the app uses it.
class Pet {
  /// Creates a pet.
  const new({
    required this.id,
    required this.name,
    required this.species,
    required this.sex,
    required this.neutered,
    required this.birthDateEstimated,
    required this.chronicConditions,
    required this.archived,
    required this.createdAt,
    required this.updatedAt,
    this.subspeciesOrBreed,
    this.sizeClass,
    this.birthDate,
    this.earType,
    this.allergies,
    this.coatColors = const [],
  });

  /// Maps a database row; unknown codes fall back to safe defaults.
  factory fromRow(PetRow row) => Pet(
    id: row.id,
    name: row.name,
    species: fromCode(Species.values, row.species) ?? Species.other,
    subspeciesOrBreed: row.subspeciesOrBreed,
    sizeClass: fromCode(SizeClass.values, row.sizeClass),
    birthDate: row.birthDate,
    birthDateEstimated: row.birthDateEstimated,
    sex: fromCode(Sex.values, row.sex) ?? Sex.unknown,
    neutered: fromCode(Neutered.values, row.neutered) ?? Neutered.unknown,
    earType: fromCode(EarType.values, row.earType),
    chronicConditions: _decodeList(row.chronicConditions),
    allergies: row.allergies,
    coatColors: decodeCoatColors(row.coatColors),
    archived: row.archived,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  /// ID.
  final String id;

  /// Name.
  final String name;

  /// Species.
  final Species species;

  /// Subspecies code (hamsters) or breed text.
  final String? subspeciesOrBreed;

  /// Size class.
  final SizeClass? sizeClass;

  /// Birth date (UTC midnight).
  final DateTime? birthDate;

  /// Whether [birthDate] came from an estimated age.
  final bool birthDateEstimated;

  /// Sex.
  final Sex sex;

  /// Neuter status.
  final Neutered neutered;

  /// Ear carriage.
  final EarType? earType;

  /// Condition labels the vet has told the owner about.
  final List<String> chronicConditions;

  /// Allergies (free text).
  final String? allergies;

  /// Coat colours for the avatar: main colour, then an optional patch
  /// colour, each `#RRGGBB` (ADR 0008). Empty when the owner has not chosen.
  final List<String> coatColors;

  /// Archived after death or rehoming.
  final bool archived;

  /// Creation time.
  final DateTime createdAt;

  /// Last update time.
  final DateTime updatedAt;

  /// Age in whole days on [today], or `null` without a birth date.
  int? ageInDays(DateTime today) {
    final born = birthDate;
    if (born == null) return null;
    return _dateOnly(today).difference(_dateOnly(born)).inDays;
  }
}

/// What the pet form edits.
class PetDraft {
  /// Creates a draft.
  const new({
    required this.name,
    required this.species,
    this.subspeciesOrBreed,
    this.sizeClass,
    this.birthDate,
    this.birthDateEstimated = false,
    this.sex = Sex.unknown,
    this.neutered = Neutered.unknown,
    this.earType,
    this.chronicConditions = const [],
    this.allergies,
    this.coatColors = const [],
  });

  /// A draft holding [pet]'s current values.
  factory fromPet(Pet pet) => PetDraft(
    name: pet.name,
    species: pet.species,
    subspeciesOrBreed: pet.subspeciesOrBreed,
    sizeClass: pet.sizeClass,
    birthDate: pet.birthDate,
    birthDateEstimated: pet.birthDateEstimated,
    sex: pet.sex,
    neutered: pet.neutered,
    earType: pet.earType,
    chronicConditions: pet.chronicConditions,
    allergies: pet.allergies,
    coatColors: pet.coatColors,
  );

  /// Name.
  final String name;

  /// Species.
  final Species species;

  /// Subspecies code (hamsters) or breed text.
  final String? subspeciesOrBreed;

  /// Size class.
  final SizeClass? sizeClass;

  /// Birth date.
  final DateTime? birthDate;

  /// Whether [birthDate] came from an estimated age.
  final bool birthDateEstimated;

  /// Sex.
  final Sex sex;

  /// Neuter status.
  final Neutered neutered;

  /// Ear carriage.
  final EarType? earType;

  /// Condition labels.
  final List<String> chronicConditions;

  /// Allergies.
  final String? allergies;

  /// Coat colours, as in [Pet.coatColors].
  final List<String> coatColors;
}

/// Birth date for an estimated age of [years] and [months] on [today]
/// (F0.1 AC2). Days past the end of a shorter month clamp to its last day.
DateTime birthDateFromEstimatedAge(DateTime today, int years, int months) {
  final total = today.year * 12 + (today.month - 1) - (years * 12 + months);
  final year = total ~/ 12;
  final month = total % 12 + 1;
  final lastDay = DateTime.utc(year, month + 1, 0).day;
  final day = today.day > lastDay ? lastDay : today.day;
  return DateTime.utc(year, month, day);
}

/// Whole calendar years and months from [birth] to [today] (inverse of
/// [birthDateFromEstimatedAge]). Negative ages become zero.
({int years, int months}) calendarAge(DateTime birth, DateTime today) {
  var months = (today.year - birth.year) * 12 + today.month - birth.month;
  if (today.day < birth.day) months--;
  if (months < 0) months = 0;
  return (years: months ~/ 12, months: months % 12);
}

/// Reads and writes pets (F0.1).
class PetRepository {
  /// Creates the repository.
  const new(this._db, this._clock);

  final AppDatabase _db;
  final IdClock _clock;

  /// All pets, active first then archived, each by name.
  Stream<List<Pet>> watchAll() {
    final query = _db.select(_db.pets)
      ..orderBy([
        (t) => OrderingTerm.asc(t.archived),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch().map((rows) => rows.map(Pet.fromRow).toList());
  }

  /// One pet, or `null` once it has been deleted.
  Stream<Pet?> watch(String id) {
    final query = _db.select(_db.pets)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : Pet.fromRow(row),
    );
  }

  /// One pet, or `null` when it does not exist.
  Future<Pet?> find(String id) async {
    final query = _db.select(_db.pets)..where((t) => t.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : Pet.fromRow(row);
  }

  /// Creates a pet and returns its ID.
  Future<String> create(PetDraft draft) async {
    final now = _clock.now();
    final id = _clock.newId();
    await _db
        .into(_db.pets)
        .insert(
          PetsCompanion.insert(
            id: id,
            name: draft.name.trim(),
            species: draft.species.code,
            createdAt: now,
            updatedAt: now,
          ).copyWith(
            subspeciesOrBreed: Value(_blankToNull(draft.subspeciesOrBreed)),
            sizeClass: Value(draft.sizeClass?.code),
            birthDate: Value(_dateOrNull(draft.birthDate)),
            birthDateEstimated: Value(draft.birthDateEstimated),
            sex: Value(draft.sex.code),
            neutered: Value(draft.neutered.code),
            earType: Value(draft.earType?.code),
            chronicConditions: Value(jsonEncode(draft.chronicConditions)),
            allergies: Value(_blankToNull(draft.allergies)),
            coatColors: Value(encodeCoatColors(draft.coatColors)),
          ),
        );
    return id;
  }

  /// Replaces the editable fields of pet [id].
  Future<void> update(String id, PetDraft draft) async {
    await (_db.update(_db.pets)..where((t) => t.id.equals(id))).write(
      PetsCompanion(
        name: Value(draft.name.trim()),
        species: Value(draft.species.code),
        subspeciesOrBreed: Value(_blankToNull(draft.subspeciesOrBreed)),
        sizeClass: Value(draft.sizeClass?.code),
        birthDate: Value(_dateOrNull(draft.birthDate)),
        birthDateEstimated: Value(draft.birthDateEstimated),
        sex: Value(draft.sex.code),
        neutered: Value(draft.neutered.code),
        earType: Value(draft.earType?.code),
        chronicConditions: Value(jsonEncode(draft.chronicConditions)),
        allergies: Value(_blankToNull(draft.allergies)),
        coatColors: Value(encodeCoatColors(draft.coatColors)),
        updatedAt: Value(_clock.now()),
      ),
    );
  }

  /// Archives or restores pet [id].
  Future<void> setArchived(String id, {required bool archived}) async {
    await (_db.update(_db.pets)..where((t) => t.id.equals(id))).write(
      PetsCompanion(archived: Value(archived), updatedAt: Value(_clock.now())),
    );
  }

  /// Permanently deletes pet [id] and everything that belongs to it
  /// (F0.1 AC4). Later tables reference pets with ON DELETE CASCADE.
  Future<void> delete(String id) async {
    await (_db.delete(_db.pets)..where((t) => t.id.equals(id))).go();
  }
}

List<String> _decodeList(String json) {
  final decoded = jsonDecode(json);
  if (decoded is! List<Object?>) return const [];
  return [
    for (final item in decoded)
      if (item is String) item,
  ];
}

final _hexColor = RegExp(r'^#[0-9A-F]{6}$');

/// The coat colours stored in [json]: valid `#RRGGBB` values only, at most
/// two, upper case. Anything else is dropped, so a bad value only loses the
/// colour, never the pet.
List<String> decodeCoatColors(String json) {
  final Object? decoded;
  try {
    decoded = jsonDecode(json);
  } on FormatException {
    return const [];
  }
  if (decoded is! List<Object?>) return const [];
  return [
    for (final item in decoded)
      if (item is String && _hexColor.hasMatch(item.toUpperCase()))
        item.toUpperCase(),
  ].take(2).toList();
}

/// [colors] as stored: the same rules as [decodeCoatColors].
String encodeCoatColors(List<String> colors) =>
    jsonEncode(decodeCoatColors(jsonEncode(colors)));

String? _blankToNull(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

DateTime? _dateOrNull(DateTime? value) =>
    value == null ? null : _dateOnly(value);

DateTime _dateOnly(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);
