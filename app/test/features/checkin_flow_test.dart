import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';

import '../helpers.dart';

const usualFood = ObservationInput(
  ObservationKind.food,
  valueNum: 2,
  unit: ObservationUnit.scale3,
);

void main() {
  late AppDatabase db;
  late FakeIdClock clock;

  setUp(() {
    db = memoryDatabase();
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 12));
  });

  Future<String> addPet(String name, Species species) =>
      PetRepository(db, clock).create(PetDraft(name: name, species: species));

  testWidgets('rabbit daily check-in from home in 6 taps (F0.2 AC1–AC2)', (
    tester,
  ) async {
    await addPet('麻糬', Species.rabbit);
    await pumpTanCare(tester, db: db, clock: clock);

    var taps = 0;
    Future<void> tap(Finder f) async {
      taps++;
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('麻糬的打卡'));
    expect(find.text('麻糬的打卡'), findsOneWidget);
    // Every reference picture from AC2 is offered.
    for (final label in ['正常圓粒', '變小變乾', '串珠狀', '有黏液', '軟爛未成形', '盲腸便沒吃完']) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    await tap(find.text('跟平常一樣').at(0)); // food
    await tap(find.text('比平常少').at(1)); // droppings
    await tap(find.bySemanticsLabel('變小變乾'));
    await tap(find.text('跟平常一樣').at(2)); // alertness
    await scrollTo(tester, find.text('儲存'));
    await tap(find.text('儲存'));
    expect(taps, lessThanOrEqualTo(6));

    expect(find.text('已記錄'), findsOneWidget);
    final obs = await db.select(db.observations).get();
    expect(
      {for (final o in obs) o.kind: o.valueNum ?? o.valueCode},
      {
        ObservationKind.food: 2,
        ObservationKind.fecesCount: 1,
        ObservationKind.fecesForm: 'rabbit_feces.small_dry',
        ObservationKind.activity: 2,
      },
    );
    expect((await db.select(db.checkIns).getSingle()).isBackfilled, isFalse);

    // Back on the profile: baseline is building, and the pending draft
    // rules are named instead of staying silent (S3).
    await scrollTo(tester, find.text('建立基準中（1/14 天）').first);
    expect(find.textContaining('自動提醒還在等獸醫設定數值'), findsOneWidget);
    await scrollTo(tester, find.textContaining('食量：跟平常一樣'));
    expect(find.textContaining('便便形狀：變小變乾'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('hamster items, weight, and input checks', (tester) async {
    final id = await addPet('黑炭', Species.hamster);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id/checkin',
    );

    expect(find.text('有沒有出來活動'), findsOneWidget);
    expect(find.text('便便形狀（點最像的一張）'), findsNothing);

    // Nothing chosen.
    await scrollTo(tester, find.text('儲存'));
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(find.text('至少記錄一項再儲存'), findsOneWidget);

    // Bad weight.
    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(find.text('請輸入 1 到 20000 之間的數字'), findsOneWidget);

    // Toggle a choice on and off, then pick one.
    await scrollTo(tester, find.text('有'));
    final no = find.widgetWithText(ChoiceChip, '沒有');
    await tester.tap(no);
    await tester.pumpAndSettle();
    await tester.tap(no);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '有'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '152');
    await scrollTo(tester, find.text('儲存'));
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();

    final obs = await db.select(db.observations).get();
    expect(
      {for (final o in obs) o.kind: (o.valueNum, o.unit)},
      {
        ObservationKind.activity: (1.0, ObservationUnit.yesNo),
        ObservationKind.weight: (152.0, ObservationUnit.grams),
      },
    );
    await scrollTo(tester, find.textContaining('體重：152 g'));
    await unmount(tester, db);
  });

  testWidgets('backfill defaults to a day ago and raises no alert (AC3)', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id/checkin',
      overrides: [
        ruleSetProvider.overrideWith((ref, fileId) async => testAnomalyRules()),
      ],
    );
    await tester.tap(find.text('完全沒有').at(0)); // food: none
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('補登之前的紀錄'));
    await tester.tap(find.text('補登之前的紀錄'));
    await tester.pumpAndSettle();
    expect(find.text('觀察時間'), findsOneWidget);
    await scrollTo(tester, find.text('儲存'));
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();

    final row = await db.select(db.checkIns).getSingle();
    expect(row.isBackfilled, isTrue);
    expect(row.observedAt, clock.now().subtract(const Duration(days: 1)));
    expect(await db.select(db.alerts).get(), isEmpty);
    await scrollTo(tester, find.textContaining('補登'));
    await unmount(tester, db);
  });

  testWidgets('emergency rule → full-screen warning with clinic search (S5)', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    final urls = UrlRecorder();
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      urls: urls,
      initialLocation: '/pets/$id/checkin',
      overrides: [
        ruleSetProvider.overrideWith((ref, fileId) async => testAnomalyRules()),
      ],
    );
    await tester.tap(find.text('完全沒有').at(0)); // food: none
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('儲存'));
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();

    expect(find.text('立即就醫'), findsOneWidget);
    expect(find.text('麻糬的紀錄符合需要立即就醫的情況。'), findsOneWidget);
    expect(find.text('測試說明 an.rabbit.t_food'), findsOneWidget);
    expect(find.text('測試建議 an.rabbit.t_food'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);

    // No area picked yet: the warning says how to list clinics here.
    expect(find.textContaining('選好你的縣市'), findsOneWidget);
    await scrollTo(tester, find.text('找附近會看特殊寵物的醫院'));
    await tester.tap(find.text('找附近會看特殊寵物的醫院'));
    await tester.pumpAndSettle();
    expect(find.text('特寵醫院'), findsOneWidget);
    expect(find.text('亞各特殊寵物醫院 南港總院'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Still open on the profile until acknowledged.
    final alert = await db.select(db.alerts).getSingle();
    expect(alert.acknowledgedAt, isNull);
    await tester.tap(find.text('我知道了'));
    await tester.pumpAndSettle();
    expect((await db.select(db.alerts).getSingle()).acknowledgedAt, isNotNull);
    expect(find.text('麻糬'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('urgent alert card on the profile, then acknowledged', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id/checkin',
      overrides: [
        ruleSetProvider.overrideWith((ref, fileId) async => testAnomalyRules()),
      ],
    );
    await tester.tap(find.text('完全沒有').at(1)); // droppings: none
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('儲存'));
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();

    expect(find.text('提醒'), findsOneWidget);
    expect(find.text('建議 24 小時內就醫'), findsOneWidget);
    expect(find.text('測試建議 an.rabbit.t_feces'), findsOneWidget);
    await tester.tap(find.text('我知道了'));
    await tester.pumpAndSettle();
    expect(find.text('建議 24 小時內就醫'), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('an open emergency alert links back to the warning', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    await db
        .into(db.alerts)
        .insert(
          AlertRow(
            id: 'alert-1',
            petId: id,
            ruleId: 'an.rabbit.unknown',
            ruleVersion: '1.0.0',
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
      initialLocation: '/pets/$id',
    );
    // The rule is not in the bundled file: say so rather than show nothing.
    expect(find.textContaining('說明暫時無法載入'), findsOneWidget);
    await tester.tap(find.text('查看'));
    await tester.pumpAndSettle();
    expect(find.text('立即就醫'), findsOneWidget);
    expect(find.textContaining('說明暫時無法載入'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('records older than a few days show the stale note (AC4)', (
    tester,
  ) async {
    final id = await addPet('麻糬', Species.rabbit);
    final old = FakeIdClock(clock.now().subtract(const Duration(days: 4)));
    await CheckInRepository(
      db,
      old,
    ).save(petId: id, values: [usualFood], evaluate: false, rules: null);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id',
    );
    await scrollTo(tester, find.textContaining('自動提醒可能不準'));
    await unmount(tester, db);
  });

  testWidgets('fresh records: no stale note; other species: records only', (
    tester,
  ) async {
    final id = await addPet('豆豆', Species.guineaPig);
    await CheckInRepository(
      db,
      clock,
    ).save(petId: id, values: [usualFood], evaluate: false, rules: null);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$id',
    );
    await scrollTo(tester, find.text('建立基準中（1/14 天）'));
    expect(find.textContaining('自動提醒可能不準'), findsNothing);
    expect(find.textContaining('自動提醒還在等'), findsNothing);
    expect(find.textContaining('目前沒有可用的自動提醒'), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('reminder can be turned on, moved and off (F0.2 AC4)', (
    tester,
  ) async {
    final reminders = FakeReminderScheduler();
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      reminders: reminders,
      initialLocation: '/settings',
    );
    expect(find.text('沒打卡也沒關係，不會扣分。'), findsOneWidget);
    await tester.tap(find.text('每日打卡提醒').last);
    await tester.pumpAndSettle();
    expect(reminders.scheduled.single, (20, 0, '炭護', '花 30 秒記錄今天的狀況吧。'));
    expect(
      await SettingsRepository(db, clock).reminder(),
      const ReminderSetting(enabled: true, hour: 20, minute: 0),
    );

    // Change the time with the picker's text input.
    await tester.tap(find.text('提醒時間'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '7');
    await tester.enterText(fields.at(1), '30');
    await tester.tap(find.text('確定'));
    await tester.pumpAndSettle();
    // zh-TW uses a 12-hour picker; the period stays PM from 20:00.
    expect(reminders.scheduled.last.$1, 19);
    expect(reminders.scheduled.last.$2, 30);

    await tester.tap(find.text('每日打卡提醒').last);
    await tester.pumpAndSettle();
    expect(reminders.cancels, 1);
    expect(
      await SettingsRepository(db, clock).reminder(),
      const ReminderSetting(enabled: false, hour: 19, minute: 30),
    );

    // Permission refused: stays off and says why.
    reminders.allow = false;
    await tester.tap(find.text('每日打卡提醒').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('沒有通知權限'), findsOneWidget);
    expect((await SettingsRepository(db, clock).reminder()).enabled, isFalse);
    await unmount(tester, db);
  });
}
