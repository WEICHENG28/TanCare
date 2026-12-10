import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/features/clinics/clinic_list_page.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;

  setUp(() {
    db = memoryDatabase();
    // Thursday 2026-12-10, 11:00 in Taiwan.
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 3));
  });

  Future<String?> savedCounty() async => (await (db.select(
    db.appSettings,
  )..where((t) => t.key.equals('clinic_county'))).getSingleOrNull())?.value;

  Future<void> choose(WidgetTester tester, Key menu, String entry) async {
    await tester.tap(find.byKey(menu));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(entry).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(entry).last);
    await tester.pumpAndSettle();
  }

  testWidgets('from home: filter by area and species; area is kept (AC2)', (
    tester,
  ) async {
    await pumpTanCare(tester, db: db, clock: clock);
    await tester.tap(find.byTooltip('特寵醫院'));
    await tester.pumpAndSettle();
    expect(find.textContaining('出發前請先打電話確認'), findsOneWidget);
    expect(find.textContaining('資料整理日期'), findsOneWidget);

    await choose(tester, const Key('clinic-county-null'), '臺中市');
    expect(await savedCounty(), 'taichung');
    expect(find.byType(ClinicCard), findsNWidgets(2));
    // Every entry is marked as not yet confirmed (F0.6 AC3).
    expect(find.text('資料待確認'), findsNWidgets(2));

    await choose(tester, const Key('clinic-species'), '兔子');
    expect(find.text('侏儸紀野生動物專科醫院'), findsOneWidget);
    expect(find.text('凡賽爾動物醫院'), findsNothing);
    expect(find.text('依公告時間：目前看診中'), findsOneWidget);
    expect(find.text('沒有特寵夜間急診'), findsOneWidget);
    expect(find.textContaining('官網列出的物種：兔子'), findsOneWidget);

    await tester.tap(find.text('只看有特寵夜間急診'));
    await tester.pumpAndSettle();
    expect(find.byType(ClinicCard), findsNothing);
    expect(find.textContaining('都沒有公告看特寵的夜間急診'), findsOneWidget);
    await tester.tap(find.text('只看有特寵夜間急診'));
    await tester.pumpAndSettle();

    await choose(tester, const Key('clinic-species'), '全部物種');
    expect(find.byType(ClinicCard), findsNWidgets(2));
    await choose(tester, const Key('clinic-county-taichung'), '全部縣市');
    expect(await savedCounty(), isNull);
    await unmount(tester, db);
  });

  testWidgets('call, directions, source and report open outside (AC2, AC4)', (
    tester,
  ) async {
    await SettingsRepository(db, clock).setClinicCounty('changhua');
    final urls = UrlRecorder();
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      urls: urls,
      initialLocation: '/clinics?species=guinea_pig',
    );
    expect(find.text('彰化築愛動物醫院'), findsOneWidget);
    // Hours not published as a text grid are said as such; this one has
    // its exotic-pet clinic on Thursday closed.
    expect(find.text('依公告時間：目前非看診時間'), findsOneWidget);
    expect(find.text('夜間急診：官網未註明'), findsOneWidget);

    await scrollTo(tester, find.text('打電話 04-723-9939'));
    await tester.tap(find.text('打電話 04-723-9939'));
    await tester.tap(find.text('導航'));
    await tester.tap(find.text('資料來源'));
    await tester.tap(find.text('回報資料錯誤'));
    await tester.pumpAndSettle();
    expect(urls.opened[0], Uri.parse('tel:047239939'));
    expect(urls.opened[1].host, 'www.google.com');
    expect(urls.opened[2], Uri.parse('https://truelovepethospital.com/'));
    expect(urls.opened[3].queryParameters['clinic_id'], 'tw.changhua.truelove');

    urls.succeed = false;
    await tester.tap(find.text('導航'));
    await tester.pumpAndSettle();
    expect(find.text('無法開啟，請稍後再試。'), findsOneWidget);

    await scrollTo(tester, find.text('用地圖搜尋更多醫院'));
    await tester.tap(find.text('用地圖搜尋更多醫院'));
    await tester.pumpAndSettle();
    expect(urls.opened.last.queryParameters['query'], '天竺鼠 特殊寵物 動物醫院');
    expect(find.textContaining('無法開啟地圖'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('a clinic without published hours says so', (tester) async {
    await SettingsRepository(db, clock).setClinicCounty('tainan');
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/clinics',
    );
    expect(find.text('酷比動物醫院'), findsOneWidget);
    expect(find.text('官網沒有以文字公告看診時間'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('list cannot load → map search only (S3)', (tester) async {
    final urls = UrlRecorder();
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      urls: urls,
      initialLocation: '/clinics',
      overrides: [clinicListProvider.overrideWith((ref) async => null)],
    );
    expect(find.text('醫院清單暫時無法載入。'), findsOneWidget);
    await tester.tap(find.text('用地圖搜尋更多醫院'));
    await tester.pumpAndSettle();
    expect(urls.opened.single.queryParameters['query'], '特殊寵物 動物醫院');
    await unmount(tester, db);
  });

  testWidgets('emergency: no listed clinic in the area says so', (
    tester,
  ) async {
    final id = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
    await SettingsRepository(db, clock).setClinicCounty('penghu');
    await db
        .into(db.alerts)
        .insert(
          AlertRow(
            id: 'alert-1',
            petId: id,
            ruleId: 'an.rabbit.food_zero',
            ruleVersion: '0.1.0',
            engineVersion: '0.1.0',
            level: 'emergency',
            triggeredAt: clock.now(),
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        );
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id/alerts/alert-1',
    );
    expect(find.text('澎湖縣目前沒有收錄會看兔子的醫院。'), findsOneWidget);
    await scrollTo(tester, find.text('看全部特寵醫院'));
    await tester.tap(find.text('看全部特寵醫院'));
    await tester.pumpAndSettle();
    expect(find.text('特寵醫院'), findsOneWidget);
    await unmount(tester, db);
  });
}
