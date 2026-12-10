import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';

import '../helpers.dart';

/// Pages must not overflow at 200 % text size (AGENTS.md section 5,
/// WCAG 2.2 AA). An overflow is reported as a test exception.
void main() {
  late AppDatabase db;
  late String petId;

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
  });

  final routes = {
    'home': (String id) => '/',
    'pet profile': (String id) => '/pets/$id',
    'pet form': (String id) => '/pets/$id/edit',
    'check-in': (String id) => '/pets/$id/checkin',
    'emergency warning': (String id) => '/pets/$id/alerts/alert-1',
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
