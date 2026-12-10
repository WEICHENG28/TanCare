// dart format width=80
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/data/database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('migration from v1 to v2 keeps pets, consents and settings', () async {
    // Raw stored values: dates as ISO-8601 UTC text, booleans as 0/1.
    const created = '2026-12-01T08:00:00.000Z';
    final oldPetsData = [
      const v1.PetsData(
        id: 'pet-1',
        name: '黑炭',
        species: 'hamster',
        subspeciesOrBreed: 'syrian',
        birthDate: '2025-06-01T00:00:00.000Z',
        birthDateEstimated: 1,
        sex: 'male',
        neutered: 'no',
        coatColors: '[]',
        chronicConditions: '[]',
        archived: 0,
        createdAt: created,
        updatedAt: created,
      ),
    ];
    final expectedNewPetsData = [
      const v2.PetsData(
        id: 'pet-1',
        name: '黑炭',
        species: 'hamster',
        subspeciesOrBreed: 'syrian',
        birthDate: '2025-06-01T00:00:00.000Z',
        birthDateEstimated: 1,
        sex: 'male',
        neutered: 'no',
        coatColors: '[]',
        chronicConditions: '[]',
        archived: 0,
        createdAt: created,
        updatedAt: created,
      ),
    ];
    final oldConsentRecordsData = [
      const v1.ConsentRecordsData(
        id: 'c-1',
        purpose: 'crash_reports',
        granted: 1,
        grantedAt: created,
        policyVersion: '0.1.0-draft',
        createdAt: created,
        updatedAt: created,
      ),
    ];
    final expectedNewConsentRecordsData = [
      const v2.ConsentRecordsData(
        id: 'c-1',
        purpose: 'crash_reports',
        granted: 1,
        grantedAt: created,
        policyVersion: '0.1.0-draft',
        createdAt: created,
        updatedAt: created,
      ),
    ];
    final oldAppSettingsData = [
      const v1.AppSettingsData(
        key: 'language',
        value: 'en',
        updatedAt: created,
      ),
    ];
    final expectedNewAppSettingsData = [
      const v2.AppSettingsData(
        key: 'language',
        value: 'en',
        updatedAt: created,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insertAll(oldDb.pets, oldPetsData)
          ..insertAll(oldDb.consentRecords, oldConsentRecordsData)
          ..insertAll(oldDb.appSettings, oldAppSettingsData);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.pets).get(), expectedNewPetsData);
        expect(
          await newDb.select(newDb.consentRecords).get(),
          expectedNewConsentRecordsData,
        );
        expect(
          await newDb.select(newDb.appSettings).get(),
          expectedNewAppSettingsData,
        );
        expect(await newDb.select(newDb.checkIns).get(), isEmpty);
      },
    );
  });
}
