import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late Directory exportDir;

  setUp(() {
    db = memoryDatabase();
    clock = FakeIdClock();
    exportDir = Directory.systemTemp.createTempSync('tancare_exports_');
  });
  tearDown(() {
    if (exportDir.existsSync()) exportDir.deleteSync(recursive: true);
  });

  testWidgets('switching language updates the whole app (F0.8 AC3)', (
    tester,
  ) async {
    await pumpTanCare(tester, db: db, clock: clock);
    await tester.tap(find.byTooltip('設定'));
    await tester.pumpAndSettle();
    expect(find.text('跟隨手機的系統字級設定。'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect((await db.select(db.appSettings).getSingle()).value, 'en');

    await tester.tap(find.text('Same as device'));
    await tester.pumpAndSettle();
    expect(find.text('設定'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('each consent is a separate, revocable switch (F0.8 AC4)', (
    tester,
  ) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/settings',
    );
    await tester.tap(find.text('同意管理'));
    await tester.pumpAndSettle();

    final switches = find.byType(SwitchListTile);
    expect(switches, findsNWidgets(ConsentPurpose.values.length));
    for (final element in switches.evaluate()) {
      expect((element.widget as SwitchListTile).value, isFalse);
    }
    expect(find.text('隱私說明版本：$privacyPolicyVersion'), findsOneWidget);

    await tester.tap(find.text('捐贈照片給研究資料集'));
    await tester.pumpAndSettle();
    var rows = await db.select(db.consentRecords).get();
    expect(rows.single.purpose, 'photo_donation');
    expect(rows.single.granted, isTrue);

    await tester.tap(find.text('捐贈照片給研究資料集'));
    await tester.pumpAndSettle();
    rows = await db.select(db.consentRecords).get();
    expect(rows, hasLength(2));
    expect(rows.last.granted, isFalse);
    expect((tester.widget(switches.first) as SwitchListTile).value, isFalse);
    await unmount(tester, db);
  });

  testWidgets('export writes a zip and hands it to the share sheet (AC1)', (
    tester,
  ) async {
    await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '炭', species: Species.hamster));
    final share = ShareRecorder();
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/settings',
      exportDir: exportDir,
      share: share,
    );
    await tester.runAsync(() async {
      await tester.tap(find.text('匯出全部資料'));
      // Real file I/O: wait until the share sheet is handed the file.
      for (var i = 0; i < 100 && share.files.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();

    expect(share.files, hasLength(1));
    final archive = ZipDecoder().decodeBytes(
      share.files.single.readAsBytesSync(),
    );
    expect(archive.findFile('data.json'), isNotNull);
    expect(find.text('已產生匯出檔。'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('a failed export says so', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/settings',
      exportDir: Directory('${exportDir.path}/missing/deeper'),
    );
    await tester.runAsync(() async {
      await tester.tap(find.text('匯出全部資料'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('匯出失敗，請再試一次。'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('delete all data needs two confirmations (F0.8 AC2)', (
    tester,
  ) async {
    await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '豆豆', species: Species.rabbit));
    await SettingsRepository(
      db,
      clock,
    ).setConsent(ConsentPurpose.crashReports, granted: true);
    File('${exportDir.path}/old.zip').writeAsStringSync('x');

    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/settings',
      exportDir: exportDir,
    );
    await scrollTo(tester, find.text('刪除全部資料'));
    await tester.tap(find.text('刪除全部資料'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await db.select(db.pets).get(), hasLength(1));

    await tester.tap(find.text('刪除全部資料'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('繼續'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('永久刪除'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    for (final table in db.allTables) {
      expect(await db.select(table).get(), isEmpty);
    }
    expect(exportDir.listSync(), isEmpty);
    expect(find.text('還沒有寵物檔案。按「新增寵物」開始記錄。'), findsOneWidget);
    await unmount(tester, db);
  });
}
