import 'package:drift/drift.dart';
import 'package:tancare/data/database.dart';

/// One entry on the pet's timeline (F0.5 AC1). DATA_MODEL `Event` is a
/// view over the source tables, not a table of its own (ADR 0007).
sealed class TimelineEvent {
  const new(this.at);

  /// When it happened (UTC).
  final DateTime at;
}

/// A check-in and how many values it had.
final class CheckInEvent extends TimelineEvent {
  /// Creates the event.
  new(this.row, this.observations) : super(row.observedAt);

  /// The check-in.
  final CheckInRow row;

  /// Its values.
  final List<ObservationRow> observations;
}

/// An anomaly alert.
final class AlertEvent extends TimelineEvent {
  /// Creates the event.
  new(this.row) : super(row.triggeredAt);

  /// The alert.
  final AlertRow row;
}

/// A red-flag check.
final class TriageEvent extends TimelineEvent {
  /// Creates the event.
  new(this.row) : super(row.createdAt);

  /// The session.
  final TriageSessionRow row;
}

/// A vet visit with counts of what is attached.
final class VisitEvent extends TimelineEvent {
  /// Creates the event.
  new(this.row, {required this.photoIds, required this.medicationCount})
    : super(row.visitedAt);

  /// The visit.
  final ClinicVisitRow row;

  /// Attached photos, oldest first.
  final List<String> photoIds;

  /// Number of prescription lines.
  final int medicationCount;
}

/// A photo that is not part of a visit.
final class PhotoEvent extends TimelineEvent {
  /// Creates the event.
  new(this.id, super.at, {this.caption});

  /// Photo id.
  final String id;

  /// Owner's caption.
  final String? caption;
}

/// Builds the timeline from the source tables.
class TimelineRepository {
  /// Creates the repository.
  const new(this._db);

  final AppDatabase _db;

  /// Every event for [petId] at or after [since], newest first.
  Future<List<TimelineEvent>> load(String petId, {DateTime? since}) async {
    final from = since?.toUtc() ?? DateTime.utc(1970);
    final checkIns =
        await (_db.select(_db.checkIns)..where(
              (c) =>
                  c.petId.equals(petId) &
                  c.observedAt.isBiggerOrEqualValue(from),
            ))
            .get();
    final observations = await (_db.select(
      _db.observations,
    )..where((o) => o.petId.equals(petId))).get();
    final byCheckIn = <String, List<ObservationRow>>{};
    for (final o in observations) {
      (byCheckIn[o.checkinId] ??= []).add(o);
    }
    final alerts =
        await (_db.select(_db.alerts)..where(
              (a) =>
                  a.petId.equals(petId) &
                  a.triggeredAt.isBiggerOrEqualValue(from),
            ))
            .get();
    final sessions =
        await (_db.select(_db.triageSessions)..where(
              (s) =>
                  s.petId.equals(petId) &
                  s.createdAt.isBiggerOrEqualValue(from),
            ))
            .get();
    final visits =
        await (_db.select(_db.clinicVisits)..where(
              (v) =>
                  v.petId.equals(petId) &
                  v.visitedAt.isBiggerOrEqualValue(from),
            ))
            .get();
    final meds = await (_db.select(
      _db.medicationRecords,
    )..where((m) => m.petId.equals(petId))).get();
    // Photo bytes are not loaded here: only ids and captions.
    final photoQuery = _db.selectOnly(_db.photos)
      ..addColumns([
        _db.photos.id,
        _db.photos.visitId,
        _db.photos.takenAt,
        _db.photos.caption,
      ])
      ..where(_db.photos.petId.equals(petId))
      ..orderBy([
        OrderingTerm.asc(_db.photos.takenAt),
        OrderingTerm.asc(_db.photos.createdAt),
        OrderingTerm.asc(_db.photos.id),
      ]);
    final photos = await photoQuery.get();
    final visitPhotos = <String, List<String>>{};
    final events = <TimelineEvent>[];
    for (final p in photos) {
      final visitId = p.read(_db.photos.visitId);
      final id = p.read(_db.photos.id)!;
      if (visitId != null) {
        (visitPhotos[visitId] ??= []).add(id);
      } else {
        final at = p.read(_db.photos.takenAt)!;
        if (!at.isBefore(from)) {
          events.add(PhotoEvent(id, at, caption: p.read(_db.photos.caption)));
        }
      }
    }
    events
      ..addAll([
        for (final c in checkIns) CheckInEvent(c, byCheckIn[c.id] ?? const []),
      ])
      ..addAll([for (final a in alerts) AlertEvent(a)])
      ..addAll([for (final s in sessions) TriageEvent(s)])
      ..addAll([
        for (final v in visits)
          VisitEvent(
            v,
            photoIds: visitPhotos[v.id] ?? const [],
            medicationCount: meds.where((m) => m.visitId == v.id).length,
          ),
      ])
      ..sort((a, b) => b.at.compareTo(a.at));
    return events;
  }

  /// [load], again whenever a source table changes. A trivial drift query
  /// over the source tables provides the change signal, so the stream
  /// follows drift's own lifecycle.
  Stream<List<TimelineEvent>> watch(String petId) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.checkIns,
          _db.observations,
          _db.alerts,
          _db.triageSessions,
          _db.clinicVisits,
          _db.medicationRecords,
          _db.photos,
        },
      )
      .watch()
      .asyncMap((_) => load(petId));
}
