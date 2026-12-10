import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/data/clinics.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/features/clinics/clinic_list_page.dart';

Map<String, Object?> entry({
  String id = 'tw.taipei.a',
  String county = 'taipei',
  List<String> species = const ['rabbit'],
  bool? night,
  Object? weekly,
  String status = 'public_source_checked',
}) => {
  'id': id,
  'name': id,
  'county': county,
  'address': '某地址 1 號',
  'phone': '02-1234-5678',
  'species_seen': species,
  'emergency_night': night,
  'hours': {'text': null, 'weekly': weekly},
  'source_urls': ['https://example.org/'],
  'last_verified_at': '2026-12-10',
  'verification_status': status,
};

void main() {
  test('the bundled list parses and every clinic has a source (F0.6 AC1)', () {
    final list = ClinicList.fromJson(
      jsonDecode(File('assets/clinical/tw.clinics.json').readAsStringSync())
          as Map<String, Object?>,
    );
    expect(list.clinics, isNotEmpty);
    for (final c in list.clinics) {
      expect(c.sourceUrls, isNotEmpty);
      expect(clinicCounties, contains(c.county));
      // Nothing is confirmed by a clinic yet: all show "not yet confirmed".
      expect(c.pendingConfirmation, isTrue);
    }
  });

  test(
    'species matching: 鼠 without a kind covers hamsters and guinea pigs',
    () {
      final rodent = Clinic.fromJson(entry(species: ['rodent']));
      expect(rodent.sees(Species.hamster), isTrue);
      expect(rodent.sees(Species.guineaPig), isTrue);
      expect(rodent.sees(Species.rabbit), isFalse);
      final reptile = Clinic.fromJson(entry(species: ['reptile', 'bird']));
      expect(reptile.sees(Species.tortoise), isTrue);
      expect(reptile.sees(Species.parrot), isTrue);
      expect(reptile.sees(Species.other), isTrue);
      final named = Clinic.fromJson(
        entry(species: ['hamster', 'guinea_pig', 'tortoise']),
      );
      expect(named.sees(Species.hamster), isTrue);
      expect(named.sees(Species.guineaPig), isTrue);
      expect(named.sees(Species.tortoise), isTrue);
      expect(named.sees(Species.parrot), isFalse);
    },
  );

  test('open now uses Taiwan time and the published spans', () {
    final clinic = Clinic.fromJson(
      entry(
        weekly: {
          'thu': [
            ['10:30', '13:30'],
            ['15:00', '21:00'],
          ],
        },
      ),
    );
    // Thursday 2026-12-10, 11:00 in Taiwan is 03:00 UTC.
    expect(clinic.openAt(DateTime.utc(2026, 12, 10, 3)), OpenStatus.open);
    // 14:00 Taiwan: between spans.
    expect(clinic.openAt(DateTime.utc(2026, 12, 10, 6)), OpenStatus.closed);
    // 21:00 Taiwan: the end is exclusive.
    expect(clinic.openAt(DateTime.utc(2026, 12, 10, 13)), OpenStatus.closed);
    // Friday: no spans means closed.
    expect(clinic.openAt(DateTime.utc(2026, 12, 11, 3)), OpenStatus.closed);
    expect(
      Clinic.fromJson(entry()).openAt(DateTime.utc(2026, 12, 10, 3)),
      OpenStatus.unknown,
    );
  });

  test('verification codes', () {
    expect(
      Clinic.fromJson(entry(status: 'clinic_confirmed')).pendingConfirmation,
      isFalse,
    );
    expect(
      Clinic.fromJson(entry(status: 'nonsense')).verification,
      ClinicVerification.unverified,
    );
  });

  test(
    'matching: filters, then night emergency first, then north to south',
    () {
      final clinics = [
        Clinic.fromJson(entry(id: 'tw.kaohsiung.k', county: 'kaohsiung')),
        Clinic.fromJson(entry(id: 'tw.taipei.no', night: false)),
        Clinic.fromJson(entry(id: 'tw.taipei.b')),
        Clinic.fromJson(entry()),
        Clinic.fromJson(
          entry(id: 'tw.tainan.yes', county: 'tainan', night: true),
        ),
        Clinic.fromJson(entry(id: 'tw.taipei.bird', species: ['bird'])),
      ];
      expect(
        [
          for (final c in matchingClinics(clinics, species: Species.rabbit))
            c.id,
        ],
        [
          'tw.tainan.yes',
          'tw.taipei.a',
          'tw.taipei.b',
          'tw.kaohsiung.k',
          'tw.taipei.no',
        ],
      );
      expect(
        [for (final c in matchingClinics(clinics, county: 'taipei')) c.id],
        ['tw.taipei.a', 'tw.taipei.b', 'tw.taipei.bird', 'tw.taipei.no'],
      );
      expect(
        [for (final c in matchingClinics(clinics, nightOnly: true)) c.id],
        ['tw.tainan.yes'],
      );
    },
  );

  test('links: phone, directions and the report form', () {
    final clinic = Clinic.fromJson(entry());
    expect(clinicPhoneUri(clinic).toString(), 'tel:0212345678');
    expect(
      clinicMapUri(clinic).queryParameters['query'],
      'tw.taipei.a 某地址 1 號',
    );
    final report = clinicReportUri(clinic);
    expect(report.host, 'github.com');
    expect(report.queryParameters['clinic_id'], 'tw.taipei.a');
    expect(report.queryParameters['template'], 'clinic_correction.yml');
  });
}
