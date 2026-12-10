import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';

import '../helpers.dart';

Future<void> chooseDropdown(
  WidgetTester tester,
  String label,
  String option,
) async {
  final field = find.widgetWithText(InputDecorator, label);
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;
  late FakeIdClock clock;

  setUp(() {
    db = memoryDatabase();
    clock = FakeIdClock();
  });

  testWidgets('add a rabbit with an estimated age, then view it (F0.1)', (
    tester,
  ) async {
    await pumpTanCare(tester, db: db, clock: clock);

    await tester.tap(find.text('新增寵物'));
    await tester.pumpAndSettle();

    // Name is required.
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(find.text('請輸入名字'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '名字'), '麻糬');
    await chooseDropdown(tester, '體型', '小型');
    await chooseDropdown(tester, '耳型', '垂耳');
    await tester.tap(find.text('估計年齡'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '歲'), '2');
    await tester.enterText(find.widgetWithText(TextFormField, '個月'), '3');
    await chooseDropdown(tester, '性別', '母');
    await tester.enterText(
      find.widgetWithText(TextFormField, '慢性病（選填）'),
      '牙齒過長\n\n  ',
    );
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();

    // Profile page.
    expect(find.text('麻糬'), findsOneWidget);
    expect(find.text('約 2 歲 3 個月（估計）'), findsOneWidget);
    expect(find.text('小型'), findsOneWidget);
    expect(find.text('垂耳'), findsOneWidget);
    expect(find.text('母'), findsOneWidget);
    // Thresholds are still null in the draft table → not determined, and
    // debug builds tag draft content (F0.1 AC3).
    expect(find.text('尚未判定'), findsOneWidget);
    expect(find.text('待獸醫審核'), findsOneWidget);
    await scrollTo(tester, find.text('牙齒過長'));
    expect(find.text('牙齒過長'), findsOneWidget);

    final saved = await db.select(db.pets).getSingle();
    expect(saved.birthDateEstimated, isTrue);
    expect(saved.birthDate, DateTime.utc(2024, 9, 10));
    expect(saved.sizeClass, 'small');
    await unmount(tester, db);
  });

  testWidgets('hamster kinds; unsupported species show a note', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/new',
    );
    await tester.enterText(find.widgetWithText(TextFormField, '名字'), '黑炭');
    await chooseDropdown(tester, '物種', '倉鼠');
    expect(find.text('體型'), findsNothing);
    await chooseDropdown(tester, '品種', '黃金鼠');
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(find.text('黃金鼠'), findsOneWidget);
    expect(find.textContaining('還不提供任何健康評估'), findsNothing);

    // Edit: switch to guinea pig (not supported in this phase).
    await tester.tap(find.byTooltip('編輯檔案'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '黑炭'), findsOneWidget);
    await chooseDropdown(tester, '物種', '天竺鼠');
    expect(find.textContaining('還不提供任何健康評估'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, '品種（選填）'),
      'Abyssinian',
    );
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(find.text('天竺鼠'), findsOneWidget);
    expect(find.text('Abyssinian'), findsOneWidget);
    expect(find.textContaining('還不提供任何健康評估'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('editing keeps an estimated age and a known birth date', (
    tester,
  ) async {
    final repo = PetRepository(db, clock);
    final estimated = await repo.create(
      PetDraft(
        name: 'A',
        species: Species.rabbit,
        birthDate: DateTime.utc(2025, 6, 10),
        birthDateEstimated: true,
      ),
    );
    final exact = await repo.create(
      PetDraft(
        name: 'B',
        species: Species.rabbit,
        birthDate: DateTime.utc(2026, 1, 5),
      ),
    );

    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$estimated/edit',
    );
    expect(find.widgetWithText(TextFormField, '1'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '6'), findsOneWidget);
    // Month limit.
    await tester.enterText(find.widgetWithText(TextFormField, '個月'), '12');
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect(find.text('不能超過 11'), findsOneWidget);
    await unmount(tester, db);

    db = memoryDatabase();
    final repo2 = PetRepository(db, clock);
    final exact2 = await repo2.create(
      PetDraft(
        name: 'B',
        species: Species.rabbit,
        birthDate: DateTime.utc(2026, 1, 5),
      ),
    );
    expect(exact, isNotEmpty);
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$exact2/edit',
    );
    expect(find.text('Jan 5, 2026'), findsNothing);
    expect(find.textContaining('2026'), findsOneWidget);
    await tester.tap(find.text('不確定').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    expect((await db.select(db.pets).getSingle()).birthDate, isNull);
    await unmount(tester, db);
  });

  testWidgets('pick a birth date with the date picker', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/new',
    );
    await tester.enterText(find.widgetWithText(TextFormField, '名字'), 'C');
    await tester.tap(find.text('知道生日'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('選擇生日'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.tap(find.text('確定'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();
    final pet = await db.select(db.pets).getSingle();
    expect(pet.birthDate, DateTime.utc(2026, 12));
    expect(pet.birthDateEstimated, isFalse);
    expect(find.text('9 天'), findsNothing);
    expect(find.text('0 個月'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('archive, then delete only after two confirmations (AC4)', (
    tester,
  ) async {
    final id = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '豆豆', species: Species.rabbit));
    await pumpTanCare(tester, db: db, clock: clock);

    await tester.tap(find.text('豆豆'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('封存這個檔案'));
    await tester.tap(find.text('封存這個檔案'));
    await tester.pumpAndSettle();
    expect((await db.select(db.pets).getSingle()).archived, isTrue);

    final delete = find.text('刪除寵物與所有紀錄');
    await scrollTo(tester, delete);

    // Cancel at the first step.
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await db.select(db.pets).get(), hasLength(1));

    // Cancel at the second step.
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('繼續'));
    await tester.pumpAndSettle();
    expect(find.text('確定要永久刪除嗎？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(await db.select(db.pets).get(), hasLength(1));

    // Confirm both.
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('繼續'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('永久刪除'));
    await tester.pumpAndSettle();
    expect(await db.select(db.pets).get(), isEmpty);
    expect(find.text('還沒有寵物檔案。按「新增寵物」開始記錄。'), findsOneWidget);
    expect(id, isNotEmpty);
    await unmount(tester, db);
  });

  testWidgets('archived pets are listed separately', (tester) async {
    final repo = PetRepository(db, clock);
    await repo.create(const PetDraft(name: 'Active', species: Species.rabbit));
    final old = await repo.create(
      const PetDraft(name: 'Old', species: Species.hamster),
    );
    await repo.setArchived(old, archived: true);
    await pumpTanCare(tester, db: db, clock: clock);
    expect(find.text('已封存'), findsOneWidget);
    expect(find.text('Old'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('unknown pet id shows a message', (tester) async {
    await pumpTanCare(tester, db: db, initialLocation: '/pets/nope');
    expect(find.text('找不到這個寵物檔案，可能已經刪除。'), findsOneWidget);
    await unmount(tester, db);
  });
}
