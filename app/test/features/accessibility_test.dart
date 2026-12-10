import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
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
  });

  final routes = {
    'home': (String id) => '/',
    'pet profile': (String id) => '/pets/$id',
    'pet form': (String id) => '/pets/$id/edit',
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
