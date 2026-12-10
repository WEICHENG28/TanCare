import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/visit_repository.dart';
import 'package:tancare/features/summary/visit_summary.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late String petId;

  setUp(() async {
    db = memoryDatabase();
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 4));
    petId = await PetRepository(db, clock).create(
      PetDraft(
        name: '麻糬',
        species: Species.rabbit,
        birthDate: DateTime.utc(2024, 3),
        chronicConditions: const ['牙齒過長'],
      ),
    );
  });

  Future<void> record() async {
    final checkIns = CheckInRepository(db, clock);
    Future<void> at(DateTime t, double food, {double? weight}) async {
      clock.time = t;
      await checkIns.save(
        petId: petId,
        values: [
          ObservationInput(
            ObservationKind.food,
            valueNum: food,
            unit: ObservationUnit.scale3,
          ),
          const ObservationInput(
            ObservationKind.fecesCount,
            valueNum: 2,
            unit: ObservationUnit.scale3,
          ),
          if (weight != null)
            ObservationInput(
              ObservationKind.weight,
              valueNum: weight,
              unit: ObservationUnit.grams,
            ),
        ],
        evaluate: false,
        rules: null,
      );
    }

    // Outside the 30 days: left out.
    await at(DateTime.utc(2026, 10, 1, 4), 0);
    await at(DateTime.utc(2026, 12, 1, 4), 2, weight: 1800);
    await at(DateTime.utc(2026, 12, 9, 1), 2);
    await at(DateTime.utc(2026, 12, 9, 2), 1, weight: 1750);
    await db
        .into(db.alerts)
        .insert(
          AlertRow(
            id: 'alert-1',
            petId: petId,
            ruleId: 'r',
            ruleVersion: '1',
            engineVersion: '1',
            level: 'urgent',
            triggeredAt: DateTime.utc(2026, 12, 9, 3),
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        );
    final visits = VisitRepository(db, clock);
    await visits.save(
      petId: petId,
      draft: VisitDraft(
        visitedAt: DateTime.utc(2026, 12, 9, 6),
        clinicName: 'A 醫院',
        vetName: '王醫師',
        reason: '不吃',
        vetExplanation: '腸胃比較慢',
        ownerReportedDiagnosis: '腸胃蠕動變慢',
        medications: const [
          MedicationDraft(nameAsPrescribed: '藥 A', instructionsAsGiven: '早晚'),
          MedicationDraft(nameAsPrescribed: '藥 B'),
        ],
      ),
      addPhotos: [PhotoDraft(testPhotoBytes, caption: '牙齒')],
    );
    clock.time = DateTime.utc(2026, 12, 10, 4);
  }

  test(
    'loads 30 days of daily medians, events, prescriptions, photos',
    () async {
      await record();
      final pet = (await PetRepository(db, clock).watch(petId).first)!;
      final data = await loadSummaryData(db, pet, clock.now());
      expect(data.food.map((d) => d.value), [2.0, 1.5]);
      expect(data.feces.map((d) => d.value), [2.0, 2.0]);
      expect(data.weight.map((d) => d.value), [1800.0, 1750.0]);
      expect(data.events, hasLength(2));
      expect(
        [for (final (m, _) in data.medications) m.nameAsPrescribed],
        ['藥 A', '藥 B'],
      );
      expect(data.photos.single.caption, '牙齒');
      await db.close();
    },
  );

  test('builds a PDF with the Chinese font, offline (F0.5 AC3, AC4)', () async {
    await record();
    final pet = (await PetRepository(db, clock).watch(petId).first)!;
    final data = await loadSummaryData(db, pet, clock.now());
    const locale = Locale('zh', 'TW');
    final l10n = await AppLocalizations.delegate.load(locale);
    final font = ByteData.sublistView(
      File('assets/fonts/NotoSansTC-Regular.ttf').readAsBytesSync(),
    );
    final bytes = await buildSummaryPdf(data, l10n, font);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    // The font is subset: far smaller than the 7 MB font file.
    expect(bytes.length, lessThan(1000000));
    final out = Platform.environment['TANCARE_SUMMARY_PDF'];
    if (out != null) File(out).writeAsBytesSync(bytes);

    // An empty period still builds.
    final empty = await loadSummaryData(db, pet, DateTime.utc(2027, 6));
    expect(empty.food, isEmpty);
    expect(empty.events, isEmpty);
    final emptyBytes = await buildSummaryPdf(empty, l10n, font);
    expect(String.fromCharCodes(emptyBytes.take(5)), '%PDF-');
    await db.close();
  });

  testWidgets('the summary page makes the PDF and shares it', (tester) async {
    final share = ShareRecorder();
    final dir = Directory.systemTemp.createTempSync('tancare_pdf_');
    addTearDown(() => dir.deleteSync(recursive: true));
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      share: share,
      exportDir: dir,
      initialLocation: '/pets/$petId/summary',
    );
    expect(find.text('麻糬的就診摘要'), findsOneWidget);
    await tester.tap(find.text('產生並分享 PDF'));
    // Real file and font I/O interleaved with frames.
    for (var i = 0; i < 300 && share.files.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(share.files.single.path, endsWith('.pdf'));
    expect(find.text('已產生就診摘要。'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('a failure says so', (tester) async {
    await pumpTanCare(
      tester,
      db: db,
      clock: clock,
      initialLocation: '/pets/$petId/summary',
      overrides: [
        pdfFontProvider.overrideWith((ref) => throw StateError('no font')),
      ],
    );
    await tester.tap(find.text('產生並分享 PDF'));
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('產生失敗，請再試一次。'), findsOneWidget);
    await unmount(tester, db);
  });
}
