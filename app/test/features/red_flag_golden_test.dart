import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/app.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/workflows/red_flag_workflow.dart';
import 'package:triage_engine/triage_engine.dart';

import '../helpers.dart';

/// Golden tests for the two key red-flag screens (AGENTS.md: key screens
/// have goldens; S5: the emergency warning is a full-screen text warning).
/// Regenerate with `flutter test --update-goldens test/features/red_flag_golden_test.dart`.
void main() {
  late AppDatabase db;
  late FakeIdClock clock;

  setUp(() {
    db = memoryDatabase();
    // 01:00 UTC: the next check shows as a one-digit morning hour on the
    // same date both in UTC (CI) and in UTC+8, so the text width matches.
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 1));
  });

  Future<String> screen(WidgetTester tester, {required bool ticked}) async {
    final petId = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
    // Read from disk: no runAsync, so drift stays in the fake-async zone.
    final rules = RuleSet.fromJson(
      jsonDecode(
        File('assets/clinical/rabbit.red_flags.json').readAsStringSync(),
      ),
      mode: ContentMode.debug,
    );
    final run =
        await RedFlagWorkflow(
          TriageRepository(db, clock),
          FakeReminderScheduler(),
          clock,
        ).run(
          petId: petId,
          rules: rules,
          answers: {
            for (final (i, rule) in rules.rules.indexed)
              rule.id: ticked && i == 1,
          },
          entry: TriageEntry.redFlag,
          texts: (title: 'T', body: 'B'),
        );
    final sessionId = run.session.id;
    return '/pets/$petId/triage/$sessionId?notified=1';
  }

  testWidgets('emergency warning', (tester) async {
    final location = await screen(tester, ticked: true);
    await pumpTanCare(tester, db: db, clock: clock, initialLocation: location);
    await expectLater(
      find.byType(TanCareApp),
      matchesGoldenFile('goldens/red_flag_emergency.png'),
    );
    await unmount(tester, db);
  });

  testWidgets('no urgent signs, with the next check', (tester) async {
    final location = await screen(tester, ticked: false);
    await pumpTanCare(tester, db: db, clock: clock, initialLocation: location);
    await expectLater(
      find.byType(TanCareApp),
      matchesGoldenFile('goldens/red_flag_monitor.png'),
    );
    await unmount(tester, db);
  });
}
