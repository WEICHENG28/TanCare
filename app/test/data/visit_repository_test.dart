import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/timeline_repository.dart';
import 'package:tancare/data/visit_repository.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late VisitRepository visits;
  late String petId;

  setUp(() async {
    db = memoryDatabase();
    clock = FakeIdClock();
    visits = VisitRepository(db, clock);
    petId = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
  });

  tearDown(() => db.close());

  PhotoDraft photo([int b = 1]) => PhotoDraft(Uint8List.fromList([b]));

  test(
    'saves a visit with prescriptions and photos; blanks become null',
    () async {
      final id = await visits.save(
        petId: petId,
        draft: VisitDraft(
          visitedAt: DateTime.utc(2026, 12, 9, 3),
          clinicId: 'tw.taipei.a',
          clinicName: ' A 醫院 ',
          vetName: '',
          reason: '不吃',
          vetExplanation: '腸胃比較慢',
          ownerReportedDiagnosis: '  ',
          medications: const [
            MedicationDraft(nameAsPrescribed: '藥 A', instructionsAsGiven: '早晚'),
            MedicationDraft(nameAsPrescribed: '  '),
            MedicationDraft(nameAsPrescribed: '藥 B'),
          ],
        ),
        addPhotos: [photo(), photo(2)],
      );
      final visit = (await visits.load(id))!;
      expect(visit.row.clinicName, 'A 醫院');
      expect(visit.row.vetName, isNull);
      expect(visit.row.ownerReportedDiagnosis, isNull);
      expect(visit.row.vetConfirmed, isFalse);
      expect(
        [for (final m in visit.medications) m.nameAsPrescribed],
        ['藥 A', '藥 B'],
      );
      expect(visit.medications.first.instructionsAsGiven, '早晚');
      expect(visit.photos, hasLength(2));
      expect(visit.photos.first.takenAt, DateTime.utc(2026, 12, 9, 3));
      expect(await visits.load('nope'), isNull);
    },
  );

  test('editing replaces prescriptions and removes chosen photos', () async {
    final id = await visits.save(
      petId: petId,
      draft: VisitDraft(
        visitedAt: clock.now(),
        medications: const [MedicationDraft(nameAsPrescribed: '舊')],
      ),
      addPhotos: [photo(), photo(2)],
    );
    final first = (await visits.load(id))!.photos.first.id;
    await visits.save(
      petId: petId,
      id: id,
      draft: VisitDraft(
        visitedAt: clock.now(),
        reason: '回診',
        medications: const [MedicationDraft(nameAsPrescribed: '新')],
      ),
      addPhotos: [photo(3)],
      removePhotoIds: [first],
    );
    final visit = (await visits.load(id))!;
    expect(visit.row.reason, '回診');
    expect([for (final m in visit.medications) m.nameAsPrescribed], ['新']);
    expect(visit.photos, hasLength(2));
    expect(visit.photos.map((p) => p.id), isNot(contains(first)));
  });

  test('deleting a visit removes its prescriptions and photos', () async {
    final id = await visits.save(
      petId: petId,
      draft: VisitDraft(
        visitedAt: clock.now(),
        medications: const [MedicationDraft(nameAsPrescribed: 'x')],
      ),
      addPhotos: [photo()],
    );
    final loose = await visits.addPhoto(petId, photo(9));
    await visits.deleteVisit(id);
    expect(await db.select(db.medicationRecords).get(), isEmpty);
    expect((await db.select(db.photos).get()).single.id, loose);
    await visits.deletePhoto(loose);
    expect(await visits.photo(loose), isNull);
  });

  test(
    'timeline merges every source, newest first, without photo bytes',
    () async {
      final checkIns = CheckInRepository(db, clock);
      clock.time = DateTime.utc(2026, 12, 1, 9);
      await checkIns.save(
        petId: petId,
        values: const [
          ObservationInput(
            ObservationKind.food,
            valueNum: 2,
            unit: ObservationUnit.scale3,
          ),
        ],
        evaluate: false,
        rules: null,
      );
      clock.time = DateTime.utc(2026, 12, 5, 9);
      await db
          .into(db.alerts)
          .insert(
            AlertRow(
              id: 'alert-1',
              petId: petId,
              ruleId: 'r',
              ruleVersion: '1',
              engineVersion: '1',
              level: 'urgent',
              triggeredAt: clock.now(),
              createdAt: clock.now(),
              updatedAt: clock.now(),
            ),
          );
      clock.time = DateTime.utc(2026, 12, 6, 9);
      await db
          .into(db.triageSessions)
          .insert(
            TriageSessionRow(
              id: 'triage-1',
              petId: petId,
              workflowVersion: 'w',
              engineVersion: '1',
              entry: 'red_flag',
              steps: '[]',
              resultLevel: 'emergency',
              candidates: '[]',
              ruleRefs: '[]',
              moduleRefs: '[]',
              followUpProvisional: false,
              createdAt: clock.now(),
              updatedAt: clock.now(),
            ),
          );
      final visitId = await visits.save(
        petId: petId,
        draft: VisitDraft(
          visitedAt: DateTime.utc(2026, 12, 7, 9),
          medications: const [MedicationDraft(nameAsPrescribed: 'x')],
        ),
        addPhotos: [photo()],
      );
      clock.time = DateTime.utc(2026, 12, 8, 9);
      final loose = await visits.addPhoto(
        petId,
        PhotoDraft(Uint8List.fromList([7]), caption: '耳朵'),
      );

      final repo = TimelineRepository(db);
      final events = await repo.load(petId);
      expect(events.map((e) => e.runtimeType), [
        PhotoEvent,
        VisitEvent,
        TriageEvent,
        AlertEvent,
        CheckInEvent,
      ]);
      final visit = events[1] as VisitEvent;
      expect(visit.row.id, visitId);
      expect(visit.photoIds, hasLength(1));
      expect(visit.medicationCount, 1);
      expect((events.first as PhotoEvent).id, loose);
      expect((events.first as PhotoEvent).caption, '耳朵');
      expect((events.last as CheckInEvent).observations, hasLength(1));

      final recent = await repo.load(petId, since: DateTime.utc(2026, 12, 6));
      expect(recent, hasLength(3));

      final stream = repo.watch(petId);
      final updates = <int>[];
      final sub = stream.listen((e) => updates.add(e.length));
      await pumpEventQueue();
      await visits.deletePhoto(loose);
      await pumpEventQueue();
      await sub.cancel();
      expect(updates, [5, 4]);
    },
  );
}
