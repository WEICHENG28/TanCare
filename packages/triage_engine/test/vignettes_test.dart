// Runs every clinical vignette in clinical/vignettes/ against the real rule
// files (docs/AI_WORKFLOWS.md, W1 "測試"). scripts/check_clinical.py makes
// sure each rule has at least one triggering and one non-triggering case.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:triage_engine/triage_engine.dart';

final _repo = Directory('../..');

Object? _readJson(String path) =>
    jsonDecode(File('${_repo.path}/$path').readAsStringSync());

void main() {
  final dir = Directory('${_repo.path}/clinical/vignettes');
  final files =
      dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.vignettes.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('vignette files exist', () => expect(files, isNotEmpty));

  for (final f in files) {
    final suite = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
    final rulesFile = suite['rules_file']! as String;
    final rules = RuleSet.fromJson(
      _readJson('clinical/rules/$rulesFile.json'),
      mode: ContentMode.debug,
    );
    group(suite['file_id'], () {
      for (final raw in suite['cases']! as List<Object?>) {
        final c = raw! as Map<String, Object?>;
        final expected = c['expect']! as Map<String, Object?>;
        test('${c['id']}: ${c['description']}', () {
          final answers = (c['answers']! as Map<String, Object?>).map(
            (k, v) => MapEntry(k, v! as bool),
          );
          final result = screenRedFlags(
            rules,
            answers,
            nextCheckAt: DateTime.utc(2026),
          );
          expect(result.level, TriageLevel.parse(expected['level']! as String));
          final triggered = [
            for (final r in result.reasons)
              if (r.code == ReasonCode.redFlagTriggered) r.rule!.id,
          ];
          expect(
            triggered,
            unorderedEquals(expected['triggered']! as List<Object?>),
          );
        });
      }
    });
  }
}
