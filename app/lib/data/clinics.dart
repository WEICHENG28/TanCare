import 'package:tancare/data/pet_fields.dart';

/// Counties in the order the clinic filter lists them (north to south,
/// then east and islands). Codes match `clinics/schema/clinics.schema.json`.
const List<String> clinicCounties = [
  'keelung',
  'taipei',
  'new_taipei',
  'taoyuan',
  'hsinchu_city',
  'hsinchu_county',
  'miaoli',
  'taichung',
  'changhua',
  'nantou',
  'yunlin',
  'chiayi_city',
  'chiayi_county',
  'tainan',
  'kaohsiung',
  'pingtung',
  'yilan',
  'hualien',
  'taitung',
  'penghu',
  'kinmen',
  'lienchiang',
];

/// Whether a clinic should be open now, from its published hours.
enum OpenStatus {
  /// Inside a published opening span.
  open,

  /// Outside every published span.
  closed,

  /// The source publishes no machine-readable hours.
  unknown,
}

/// How far the source vouches for a clinic entry (DATA_MODEL `Clinic`).
enum ClinicVerification {
  /// Not yet checked against a source.
  unverified('unverified'),

  /// Read from the clinic's own public source.
  publicSourceChecked('public_source_checked'),

  /// Confirmed by the clinic itself.
  clinicConfirmed('clinic_confirmed');

  new(this.code);

  /// Stored code.
  final String code;
}

/// A clinic from the bundled list (F0.6). Only what its public source
/// states; unknown values are null.
class Clinic {
  /// Creates a clinic.
  const new({
    required this.id,
    required this.name,
    required this.county,
    required this.address,
    required this.phone,
    required this.speciesSeen,
    required this.emergencyNight,
    required this.hoursText,
    required this.weekly,
    required this.sourceUrls,
    required this.lastVerifiedAt,
    required this.verification,
    this.emergencyNote,
    this.note,
  });

  /// Parses one entry of `tw.clinics.json`.
  factory fromJson(Map<String, Object?> json) {
    final hours = json['hours']! as Map<String, Object?>;
    final weekly = hours['weekly'] as Map<String, Object?>?;
    return Clinic(
      id: json['id']! as String,
      name: json['name']! as String,
      county: json['county']! as String,
      address: json['address']! as String,
      phone: json['phone']! as String,
      speciesSeen: {
        for (final s in json['species_seen']! as List<Object?>) s! as String,
      },
      emergencyNight: json['emergency_night'] as bool?,
      emergencyNote: json['emergency_note'] as String?,
      hoursText: hours['text'] as String?,
      weekly: weekly == null
          ? null
          : {
              for (final MapEntry(:key, :value) in weekly.entries)
                _days.indexOf(key) + 1: [
                  for (final span in value! as List<Object?>)
                    if (span case [final String start, final String end])
                      (_minutes(start), _minutes(end)),
                ],
            },
      note: json['note'] as String?,
      sourceUrls: [
        for (final u in json['source_urls']! as List<Object?>) u! as String,
      ],
      lastVerifiedAt: DateTime.parse(json['last_verified_at']! as String),
      verification: ClinicVerification.values.firstWhere(
        (v) => v.code == json['verification_status'],
        orElse: () => ClinicVerification.unverified,
      ),
    );
  }

  /// Stable id, e.g. `tw.taipei.ark-nangang`.
  final String id;

  /// Name.
  final String name;

  /// County code.
  final String county;

  /// Address.
  final String address;

  /// Phone, e.g. `02-2653-3636`.
  final String phone;

  /// Species codes the source names (`rodent`: 鼠 without a kind).
  final Set<String> speciesSeen;

  /// Night emergency for exotic pets: true, false, or null (not stated).
  final bool? emergencyNight;

  /// What the source says about emergencies.
  final String? emergencyNote;

  /// Hours as the source writes them.
  final String? hoursText;

  /// Opening spans by ISO weekday (1 Monday), in minutes after midnight,
  /// Taiwan time; null when not published as text.
  final Map<int, List<(int, int)>>? weekly;

  /// Other remarks.
  final String? note;

  /// Public sources (at least one).
  final List<String> sourceUrls;

  /// When the entry was last checked.
  final DateTime lastVerifiedAt;

  /// How far the entry is verified.
  final ClinicVerification verification;

  /// Not yet confirmed by the clinic or a user (F0.6 AC3).
  bool get pendingConfirmation =>
      verification != ClinicVerification.clinicConfirmed;

  /// Whether the source says it sees [species]. Hamsters and guinea pigs
  /// also match `rodent` (鼠 without a kind); `other` matches every clinic.
  bool sees(Species species) => switch (species) {
    Species.rabbit => speciesSeen.contains('rabbit'),
    Species.hamster =>
      speciesSeen.contains('hamster') || speciesSeen.contains('rodent'),
    Species.guineaPig =>
      speciesSeen.contains('guinea_pig') || speciesSeen.contains('rodent'),
    Species.tortoise =>
      speciesSeen.contains('tortoise') || speciesSeen.contains('reptile'),
    Species.parrot => speciesSeen.contains('bird'),
    Species.other => true,
  };

  /// Whether it should be open at [nowUtc] by its published hours, in
  /// Taiwan time (UTC+8, no daylight saving). Holidays are not known.
  OpenStatus openAt(DateTime nowUtc) {
    final spans = weekly;
    if (spans == null) return OpenStatus.unknown;
    final local = nowUtc.toUtc().add(const Duration(hours: 8));
    final minute = local.hour * 60 + local.minute;
    for (final (start, end) in spans[local.weekday] ?? const <(int, int)>[]) {
      if (minute >= start && minute < end) return OpenStatus.open;
    }
    return OpenStatus.closed;
  }
}

/// The bundled clinic list file.
class ClinicList {
  /// Creates the list.
  const new(this.version, this.updatedAt, this.clinics);

  /// Parses `tw.clinics.json`.
  factory fromJson(Map<String, Object?> json) => ClinicList(
    json['version']! as String,
    DateTime.parse(json['updated_at']! as String),
    [
      for (final c in json['clinics']! as List<Object?>)
        Clinic.fromJson(c! as Map<String, Object?>),
    ],
  );

  /// Data version.
  final String version;

  /// When the list was last updated.
  final DateTime updatedAt;

  /// The clinics.
  final List<Clinic> clinics;
}

const _days = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

int _minutes(String hhmm) {
  final [h, m] = hhmm.split(':');
  return int.parse(h) * 60 + int.parse(m);
}
