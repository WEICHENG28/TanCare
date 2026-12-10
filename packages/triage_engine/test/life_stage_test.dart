import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:triage_engine/triage_engine.dart';

Map<String, Object?> table(
  List<Map<String, Object?>> entries, {
  String status = 'draft',
}) => {'review_status': status, 'entries': entries};

Map<String, Object?> entry(
  String species, {
  Map<String, Object?> group = const {},
  num? adult,
  num? senior,
}) => {
  'species': species,
  'group': group,
  'adult_from_months': adult,
  'senior_from_years': senior,
};

int years(num y) => (y * 365.25).round();

void main() {
  final set = LifeStageTable.fromJson(
    table([
      entry('rabbit', group: {'size_class': 'small'}, adult: 6, senior: 5),
      entry('rabbit', group: {'size_class': 'large'}, adult: 9, senior: 4),
      entry('hamster', group: {'subspecies': 'syrian'}, adult: 2, senior: 1.5),
      entry('hamster', group: {'subspecies': 'dwarf'}, adult: 2, senior: 1),
      entry('guinea_pig', adult: 4),
    ]),
    mode: ContentMode.debug,
  );

  LifeStage stageOf(String species, int? days, {String? sub, String? size}) =>
      set
          .lookup(
            LifeStageQuery(
              species: species,
              ageInDays: days,
              subspecies: sub,
              sizeClass: size,
            ),
          )
          .stage;

  test('juvenile, adult and senior by thresholds', () {
    expect(stageOf('rabbit', 30, size: 'small'), LifeStage.juvenile);
    expect(stageOf('rabbit', years(2), size: 'small'), LifeStage.adult);
    expect(stageOf('rabbit', years(5.01), size: 'small'), LifeStage.senior);
    expect(stageOf('rabbit', years(4.5), size: 'large'), LifeStage.senior);
  });

  test('group must match; dwarf covers the Phodopus species only', () {
    expect(stageOf('hamster', years(1.2), sub: 'syrian'), LifeStage.adult);
    expect(stageOf('hamster', years(1.2), sub: 'campbell'), LifeStage.senior);
    expect(stageOf('hamster', years(1.2), sub: 'roborovski'), LifeStage.senior);
    expect(
      stageOf('hamster', years(1.2), sub: 'winter_white'),
      LifeStage.senior,
    );
    expect(stageOf('hamster', years(1.2), sub: 'chinese'), LifeStage.unknown);
    expect(stageOf('rabbit', years(2), size: 'medium'), LifeStage.unknown);
    expect(stageOf('rabbit', years(2)), LifeStage.unknown);
    expect(stageOf('parrot', years(2)), LifeStage.unknown);
  });

  test('unknown without age, with a negative age or a missing threshold', () {
    expect(stageOf('rabbit', null, size: 'small'), LifeStage.unknown);
    expect(stageOf('rabbit', -1, size: 'small'), LifeStage.unknown);
    expect(stageOf('guinea_pig', 30), LifeStage.juvenile);
    expect(stageOf('guinea_pig', years(3)), LifeStage.unknown);
  });

  test('draft flag is reported', () {
    final r = set.lookup(
      const LifeStageQuery(species: 'rabbit', ageInDays: 1, sizeClass: 'small'),
    );
    expect(r.fromDraft, isTrue);
    expect(set.fromDraft, isTrue);
  });

  test('release mode ignores a draft table (S6)', () {
    final release = LifeStageTable.fromJson(
      table([entry('guinea_pig', adult: 4, senior: 5)]),
      mode: ContentMode.release,
    );
    final r = release.lookup(
      const LifeStageQuery(species: 'guinea_pig', ageInDays: 10),
    );
    expect(r.stage, LifeStage.unknown);
  });

  test('approved table works in release mode', () {
    final approved = LifeStageTable.fromJson(
      table([entry('guinea_pig', adult: 4, senior: 5)], status: 'vet_approved'),
      mode: ContentMode.release,
    );
    final r = approved.lookup(
      const LifeStageQuery(species: 'guinea_pig', ageInDays: 10),
    );
    expect(r.stage, LifeStage.juvenile);
    expect(r.fromDraft, isFalse);
  });

  test('deprecated table is never used', () {
    final old = LifeStageTable.fromJson(
      table([entry('guinea_pig', adult: 4, senior: 5)], status: 'deprecated'),
      mode: ContentMode.debug,
    );
    expect(
      old
          .lookup(const LifeStageQuery(species: 'guinea_pig', ageInDays: 10))
          .stage,
      LifeStage.unknown,
    );
  });

  final malformed = <String, Object?>{
    'not an object': [1],
    'entries missing': {'review_status': 'draft'},
    'entry not an object': table([])
        .map((k, v) => MapEntry(k, k == 'entries' ? ['x'] : v)),
    'species missing': table([
      {'group': <String, Object?>{}},
    ]),
    'subspecies not a string': table([
      entry('hamster', group: {'subspecies': 3}),
    ]),
    'threshold not a number': table([
      {...entry('rabbit'), 'adult_from_months': '6'},
    ]),
  };
  for (final MapEntry(:key, :value) in malformed.entries) {
    test('rejects $key', () {
      expect(
        () => LifeStageTable.fromJson(value, mode: ContentMode.debug),
        throwsA(isA<ContentFormatException>()),
      );
    });
  }

  test('the real table parses and answers unknown while values are null', () {
    final json = jsonDecode(
      File('../../clinical/species/life_stages.json').readAsStringSync(),
    );
    final real = LifeStageTable.fromJson(json, mode: ContentMode.debug);
    final r = real.lookup(
      const LifeStageQuery(
        species: 'rabbit',
        ageInDays: 400,
        sizeClass: 'small',
      ),
    );
    expect(r.stage, LifeStage.unknown);
    expect(r.fromDraft, isTrue);
  });
}
