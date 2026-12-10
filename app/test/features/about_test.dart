import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/app_info.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:triage_engine/triage_engine.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = memoryDatabase());

  testWidgets('the internal build says so on home and in settings (S6)', (
    tester,
  ) async {
    final urls = UrlRecorder();
    await pumpTanCare(tester, db: db, urls: urls);
    expect(find.text('內部版：含待獸醫審核的內容，請勿提供給一般飼主。'), findsOneWidget);
    await tester.tap(find.byTooltip('設定'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('版本 $appVersion'));
    expect(find.text('內部版：含待獸醫審核的內容，只給開發與內部測試使用。'), findsOneWidget);
    await scrollTo(tester, find.text('回報問題或建議'));
    await tester.tap(find.text('回報問題或建議'));
    await tester.pumpAndSettle();
    expect(urls.opened, [feedbackUri]);

    await scrollTo(tester, find.text('授權聲明'));
    await tester.tap(find.text('授權聲明'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('the test build uses approved content and has no banner', (
    tester,
  ) async {
    await pumpTanCare(
      tester,
      db: db,
      overrides: [contentModeProvider.overrideWithValue(ContentMode.release)],
    );
    expect(find.textContaining('內部版'), findsNothing);
    await tester.tap(find.byTooltip('設定'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('版本 $appVersion'));
    expect(find.text('測試版：只使用獸醫審核通過的內容。'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('before vet review the test build says the red-flag check '
      'is waiting for review, and still points to a vet (S3, S6)', (
    tester,
  ) async {
    final petId = await PetRepository(
      db,
      FakeIdClock(),
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
    await pumpTanCare(
      tester,
      db: db,
      initialLocation: '/pets/$petId/redflags',
      overrides: [contentModeProvider.overrideWithValue(ContentMode.release)],
    );
    expect(
      find.text('紅旗快篩還在等獸醫審核，目前無法提供評估。覺得不對勁，請直接聯絡會看兔子的獸醫。'),
      findsOneWidget,
    );
    expect(find.byType(CheckboxListTile), findsNothing);
    await tester.tap(find.text('查看建議'));
    await tester.pumpAndSettle();
    expect(find.textContaining('這次無法完成評估'), findsOneWidget);
    await unmount(tester, db);
  });
}
