import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:triage_engine/triage_engine.dart';

/// How a triage run started (DATA_MODEL `TriageSession.entry`).
enum TriageEntry {
  /// From the red-flag button.
  redFlag('red_flag'),

  /// From an anomaly alert.
  alert('alert'),

  /// Any other manual start.
  manual('manual'),

  /// From a follow-up reminder (W3).
  followUp('follow_up');

  new(this.code);

  /// Stored code.
  final String code;
}

/// What the owner said at a follow-up (W3).
enum FollowUpOutcome {
  /// Better: the follow-up ends.
  improved('improved'),

  /// About the same: a new check is offered.
  same('same'),

  /// Worse: a new check that is at least `urgent`.
  worse('worse'),

  /// The owner closed the reminder without answering.
  dismissed('dismissed');

  new(this.code);

  /// Stored code.
  final String code;
}

/// Version of the Phase 0 red-flag workflow (W1 step S1), logged with
/// every session (S7).
const String redFlagWorkflowVersion = 'w1.red_flags@0.1.0';

/// Triage sessions and their follow-ups (F0.4 AC4, W3).
class TriageRepository {
  /// Creates the repository.
  const new(this._db, this._clock);

  final AppDatabase _db;
  final IdClock _clock;

  /// Stores one red-flag check: answers, result, rule versions (S7). When
  /// [alertId] is given, the alert is linked to the new session.
  Future<TriageSessionRow> record({
    required String petId,
    required TriageEntry entry,
    required Map<String, bool> answers,
    required TriageResult result,
    String? alertId,
  }) async {
    final now = _clock.now();
    final row = TriageSessionRow(
      id: _clock.newId(),
      petId: petId,
      workflowVersion: redFlagWorkflowVersion,
      engineVersion: result.engineVersionUsed,
      entry: entry.code,
      steps: jsonEncode([
        {
          'step': 'S1',
          'answers': answers,
          'reasons': [
            for (final r in result.reasons)
              {'code': r.code.name, 'rule': ?r.rule?.toJson()},
          ],
        },
      ]),
      resultLevel: result.level.code,
      candidates: '[]',
      ruleRefs: jsonEncode([for (final r in result.ruleRefs) r.toJson()]),
      moduleRefs: jsonEncode([for (final m in result.moduleRefs) m.toJson()]),
      followUpAt: result.followUpAt?.toUtc(),
      followUpProvisional: result.followUpProvisional,
      createdAt: now,
      updatedAt: now,
    );
    await _db.transaction(() async {
      await _db.into(_db.triageSessions).insert(row);
      if (alertId != null) {
        await (_db.update(
          _db.alerts,
        )..where((a) => a.id.equals(alertId))).write(
          AlertsCompanion(
            triageSessionId: Value(row.id),
            updatedAt: Value(now),
          ),
        );
      }
    });
    return row;
  }

  /// One session.
  Stream<TriageSessionRow?> watch(String id) => (_db.select(
    _db.triageSessions,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// `monitor` sessions still waiting for a follow-up answer, soonest
  /// first; for one pet when [petId] is given.
  Stream<List<TriageSessionRow>> watchOpenFollowUps({String? petId}) {
    final query = _db.select(_db.triageSessions)
      ..where(
        (t) =>
            t.resultLevel.equals(TriageLevel.monitor.code) &
            t.outcome.isNull() &
            (petId == null ? const Constant(true) : t.petId.equals(petId)),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.followUpAt)]);
    return query.watch();
  }

  /// Records the owner's follow-up answer; the reminder then ends.
  Future<void> reportFollowUp(String sessionId, FollowUpOutcome outcome) async {
    final now = _clock.now();
    await (_db.update(
      _db.triageSessions,
    )..where((t) => t.id.equals(sessionId))).write(
      TriageSessionsCompanion(
        outcome: Value(
          jsonEncode({'follow_up': outcome.code, 'at': now.toIso8601String()}),
        ),
        updatedAt: Value(now),
      ),
    );
  }
}

/// The answers stored in a session's steps.
Map<String, bool> sessionAnswers(TriageSessionRow row) {
  final steps = jsonDecode(row.steps) as List<Object?>;
  final first = steps.firstOrNull as Map<String, Object?>?;
  final answers = first?['answers'] as Map<String, Object?>? ?? const {};
  return {
    for (final MapEntry(:key, :value) in answers.entries) key: value == true,
  };
}

/// The reason codes stored in a session's steps.
List<String> sessionReasonCodes(TriageSessionRow row) {
  final steps = jsonDecode(row.steps) as List<Object?>;
  final first = steps.firstOrNull as Map<String, Object?>?;
  final reasons = first?['reasons'] as List<Object?>? ?? const [];
  return [
    for (final r in reasons) (r! as Map<String, Object?>)['code']! as String,
  ];
}
