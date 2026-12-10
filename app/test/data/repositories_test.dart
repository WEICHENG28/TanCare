import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/export_service.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/data/visit_repository.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late PetRepository pets;
  late SettingsRepository settings;

  setUp(() {
    db = memoryDatabase();
    clock = FakeIdClock();
    pets = PetRepository(db, clock);
    settings = SettingsRepository(db, clock);
  });
  tearDown(() => db.close());

  group('birthDateFromEstimatedAge', () {
    test('subtracts years and months', () {
      expect(
        birthDateFromEstimatedAge(DateTime.utc(2026, 12, 10), 2, 3),
        DateTime.utc(2024, 9, 10),
      );
      expect(
        birthDateFromEstimatedAge(DateTime.utc(2026, 2, 10), 0, 3),
        DateTime.utc(2025, 11, 10),
      );
    });

    test('clamps to the end of a shorter month', () {
      expect(
        birthDateFromEstimatedAge(DateTime.utc(2026, 3, 31), 0, 1),
        DateTime.utc(2026, 2, 28),
      );
      expect(
        birthDateFromEstimatedAge(DateTime.utc(2024, 3, 31), 0, 1),
        DateTime.utc(2024, 2, 29),
      );
    });
  });

  group('PetRepository', () {
    const draft = PetDraft(
      name: '  黑炭 ',
      species: Species.hamster,
      subspeciesOrBreed: 'syrian',
      sex: Sex.male,
      chronicConditions: ['齒列不正'],
      allergies: '  ',
    );

    test('create stores trimmed fields and date-only birth dates', () async {
      final id = await pets.create(
        PetDraft(
          name: draft.name,
          species: draft.species,
          subspeciesOrBreed: draft.subspeciesOrBreed,
          sex: draft.sex,
          chronicConditions: draft.chronicConditions,
          allergies: draft.allergies,
          birthDate: DateTime.utc(2025, 1, 2, 15, 30),
          birthDateEstimated: true,
        ),
      );
      final pet = (await pets.watch(id).first)!;
      expect(pet.id, 'id-0000');
      expect(pet.name, '黑炭');
      expect(pet.species, Species.hamster);
      expect(pet.subspeciesOrBreed, 'syrian');
      expect(pet.sex, Sex.male);
      expect(pet.neutered, Neutered.unknown);
      expect(pet.allergies, isNull);
      expect(pet.chronicConditions, ['齒列不正']);
      expect(pet.birthDate, DateTime.utc(2025, 1, 2));
      expect(pet.birthDateEstimated, isTrue);
      expect(pet.createdAt, clock.time);
      expect(pet.ageInDays(DateTime.utc(2025, 1, 12, 23)), 10);
      expect(pet.archived, isFalse);
    });

    test('update, archive and ordering', () async {
      final a = await pets.create(
        const PetDraft(name: 'Bun', species: Species.rabbit),
      );
      final b = await pets.create(draft);
      clock.time = clock.time.add(const Duration(days: 1));
      await pets.update(
        a,
        const PetDraft(
          name: 'Bunny',
          species: Species.rabbit,
          sizeClass: SizeClass.small,
          earType: EarType.lop,
          neutered: Neutered.yes,
        ),
      );
      final updated = (await pets.watch(a).first)!;
      expect(updated.name, 'Bunny');
      expect(updated.sizeClass, SizeClass.small);
      expect(updated.earType, EarType.lop);
      expect(updated.neutered, Neutered.yes);
      expect(updated.updatedAt, clock.time);
      expect(updated.ageInDays(clock.time), isNull);

      expect((await pets.watchAll().first).map((p) => p.id), [a, b]);
      await pets.setArchived(a, archived: true);
      expect((await pets.watchAll().first).map((p) => p.id), [b, a]);

      final edit = PetDraft.fromPet(updated);
      expect(edit.name, 'Bunny');
      expect(edit.earType, EarType.lop);
    });

    test('delete removes the pet', () async {
      final id = await pets.create(draft);
      await pets.delete(id);
      expect(await pets.watch(id).first, isNull);
      expect(await pets.watchAll().first, isEmpty);
    });

    test('unknown codes and odd JSON map to safe defaults', () async {
      final now = clock.time;
      await db
          .into(db.pets)
          .insert(
            PetsCompanion.insert(
              id: 'x',
              name: 'X',
              species: 'dragon',
              createdAt: now,
              updatedAt: now,
              sex: const Value('?'),
              neutered: const Value('?'),
              earType: const Value('?'),
              chronicConditions: const Value('{"not": "a list"}'),
            ),
          );
      final pet = (await pets.watch('x').first)!;
      expect(pet.species, Species.other);
      expect(pet.sex, Sex.unknown);
      expect(pet.neutered, Neutered.unknown);
      expect(pet.earType, isNull);
      expect(pet.chronicConditions, isEmpty);
    });
  });

  group('SettingsRepository', () {
    test('language defaults to system and can be changed', () async {
      expect(await settings.watchLanguage().first, LanguageChoice.system);
      await settings.setLanguage(LanguageChoice.en);
      expect(await settings.watchLanguage().first, LanguageChoice.en);
      await settings.setLanguage(LanguageChoice.zhTw);
      expect(await settings.watchLanguage().first, LanguageChoice.zhTw);
    });

    test('consents default to off; grant and revoke keep history', () async {
      final initial = await settings.watchConsents().first;
      expect(initial.values, everyElement(isFalse));
      expect(initial.keys, ConsentPurpose.values);

      await settings.setConsent(ConsentPurpose.photoDonation, granted: true);
      clock.time = clock.time.add(const Duration(minutes: 1));
      await settings.setConsent(ConsentPurpose.photoDonation, granted: false);
      await settings.setConsent(ConsentPurpose.crashReports, granted: true);

      final state = await settings.watchConsents().first;
      expect(state[ConsentPurpose.photoDonation], isFalse);
      expect(state[ConsentPurpose.crashReports], isTrue);

      final rows = await db.select(db.consentRecords).get();
      expect(rows, hasLength(3));
      final revoked = rows.firstWhere(
        (r) => r.purpose == 'photo_donation' && !r.granted,
      );
      expect(revoked.revokedAt, clock.time);
      expect(revoked.grantedAt, isNull);
      expect(revoked.policyVersion, privacyPolicyVersion);
    });
  });

  group('AppDatabase.deleteEverything', () {
    test('empties every table', () async {
      await pets.create(draft());
      await settings.setLanguage(LanguageChoice.en);
      await settings.setConsent(ConsentPurpose.caseSharing, granted: true);
      await db.deleteEverything();
      for (final table in db.allTables) {
        expect(await db.select(table).get(), isEmpty);
      }
    });
  });

  group('ExportService', () {
    test('archive holds every table as JSON plus photos', () async {
      final petId = await pets.create(draft());
      await settings.setConsent(ConsentPurpose.crashReports, granted: true);
      final photoId = await VisitRepository(
        db,
        clock,
      ).addPhoto(petId, PhotoDraft(Uint8List.fromList([1, 2, 3])));

      final bytes = await ExportService(db).buildArchive(clock.time);
      final archive = ZipDecoder().decodeBytes(bytes);
      final names = archive.files.map((f) => f.name).toList();
      expect(names, containsAll(['data.json', 'photos/$photoId.jpg']));
      expect(archive.findFile('photos/$photoId.jpg')!.content, [1, 2, 3]);

      final data = jsonDecode(
        utf8.decode(archive.findFile('data.json')!.content),
      ) as Map<String, Object?>;
      expect(data['format'], 'tancare-export');
      expect(data['format_version'], exportFormatVersion);
      expect(data['schema_version'], 5);
      expect(data['exported_at'], '2026-12-10T09:00:00.000Z');
      final tables = data['tables']! as Map<String, Object?>;
      expect(
        tables.keys,
        containsAll([
          'pets',
          'consent_records',
          'check_ins',
          'alerts',
          'triage_sessions',
          'clinic_visits',
          'medication_records',
          'photos',
        ]),
      );
      final photo = (tables['photos']! as List<Object?>).single! as Map;
      expect(photo.containsKey('bytes'), isFalse);
      expect(photo['file'], 'photos/$photoId.jpg');
      final pet = (tables['pets']! as List<Object?>).single! as Map;
      expect(pet['name'], '炭');
      expect(pet['createdAt'], '2026-12-10T09:00:00.000Z');
    });

    test('writeArchive names the file by time; no photo dir is fine', () async {
      final dir = Directory.systemTemp.createTempSync('tancare_export_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = await ExportService(db).writeArchive(dir, clock.time);
      expect(file.path, endsWith('tancare-export-20261210T090000.zip'));
      final archive = ZipDecoder().decodeBytes(file.readAsBytesSync());
      expect(archive.files.map((f) => f.name), ['data.json']);
    });
  });
}

PetDraft draft() => const PetDraft(name: '炭', species: Species.hamster);
