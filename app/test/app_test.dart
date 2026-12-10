import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/app.dart';

Future<void> pumpAppWithLocales(
  WidgetTester tester,
  List<Locale> locales,
) async {
  tester.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await tester.pumpWidget(const TanCareApp());
  await tester.pumpAndSettle();
}

void main() {
  const zhDisclaimer = '炭護提供健康評估與就醫建議，不能取代獸醫診療。';

  testWidgets('shows zh-TW strings on a zh-TW device', (tester) async {
    await pumpAppWithLocales(tester, const [Locale('zh', 'TW')]);

    expect(find.text('炭護'), findsOneWidget);
    expect(find.text(zhDisclaimer), findsOneWidget);
  });

  testWidgets('falls back to zh-TW for an unsupported language', (
    tester,
  ) async {
    await pumpAppWithLocales(tester, const [Locale('ja', 'JP')]);

    expect(find.text(zhDisclaimer), findsOneWidget);
  });

  testWidgets('shows English strings on an English device', (tester) async {
    await pumpAppWithLocales(tester, const [Locale('en', 'US')]);

    expect(find.text('TanCare'), findsOneWidget);
  });
}
