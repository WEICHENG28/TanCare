import 'package:drift/drift.dart';

part 'database.g.dart';

/// Pet profile (DATA_MODEL `Pet`).
@DataClassName('PetRow')
class Pets extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// Name given by the owner.
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// `rabbit`, `hamster`, `guinea_pig`, `tortoise`, `parrot`, `other`.
  TextColumn get species => text()();

  /// Subspecies or breed code or free text, e.g. `syrian`, `holland_lop`.
  TextColumn get subspeciesOrBreed => text().nullable()();

  /// `small`, `medium`, `large`.
  TextColumn get sizeClass => text().nullable()();

  /// Birth date (UTC midnight).
  DateTimeColumn get birthDate => dateTime().nullable()();

  /// Whether [birthDate] was derived from an estimated age (F0.1 AC2).
  BoolColumn get birthDateEstimated =>
      boolean().withDefault(const Constant(false))();

  /// `male`, `female`, `unknown`.
  TextColumn get sex => text().withDefault(const Constant('unknown'))();

  /// `yes`, `no`, `unknown`.
  TextColumn get neutered => text().withDefault(const Constant('unknown'))();

  /// `erect`, `lop`.
  TextColumn get earType => text().nullable()();

  /// JSON list of colour codes (avatar, M0.8).
  TextColumn get coatColors => text().withDefault(const Constant('[]'))();

  /// JSON list of condition labels the vet has told the owner about.
  TextColumn get chronicConditions =>
      text().withDefault(const Constant('[]'))();

  /// Free text.
  TextColumn get allergies => text().nullable()();

  /// Clinic ID (clinics arrive in M0.7).
  TextColumn get usualClinicId => text().nullable()();

  /// Archived after death or rehoming; data is kept.
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One consent decision (DATA_MODEL `ConsentRecord`). Rows are never
/// edited: granting or revoking adds a row, so the history is kept.
@DataClassName('ConsentRow')
class ConsentRecords extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// Purpose code, e.g. `photo_donation` (PRIVACY section 2).
  TextColumn get purpose => text()();

  /// Whether consent was granted.
  BoolColumn get granted => boolean()();

  /// When consent was granted (UTC).
  DateTimeColumn get grantedAt => dateTime().nullable()();

  /// When consent was revoked (UTC).
  DateTimeColumn get revokedAt => dateTime().nullable()();

  /// Version of the privacy text the user saw.
  TextColumn get policyVersion => text()();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Small app settings such as the chosen language.
@DataClassName('SettingRow')
class AppSettings extends Table {
  /// Setting key.
  TextColumn get key => text()();

  /// Setting value.
  TextColumn get value => text()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// The app's local database (drift + SQLCipher, DATA_MODEL).
///
/// Later milestones add tables; every schema change bumps [schemaVersion],
/// adds a migration step and a migration test (DATA_MODEL).
@DriftDatabase(tables: [Pets, ConsentRecords, AppSettings])
class AppDatabase extends _$AppDatabase {
  /// Opens the database on the query executor [e].
  new(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Deletes every row in every table (F0.8 AC2), in one transaction.
  Future<void> deleteEverything() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}
