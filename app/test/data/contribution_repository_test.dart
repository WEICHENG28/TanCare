import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:tancare/data/contribution_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/data/visit_repository.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late SettingsRepository settings;
  late VisitRepository visits;
  late ContributionRepository repo;
  late String petId;

  setUp(() async {
    db = memoryDatabase();
    clock = FakeIdClock();
    settings = SettingsRepository(db, clock);
    visits = VisitRepository(db, clock);
    repo = ContributionRepository(db, clock, settings);
    petId = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
  });

  tearDown(() => db.close());

  Future<String> addPhoto({String? caption}) =>
      visits.addPhoto(petId, PhotoDraft(testPhotoBytes, caption: caption));

  group('scrubPersonalText', () {
    // The address rule may take a few words before the street with it: too
    // much removed is safer than too little.
    test('removes contact details and keeps the statement', () {
      expect(
        scrubPersonalText(
          [
            '王醫師說是牙齒問題，電話 0912-345-678，',
            'Email vet@clinic.tw，LINE ID: bunnyvet，',
            '診所在台北市大安區復興南路一段100號3樓，網站 https://x.tw/a',
          ].join(),
        ),
        [
          '王醫師說是牙齒問題，電話 $redacted，',
          'Email $redacted，$redacted，',
          '$redacted，網站 $redacted',
        ].join(),
      );
      expect(scrubPersonalText('(02) 2345-6789'), redacted);
      expect(scrubPersonalText('+886 912 345 678'), redacted);
    });

    test('keeps short numbers such as ages and weights', () {
      expect(scrubPersonalText('3 歲，1.8 公斤，門牙過長'), '3 歲，1.8 公斤，門牙過長');
    });

    test('null for blank text, capped length', () {
      expect(scrubPersonalText(null), isNull);
      expect(scrubPersonalText('   '), isNull);
      expect(scrubPersonalText('a' * 900)!.length, maxVetSaidLength);
    });
  });

  test('needs photo_donation consent (S8)', () async {
    final photoId = await addPhoto();
    await expectLater(repo.add(photoId), throwsA(isA<ConsentRequiredError>()));
    await expectLater(
      repo.build(appVersion: '0.1.0'),
      throwsA(isA<ConsentRequiredError>()),
    );
  });

  test('adds once per photo, scrubs text, edits and removes', () async {
    await repo.grant();
    final photoId = await addPhoto();
    final id = await repo.add(photoId, vetSaid: '牙齒，電話 0912345678');
    var row = (await repo.watchForPhoto(photoId).first)!;
    expect(row.status, 'queued');
    expect(row.labelQuality, weakLabel);
    expect(row.vetSaid, '牙齒，電話 $redacted');
    expect(row.petId, petId);

    expect(await repo.add(photoId, vetSaid: '腸胃'), id);
    expect(await repo.watchAll().first, hasLength(1));
    row = (await repo.watchForPhoto(photoId).first)!;
    expect(row.vetSaid, '腸胃');

    await repo.updateStatement(id, vetSaid: '  ');
    expect((await repo.watchForPhoto(photoId).first)!.vetSaid, isNull);

    await repo.remove(id);
    expect(await repo.watchAll().first, isEmpty);
    await expectLater(repo.add('missing'), throwsArgumentError);
  });

  test(
    'a visit photo links to its visit; deleting the photo removes it',
    () async {
      await repo.grant();
      final visitId = await visits.save(
        petId: petId,
        draft: VisitDraft(visitedAt: DateTime.utc(2026, 11, 3)),
        addPhotos: [PhotoDraft(testPhotoBytes)],
      );
      final photo = (await visits.load(visitId))!.photos.single;
      await repo.add(photo.id);
      expect((await repo.watchForPhoto(photo.id).first)!.visitId, visitId);
      await visits.deletePhoto(photo.id);
      expect(await repo.watchAll().first, isEmpty);
    },
  );

  test('withdrawing deletes queued items, keeps sent records', () async {
    await repo.grant();
    final sentId = await repo.add(await addPhoto());
    final package = (await repo.build(appVersion: '0.1.0'))!;
    await repo.markSent(package);
    await repo.add(await addPhoto());
    await repo.add(await addPhoto());

    expect(await repo.withdraw(), 2);
    final rows = await repo.watchAll().first;
    expect(rows.map((r) => r.id), [sentId]);
    expect(
      (await settings.watchConsents().first)[ConsentPurpose.photoDonation],
      isFalse,
    );
    // Sent rows cannot be edited or removed from the phone.
    await repo.remove(sentId);
    await repo.updateStatement(sentId, vetSaid: 'x');
    expect((await repo.watchAll().first).single.vetSaid, isNull);
  });

  test('builds a package without names, marks items sent', () async {
    await repo.grant();
    final visitId = await visits.save(
      petId: petId,
      draft: VisitDraft(
        visitedAt: DateTime.utc(2026, 11, 3),
        clinicName: '某某動物醫院',
        vetName: '王醫師',
        ownerReportedDiagnosis: '門牙咬合不正',
      ),
      addPhotos: [PhotoDraft(testPhotoBytes, caption: '麻糬的牙')],
    );
    final visitPhoto = (await visits.load(visitId))!.photos.single;
    final first = await repo.add(visitPhoto.id, vetSaid: '門牙咬合不正');
    clock.time = clock.time.add(const Duration(minutes: 1));
    final second = await repo.add(await addPhoto(caption: '住在信義路5號'));

    final package = (await repo.build(
      appVersion: '0.1.0',
      lifeStages: {petId: 'adult'},
    ))!;
    expect(package.itemIds, [first, second]);
    final archive = ZipDecoder().decodeBytes(package.bytes);
    final manifest = jsonDecode(
      utf8.decode(archive.findFile('contribution.json')!.content),
    ) as Map<String, Object?>;
    final text = jsonEncode(manifest);
    for (final secret in ['麻糬', '某某動物醫院', '王醫師', '信義路']) {
      expect(text, isNot(contains(secret)));
    }
    expect(manifest['format'], 'tancare-photo-contribution');
    expect(manifest['package_id'], package.id);
    expect(manifest['contributor_id'], isNotEmpty);
    expect(
      (manifest['consent']! as Map)['policy_version'],
      privacyPolicyVersion,
    );
    final items = (manifest['items']! as List).cast<Map<String, Object?>>();
    expect(items.first['species'], 'rabbit');
    expect(items.first['life_stage'], 'adult');
    final label = items.first['weak_label']! as Map<String, Object?>;
    expect(label['label_quality'], weakLabel);
    expect(label['gold_standard'], isFalse);
    expect(label['text'], '門牙咬合不正');
    expect(label['visit_month'], '2026-11');
    expect((items.last['weak_label']! as Map)['visit_month'], isNull);
    final photoFile = archive.findFile(items.first['file']! as String)!;
    final decoded = img.decodeJpg(photoFile.content)!;
    expect(decoded.exif.isEmpty, isTrue);

    final contributor = manifest['contributor_id'];
    await repo.markSent(package);
    expect(await repo.build(appVersion: '0.1.0'), isNull);
    final sent = await repo.watchSent().first;
    expect(sent.single.id, package.id);
    expect(sent.single.count, 2);
    // The contributor id is stable across packages.
    expect(await repo.contributorId(), contributor);

    final dir = Directory.systemTemp.createTempSync('tancare_c_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = await repo.write(dir, package);
    expect(file.path, endsWith('tancare-contribution-${package.id}.zip'));
    expect(file.readAsBytesSync(), package.bytes);
  });
}
