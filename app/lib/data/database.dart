import 'package:drift/drift.dart';
import 'package:tancare/data/database.steps.dart';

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

/// One check-in (DATA_MODEL `CheckIn`, F0.2). Its values are
/// [Observations] rows.
@DataClassName('CheckInRow')
class CheckIns extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// The pet.
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// When the owner observed it (UTC).
  DateTimeColumn get observedAt => dateTime()();

  /// Entered later for a past time (F0.2 AC3). Never raises alerts (W4).
  BoolColumn get isBackfilled => boolean().withDefault(const Constant(false))();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One recorded value (DATA_MODEL `Observation`).
@DataClassName('ObservationRow')
class Observations extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// The check-in it belongs to.
  TextColumn get checkinId =>
      text().references(CheckIns, #id, onDelete: KeyAction.cascade)();

  /// The pet (denormalised for queries).
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// `food_intake`, `feces_count`, `feces_form`, `activity`, `weight_g`, ...
  TextColumn get kind => text()();

  /// Numeric value, in [unit].
  RealColumn get valueNum => real().nullable()();

  /// Reference-picture code, e.g. `rabbit_feces.small_dry`.
  TextColumn get valueCode => text().nullable()();

  /// `scale3` (0 none, 1 less than usual, 2 usual), `yes_no` or `g`.
  TextColumn get unit => text().nullable()();

  /// Photo (later milestones).
  TextColumn get photoId => text().nullable()();

  /// Free text.
  TextColumn get note => text().nullable()();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A pet's usual range for one metric (DATA_MODEL `Baseline`), recomputed
/// after every check-in.
@DataClassName('BaselineRow')
class Baselines extends Table {
  /// The pet.
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// Metric code.
  TextColumn get kind => text()();

  /// Unit or scale; empty when none. Part of the key because values in
  /// different units are never mixed.
  TextColumn get unit => text().withDefault(const Constant(''))();

  /// `building` or `ready`.
  TextColumn get status => text()();

  /// Median of the daily values; null while building.
  RealColumn get median => real().nullable()();

  /// Low end of the usual range; null while building.
  RealColumn get low => real().nullable()();

  /// High end of the usual range; null while building.
  RealColumn get high => real().nullable()();

  /// Window length in days.
  IntColumn get windowDays => integer()();

  /// Days with data in the window.
  IntColumn get sampleCount => integer()();

  /// Newest data point used (UTC).
  DateTimeColumn get latestSampleAt => dateTime().nullable()();

  /// When it was computed (UTC).
  DateTimeColumn get computedAt => dateTime()();

  /// Baseline algorithm version.
  TextColumn get algorithmVersion => text()();

  @override
  Set<Column<Object>> get primaryKey => {petId, kind, unit};
}

/// An anomaly alert (DATA_MODEL `Alert`, F0.3 AC3).
@DataClassName('AlertRow')
class Alerts extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// The pet.
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// Rule ID (S7).
  TextColumn get ruleId => text()();

  /// Rule version (S7).
  TextColumn get ruleVersion => text()();

  /// Engine version that evaluated the rule (S7).
  TextColumn get engineVersion => text()();

  /// `emergency`, `urgent` or `monitor`.
  TextColumn get level => text()();

  /// When it was raised (UTC).
  DateTimeColumn get triggeredAt => dateTime()();

  /// When the owner acknowledged it (UTC).
  DateTimeColumn get acknowledgedAt => dateTime().nullable()();

  /// Triage session started from it (M0.6).
  TextColumn get triageSessionId => text().nullable()();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One triage run (DATA_MODEL `TriageSession`, S7). Phase 0 only has the
/// red-flag check (W1 step S1).
@DataClassName('TriageSessionRow')
class TriageSessions extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// The pet.
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// Workflow name and version, e.g. `w1.red_flags@0.1.0`.
  TextColumn get workflowVersion => text()();

  /// Engine version (S7).
  TextColumn get engineVersion => text()();

  /// `red_flag`, `alert`, `manual` or `follow_up`.
  TextColumn get entry => text()();

  /// JSON: each step's inputs and outputs (answers, reasons).
  TextColumn get steps => text()();

  /// `emergency`, `urgent`, `unable` or `monitor`.
  TextColumn get resultLevel => text()();

  /// JSON list of candidates; empty until validated modules exist (S4).
  TextColumn get candidates => text().withDefault(const Constant('[]'))();

  /// JSON list of `{id, version}` for every rule consulted (S7).
  TextColumn get ruleRefs => text()();

  /// JSON list of `{id, version}` for every module consulted (S7).
  TextColumn get moduleRefs => text().withDefault(const Constant('[]'))();

  /// When to check again (UTC). Required for `monitor`.
  DateTimeColumn get followUpAt => dateTime().nullable()();

  /// Whether [followUpAt] is provisional (interval not yet reviewed).
  BoolColumn get followUpProvisional =>
      boolean().withDefault(const Constant(false))();

  /// JSON outcome reported later, e.g. `{"follow_up": "improved"}`.
  TextColumn get outcome => text().nullable()();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (result_level <> 'monitor' OR follow_up_at IS NOT NULL)",
  ];
}

/// A vet visit the owner recorded (DATA_MODEL `ClinicVisit`, F0.5 AC2).
/// Everything is the owner's own account; the app adds nothing (S2, S9).
@DataClassName('ClinicVisitRow')
class ClinicVisits extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// The pet.
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// When the visit was (UTC).
  DateTimeColumn get visitedAt => dateTime()();

  /// Bundled clinic id, when picked from the clinic list (F0.6).
  TextColumn get clinicId => text().nullable()();

  /// Clinic name as picked or typed.
  TextColumn get clinicName => text().nullable()();

  /// Vet's name.
  TextColumn get vetName => text().nullable()();

  /// Why the owner went.
  TextColumn get reason => text().nullable()();

  /// What the vet explained, in the owner's words.
  TextColumn get vetExplanation => text().nullable()();

  /// What the vet said the problem is, in the owner's words.
  TextColumn get ownerReportedDiagnosis => text().nullable()();

  /// Confirmed by the vet through the platform (Phase 2); always false now.
  BoolColumn get vetConfirmed => boolean().withDefault(const Constant(false))();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A prescription exactly as written or told (DATA_MODEL
/// `MedicationRecord`). The app only stores and shows it (S2).
@DataClassName('MedicationRow')
class MedicationRecords extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// The pet.
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// The visit it came from.
  TextColumn get visitId => text().nullable().references(
    ClinicVisits,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Name exactly as on the prescription.
  TextColumn get nameAsPrescribed => text()();

  /// Instructions exactly as given.
  TextColumn get instructionsAsGiven => text().nullable()();

  /// Order within the visit, from 0.
  IntColumn get position => integer().withDefault(const Constant(0))();

  /// First day (UTC).
  DateTimeColumn get start => dateTime().nullable()();

  /// Last day (UTC).
  DateTimeColumn get end => dateTime().nullable()();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A photo. The JPEG bytes live in the encrypted database, so photos are
/// encrypted at rest with everything else (S8) and leave only on export.
@DataClassName('PhotoRow')
class Photos extends Table {
  /// UUID v7.
  TextColumn get id => text()();

  /// The pet.
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// The visit it is attached to, if any.
  TextColumn get visitId => text().nullable().references(
    ClinicVisits,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// When it was taken or added (UTC).
  DateTimeColumn get takenAt => dateTime()();

  /// Image bytes (JPEG, resized when picked).
  BlobColumn get bytes => blob()();

  /// MIME type, e.g. `image/jpeg`.
  TextColumn get mimeType => text()();

  /// Owner's caption.
  TextColumn get caption => text().nullable()();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A photo the owner chose to contribute to research (M0.10, ADR 0010).
///
/// Needs `photo_donation` consent. Rows wait as `queued` until the owner
/// packs them into a contribution package and shares it; then they become
/// `sent` and remember the package id, so the owner can ask for deletion.
/// What the owner says the vet said is a weak label: never a gold standard.
@DataClassName('PhotoContributionRow')
class PhotoContributions extends Table {
  /// UUID v7. Also the photo's file name inside the package.
  TextColumn get id => text()();

  /// The photo. Deleting the photo removes the contribution.
  TextColumn get photoId =>
      text().unique().references(Photos, #id, onDelete: KeyAction.cascade)();

  /// The pet.
  TextColumn get petId =>
      text().references(Pets, #id, onDelete: KeyAction.cascade)();

  /// The visit the vet statement comes from, if any.
  TextColumn get visitId => text().nullable().references(
    ClinicVisits,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// What the owner says the vet said, with contact details removed.
  TextColumn get vetSaid => text().nullable()();

  /// Always `weak_label` in this version (ADR 0010).
  TextColumn get labelQuality =>
      text().withDefault(const Constant('weak_label'))();

  /// `queued` or `sent`.
  TextColumn get status => text().withDefault(const Constant('queued'))();

  /// The package it was sent in.
  TextColumn get packageId => text().nullable()();

  /// When it was packed and shared (UTC).
  DateTimeColumn get sentAt => dateTime().nullable()();

  /// Creation time (UTC).
  DateTimeColumn get createdAt => dateTime()();

  /// Last update time (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The app's local database (drift + SQLCipher, DATA_MODEL).
///
/// Later milestones add tables; every schema change bumps [schemaVersion],
/// adds a migration step and a migration test (DATA_MODEL).
@DriftDatabase(
  tables: [
    Pets,
    ConsentRecords,
    AppSettings,
    CheckIns,
    Observations,
    Baselines,
    Alerts,
    TriageSessions,
    ClinicVisits,
    MedicationRecords,
    Photos,
    PhotoContributions,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the database on the query executor [e].
  new(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.checkIns);
        await m.createTable(schema.observations);
        await m.createTable(schema.baselines);
        await m.createTable(schema.alerts);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.triageSessions);
      },
      from3To4: (m, schema) async {
        await m.createTable(schema.clinicVisits);
        await m.createTable(schema.medicationRecords);
        await m.createTable(schema.photos);
      },
      from4To5: (m, schema) async {
        await m.createTable(schema.photoContributions);
      },
    ),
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
