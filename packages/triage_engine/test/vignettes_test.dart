// Runs every clinical vignette in clinical/vignettes/ against the real rule
// files (docs/AI_WORKFLOWS.md, W1 "測試"). scripts/check_clinical.py makes
// sure each rule has at least one triggering and one non-triggering case.
//
// Anomaly vignettes wait for the review panel's numbers; until then the
// runner's anomaly path is exercised by test/fixtures/, whose numbers are
// test values only.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:triage_engine/triage_engine.dart';

final _repo = Directory('../..');

Object? _readJson(File f) => jsonDecode(f.readAsStringSync());

List<File> _vignetteFiles(Directory dir) =>
    dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.vignettes.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

void _runSuite(File vignettes, Directory rulesDir) {
  final suite = _readJson(vignettes)! as Map<String, Object?>;
  final rulesFile = suite['rules_file']! as String;
  final rules = RuleSet.fromJson(
    _readJson(File('${rulesDir.path}/$rulesFile.json')),
    mode: ContentMode.debug,
  );
  group(suite['file_id'], () {
    for (final raw in suite['cases']! as List<Object?>) {
      final c = raw! as Map<String, Object?>;
      final expected = c['expect']! as Map<String, Object?>;
      final expectedLevel = expected['level']! as String;
      final expectedTriggered = expected['triggered']! as List<Object?>;
      test('${c['id']}: ${c['description']}', () {
        if (rules.kind == RuleKind.redFlags) {
          final answers = (c['answers']! as Map<String, Object?>).map(
            (k, v) => MapEntry(k, v! as bool),
          );
          final result = screenRedFlags(
            rules,
            answers,
            nextCheckAt: DateTime.utc(2026),
          );
          expect(result.level, TriageLevel.parse(expectedLevel));
          expect([
            for (final r in result.reasons)
              if (r.code == ReasonCode.redFlagTriggered) r.rule!.id,
          ], unorderedEquals(expectedTriggered));
        } else {
          final points = [
            for (final o in c['observations']! as List<Object?>)
              _point(o! as Map<String, Object?>),
          ];
          final report = evaluateAnomalies(
            rules,
            points,
            now: DateTime.parse(c['now']! as String),
          );
          expect(report.unavailable, isNull);
          expect(
            report.level,
            expectedLevel == 'none' ? isNull : TriageLevel.parse(expectedLevel),
          );
          expect([
            for (final f in report.triggered) f.rule.id,
          ], unorderedEquals(expectedTriggered));
        }
      });
    }
  });
}

MetricPoint _point(Map<String, Object?> o) => MetricPoint(
  o['metric']! as String,
  (o['value']! as num).toDouble(),
  DateTime.parse(o['at']! as String),
  unit: o['unit'] as String?,
);

void main() {
  final files = _vignetteFiles(Directory('${_repo.path}/clinical/vignettes'));
  test('vignette files exist', () => expect(files, isNotEmpty));
  for (final f in files) {
    _runSuite(f, Directory('${_repo.path}/clinical/rules'));
  }

  group('runner self-test (fixture numbers, not clinical)', () {
    final fixtures = Directory('test/fixtures');
    for (final f in _vignetteFiles(fixtures)) {
      _runSuite(f, fixtures);
    }
  });
}
