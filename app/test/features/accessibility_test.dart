import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/workflows/red_flag_workflow.dart';
import 'package:triage_engine/triage_engine.dart';

import '../helpers.dart';

/// Pages must not overflow at 200 % text size (AGENTS.md section 5,
/// WCAG 2.2 AA). An overflow is reported as a test exception.
void main() {
  late AppDatabase db;
  late String petId;
  final sessions = <String, String>{};

  setUp(() async {
    db = memoryDatabase();
    petId = await PetRepository(db, FakeIdClock()).create(
      PetDraft(
        name: '一隻名字很長很長的兔子麻糬',
        species: Species.rabbit,
        subspeciesOrBreed: 'Netherland Dwarf',
        sizeClass: SizeClass.small,
        earType: EarType.erect,
        birthDate: DateTime.utc(2024, 3),
        chronicConditions: const ['牙齒過長', '淚管阻塞'],
        allergies: '某些乾草',
      ),
    );
    // A check-in and two alerts, so the profile shows every section.
    final clock = FakeIdClock();
    await CheckInRepository(db, clock).save(
      petId: petId,
      values: const [
        ObservationInput(
          ObservationKind.food,
          valueNum: 1,
          unit: ObservationUnit.scale3,
        ),
        ObservationInput(
          ObservationKind.fecesForm,
          valueCode: 'rabbit_feces.cecotropes_uneaten',
        ),
        ObservationInput(
          ObservationKind.weight,
          valueNum: 1820,
          unit: ObservationUnit.grams,
        ),
      ],
      evaluate: false,
      rules: null,
    );
    for (final (id, level) in [
      ('alert-1', 'emergency'),
      ('alert-2', 'urgent'),
    ]) {
      await db
          .into(db.alerts)
          .insert(
            AlertRow(
              id: id,
              petId: petId,
              ruleId: 'an.rabbit.food_zero',
              ruleVersion: '0.1.0',
              engineVersion: '0.1.0',
              level: level,
              triggeredAt: clock.now(),
              createdAt: clock.now(),
              updatedAt: clock.now(),
            ),
          );
    }
    // Red-flag results of every kind, and one follow-up already due so the
    // home and profile pages pin the follow-up card.
    final rules = RuleSet.fromJson(
      jsonDecode(
        File('assets/clinical/rabbit.red_flags.json').readAsStringSync(),
      ),
      mode: ContentMode.debug,
    );
    final triageClock = FakeIdClock(DateTime.utc(2026, 12, 8));
    final workflow = RedFlagWorkflow(
      TriageRepository(db, triageClock),
      FakeReminderScheduler(),
      triageClock,
    );
    Future<String> run({
      bool ticked = false,
      bool worse = false,
      bool noRules = false,
    }) async => (await workflow.run(
      petId: petId,
      rules: noRules ? null : rules,
      answers: {
        for (final (i, rule) in rules.rules.indexed) rule.id: ticked && i == 1,
      },
      entry: TriageEntry.redFlag,
      texts: (title: 'T', body: 'B'),
      ownerReportedWorse: worse,
    )).session.id;
    await run();
    triageClock.time = clock.now();
    sessions['monitor'] = await run();
    sessions['emergency'] = await run(ticked: true);
    sessions['urgent'] = await run(worse: true);
    sessions['unable'] = await run(noRules: true);
  });

  final routes = {
    'home': (String id) => '/',
    'pet profile': (String id) => '/pets/$id',
    'pet form': (String id) => '/pets/$id/edit',
    'check-in': (String id) => '/pets/$id/checkin',
    'emergency warning': (String id) => '/pets/$id/alerts/alert-1',
    'red-flag check': (String id) => '/pets/$id/redflags?worse=1',
    for (final kind in ['monitor', 'emergency', 'urgent', 'unable'])
      'red-flag result, $kind': (String id) =>
          '/pets/$id/triage/${sessions[kind]}?notified=1',
    'new pet form': (String id) => '/pets/new',
    'settings': (String id) => '/settings',
    'consent': (String id) => '/settings/consent',
  };

  for (final MapEntry(key: name, value: route) in routes.entries) {
    for (final locale in const [Locale('zh', 'TW'), Locale('en')]) {
      testWidgets('$name at 200 % text, $locale', (tester) async {
        await pumpTanCare(
          tester,
          db: db,
          initialLocation: route(petId),
          deviceLocales: [locale],
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
        await unmount(tester, db);
      });
    }
  }
}
