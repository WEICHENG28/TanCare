import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/app.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/settings_repository.dart';

import 'helpers.dart';

void main() {
  const zhDisclaimer = '炭護提供健康評估與就醫建議，不能取代獸醫診療。';
  late AppDatabase db;

  setUp(() => db = memoryDatabase());

  testWidgets('shows zh-TW strings on a zh-TW device', (tester) async {
    await pumpTanCare(tester, db: db);
    expect(find.text('炭護'), findsOneWidget);
    expect(find.text(zhDisclaimer), findsOneWidget);
    expect(find.text('還沒有寵物檔案。按「新增寵物」開始記錄。'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('falls back to zh-TW for an unsupported language', (
    tester,
  ) async {
    await pumpTanCare(tester, db: db, deviceLocales: const [Locale('ja')]);
    expect(find.text(zhDisclaimer), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('shows English strings on an English device', (tester) async {
    await pumpTanCare(tester, db: db, deviceLocales: const [Locale('en')]);
    expect(find.text('TanCare'), findsOneWidget);
    expect(find.text('Add pet'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('a stored language choice overrides the device', (tester) async {
    await SettingsRepository(db, FakeIdClock()).setLanguage(LanguageChoice.en);
    await pumpTanCare(tester, db: db);
    expect(find.text('Add pet'), findsOneWidget);
    await unmount(tester, db);
  });

  test('localeFor maps every choice', () {
    expect(localeFor(LanguageChoice.system), isNull);
    expect(localeFor(LanguageChoice.zhTw), const Locale('zh', 'TW'));
    expect(localeFor(LanguageChoice.en), const Locale('en'));
  });

  testWidgets('database error screen explains and stores nothing', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('zh', 'TW')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(const DatabaseErrorApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('無法開啟加密的資料庫'), findsOneWidget);
    await db.close();
  });

  test('databaseProvider must be overridden', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(() => container.read(databaseProvider), throwsA(anything));
    expect(const SystemIdClock().now().isUtc, isTrue);
    expect(const SystemIdClock().newId(), hasLength(36));
  });
}
