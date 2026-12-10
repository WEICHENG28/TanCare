import 'package:drift/drift.dart';
import 'package:tancare/data/database.dart';
import 'package:triage_engine/triage_engine.dart';

/// How the avatar looks after the owner's records (F0.7 AC2, ADR 0008).
/// Listed from least to most in need of care.
enum AvatarMood {
  /// Nothing recorded that needs attention.
  normal,

  /// A vet visit in the last [recoveryDays] days, nothing after it.
  recovering,

  /// A home-monitoring result still waiting for its follow-up.
  attention,

  /// A see-a-vet-within-24-hours or could-not-assess result.
  unwell,

  /// A see-a-vet-now result: the avatar is not drawn (S5).
  emergency,
}

/// Days after a vet visit during which the avatar wears its bandage. Only
/// changes decoration and wording, never a level, so it is not a clinical
/// value (ADR 0008).
const recoveryDays = 7;

/// What the avatar shows and the record behind it.
class AvatarStatus {
  /// Creates a status.
  const new(this.mood, {this.alert, this.session, this.visit});

  /// The avatar's mood.
  final AvatarMood mood;

  /// The alert behind [mood], if an alert set it.
  final AlertRow? alert;

  /// The red-flag check behind [mood], if a check set it.
  final TriageSessionRow? session;

  /// The visit behind [AvatarMood.recovering].
  final ClinicVisitRow? visit;

  /// The engine level behind [mood], when a level set it.
  TriageLevel? get level => switch ((alert, session)) {
    (final AlertRow a, _) => _level(a.level),
    (_, final TriageSessionRow s) => _level(s.resultLevel),
    _ => null,
  };
}

/// The avatar's status from a pet's records (ADR 0008). Only maps levels
/// the triage engine already produced (S1). A visit on or after the day of
/// a signal settles it; nothing else does, so a see-a-vet result never
/// expires on its own and a later, milder result does not hide it (S3).
AvatarStatus avatarStatusFrom({
  required List<AlertRow> alerts,
  required List<TriageSessionRow> sessions,
  required ClinicVisitRow? latestVisit,
  required DateTime now,
}) {
  final settledUntil = latestVisit == null ? null : _day(latestVisit.visitedAt);
  bool open(DateTime at) =>
      settledUntil == null || _day(at).isAfter(settledUntil);

  var best = const AvatarStatus(AvatarMood.normal);
  var bestAt = DateTime.utc(0);
  void consider(AvatarStatus candidate, DateTime at) {
    final rank = candidate.mood.index.compareTo(best.mood.index);
    if (rank > 0 || (rank == 0 && at.isAfter(bestAt))) {
      best = candidate;
      bestAt = at;
    }
  }

  for (final alert in alerts) {
    if (!open(alert.triggeredAt)) continue;
    final mood = switch (_level(alert.level)) {
      TriageLevel.emergency => AvatarMood.emergency,
      TriageLevel.urgent || TriageLevel.unable => AvatarMood.unwell,
      // A monitor alert asks for attention until the owner has seen it.
      TriageLevel.monitor when alert.acknowledgedAt == null =>
        AvatarMood.attention,
      TriageLevel.monitor => null,
    };
    if (mood != null) {
      consider(AvatarStatus(mood, alert: alert), alert.triggeredAt);
    }
  }
  for (final session in sessions) {
    if (!open(session.createdAt)) continue;
    final mood = switch (_level(session.resultLevel)) {
      TriageLevel.emergency => AvatarMood.emergency,
      TriageLevel.urgent || TriageLevel.unable => AvatarMood.unwell,
      // Until the owner answers the follow-up.
      TriageLevel.monitor when session.outcome == null => AvatarMood.attention,
      TriageLevel.monitor => null,
    };
    if (mood != null) {
      consider(AvatarStatus(mood, session: session), session.createdAt);
    }
  }
  if (best.mood == AvatarMood.normal &&
      latestVisit != null &&
      now.difference(latestVisit.visitedAt).inDays < recoveryDays &&
      !latestVisit.visitedAt.isAfter(now)) {
    return AvatarStatus(AvatarMood.recovering, visit: latestVisit);
  }
  return best;
}

/// An unknown level counts as `unable`, which leads to more care (S3).
TriageLevel _level(String code) =>
    TriageLevel.values.where((l) => l.code == code).firstOrNull ??
    TriageLevel.unable;

/// The local calendar day of [at].
DateTime _day(DateTime at) {
  final local = at.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Watches the records the avatar depends on.
class AvatarRepository {
  /// Creates the repository.
  const new(this._db);

  final AppDatabase _db;

  /// The avatar status of [petId], updated whenever an alert, a check or a
  /// visit changes. [now] is read on every update.
  Stream<AvatarStatus> watch(String petId, DateTime Function() now) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.alerts, _db.triageSessions, _db.clinicVisits},
      )
      .watch()
      .asyncMap((_) => load(petId, now()));

  /// The avatar status of [petId] at [now].
  Future<AvatarStatus> load(String petId, DateTime now) async {
    final visit =
        await (_db.select(_db.clinicVisits)
              ..where((v) => v.petId.equals(petId))
              ..orderBy([
                (v) => OrderingTerm.desc(v.visitedAt),
                (v) => OrderingTerm.desc(v.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    // Signals from the visit's day onwards; earlier ones are settled.
    final since = visit == null
        ? DateTime.utc(0)
        : _day(visit.visitedAt).toUtc();
    final alerts =
        await (_db.select(_db.alerts)..where(
              (a) =>
                  a.petId.equals(petId) &
                  a.triggeredAt.isBiggerOrEqualValue(since),
            ))
            .get();
    final sessions =
        await (_db.select(_db.triageSessions)..where(
              (t) =>
                  t.petId.equals(petId) &
                  t.createdAt.isBiggerOrEqualValue(since),
            ))
            .get();
    return avatarStatusFrom(
      alerts: alerts,
      sessions: sessions,
      latestVisit: visit,
      now: now,
    );
  }
}
