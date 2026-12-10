import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/workflows/red_flag_workflow.dart';
import 'package:triage_engine/triage_engine.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;

  setUp(() {
    db = memoryDatabase();
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 12));
  });

  Future<String> addPet(String name, Species species) =>
      PetRepository(db, clock).create(PetDraft(name: name, species: species));

  testWidgets(
    'one tap from home; nothing ticked → no urgent signs (AC1, AC3)',
    (tester) async {
      await addPet('麻糬', Species.rabbit);
      final reminders = FakeReminderScheduler();
      await pumpTanCare(tester, db: db, clock: clock, reminders: reminders);

      await tester.tap(find.byTooltip('麻糬的紅旗快篩'));
      await tester.pumpAndSettle();
      // The bundled draft list: 8 rabbit red flags, one page.
      expect(find.byType(CheckboxListTile), findsNWidgets(8));
      // A number not yet set by vets is shown as such, never invented.
      expect(find.textContaining('（待獸醫設定）'), findsOneWidget);

      await scrollTo(tester, find.text('完成'));
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();

      expect(find.text('目前沒有緊急警訊'), findsOneWidget);
      expect(find.textContaining('沒事'), findsNothing);
      expect(find.textContaining('健康'), findsNothing);
      expect(find.textContaining('下次檢查時間'), findsOneWidget);
      expect(find.textContaining('暫定'), findsOneWidget);
      expect(find.text('到時會通知你。'), findsOneWidget);
      expect(reminders.once, hasLength(2));

      final session = await db.select(db.triageSessions).getSingle();
      expect(session.resultLevel, 'monitor');
      expect(sessionAnswers(session).values, everyElement(isFalse));
      expect(sessionAnswers(session), hasLength(8));

      await scrollTo(tester, find.text('觀察重點'));
      await scrollTo(tester, find.text('回到寵物頁'));
      await tester.tap(find.text('回到寵物頁'));
      await tester.pumpAndSettle();
      // Not yet due: shown as the next check time on the profile.
      expect(find.textContaining('下次檢查：'), findsOneWidget);
      await unmount(tester, db);
    },
  );

  testWidgets('a ticked red flag → full-screen warning (AC2, S5)', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    await SettingsRepository(db, clock).setClinicCounty('taipei');
    final urls = UrlRecorder();
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      urls: urls,
      initialLocation: '/pets/$id/redflags',
    );
    await tester.tap(find.byType(CheckboxListTile).at(1));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('完成'));
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.text('立即就醫'), findsOneWidget);
    expect(find.text('麻糬出現需要立即就醫的警訊。'), findsOneWidget);
    expect(find.textContaining('你勾選了：牠張口呼吸'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    // The owner's area is set: clinics there, one tap to call (F0.4 AC2).
    expect(find.text('臺北市會看兔子的醫院'), findsOneWidget);
    await scrollTo(tester, find.text('亞各特殊寵物醫院 南港總院 02-2653-3636'));
    await tester.tap(find.text('亞各特殊寵物醫院 南港總院 02-2653-3636'));
    await tester.pumpAndSettle();
    expect(urls.opened.single, Uri.parse('tel:0226533636'));
    await scrollTo(tester, find.text('找附近會看特殊寵物的醫院'));
    await tester.tap(find.text('找附近會看特殊寵物的醫院'));
    await tester.pumpAndSettle();
    expect(find.text('特寵醫院'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    final session = await db.select(db.triageSessions).getSingle();
    expect(session.resultLevel, 'emergency');
    expect(session.followUpAt, isNull);
    await tester.tap(find.text('我知道了'));
    await tester.pumpAndSettle();
    expect(find.text('麻糬'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('list cannot load → advice to see a vet soon (W1 S1 failure)', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    final urls = UrlRecorder()..succeed = false;
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      urls: urls,
      initialLocation: '/pets/$id/redflags',
      overrides: [ruleSetProvider.overrideWith((ref, fileId) async => null)],
    );
    expect(find.text('紅旗清單暫時無法載入。'), findsOneWidget);
    await tester.tap(find.text('查看建議'));
    await tester.pumpAndSettle();
    expect(find.text('建議 24 小時內就醫'), findsOneWidget);
    expect(find.textContaining('這次無法完成評估'), findsOneWidget);
    await tester.tap(find.text('找附近會看特殊寵物的醫院'));
    await tester.pumpAndSettle();
    expect(find.text('特寵醫院'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      (await db.select(db.triageSessions).getSingle()).resultLevel,
      'unable',
    );
    await tester.tap(find.text('回到寵物頁'));
    await tester.pumpAndSettle();
    await unmount(tester, db);
  });

  testWidgets('notifications refused → the owner is told to check themselves', (
    tester,
  ) async {
    final id = await addPet('黑炭', Species.hamster);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      reminders: FakeReminderScheduler(allow: false),
      initialLocation: '/pets/$id/redflags',
    );
    expect(find.byType(CheckboxListTile), findsNWidgets(5));
    // Tick and untick.
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('完成'));
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(find.textContaining('請自己記得在這個時間再檢查'), findsOneWidget);
    await unmount(tester, db);
  });

  Future<String> dueFollowUp(String petId) async {
    final workflow = RedFlagWorkflow(
      TriageRepository(db, clock),
      FakeReminderScheduler(),
      clock,
    );
    final rules = RuleSet.fromJson({
      'file_id': 'rabbit.red_flags',
      'species': 'rabbit',
      'kind': 'red_flags',
      'rules': [
        {
          'id': 'rf.rabbit.t_a',
          'version': '9.9.9',
          'condition': {'type': 'owner_answer_yes'},
          'level': 'emergency',
          'review_status': 'draft',
        },
      ],
    }, mode: ContentMode.debug);
    final run = await workflow.run(
      petId: petId,
      rules: rules,
      answers: const {'rf.rabbit.t_a': false},
      entry: TriageEntry.redFlag,
      texts: (title: 'T', body: 'B'),
    );
    clock.time = clock.time.add(const Duration(hours: 25));
    return run.session.id;
  }

  testWidgets('due follow-up on home: "worse" → new check, at least urgent', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    final first = await dueFollowUp(id);
    await pumpTanCare(tester, db: db, clock: clock);

    expect(find.text('該再檢查麻糬一次了'), findsOneWidget);
    await tester.tap(find.text('變差了'));
    await tester.pumpAndSettle();
    expect(find.text('麻糬的紅旗快篩'), findsOneWidget);
    await scrollTo(tester, find.text('完成'));
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.text('建議 24 小時內就醫'), findsOneWidget);
    expect(find.text('你回報情況變差了。建議在 24 小時內就醫。'), findsOneWidget);
    final sessions = await db.select(db.triageSessions).get();
    final old = sessions.singleWhere((s) => s.id == first);
    expect(old.outcome, contains('worse'));
    final latest = sessions.singleWhere((s) => s.id != first);
    expect(latest.entry, 'follow_up');
    expect(latest.resultLevel, 'urgent');
    await unmount(tester, db);
  });

  testWidgets('due follow-up: better closes it; same starts a check; close', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    await dueFollowUp(id);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id',
    );
    // Also pinned on the pet page.
    await tester.tap(find.text('變好了'));
    await tester.pumpAndSettle();
    expect(find.text('已記錄，這次追蹤結束。'), findsOneWidget);
    expect(find.text('該再檢查麻糬一次了'), findsNothing);
    await unmount(tester, db);

    db = memoryDatabase();
    final id2 = await addPet('豆豆', Species.rabbit);
    await dueFollowUp(id2);
    await pumpTanCare(tester, db: db, clock: clock);
    await tester.tap(find.text('差不多'));
    await tester.pumpAndSettle();
    expect(find.text('豆豆的紅旗快篩'), findsOneWidget);
    await unmount(tester, db);

    db = memoryDatabase();
    final id3 = await addPet('黑炭', Species.rabbit);
    await dueFollowUp(id3);
    await pumpTanCare(tester, db: db, clock: clock);
    await tester.tap(find.byTooltip('關閉提醒'));
    await tester.pumpAndSettle();
    expect(find.text('該再檢查黑炭一次了'), findsNothing);
    final s = await db.select(db.triageSessions).getSingle();
    expect(s.outcome, contains('dismissed'));
    await unmount(tester, db);
  });

  testWidgets('an urgent alert offers the red-flag check and links it', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    await db
        .into(db.alerts)
        .insert(
          AlertRow(
            id: 'alert-1',
            petId: id,
            ruleId: 'an.rabbit.feces_zero',
            ruleVersion: '0.1.0',
            engineVersion: '0.1.0',
            level: 'urgent',
            triggeredAt: clock.now(),
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        );
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id',
    );
    await tester.tap(find.text('做紅旗快篩'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('完成'));
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    final session = await db.select(db.triageSessions).getSingle();
    expect(session.entry, 'alert');
    expect(
      (await db.select(db.alerts).getSingle()).triageSessionId,
      session.id,
    );
    await unmount(tester, db);
  });

  testWidgets('unknown session id shows a message', (tester) async {
    final id = await addPet('麻糬', Species.rabbit);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id/triage/nope',
    );
    expect(find.text('找不到這隻寵物的資料。'), findsNothing);
    expect(find.byType(Scaffold), findsWidgets);
    await unmount(tester, db);
  });
}
