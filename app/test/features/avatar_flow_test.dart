import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/photo_picker.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/data/visit_repository.dart';
import 'package:tancare/features/avatar/avatar_page.dart';
import 'package:tancare/features/avatar/avatar_painter.dart';
import 'package:tancare/features/avatar/pet_avatar.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late String petId;

  setUp(() async {
    db = memoryDatabase();
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 3));
    petId = await PetRepository(db, clock).create(
      const PetDraft(
        name: '麻糬',
        species: Species.rabbit,
        earType: EarType.lop,
        coatColors: ['#F5F3EE', '#2E2B2A'],
      ),
    );
  });

  Future<void> addCheck(String level, {String? outcome}) => db
      .into(db.triageSessions)
      .insert(
        TriageSessionRow(
          id: 'check-$level',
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
          outcome: outcome,
          createdAt: DateTime.utc(2026, 12, 10, 2),
          updatedAt: clock.now(),
        ),
      );

  Future<void> addAlert(String level) => db
      .into(db.alerts)
      .insert(
        AlertRow(
          id: 'alert-$level',
          petId: petId,
          ruleId: 'r',
          ruleVersion: '1',
          engineVersion: '1',
          level: level,
          triggeredAt: DateTime.utc(2026, 12, 10, 2),
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      );

  // The clinic list loads through real I/O.
  Future<void> settleIo(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
  }

  AvatarFigure figure(WidgetTester tester) =>
      tester.widget<AvatarFigure>(find.byType(AvatarFigure));

  testWidgets('home and profile show the avatar; the page says it only '
      'reflects records (AC1, AC3)', (tester) async {
    await pumpTanCare(tester, db: db, clock: clock);
    final look = figure(tester).look;
    expect(look.species, Species.rabbit);
    expect(look.earType, EarType.lop);
    expect(look.main, const Color(0xFFF5F3EE));
    expect(look.patch, const Color(0xFF2E2B2A));
    expect(find.bySemanticsLabel(RegExp('麻糬的化身：沒有需要留意的紀錄')), findsOneWidget);

    await tester.tap(find.text('麻糬'));
    await tester.pumpAndSettle();
    expect(find.text('只反映你記錄的資料'), findsOneWidget);
    await tester.tap(find.text('沒有需要留意的紀錄'));
    await tester.pumpAndSettle();
    expect(find.text('麻糬的化身'), findsOneWidget);
    expect(find.text('只反映你記錄的資料'), findsOneWidget);
    expect(find.textContaining('不代表麻糬一定沒問題'), findsOneWidget);
    expect(find.textContaining('每天打卡'), findsOneWidget);

    await tester.tap(find.text('改變化身的毛色'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('化身毛色'));
    expect(find.text('化身毛色'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('see-a-vet-now: no character, a still warning instead (S5)', (
    tester,
  ) async {
    await SettingsRepository(db, clock).setClinicCounty('taipei');
    await addCheck('emergency');
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId',
    );
    expect(find.byType(AvatarFigure), findsNothing);
    expect(find.bySemanticsLabel(RegExp('麻糬的化身：立即就醫')), findsOneWidget);

    await tester.tap(find.text('立即就醫'));
    await tester.pumpAndSettle();
    await settleIo(tester);
    expect(find.byType(AvatarFigure), findsNothing);
    expect(find.text('紅旗快篩建議立即就醫。化身先暫停，直到你記錄就醫。'), findsOneWidget);
    expect(find.text('臺北市會看兔子的醫院'), findsOneWidget);

    await scrollTo(tester, find.text('看這次的結果'));
    await tester.tap(find.text('看這次的結果'));
    await tester.pumpAndSettle();
    expect(find.byType(AvatarPage), findsNothing);
    // The full-screen warning has no back arrow; "got it" goes to the
    // profile, where the avatar still shows the warning (S3).
    await scrollTo(tester, find.text('我知道了'));
    await tester.tap(find.text('我知道了'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('立即就醫'));
    await tester.pumpAndSettle();
    await settleIo(tester);

    await scrollTo(tester, find.text('記錄就醫'));
    await tester.tap(find.text('記錄就醫'));
    await tester.pumpAndSettle();
    expect(find.text('記錄就醫'), findsWidgets);
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    // Back on the avatar page, the visit settles the result.
    expect(find.text('就醫後恢復中'), findsOneWidget);
    expect(figure(tester).look.bandage, isTrue);
    await tester.tap(find.text('看就醫紀錄'));
    await tester.pumpAndSettle();
    expect(find.text('就醫紀錄'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('an emergency alert opens its warning', (tester) async {
    await addAlert('emergency');
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/avatar',
    );
    await settleIo(tester);
    expect(find.text('自動提醒建議立即就醫。化身先暫停，直到你記錄就醫。'), findsOneWidget);
    await scrollTo(tester, find.text('看這次的結果'));
    await tester.tap(find.text('看這次的結果'));
    await tester.pumpAndSettle();
    await settleIo(tester);
    expect(find.byType(AvatarPage), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('24-hour result: resting in a red frame, with a clinic link', (
    tester,
  ) async {
    await addAlert('urgent');
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/avatar',
    );
    final avatar = figure(tester);
    expect(avatar.look.pose, AvatarPose.resting);
    expect(avatar.framed, isTrue);
    expect(find.text('建議盡快就醫'), findsOneWidget);
    expect(find.textContaining('自動提醒建議 24 小時內就醫'), findsOneWidget);
    // Alerts below emergency have no page of their own.
    expect(find.text('看這次的結果'), findsNothing);
    await tester.tap(find.text('找醫院'));
    await tester.pumpAndSettle();
    await settleIo(tester);
    expect(find.text('特寵醫院'), findsWidgets);
    await unmount(tester, db);
  });

  testWidgets('could not assess: resting, ask a vet who sees the species', (
    tester,
  ) async {
    await addCheck('unable');
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/avatar',
    );
    expect(figure(tester).look.pose, AvatarPose.resting);
    expect(find.textContaining('建議諮詢會看兔子的獸醫'), findsOneWidget);
    await scrollTo(tester, find.text('看這次的結果'));
    await tester.tap(find.text('看這次的結果'));
    await tester.pumpAndSettle();
    expect(find.textContaining('這次無法完成評估'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('home monitoring: a glowing dot until the follow-up', (
    tester,
  ) async {
    await addCheck('monitor');
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/avatar',
    );
    expect(figure(tester).look.glow, isTrue);
    expect(find.text('請留意'), findsOneWidget);
    expect(find.textContaining('還在等你回報複查'), findsOneWidget);
    expect(find.text('看這次的結果'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('an unread monitor alert also asks for attention', (
    tester,
  ) async {
    await addAlert('monitor');
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/avatar',
    );
    expect(find.textContaining('自動提醒還沒看'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('the avatar follows the records as they change', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/avatar',
    );
    expect(find.text('沒有需要留意的紀錄'), findsOneWidget);
    await addCheck('urgent');
    await tester.pumpAndSettle();
    expect(find.text('建議盡快就醫'), findsOneWidget);
    await VisitRepository(db, clock).save(
      petId: petId,
      draft: VisitDraft(visitedAt: clock.now()),
    );
    await tester.pumpAndSettle();
    expect(find.text('就醫後恢復中'), findsOneWidget);
    expect(find.textContaining('看過獸醫'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('a missing pet says so', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/nope/avatar',
    );
    expect(find.byType(AvatarFigure), findsNothing);
    expect(find.text('找不到這個寵物檔案，可能已經刪除。'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('choose colours by hand and from a photo (AC1)', (tester) async {
    final photos = FakePhotoPicker();
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      photos: photos,
      initialLocation: '/pets/$petId/edit',
    );
    Future<void> tapSwatch(String label, {bool last = false}) async {
      final finder = last
          ? find.bySemanticsLabel(label).last
          : find.bySemanticsLabel(label).first;
      await scrollTo(tester, finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<List<String>> saved() async =>
        decodeCoatColors((await db.select(db.pets).getSingle()).coatColors);

    // Main colour orange, patch: none.
    await tapSwatch('橘色');
    await tapSwatch('沒有斑紋');
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(await saved(), ['#D98C4A']);

    await tester.tap(find.byTooltip('編輯檔案'));
    await tester.pumpAndSettle();
    // A patch without a main colour keeps the species default as main.
    await tapSwatch('預設顏色');
    await tapSwatch('黑色', last: true);
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(await saved(), ['#D9B98A', '#2E2B2A']);

    await tester.tap(find.byTooltip('編輯檔案'));
    await tester.pumpAndSettle();
    // Cancelled picker: nothing changes.
    photos.cancel = true;
    await scrollTo(tester, find.text('從照片取色'));
    await tester.tap(find.text('從照片取色'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();
    photos.cancel = false;
    // Dismissed source sheet: nothing asked.
    await tester.tap(find.text('從照片取色'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(photos.asked, [PhotoSource.camera]);
    // The test photo is one flat colour.
    await tester.tap(find.text('從照片取色'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('從相簿選'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('照片取的顏色'), findsOneWidget);
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(await saved(), ['#C87828']);
    // The photo was only read, never stored (S8).
    expect(await db.select(db.photos).get(), isEmpty);
    await unmount(tester, db);
  });

  testWidgets('a photo without readable colours says so', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/edit',
      coatExtractor: (_) async => null,
    );
    await scrollTo(tester, find.text('從照片取色'));
    await tester.tap(find.text('從照片取色'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();
    expect(find.text('無法從這張照片取色，請換一張或手動選擇。'), findsOneWidget);
    await unmount(tester, db);
  });

  group('motion', () {
    Future<void> pumpFigure(WidgetTester tester, {required bool motion}) =>
        tester.pumpWidget(
          ProviderScope(
            overrides: [avatarMotionProvider.overrideWithValue(motion)],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: AvatarFigure(
                  look: AvatarLook(
                    species: Species.hamster,
                    main: Color(0xFFD98C4A),
                  ),
                  semanticLabel: 'h',
                ),
              ),
            ),
          ),
        );

    testWidgets('loops while motion is on', (tester) async {
      await pumpFigure(tester, motion: true);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isTrue);
      // Turning motion off stops on the still frame.
      await pumpFigure(tester, motion: false);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('stays still when the system reduces motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpFigure(tester, motion: true);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}
