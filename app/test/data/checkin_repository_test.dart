import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:triage_engine/triage_engine.dart';

import '../helpers.dart';

const usualFood = ObservationInput(
  ObservationKind.food,
  valueNum: 2,
  unit: ObservationUnit.scale3,
);
const noFood = ObservationInput(
  ObservationKind.food,
  valueNum: 0,
  unit: ObservationUnit.scale3,
);

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late CheckInRepository repo;
  late String petId;

  setUp(() async {
    db = memoryDatabase();
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 12));
    repo = CheckInRepository(db, clock);
    petId = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
  });
  tearDown(() => db.close());

  Future<CheckInOutcome> save(
    List<ObservationInput> values, {
    RuleSet? rules,
    bool evaluate = true,
    DateTime? backfilledAt,
  }) => repo.save(
    petId: petId,
    values: values,
    evaluate: evaluate,
    rules: rules,
    backfilledAt: backfilledAt,
  );

  test('stores the check-in and its values, marking backfills', () async {
    await save([
      usualFood,
      const ObservationInput(
        ObservationKind.fecesForm,
        valueCode: 'rabbit_feces.small_dry',
      ),
    ]);
    final earlier = clock.now().subtract(const Duration(hours: 30));
    final outcome = await save([usualFood], backfilledAt: earlier);
    expect(outcome.report, isNull);
    expect(outcome.newAlerts, isEmpty);

    final rows = await db.select(db.checkIns).get();
    expect(rows, hasLength(2));
    expect(rows.where((r) => r.isBackfilled).single.observedAt, earlier);
    final obs = await db.select(db.observations).get();
    expect(obs, hasLength(3));
    expect(
      obs.where((o) => o.kind == ObservationKind.fecesForm).single.valueCode,
      'rabbit_feces.small_dry',
    );
    // Only numeric values become metric points.
    expect(await repo.metricPoints(petId), hasLength(2));
  });

  test('baseline builds, then is ready after 14 days', () async {
    for (var day = 0; day < 14; day++) {
      await save([usualFood]);
      final baseline = await db.select(db.baselines).getSingle();
      expect(baseline.sampleCount, day + 1);
      expect(
        baseline.status,
        day < 13 ? BaselineStatus.building.name : BaselineStatus.ready.name,
      );
      clock.time = clock.time.add(const Duration(days: 1));
    }
    final ready = await db.select(db.baselines).getSingle();
    expect(ready.median, 2);
    expect(ready.unit, ObservationUnit.scale3);
    expect(ready.algorithmVersion, baselineAlgorithmVersion);
    expect(ready.windowDays, baselineWindowDays);
  });

  test('a triggered rule raises one alert until acknowledged', () async {
    final rules = testAnomalyRules();
    final first = await save([noFood], rules: rules);
    expect(first.report!.level, TriageLevel.emergency);
    final alert = first.newAlerts.single;
    expect(alert.ruleId, 'an.rabbit.t_food');
    expect(alert.ruleVersion, '9.9.9');
    expect(alert.engineVersion, engineVersion);
    expect(alert.level, 'emergency');

    // Still open → not raised again.
    final second = await save([noFood], rules: rules);
    expect(second.report!.triggered, hasLength(1));
    expect(second.newAlerts, isEmpty);
    expect(await repo.watchOpenAlerts(petId).first, hasLength(1));

    await repo.acknowledge(alert.id);
    expect(await repo.watchOpenAlerts(petId).first, isEmpty);
    expect(
      (await repo.watchAlert(alert.id).first)!.acknowledgedAt,
      clock.now(),
    );
    final third = await save([noFood], rules: rules);
    expect(third.newAlerts, hasLength(1));
  });

  test(
    'backfilled entries and unsupported species never raise alerts',
    () async {
      final rules = testAnomalyRules();
      final backfilled = await save(
        [noFood],
        rules: rules,
        backfilledAt: clock.now().subtract(const Duration(hours: 1)),
      );
      expect(backfilled.report, isNull);
      final skipped = await save([noFood], rules: rules, evaluate: false);
      expect(skipped.report, isNull);
      expect(await db.select(db.alerts).get(), isEmpty);
    },
  );

  test('pending numbers or missing rules raise nothing, and say so', () async {
    final pending = await save([
      const ObservationInput(ObservationKind.fecesCount, valueNum: 0),
    ], rules: testAnomalyRules(pendingFeces: true));
    expect(pending.report!.findings.map((f) => f.status), [
      AnomalyStatus.noData,
      AnomalyStatus.paramsPending,
    ]);
    final missing = await save([noFood]);
    expect(missing.report!.unavailable, AnomalyUnavailable.contentUnavailable);
    expect(await db.select(db.alerts).get(), isEmpty);
  });

  test('recent check-ins come newest first with their values', () async {
    await save([usualFood]);
    clock.time = clock.time.add(const Duration(hours: 1));
    await save([noFood]);
    final recent = await repo.watchRecent(petId).first;
    expect(recent.map((c) => c.observations.single.valueNum), [0, 2]);
    expect(await repo.watchBaselines(petId).first, hasLength(1));
  });

  test(
    'deleting the pet deletes its check-ins, baselines and alerts',
    () async {
      await save([noFood], rules: testAnomalyRules());
      await PetRepository(db, clock).delete(petId);
      expect(await db.select(db.checkIns).get(), isEmpty);
      expect(await db.select(db.observations).get(), isEmpty);
      expect(await db.select(db.baselines).get(), isEmpty);
      expect(await db.select(db.alerts).get(), isEmpty);
    },
  );

  group('ReminderSetting', () {
    test('round-trips and treats malformed codes as off', () {
      const s = ReminderSetting(enabled: true, hour: 7, minute: 5);
      expect(s.code, 'on 07:05');
      expect(ReminderSetting.parse(s.code), s);
      expect(ReminderSetting.parse(s.code).hashCode, s.hashCode);
      for (final bad in [null, '', 'on 24:00', 'maybe 07:00', 'on 7:00']) {
        expect(ReminderSetting.parse(bad), ReminderSetting.off);
      }
    });

    test('is stored in settings', () async {
      final settings = SettingsRepository(db, clock);
      expect(await settings.reminder(), ReminderSetting.off);
      const on = ReminderSetting(enabled: true, hour: 21, minute: 30);
      await settings.setReminder(on);
      expect(await settings.reminder(), on);
      expect(await settings.watchReminder().first, on);
    });
  });
}
