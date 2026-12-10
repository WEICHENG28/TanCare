import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/data/avatar_status.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/visit_repository.dart';
import 'package:triage_engine/triage_engine.dart';

import '../helpers.dart';

// Times at 03:00 UTC fall on the same calendar day in UTC and in Taiwan.
DateTime day(int d, [int hour = 3]) => DateTime.utc(2026, 12, d, hour);

AlertRow alert(String level, int d, {bool seen = false}) => AlertRow(
  id: 'a-$level-$d',
  petId: 'p',
  ruleId: 'r',
  ruleVersion: '1',
  engineVersion: '1',
  level: level,
  triggeredAt: day(d),
  acknowledgedAt: seen ? day(d, 4) : null,
  createdAt: day(d),
  updatedAt: day(d),
);

TriageSessionRow check(String level, int d, {String? outcome}) =>
    TriageSessionRow(
      id: 't-$level-$d',
      petId: 'p',
      workflowVersion: 'w',
      engineVersion: '1',
      entry: 'red_flag',
      steps: '[]',
      resultLevel: level,
      candidates: '[]',
      ruleRefs: '[]',
      moduleRefs: '[]',
      followUpProvisional: false,
      outcome: outcome,
      createdAt: day(d),
      updatedAt: day(d),
    );

ClinicVisitRow visit(int d) => ClinicVisitRow(
  id: 'v-$d',
  petId: 'p',
  visitedAt: day(d, 2),
  vetConfirmed: false,
  createdAt: day(d),
  updatedAt: day(d),
);

AvatarStatus status({
  List<AlertRow> alerts = const [],
  List<TriageSessionRow> sessions = const [],
  ClinicVisitRow? latestVisit,
  int today = 10,
}) => avatarStatusFrom(
  alerts: alerts,
  sessions: sessions,
  latestVisit: latestVisit,
  now: day(today),
);

void main() {
  group('avatarStatusFrom (ADR 0008)', () {
    test('no records: normal', () {
      final s = status();
      expect(s.mood, AvatarMood.normal);
      expect(s.level, isNull);
    });

    test('each engine level maps to its mood', () {
      expect(
        status(sessions: [check('emergency', 9)]).mood,
        AvatarMood.emergency,
      );
      expect(status(sessions: [check('urgent', 9)]).mood, AvatarMood.unwell);
      expect(status(sessions: [check('unable', 9)]).mood, AvatarMood.unwell);
      expect(
        status(sessions: [check('monitor', 9)]).mood,
        AvatarMood.attention,
      );
      expect(
        status(alerts: [alert('emergency', 9)]).mood,
        AvatarMood.emergency,
      );
      expect(status(alerts: [alert('urgent', 9)]).mood, AvatarMood.unwell);
      expect(status(alerts: [alert('monitor', 9)]).mood, AvatarMood.attention);
    });

    test('an unknown level counts as unable (S3)', () {
      final s = status(sessions: [check('whatever', 9)]);
      expect(s.mood, AvatarMood.unwell);
      expect(s.level, TriageLevel.unable);
    });

    test('answered follow-ups and seen monitor alerts no longer ask', () {
      expect(
        status(sessions: [check('monitor', 9, outcome: '{}')]).mood,
        AvatarMood.normal,
      );
      expect(
        status(alerts: [alert('monitor', 9, seen: true)]).mood,
        AvatarMood.normal,
      );
    });

    test('closing an emergency warning does not settle it (S3)', () {
      final s = status(alerts: [alert('emergency', 2, seen: true)], today: 30);
      expect(s.mood, AvatarMood.emergency);
      expect(s.alert?.id, 'a-emergency-2');
      expect(s.level, TriageLevel.emergency);
    });

    test('a later, milder check does not hide a worse one (S3)', () {
      final s = status(
        alerts: [alert('urgent', 8)],
        sessions: [check('monitor', 9), check('emergency', 7)],
      );
      expect(s.mood, AvatarMood.emergency);
      expect(s.session?.id, 't-emergency-7');
    });

    test('the same mood keeps the newest record', () {
      final s = status(sessions: [check('urgent', 7), check('urgent', 9)]);
      expect(s.session?.id, 't-urgent-9');
      expect(s.level, TriageLevel.urgent);
    });

    test('a visit settles signals up to its day, then recovers', () {
      final s = status(
        sessions: [check('emergency', 8)],
        alerts: [alert('urgent', 9)],
        latestVisit: visit(9),
      );
      expect(s.mood, AvatarMood.recovering);
      expect(s.visit?.id, 'v-9');
    });

    test('signals after the visit day still count', () {
      final s = status(sessions: [check('urgent', 10)], latestVisit: visit(9));
      expect(s.mood, AvatarMood.unwell);
    });

    test('recovering lasts $recoveryDays days', () {
      expect(status(latestVisit: visit(4)).mood, AvatarMood.recovering);
      expect(status(latestVisit: visit(3)).mood, AvatarMood.normal);
      // A visit dated in the future is not a recovery yet.
      expect(status(latestVisit: visit(12)).mood, AvatarMood.normal);
    });
  });

  group('AvatarRepository', () {
    late AppDatabase db;
    late FakeIdClock clock;
    late String petId;

    setUp(() async {
      db = memoryDatabase();
      clock = FakeIdClock(day(10));
      petId = await PetRepository(
        db,
        clock,
      ).create(const PetDraft(name: 'M', species: Species.rabbit));
    });

    tearDown(() => db.close());

    test('reads only this pet, and only since the last visit', () async {
      final other = await PetRepository(
        db,
        clock,
      ).create(const PetDraft(name: 'O', species: Species.rabbit));
      final repo = AvatarRepository(db);
      await db
          .into(db.triageSessions)
          .insert(check('emergency', 8).copyWith(id: 'mine', petId: petId));
      await db
          .into(db.triageSessions)
          .insert(check('urgent', 9).copyWith(id: 'theirs', petId: other));
      expect((await repo.load(petId, clock.now())).mood, AvatarMood.emergency);

      await VisitRepository(db, clock).save(
        petId: petId,
        draft: VisitDraft(visitedAt: day(9)),
      );
      expect((await repo.load(petId, clock.now())).mood, AvatarMood.recovering);
      await db
          .into(db.alerts)
          .insert(alert('urgent', 10).copyWith(petId: petId));
      final watched = await repo.watch(petId, clock.now).first;
      expect(watched.mood, AvatarMood.unwell);
    });
  });
}
