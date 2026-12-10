import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/photo_picker.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/visit_repository.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late String petId;

  setUp(() async {
    db = memoryDatabase();
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 3));
    petId = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
  });

  Future<void> enter(WidgetTester tester, String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await scrollTo(tester, field);
    await tester.enterText(field, text);
  }

  // Photo bytes load through real I/O, which fake time does not advance.
  Future<void> settleIo(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await scrollTo(tester, find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('record a visit with a clinic, prescriptions and a photo (AC2)', (
    tester,
  ) async {
    final photos = FakePhotoPicker();
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      photos: photos,
      initialLocation: '/pets/$petId',
    );
    await tapText(tester, '時間軸');
    expect(find.text('麻糬的時間軸'), findsOneWidget);
    expect(find.text('還沒有任何紀錄。'), findsOneWidget);

    await tester.tap(find.text('記錄就醫'));
    await tester.pumpAndSettle();
    expect(find.textContaining('不提供任何判斷或用藥建議'), findsOneWidget);
    // S9: the form never uses the word for a medical diagnosis.
    expect(find.textContaining('診斷'), findsNothing);

    await tapText(tester, '從醫院清單選');
    await tester.tap(find.text('侏儸紀野生動物專科醫院'));
    await tester.pumpAndSettle();
    await enter(tester, '獸醫師', '王醫師');
    await enter(tester, '為什麼去看醫生', '不太吃');
    await enter(tester, '獸醫的說明', '腸胃比較慢');
    await enter(tester, '獸醫說是什麼問題（照獸醫說的填）', '腸胃蠕動變慢');

    await tapText(tester, '加一筆處方');
    await tapText(tester, '加一筆處方');
    await tester.enterText(
      find.widgetWithText(TextField, '名稱（照處方寫）').first,
      '藥 A',
    );
    await tester.enterText(
      find.widgetWithText(TextField, '用法（照獸醫說的）').first,
      '早晚各一次',
    );
    await scrollTo(tester, find.byTooltip('移除這筆處方').last);
    await tester.tap(find.byTooltip('移除這筆處方').last);
    await tester.pumpAndSettle();

    // Cancelled picker: nothing added.
    photos.cancel = true;
    await tapText(tester, '加照片');
    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();
    photos.cancel = false;
    await tapText(tester, '加照片');
    await tester.tap(find.text('從相簿選'));
    await tester.pumpAndSettle();
    expect(photos.asked, [PhotoSource.camera, PhotoSource.gallery]);
    // Dismissing the source sheet asks nothing.
    await tapText(tester, '加照片');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tapText(tester, '儲存');
    expect(find.text('麻糬的時間軸'), findsOneWidget);
    expect(find.text('就醫：侏儸紀野生動物專科醫院'), findsOneWidget);
    expect(find.text('1 張照片、1 筆處方'), findsOneWidget);

    final visit = await db.select(db.clinicVisits).getSingle();
    expect(visit.clinicId, 'tw.taichung.jurassic');
    expect(visit.ownerReportedDiagnosis, '腸胃蠕動變慢');
    final med = await db.select(db.medicationRecords).getSingle();
    expect(med.nameAsPrescribed, '藥 A');
    expect(med.instructionsAsGiven, '早晚各一次');
    expect(await db.select(db.photos).get(), hasLength(1));
    await unmount(tester, db);
  });

  testWidgets('edit a visit: retype the clinic, remove a photo; then delete', (
    tester,
  ) async {
    final visits = VisitRepository(db, clock);
    final id = await visits.save(
      petId: petId,
      draft: VisitDraft(
        visitedAt: clock.now(),
        clinicId: 'tw.taichung.jurassic',
        clinicName: '侏儸紀野生動物專科醫院',
        reason: '不吃',
        medications: const [
          MedicationDraft(nameAsPrescribed: '藥 A', instructionsAsGiven: '早晚'),
        ],
      ),
      addPhotos: [PhotoDraft(testPhotoBytes)],
    );
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/timeline',
    );
    await tester.tap(find.text('就醫：侏儸紀野生動物專科醫院'));
    await tester.pumpAndSettle();
    expect(find.text('就醫紀錄'), findsOneWidget);
    expect(find.text('藥 A'), findsOneWidget);

    await enter(tester, '醫院', '另一間醫院');
    await scrollTo(tester, find.byTooltip('移除照片'));
    await tester.tap(find.byTooltip('移除照片'));
    await tester.pumpAndSettle();
    await tapText(tester, '儲存');
    final row = await db.select(db.clinicVisits).getSingle();
    expect(row.clinicName, '另一間醫院');
    // Typed over the picked clinic: no longer linked to the list entry.
    expect(row.clinicId, isNull);
    expect(await db.select(db.photos).get(), isEmpty);
    expect(find.text('0 張照片、1 筆處方'), findsOneWidget);

    await tester.tap(find.text('就醫：另一間醫院'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('刪除這筆就醫紀錄'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await db.select(db.clinicVisits).get(), hasLength(1));
    await tester.tap(find.byTooltip('刪除這筆就醫紀錄'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('永久刪除'));
    await tester.pumpAndSettle();
    expect(await db.select(db.clinicVisits).get(), isEmpty);
    expect(await db.select(db.medicationRecords).get(), isEmpty);
    expect(find.text('還沒有任何紀錄。'), findsOneWidget);
    expect(id, isNotEmpty);
    await unmount(tester, db);
  });

  testWidgets('a missing visit says so', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/visits/nope',
    );
    expect(find.text('找不到這筆紀錄。'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('a photo on its own: add, view, delete (AC1)', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/timeline',
    );
    await tester.tap(find.text('加照片'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();
    expect(find.text('照片'), findsOneWidget);
    await tester.tap(find.text('照片'));
    await tester.pumpAndSettle();
    await settleIo(tester);
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.tap(find.byTooltip('刪除這張照片'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('刪除這張照片'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('永久刪除'));
    await tester.pumpAndSettle();
    expect(find.text('已刪除照片。'), findsOneWidget);
    expect(await db.select(db.photos).get(), isEmpty);
    await unmount(tester, db);
  });

  testWidgets('a missing photo says so', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/photos/nope',
    );
    await settleIo(tester);
    expect(find.text('找不到這筆紀錄。'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('the timeline lists check-ins, alerts and checks (AC1)', (
    tester,
  ) async {
    await db
        .into(db.checkIns)
        .insert(
          CheckInRow(
            id: 'c-1',
            petId: petId,
            observedAt: DateTime.utc(2026, 12, 8, 3),
            isBackfilled: true,
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        );
    await db
        .into(db.alerts)
        .insert(
          AlertRow(
            id: 'a-1',
            petId: petId,
            ruleId: 'r',
            ruleVersion: '1',
            engineVersion: '1',
            level: 'urgent',
            triggeredAt: DateTime.utc(2026, 12, 9, 3),
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        );
    for (final (id, level, day) in [
      ('t-1', 'monitor', 9),
      ('t-2', 'unable', 9),
      ('t-3', 'emergency', 10),
    ]) {
      await db
          .into(db.triageSessions)
          .insert(
            TriageSessionRow(
              id: id,
              petId: petId,
              workflowVersion: 'w',
              engineVersion: '1',
              entry: 'red_flag',
              steps: '[]',
              resultLevel: level,
              candidates: '[]',
              ruleRefs: '[]',
              moduleRefs: '[]',
              followUpAt: level == 'monitor' ? clock.now() : null,
              followUpProvisional: false,
              createdAt: DateTime.utc(2026, 12, day, 2),
              updatedAt: clock.now(),
            ),
          );
    }
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/timeline',
    );
    expect(find.text('紅旗快篩：立即就醫'), findsOneWidget);
    expect(find.text('紅旗快篩：目前沒有緊急警訊'), findsOneWidget);
    expect(find.text('紅旗快篩：無法完成評估'), findsOneWidget);
    expect(find.text('自動提醒：建議 24 小時內就醫'), findsOneWidget);
    await scrollTo(tester, find.text('打卡'));
    expect(find.textContaining('補登'), findsOneWidget);

    await scrollTo(tester, find.text('紅旗快篩：無法完成評估'));
    await tester.tap(find.text('紅旗快篩：無法完成評估'));
    await tester.pumpAndSettle();
    expect(find.textContaining('這次無法完成評估'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('就診摘要'));
    await tester.pumpAndSettle();
    expect(find.text('麻糬的就診摘要'), findsOneWidget);
    await unmount(tester, db);
  });
}
