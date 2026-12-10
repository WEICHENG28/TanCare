import 'package:drift/drift.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';

/// A prescription line as the owner enters it (S2: stored, never advised).
class MedicationDraft {
  /// Creates a line.
  const new({
    required this.nameAsPrescribed,
    this.instructionsAsGiven,
    this.start,
    this.end,
  });

  /// Name exactly as on the prescription.
  final String nameAsPrescribed;

  /// Instructions exactly as given.
  final String? instructionsAsGiven;

  /// First day.
  final DateTime? start;

  /// Last day.
  final DateTime? end;
}

/// A photo to add: JPEG bytes, already resized by the picker.
class PhotoDraft {
  /// Creates a draft.
  const new(this.bytes, {this.mimeType = 'image/jpeg', this.caption});

  /// Image bytes.
  final Uint8List bytes;

  /// MIME type.
  final String mimeType;

  /// Owner's caption.
  final String? caption;
}

/// What the owner entered for a visit (F0.5 AC2).
class VisitDraft {
  /// Creates a draft.
  const new({
    required this.visitedAt,
    this.clinicId,
    this.clinicName,
    this.vetName,
    this.reason,
    this.vetExplanation,
    this.ownerReportedDiagnosis,
    this.medications = const [],
  });

  /// When the visit was.
  final DateTime visitedAt;

  /// Bundled clinic id.
  final String? clinicId;

  /// Clinic name.
  final String? clinicName;

  /// Vet's name.
  final String? vetName;

  /// Why the owner went.
  final String? reason;

  /// What the vet explained.
  final String? vetExplanation;

  /// What the vet said the problem is, in the owner's words.
  final String? ownerReportedDiagnosis;

  /// Prescriptions; replaces the visit's existing lines on save.
  final List<MedicationDraft> medications;
}

/// A visit with its prescriptions and photos.
class Visit {
  /// Creates a visit.
  const new(this.row, this.medications, this.photos);

  /// The visit.
  final ClinicVisitRow row;

  /// Prescriptions, in entry order.
  final List<MedicationRow> medications;

  /// Attached photos, oldest first.
  final List<PhotoRow> photos;
}

/// Vet visits, prescriptions and photos (F0.5).
class VisitRepository {
  /// Creates the repository.
  const new(this._db, this._clock);

  final AppDatabase _db;
  final IdClock _clock;

  /// Saves [draft] as a new visit ([id] null) or over visit [id], with
  /// [addPhotos] attached and [removePhotoIds] deleted. Returns the id.
  Future<String> save({
    required String petId,
    required VisitDraft draft,
    String? id,
    List<PhotoDraft> addPhotos = const [],
    List<String> removePhotoIds = const [],
  }) => _db.transaction(() async {
    final now = _clock.now();
    final visitId = id ?? _clock.newId();
    final companion = ClinicVisitsCompanion(
      id: Value(visitId),
      petId: Value(petId),
      visitedAt: Value(draft.visitedAt.toUtc()),
      clinicId: Value(draft.clinicId),
      clinicName: Value(_clean(draft.clinicName)),
      vetName: Value(_clean(draft.vetName)),
      reason: Value(_clean(draft.reason)),
      vetExplanation: Value(_clean(draft.vetExplanation)),
      ownerReportedDiagnosis: Value(_clean(draft.ownerReportedDiagnosis)),
      updatedAt: Value(now),
    );
    if (id == null) {
      await _db
          .into(_db.clinicVisits)
          .insert(companion.copyWith(createdAt: Value(now)));
    } else {
      await (_db.update(
        _db.clinicVisits,
      )..where((v) => v.id.equals(id))).write(companion);
      await (_db.delete(
        _db.medicationRecords,
      )..where((m) => m.visitId.equals(id))).go();
    }
    var position = 0;
    for (final med in draft.medications) {
      final name = _clean(med.nameAsPrescribed);
      if (name == null) continue;
      await _db
          .into(_db.medicationRecords)
          .insert(
            MedicationRecordsCompanion.insert(
              id: _clock.newId(),
              petId: petId,
              visitId: Value(visitId),
              nameAsPrescribed: name,
              instructionsAsGiven: Value(_clean(med.instructionsAsGiven)),
              position: Value(position++),
              start: Value(med.start?.toUtc()),
              end: Value(med.end?.toUtc()),
              createdAt: now,
              updatedAt: now,
            ),
          );
    }
    if (removePhotoIds.isNotEmpty) {
      await (_db.delete(_db.photos)..where(
            (p) => p.id.isIn(removePhotoIds) & p.visitId.equals(visitId),
          ))
          .go();
    }
    for (final photo in addPhotos) {
      await _insertPhoto(petId, photo, visitId: visitId, at: draft.visitedAt);
    }
    return visitId;
  });

  /// Adds a photo that is not part of a visit. Returns its id.
  Future<String> addPhoto(String petId, PhotoDraft photo) =>
      _insertPhoto(petId, photo, at: _clock.now());

  Future<String> _insertPhoto(
    String petId,
    PhotoDraft photo, {
    required DateTime at,
    String? visitId,
  }) async {
    final id = _clock.newId();
    await _db
        .into(_db.photos)
        .insert(
          PhotosCompanion.insert(
            id: id,
            petId: petId,
            visitId: Value(visitId),
            takenAt: at.toUtc(),
            bytes: photo.bytes,
            mimeType: photo.mimeType,
            caption: Value(_clean(photo.caption)),
            createdAt: _clock.now(),
          ),
        );
    return id;
  }

  /// Deletes photo [id].
  Future<void> deletePhoto(String id) =>
      (_db.delete(_db.photos)..where((p) => p.id.equals(id))).go();

  /// Deletes visit [id] with its prescriptions and photos.
  Future<void> deleteVisit(String id) =>
      (_db.delete(_db.clinicVisits)..where((v) => v.id.equals(id))).go();

  /// Visit [id] with its details, or null.
  Future<Visit?> load(String id) async {
    final row = await (_db.select(
      _db.clinicVisits,
    )..where((v) => v.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final meds =
        await (_db.select(_db.medicationRecords)
              ..where((m) => m.visitId.equals(id))
              ..orderBy([(m) => OrderingTerm.asc(m.position)]))
            .get();
    final photos =
        await (_db.select(_db.photos)
              ..where((p) => p.visitId.equals(id))
              ..orderBy([
                (p) => OrderingTerm.asc(p.takenAt),
                (p) => OrderingTerm.asc(p.createdAt),
                (p) => OrderingTerm.asc(p.id),
              ]))
            .get();
    return Visit(row, meds, photos);
  }

  /// Photo [id], or null.
  Future<PhotoRow?> photo(String id) =>
      (_db.select(_db.photos)..where((p) => p.id.equals(id))).getSingleOrNull();
}

String? _clean(String? text) {
  final t = text?.trim();
  return t == null || t.isEmpty ? null : t;
}
