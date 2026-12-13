import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/data/contribution_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/data/visit_repository.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late ContributionRepository repo;
  late String petId;
  late String photoId;

  setUp(() async {
    db = memoryDatabase();
    clock = FakeIdClock();
    repo = ContributionRepository(db, clock, SettingsRepository(db, clock));
    petId = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
    photoId = await VisitRepository(
      db,
      clock,
    ).addPhoto(petId, PhotoDraft(testPhotoBytes));
  });

  tearDown(() => db.close());

  /// Runs database work for real: drift streams never finish in the
  /// fake-async zone of a widget test.
  Future<T> io<T>(WidgetTester tester, Future<T> Function() work) async =>
      (await tester.runAsync(work)) as T;

  /// Pumps the app and unmounts it after the test, even a failing one, so
  /// open database streams cannot keep the test run from finishing.
  Future<void> open(
    WidgetTester tester, {
    String initialLocation = '/',
    ShareRecorder? share,
  }) async {
    addTearDown(() => unmount(tester, db));
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      share: share,
      initialLocation: initialLocation,
    );
  }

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

  testWidgets('photo page asks for consent, then queues the photo', (
    tester,
  ) async {
    await open(tester, initialLocation: '/pets/$petId/photos/$photoId');
    await settleIo(tester);
    await tapText(tester, '貢獻這張照片');
    expect(find.text('要先在「照片貢獻」頁同意，才能貢獻照片。'), findsOneWidget);
    await tapText(tester, '前往照片貢獻');
    expect(find.text('同意貢獻照片'), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile));
    await settleIo(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tapText(tester, '貢獻這張照片');
    final add = find.widgetWithText(FilledButton, '加入貢獻清單');
    expect(tester.widget<FilledButton>(add).onPressed, isNull);
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '門牙太長，電話 0912345678');
    await tester.tap(add);
    await settleIo(tester);
    await tester.pumpAndSettle();
    expect(find.text('已加入貢獻清單'), findsOneWidget);
    expect(find.text('已加入貢獻清單，等待送出'), findsOneWidget);
    final row = (await io(tester, () => repo.watchForPhoto(photoId).first))!;
    expect(row.vetSaid, '門牙太長，電話 $redacted');

    await tapText(tester, '修改獸醫說法');
    expect(find.byType(Checkbox), findsNothing);
    await tester.enterText(find.byType(TextField), '牙齒');
    await tester.tap(find.widgetWithText(FilledButton, '儲存'));
    await settleIo(tester);
    expect(
      (await io(tester, () => repo.watchForPhoto(photoId).first))!.vetSaid,
      '牙齒',
    );
  });

  testWidgets('cancelling the consent hint leaves nothing queued', (
    tester,
  ) async {
    await open(tester, initialLocation: '/pets/$petId/photos/$photoId');
    await settleIo(tester);
    await tapText(tester, '貢獻這張照片');
    await tapText(tester, '取消');
    expect(find.text('同意貢獻照片'), findsNothing);
    expect(await io(tester, () => repo.watchAll().first), isEmpty);
  });

  testWidgets('settings opens the contribution page; empty list', (
    tester,
  ) async {
    await open(tester, initialLocation: '/settings');
    await tapText(tester, '照片貢獻');
    expect(find.text('等待送出（0）'), findsOneWidget);
    expect(find.text('還沒有照片。到時間軸打開一張照片，按「貢獻這張照片」。'), findsOneWidget);
    final share = find.widgetWithText(FilledButton, '打包並分享 0 張');
    expect(tester.widget<FilledButton>(share).onPressed, isNull);
  });

  testWidgets('pack and share hands a zip to the share sheet', (tester) async {
    await io(tester, () => repo.grant());
    await io(tester, () => repo.add(photoId, vetSaid: '門牙咬合不正'));
    final share = ShareRecorder();
    await open(
      tester,
      share: share,
      initialLocation: '/settings/contributions',
    );
    await settleIo(tester);
    expect(find.text('等待送出（1）'), findsOneWidget);
    expect(find.text('門牙咬合不正'), findsOneWidget);
    await tapText(tester, '打包並分享 1 張');
    await settleIo(tester);
    await tester.pumpAndSettle();
    expect(share.files, hasLength(1));
    expect(share.files.single.path, contains('tancare-contribution-'));
    final sent = await io(tester, () => repo.watchSent().first);
    expect(find.text('已打包，套件編號 ${sent.single.id}'), findsOneWidget);
    expect(find.text('已送出的套件'), findsOneWidget);
    expect(find.text('等待送出（0）'), findsOneWidget);
  });

  testWidgets('a failed share keeps the photos queued', (tester) async {
    await io(tester, () => repo.grant());
    await io(tester, () => repo.add(photoId));
    await open(
      tester,
      initialLocation: '/settings/contributions',
      share: _FailingShare(),
    );
    await settleIo(tester);
    await tapText(tester, '打包並分享 1 張');
    await settleIo(tester);
    await tester.pumpAndSettle();
    expect(find.text('打包失敗，請再試一次。'), findsOneWidget);
    expect(
      (await io(tester, () => repo.watchAll().first)).single.status,
      'queued',
    );
  });

  testWidgets('removing from the list and withdrawing consent', (tester) async {
    await io(tester, () => repo.grant());
    await io(tester, () => repo.add(photoId));
    final second = await io(
      tester,
      () => VisitRepository(
        db,
        clock,
      ).addPhoto(petId, PhotoDraft(testPhotoBytes)),
    );
    await io(tester, () => repo.add(second));
    await open(tester, initialLocation: '/settings/contributions');
    await settleIo(tester);
    expect(find.text('等待送出（2）'), findsOneWidget);
    await tester.tap(find.byTooltip('從貢獻清單移除').first);
    await settleIo(tester);
    expect(find.text('等待送出（1）'), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(find.textContaining('還沒送出的 1 張照片'), findsOneWidget);
    await tapText(tester, '停止貢獻');
    await settleIo(tester);
    expect(find.text('等待送出（0）'), findsOneWidget);
    expect(await io(tester, () => repo.watchAll().first), isEmpty);
  });

  testWidgets('turning photo donation off on the consent page withdraws', (
    tester,
  ) async {
    await io(tester, () => repo.grant());
    await io(tester, () => repo.add(photoId));
    await open(tester, initialLocation: '/settings/consent');
    await tester.tap(find.byType(SwitchListTile).first);
    await settleIo(tester);
    expect(await io(tester, () => repo.watchAll().first), isEmpty);
  });

  testWidgets('a sent photo shows its package', (tester) async {
    await io(tester, () => repo.grant());
    await io(tester, () => repo.add(photoId));
    final package = (await io(tester, () => repo.build(appVersion: '0.1.0')))!;
    await io(tester, () => repo.markSent(package));
    await open(tester, initialLocation: '/pets/$petId/photos/$photoId');
    await settleIo(tester);
    expect(find.text('已送出（套件 ${package.id}）'), findsOneWidget);
    expect(find.text('貢獻這張照片'), findsNothing);
  });
}

class _FailingShare extends ShareRecorder {
  @override
  Future<void> call(File file) async => throw const FileSystemException('no');
}
