import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:triage_engine/triage_engine.dart';

/// One value to record.
@immutable
class ObservationInput {
  /// Creates an input.
  const new(this.kind, {this.valueNum, this.valueCode, this.unit});

  /// Observation kind.
  final String kind;

  /// Number, in [unit].
  final double? valueNum;

  /// Reference-picture code.
  final String? valueCode;

  /// Unit or scale.
  final String? unit;
}

/// A check-in with its values.
@immutable
class CheckIn {
  /// Creates a check-in.
  const new(this.row, this.observations);

  /// The check-in.
  final CheckInRow row;

  /// Its values.
  final List<ObservationRow> observations;
}

/// What saving a check-in produced.
@immutable
class CheckInOutcome {
  /// Creates an outcome.
  const new(this.checkInId, this.report, this.newAlerts);

  /// The saved check-in.
  final String checkInId;

  /// Anomaly detection result; `null` when it did not run (backfilled
  /// entry, or a species without health judgements).
  final AnomalyReport? report;

  /// Alerts raised by this check-in.
  final List<AlertRow> newAlerts;
}

/// Check-ins, baselines and alerts (F0.2, F0.3, W4).
class CheckInRepository {
  /// Creates the repository.
  const new(this._db, this._clock);

  final AppDatabase _db;
  final IdClock _clock;

  /// Saves a check-in, recomputes the pet's baselines and, when [rules] is
  /// given and the entry is not backfilled, runs anomaly detection (W4).
  ///
  /// Backfilled entries update baselines but never raise alerts for the
  /// past (W4). An alert is not raised again while an earlier alert for
  /// the same rule is still unacknowledged.
  ///
  /// Pass [evaluate] `false` for species without health judgements; then
  /// [rules] is ignored.
  Future<CheckInOutcome> save({
    required String petId,
    required List<ObservationInput> values,
    required bool evaluate,
    required RuleSet? rules,
    DateTime? backfilledAt,
  }) async {
    final now = _clock.now();
    final checkInId = _clock.newId();
    await _db.transaction(() async {
      await _db
          .into(_db.checkIns)
          .insert(
            CheckInsCompanion.insert(
              id: checkInId,
              petId: petId,
              observedAt: (backfilledAt ?? now).toUtc(),
              isBackfilled: Value(backfilledAt != null),
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (final v in values) {
        await _db
            .into(_db.observations)
            .insert(
              ObservationsCompanion.insert(
                id: _clock.newId(),
                checkinId: checkInId,
                petId: petId,
                kind: v.kind,
                valueNum: Value(v.valueNum),
                valueCode: Value(v.valueCode),
                unit: Value(v.unit),
                createdAt: now,
                updatedAt: now,
              ),
            );
      }
    });
    final points = await metricPoints(petId);
    await _refreshBaselines(petId, points, now);
    if (!evaluate || backfilledAt != null) {
      return CheckInOutcome(checkInId, null, const []);
    }
    final report = evaluateAnomalies(rules, points, now: now.toLocal());
    final alerts = await _raiseAlerts(petId, report, now);
    return CheckInOutcome(checkInId, report, alerts);
  }

  /// Every numeric value recorded for [petId], with local observation
  /// times so calendar days match the owner's days.
  Future<List<MetricPoint>> metricPoints(String petId) async {
    final query =
        _db.select(_db.observations).join([
          innerJoin(
            _db.checkIns,
            _db.checkIns.id.equalsExp(_db.observations.checkinId),
          ),
        ])..where(
          _db.observations.petId.equals(petId) &
              _db.observations.valueNum.isNotNull(),
        );
    return [
      for (final row in await query.get())
        MetricPoint(
          row.readTable(_db.observations).kind,
          row.readTable(_db.observations).valueNum!,
          row.readTable(_db.checkIns).observedAt.toLocal(),
          unit: row.readTable(_db.observations).unit,
        ),
    ];
  }

  Future<void> _refreshBaselines(
    String petId,
    List<MetricPoint> points,
    DateTime now,
  ) async {
    final keys = {for (final p in points) (p.metric, p.unit)};
    await _db.transaction(() async {
      for (final (metric, unit) in keys) {
        final b = computeBaseline(
          points,
          metric: metric,
          unit: unit,
          now: now.toLocal(),
        );
        await _db
            .into(_db.baselines)
            .insertOnConflictUpdate(
              BaselinesCompanion.insert(
                petId: petId,
                kind: metric,
                unit: Value(unit ?? ''),
                status: b.status.name,
                median: Value(b.median),
                low: Value(b.low),
                high: Value(b.high),
                windowDays: b.windowDays,
                sampleCount: b.sampleDays,
                latestSampleAt: Value(b.latestSampleAt?.toUtc()),
                computedAt: now,
                algorithmVersion: b.algorithmVersion,
              ),
            );
      }
    });
  }

  Future<List<AlertRow>> _raiseAlerts(
    String petId,
    AnomalyReport report,
    DateTime now,
  ) async {
    final open = await (_db.select(
      _db.alerts,
    )..where((a) => a.petId.equals(petId) & a.acknowledgedAt.isNull())).get();
    final openRules = {for (final a in open) a.ruleId};
    final raised = <AlertRow>[];
    for (final finding in report.triggered) {
      if (openRules.contains(finding.rule.id)) continue;
      final row = AlertRow(
        id: _clock.newId(),
        petId: petId,
        ruleId: finding.rule.id,
        ruleVersion: finding.rule.version,
        engineVersion: report.engineVersionUsed,
        level: finding.level!.code,
        triggeredAt: now,
        createdAt: now,
        updatedAt: now,
      );
      await _db.into(_db.alerts).insert(row);
      raised.add(row);
    }
    return raised;
  }

  /// The newest check-ins first, at most [limit].
  Stream<List<CheckIn>> watchRecent(String petId, {int limit = 7}) {
    final checkIns =
        (_db.select(_db.checkIns)
              ..where((c) => c.petId.equals(petId))
              ..orderBy([
                (c) => OrderingTerm.desc(c.observedAt),
                (c) => OrderingTerm.desc(c.id),
              ])
              ..limit(limit))
            .watch();
    return checkIns.asyncMap((rows) async {
      final ids = [for (final r in rows) r.id];
      final obs = await (_db.select(
        _db.observations,
      )..where((o) => o.checkinId.isIn(ids))).get();
      return [
        for (final r in rows)
          CheckIn(r, [
            for (final o in obs)
              if (o.checkinId == r.id) o,
          ]),
      ];
    });
  }

  /// The pet's stored baselines.
  Stream<List<BaselineRow>> watchBaselines(String petId) =>
      (_db.select(_db.baselines)
            ..where((b) => b.petId.equals(petId))
            ..orderBy([(b) => OrderingTerm.asc(b.kind)]))
          .watch();

  /// Unacknowledged alerts, newest first.
  Stream<List<AlertRow>> watchOpenAlerts(String petId) =>
      (_db.select(_db.alerts)
            ..where((a) => a.petId.equals(petId) & a.acknowledgedAt.isNull())
            ..orderBy([
              (a) => OrderingTerm.desc(a.triggeredAt),
              (a) => OrderingTerm.desc(a.id),
            ]))
          .watch();

  /// One alert.
  Stream<AlertRow?> watchAlert(String id) => (_db.select(
    _db.alerts,
  )..where((a) => a.id.equals(id))).watchSingleOrNull();

  /// Marks an alert as seen.
  Future<void> acknowledge(String alertId) async {
    final now = _clock.now();
    await (_db.update(_db.alerts)..where((a) => a.id.equals(alertId))).write(
      AlertsCompanion(acknowledgedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
