import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';

/// Format version of a contribution package (ADR 0010).
const int contributionFormatVersion = 1;

/// Label quality of every owner-reported vet statement. Never a gold
/// standard (ML_PIPELINE, ADR 0010).
const String weakLabel = 'weak_label';

/// What replaces contact details removed from free text.
const String redacted = '[REDACTED]';

/// The longest vet statement kept.
const int maxVetSaidLength = 500;

final List<RegExp> _personalPatterns = [
  // E-mail addresses.
  RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'),
  // Links.
  RegExp(r'(https?://|www\.)\S+', caseSensitive: false),
  // LINE IDs.
  RegExp(r'line\s*(id)?\s*[:：]?\s*@?[\w.-]{3,}', caseSensitive: false),
  // Taiwan street addresses: "...路/街/大道 ... 號 (... 樓)".
  RegExp(r'\S{0,12}(路|街|大道)\S{0,12}?\d+\s*號(\S{0,4}樓)?'),
  // Phone numbers and other long digit runs (+886, 09xx, (02) ...).
  RegExp(r'\+?\(?\d[\d\s()-]{6,}\d'),
];

/// [text] with e-mail addresses, links, LINE IDs, street addresses and phone
/// numbers replaced by [redacted], trimmed and capped at
/// [maxVetSaidLength]. Returns null for empty text.
String? scrubPersonalText(String? text) {
  var out = text?.trim() ?? '';
  for (final pattern in _personalPatterns) {
    out = out.replaceAll(pattern, redacted);
  }
  out = out.trim();
  if (out.isEmpty) return null;
  return out.length > maxVetSaidLength
      ? out.substring(0, maxVetSaidLength)
      : out;
}

/// Thrown when contributing without `photo_donation` consent (S8).
class ConsentRequiredError extends StateError {
  /// Creates the error.
  new() : super('photo_donation consent is required');
}

/// A built contribution package.
class ContributionPackage {
  /// Creates a package.
  const new({required this.id, required this.bytes, required this.itemIds});

  /// Package id (UUID v7), shown to the owner for deletion requests.
  final String id;

  /// The zip bytes.
  final Uint8List bytes;

  /// Contributions inside.
  final List<String> itemIds;
}

/// A package the owner already shared.
class SentPackage {
  /// Creates a summary.
  const new({required this.id, required this.sentAt, required this.count});

  /// Package id.
  final String id;

  /// When it was shared (UTC).
  final DateTime sentAt;

  /// Number of photos.
  final int count;
}

/// Photo contributions (M0.10, ADR 0010, PRIVACY `photo_donation`).
///
/// Nothing leaves the phone here: the package is a file the owner shares
/// themselves. Withdrawing consent deletes every queued contribution.
class ContributionRepository {
  /// Creates the repository.
  const new(this._db, this._clock, this._settings);

  final AppDatabase _db;
  final IdClock _clock;
  final SettingsRepository _settings;

  static const _contributorKey = 'contributor_id';

  /// All contributions, newest first.
  Stream<List<PhotoContributionRow>> watchAll() =>
      (_db.select(_db.photoContributions)..orderBy([
            (c) => OrderingTerm.desc(c.createdAt),
            (c) => OrderingTerm.desc(c.id),
          ]))
          .watch();

  /// The contribution of photo [photoId], if any.
  Stream<PhotoContributionRow?> watchForPhoto(String photoId) => (_db.select(
    _db.photoContributions,
  )..where((c) => c.photoId.equals(photoId))).watchSingleOrNull();

  Future<bool> _consented() async =>
      (await _settings.watchConsents().first)[ConsentPurpose.photoDonation] ??
      false;

  /// Queues photo [photoId] with what the owner says the vet said.
  ///
  /// Throws [ConsentRequiredError] without consent and [ArgumentError] for
  /// an unknown photo. A photo is contributed at most once; adding it again
  /// updates the statement.
  Future<String> add(String photoId, {String? visitId, String? vetSaid}) async {
    if (!await _consented()) throw ConsentRequiredError();
    final photo = await (_db.select(
      _db.photos,
    )..where((p) => p.id.equals(photoId))).getSingleOrNull();
    if (photo == null) throw ArgumentError.value(photoId, 'photoId');
    final existing = await (_db.select(
      _db.photoContributions,
    )..where((c) => c.photoId.equals(photoId))).getSingleOrNull();
    final now = _clock.now();
    if (existing != null) {
      await updateStatement(existing.id, visitId: visitId, vetSaid: vetSaid);
      return existing.id;
    }
    final id = _clock.newId();
    await _db
        .into(_db.photoContributions)
        .insert(
          PhotoContributionsCompanion.insert(
            id: id,
            photoId: photoId,
            petId: photo.petId,
            visitId: Value(visitId ?? photo.visitId),
            vetSaid: Value(scrubPersonalText(vetSaid)),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  /// Changes the vet statement of a queued contribution.
  Future<void> updateStatement(String id, {String? visitId, String? vetSaid}) =>
      (_db.update(
        _db.photoContributions,
      )..where((c) => c.id.equals(id) & c.status.equals('queued'))).write(
        PhotoContributionsCompanion(
          visitId: Value(visitId),
          vetSaid: Value(scrubPersonalText(vetSaid)),
          updatedAt: Value(_clock.now()),
        ),
      );

  /// Removes a queued contribution. Sent ones stay as a record.
  Future<void> remove(String id) => (_db.delete(
    _db.photoContributions,
  )..where((c) => c.id.equals(id) & c.status.equals('queued'))).go();

  /// Grants `photo_donation` consent.
  Future<void> grant() =>
      _settings.setConsent(ConsentPurpose.photoDonation, granted: true);

  /// Withdraws consent and deletes every queued contribution. Returns how
  /// many were deleted.
  Future<int> withdraw() => _db.transaction(() async {
    await _settings.setConsent(ConsentPurpose.photoDonation, granted: false);
    return await (_db.delete(
      _db.photoContributions,
    )..where((c) => c.status.equals('queued'))).go();
  });

  /// Packages already shared, newest first.
  Stream<List<SentPackage>> watchSent() => watchAll().map((rows) {
    final byId = <String, SentPackage>{};
    for (final row in rows) {
      final id = row.packageId;
      final sentAt = row.sentAt;
      if (row.status != 'sent' || id == null || sentAt == null) continue;
      final seen = byId[id];
      byId[id] = SentPackage(
        id: id,
        sentAt: sentAt,
        count: (seen?.count ?? 0) + 1,
      );
    }
    return byId.values.toList()..sort((a, b) => b.sentAt.compareTo(a.sentAt));
  });

  /// A random id for this install, so the owner can ask for all their
  /// packages to be deleted without giving a name.
  Future<String> contributorId() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((s) => s.key.equals(_contributorKey))).getSingleOrNull();
    if (row != null) return row.value;
    final id = _clock.newId();
    await _db
        .into(_db.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            key: _contributorKey,
            value: id,
            updatedAt: _clock.now(),
          ),
        );
    return id;
  }

  /// Packs every queued contribution, or returns null when none is queued.
  ///
  /// The zip holds `contribution.json` and `photos/<id>.jpg`. Photos are
  /// re-encoded without metadata. It carries species, life stage and the
  /// month only: no pet, clinic or vet names and no captions.
  /// [lifeStages] maps pet ids to life stage codes.
  Future<ContributionPackage?> build({
    required String appVersion,
    Map<String, String> lifeStages = const {},
  }) async {
    if (!await _consented()) throw ConsentRequiredError();
    final query =
        _db.select(_db.photoContributions).join([
            innerJoin(
              _db.photos,
              _db.photos.id.equalsExp(_db.photoContributions.photoId),
            ),
            innerJoin(
              _db.pets,
              _db.pets.id.equalsExp(_db.photoContributions.petId),
            ),
            leftOuterJoin(
              _db.clinicVisits,
              _db.clinicVisits.id.equalsExp(_db.photoContributions.visitId),
            ),
          ])
          ..where(_db.photoContributions.status.equals('queued'))
          ..orderBy([OrderingTerm.asc(_db.photoContributions.createdAt)]);
    final rows = await query.get();
    if (rows.isEmpty) return null;
    final consent =
        await (_db.select(_db.consentRecords)
              ..where(
                (c) => c.purpose.equals(ConsentPurpose.photoDonation.code),
              )
              ..orderBy([(c) => OrderingTerm.desc(c.createdAt)])
              ..limit(1))
            .getSingle();
    final now = _clock.now().toUtc();
    final packageId = _clock.newId();
    final archive = Archive();
    final items = <Map<String, Object?>>[];
    for (final row in rows) {
      final item = row.readTable(_db.photoContributions);
      final photo = row.readTable(_db.photos);
      final pet = row.readTable(_db.pets);
      final visit = row.readTableOrNull(_db.clinicVisits);
      final file = 'photos/${item.id}.jpg';
      archive.addFile(ArchiveFile.bytes(file, _cleanJpeg(photo.bytes)));
      items.add({
        'id': item.id,
        'file': file,
        'species': pet.species,
        'life_stage': lifeStages[pet.id] ?? 'unknown',
        'photo_month': _month(photo.takenAt),
        'weak_label': {
          'label_quality': item.labelQuality,
          'gold_standard': false,
          'source': 'owner_reported_vet_statement',
          'text': item.vetSaid,
          'visit_month': visit == null ? null : _month(visit.visitedAt),
        },
      });
    }
    final manifest = {
      'format': 'tancare-photo-contribution',
      'format_version': contributionFormatVersion,
      'package_id': packageId,
      'contributor_id': await contributorId(),
      'created_at': now.toIso8601String(),
      'app_version': appVersion,
      'consent': {
        'purpose': ConsentPurpose.photoDonation.code,
        'policy_version': consent.policyVersion,
        'granted_at': consent.grantedAt?.toUtc().toIso8601String(),
      },
      'items': items,
    };
    archive.addFile(
      ArchiveFile.bytes(
        'contribution.json',
        utf8.encode(const JsonEncoder.withIndent('  ').convert(manifest)),
      ),
    );
    return ContributionPackage(
      id: packageId,
      bytes: Uint8List.fromList(ZipEncoder().encodeBytes(archive)),
      itemIds: [
        for (final row in rows) row.readTable(_db.photoContributions).id,
      ],
    );
  }

  /// Writes [package] into [dir] and returns the file.
  Future<File> write(Directory dir, ContributionPackage package) async {
    final file = File(
      p.join(dir.path, 'tancare-contribution-${package.id}.zip'),
    );
    await file.writeAsBytes(package.bytes, flush: true);
    return file;
  }

  /// Marks the contributions in [package] as sent.
  Future<void> markSent(ContributionPackage package) {
    final now = _clock.now();
    return (_db.update(
      _db.photoContributions,
    )..where((c) => c.id.isIn(package.itemIds))).write(
      PhotoContributionsCompanion(
        status: const Value('sent'),
        packageId: Value(package.id),
        sentAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }
}

String _month(DateTime time) {
  final utc = time.toUtc();
  return '${utc.year.toString().padLeft(4, '0')}-'
      '${utc.month.toString().padLeft(2, '0')}';
}

/// [bytes] decoded and re-encoded as JPEG without any metadata. Returns the
/// original bytes if they cannot be decoded.
Uint8List _cleanJpeg(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return bytes;
  decoded.exif = img.ExifData();
  return img.encodeJpg(decoded, quality: 90);
}
