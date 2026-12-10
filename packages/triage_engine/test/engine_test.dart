import 'package:test/test.dart';
import 'package:triage_engine/triage_engine.dart';

Map<String, Object?> rule(
  String id, {
  String level = 'emergency',
  String status = 'draft',
  String type = 'owner_answer_yes',
  Map<String, Object?>? params,
  String? metric,
}) => {
  'id': id,
  'version': '0.1.0',
  'condition': {'type': type, 'params': ?params, 'metric': ?metric},
  'level': level,
  'review_status': status,
};

Map<String, Object?> file(
  List<Map<String, Object?>> rules, {
  String kind = 'red_flags',
}) => {
  'file_id': 'test.$kind',
  'species': 'rabbit',
  'kind': kind,
  'rules': rules,
};

final nextCheck = DateTime.utc(2026, 12, 11, 9);

void main() {
  group('TriageLevel', () {
    test('combine keeps the more severe level, in either order', () {
      const order = [
        TriageLevel.monitor,
        TriageLevel.unable,
        TriageLevel.urgent,
        TriageLevel.emergency,
      ];
      for (var i = 0; i < order.length; i++) {
        for (var j = 0; j < order.length; j++) {
          final expected = order[i > j ? i : j];
          expect(order[i].combine(order[j]), expected);
        }
      }
    });

    test('parse round-trips every code and rejects unknown ones', () {
      for (final level in TriageLevel.values) {
        expect(TriageLevel.parse(level.code), level);
      }
      expect(() => TriageLevel.parse('healthy'), throwsFormatException);
    });
  });

  group('refs', () {
    test('RuleRef and ModuleRef compare by value and serialise', () {
      expect(const RuleRef('a', '1.0.0'), const RuleRef('a', '1.0.0'));
      expect(const RuleRef('a', '1.0.0'), isNot(const RuleRef('a', '1.0.1')));
      expect(
        const RuleRef('a', '1.0.0').hashCode,
        const RuleRef('a', '1.0.0').hashCode,
      );
      expect(const RuleRef('a', '1.0.0').toJson(), {
        'id': 'a',
        'version': '1.0.0',
      });
      expect(const RuleRef('a', '1.0.0').toString(), 'a@1.0.0');

      expect(const ModuleRef('m', '2.0.0'), const ModuleRef('m', '2.0.0'));
      expect(
        const ModuleRef('m', '2.0.0'),
        isNot(const ModuleRef('n', '2.0.0')),
      );
      expect(
        const ModuleRef('m', '2.0.0').hashCode,
        const ModuleRef('m', '2.0.0').hashCode,
      );
      expect(const ModuleRef('m', '2.0.0').toJson(), {
        'id': 'm',
        'version': '2.0.0',
      });
      expect(const ModuleRef('m', '2.0.0').toString(), 'm@2.0.0');
    });

    test('TriageReason compares by value and prints its rule', () {
      const ref = RuleRef('rf.x.y', '0.1.0');
      const a = TriageReason(ReasonCode.redFlagTriggered, rule: ref);
      expect(a, const TriageReason(ReasonCode.redFlagTriggered, rule: ref));
      expect(a, isNot(const TriageReason(ReasonCode.missingAnswer, rule: ref)));
      expect(
        a.hashCode,
        const TriageReason(ReasonCode.redFlagTriggered, rule: ref).hashCode,
      );
      expect(a.toString(), 'redFlagTriggered(rf.x.y@0.1.0)');
      expect(
        const TriageReason(ReasonCode.engineError).toString(),
        'engineError',
      );
    });

    test('Candidate keeps its fields', () {
      const c = Candidate('rabbit.gi_stasis', Likelihood.medium);
      expect(c.conditionId, 'rabbit.gi_stasis');
      expect(c.likelihood, Likelihood.medium);
    });
  });

  group('RuleSet.fromJson', () {
    test('parses rules, params and metric', () {
      final set = RuleSet.fromJson(
        file(kind: 'anomaly', [
          rule(
            'an.rabbit.food_zero',
            type: 'absolute_zero_for_hours',
            metric: 'food_intake',
            params: {'hours': null},
          ),
          rule(
            'an.rabbit.food_drop',
            level: 'urgent',
            type: 'relative_drop_vs_baseline',
            metric: 'food_intake',
            params: {'drop_percent': 30, 'consecutive_checkins': 2},
          ),
        ]),
        mode: ContentMode.debug,
      );
      expect(set.fileId, 'test.anomaly');
      expect(set.species, 'rabbit');
      expect(set.kind, RuleKind.anomaly);
      expect(set.rules, hasLength(2));
      final first = set.rules.first;
      expect(first.ref, const RuleRef('an.rabbit.food_zero', '0.1.0'));
      expect(first.conditionType, ConditionType.absoluteZeroForHours);
      expect(first.metric, 'food_intake');
      expect(first.reviewStatus, ReviewStatus.draft);
      expect(first.hasAllParams, isFalse);
      expect(set.rules.last.hasAllParams, isTrue);
      expect(set.rules.last.level, TriageLevel.urgent);
      expect(set.rules.last.params['drop_percent'], 30);
    });

    test('debug keeps drafts; release keeps only vet_approved (S6)', () {
      final json = file([
        rule('rf.rabbit.a'),
        rule('rf.rabbit.b', status: 'vet_approved'),
        rule('rf.rabbit.c', status: 'deprecated'),
      ]);
      final debug = RuleSet.fromJson(json, mode: ContentMode.debug);
      final release = RuleSet.fromJson(json, mode: ContentMode.release);
      expect(debug.rules.map((r) => r.id), ['rf.rabbit.a', 'rf.rabbit.b']);
      expect(release.rules.map((r) => r.id), ['rf.rabbit.b']);
      expect(release.rules.single.reviewStatus, ReviewStatus.vetApproved);
    });

    test('result lists cannot be modified', () {
      final set = RuleSet.fromJson(
        file([rule('rf.rabbit.a')]),
        mode: ContentMode.debug,
      );
      expect(() => set.rules.add(set.rules.first), throwsUnsupportedError);
      expect(() => set.rules.first.params['x'] = 1, throwsUnsupportedError);
    });

    final malformed = <String, Object?>{
      'not an object': 'rabbit',
      'rules missing': {
        'file_id': 'x',
        'species': 'rabbit',
        'kind': 'red_flags',
      },
      'rules empty': file([]),
      'unknown kind': file([rule('rf.rabbit.a')], kind: 'vibes'),
      'empty file_id': {
        ...file([rule('rf.rabbit.a')]),
        'file_id': '',
      },
      'rule not an object': {
        ...file([]),
        'rules': ['rf.rabbit.a'],
      },
      'condition missing': file([
        {...rule('rf.rabbit.a'), 'condition': null},
      ]),
      'params not an object': file([
        {
          ...rule('an.rabbit.a'),
          'condition': {
            'type': 'absolute_zero_for_hours',
            'params': [1],
          },
        },
      ], kind: 'anomaly'),
      'param not a number': file([
        rule(
          'an.rabbit.a',
          type: 'absolute_zero_for_hours',
          params: {'hours': '48'},
        ),
      ], kind: 'anomaly'),
      'metric not a string': file([
        {
          ...rule('an.rabbit.a'),
          'condition': {'type': 'absolute_zero_for_hours', 'metric': 3},
        },
      ], kind: 'anomaly'),
      'unknown level': file([rule('rf.rabbit.a', level: 'fine')]),
      'unknown review status': file([rule('rf.rabbit.a', status: 'ok')]),
      'red flag with a measured condition': file([
        rule('rf.rabbit.a', type: 'absolute_zero_for_hours'),
      ]),
    };
    for (final MapEntry(:key, :value) in malformed.entries) {
      test('rejects $key', () {
        expect(
          () => RuleSet.fromJson(value, mode: ContentMode.debug),
          throwsA(isA<ContentFormatException>()),
        );
      });
    }

    test('ContentFormatException prints its message', () {
      expect(
        const ContentFormatException('bad').toString(),
        'ContentFormatException: bad',
      );
    });
  });

  group('screenRedFlags', () {
    final set = RuleSet.fromJson(
      file([rule('rf.rabbit.a'), rule('rf.rabbit.b', level: 'urgent')]),
      mode: ContentMode.debug,
    );
    const refA = RuleRef('rf.rabbit.a', '0.1.0');
    const refB = RuleRef('rf.rabbit.b', '0.1.0');

    test('all no → monitor with a re-check time and every rule logged', () {
      final r = screenRedFlags(set, {
        'rf.rabbit.a': false,
        'rf.rabbit.b': false,
      }, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.monitor);
      expect(r.followUpAt, nextCheck);
      expect(r.reasons, [const TriageReason(ReasonCode.noRedFlagTriggered)]);
      expect(r.ruleRefs, [refA, refB]);
      expect(r.candidates, isEmpty);
      expect(r.moduleRefs, isEmpty);
      expect(r.engineVersionUsed, engineVersion);
    });

    test('one yes → that rule level, with the rule as reason', () {
      final r = screenRedFlags(set, {
        'rf.rabbit.a': false,
        'rf.rabbit.b': true,
      }, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.urgent);
      expect(r.followUpAt, isNull);
      expect(r.reasons, [
        const TriageReason(ReasonCode.redFlagTriggered, rule: refB),
      ]);
      expect(r.ruleRefs, [refA, refB]);
    });

    test('several yes → most severe wins', () {
      final r = screenRedFlags(set, {
        'rf.rabbit.a': true,
        'rf.rabbit.b': true,
      }, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.emergency);
      expect(r.reasons, hasLength(2));
    });

    test('missing answer → unable, never monitor (S3)', () {
      final r = screenRedFlags(set, {
        'rf.rabbit.a': false,
      }, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.unable);
      expect(r.reasons, [
        const TriageReason(ReasonCode.missingAnswer, rule: refB),
      ]);
    });

    test('missing answer does not hide a yes', () {
      final r = screenRedFlags(set, {
        'rf.rabbit.a': true,
      }, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.emergency);
    });

    test('answers for unknown rules are ignored', () {
      final r = screenRedFlags(set, {
        'rf.rabbit.a': false,
        'rf.rabbit.b': false,
        'rf.rabbit.zzz': true,
      }, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.monitor);
    });

    test('no content → unable (W1 S1 failure path)', () {
      final r = screenRedFlags(null, {}, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.unable);
      expect(r.reasons, [const TriageReason(ReasonCode.contentUnavailable)]);
      expect(r.ruleRefs, isEmpty);
      expect(r.followUpAt, isNull);
    });

    test('release build with only drafts → unable, not monitor (S3, S6)', () {
      final releaseSet = RuleSet.fromJson(
        file([rule('rf.rabbit.a')]),
        mode: ContentMode.release,
      );
      final r = screenRedFlags(releaseSet, {
        'rf.rabbit.a': false,
      }, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.unable);
      expect(r.reasons, [const TriageReason(ReasonCode.contentUnavailable)]);
    });

    test('an anomaly set is not a red-flag checklist → unable', () {
      final anomaly = RuleSet.fromJson(
        file([
          rule('an.rabbit.a', type: 'absolute_zero_for_hours', params: {}),
        ], kind: 'anomaly'),
        mode: ContentMode.debug,
      );
      final r = screenRedFlags(anomaly, {}, nextCheckAt: nextCheck);
      expect(r.level, TriageLevel.unable);
    });

    test('result lists cannot be modified', () {
      final r = screenRedFlags(set, {
        'rf.rabbit.a': true,
        'rf.rabbit.b': false,
      }, nextCheckAt: nextCheck);
      expect(r.reasons.clear, throwsUnsupportedError);
      expect(r.ruleRefs.clear, throwsUnsupportedError);
    });
  });

  group('guardedTriage', () {
    test('turns any thrown object into unable (S3)', () {
      final error = guardedTriage(() => throw StateError('boom'));
      expect(error.level, TriageLevel.unable);
      expect(error.reasons, [const TriageReason(ReasonCode.engineError)]);

      final exception = guardedTriage(
        () => throw const ContentFormatException('bad'),
      );
      expect(exception.level, TriageLevel.unable);
    });

    test('passes a normal result through', () {
      final r = guardedTriage(
        () => screenRedFlags(null, {}, nextCheckAt: nextCheck),
      );
      expect(r.reasons, [const TriageReason(ReasonCode.contentUnavailable)]);
    });
  });

  group('screenRedFlagChecklist (follow-up interval from content)', () {
    final now = DateTime.utc(2026, 12, 10, 9);
    Map<String, Object?> withFollowUp(Object? hours, String status) => {
      ...file([rule('rf.rabbit.a', status: 'vet_approved')]),
      'follow_up': {'hours': hours, 'review_status': status},
    };

    test('an approved interval sets the re-check time', () {
      final rules = RuleSet.fromJson(
        withFollowUp(6.5, 'vet_approved'),
        mode: ContentMode.release,
      );
      expect(rules.followUpHours, 6.5);
      final r = screenRedFlagChecklist(rules, {'rf.rabbit.a': false}, now: now);
      expect(r.level, TriageLevel.monitor);
      expect(r.followUpAt, now.add(const Duration(hours: 6, minutes: 30)));
      expect(r.followUpProvisional, isFalse);
    });

    test('debug builds use the provisional interval, marked as such', () {
      for (final json in [
        withFollowUp(null, 'draft'),
        file([rule('rf.rabbit.a')]),
      ]) {
        final rules = RuleSet.fromJson(json, mode: ContentMode.debug);
        expect(rules.followUpHours, isNull);
        final r = screenRedFlagChecklist(rules, {
          'rf.rabbit.a': false,
        }, now: now);
        expect(r.level, TriageLevel.monitor);
        expect(r.followUpAt, now.add(provisionalFollowUp));
        expect(r.followUpProvisional, isTrue);
      }
    });

    test('a ticked red flag needs no re-check time', () {
      final rules = RuleSet.fromJson(
        withFollowUp(null, 'draft'),
        mode: ContentMode.debug,
      );
      final r = screenRedFlagChecklist(rules, {'rf.rabbit.a': true}, now: now);
      expect(r.level, TriageLevel.emergency);
      expect(r.followUpAt, isNull);
      expect(r.followUpProvisional, isFalse);
    });

    test('release without an approved interval → unable (S3, S6)', () {
      for (final json in [
        withFollowUp(12, 'draft'),
        withFollowUp(12, 'deprecated'),
        {
          ...file([rule('rf.rabbit.a', status: 'vet_approved')]),
        },
      ]) {
        final rules = RuleSet.fromJson(json, mode: ContentMode.release);
        expect(rules.followUpHours, isNull);
        final r = screenRedFlagChecklist(rules, {
          'rf.rabbit.a': false,
        }, now: now);
        expect(r.level, TriageLevel.unable);
        expect(r.reasons.single.code, ReasonCode.contentUnavailable);
      }
      expect(
        screenRedFlagChecklist(null, const {}, now: now).level,
        TriageLevel.unable,
      );
    });

    test('"worse" at a follow-up makes the result at least urgent (W3)', () {
      final rules = RuleSet.fromJson(
        withFollowUp(null, 'draft'),
        mode: ContentMode.debug,
      );
      final calm = screenRedFlagChecklist(
        rules,
        {'rf.rabbit.a': false},
        now: now,
        ownerReportedWorse: true,
      );
      expect(calm.level, TriageLevel.urgent);
      expect(calm.followUpAt, isNull);
      expect(calm.reasons, [const TriageReason(ReasonCode.ownerReportedWorse)]);
      expect(calm.ruleRefs, [const RuleRef('rf.rabbit.a', '0.1.0')]);

      final ticked = screenRedFlagChecklist(
        rules,
        {'rf.rabbit.a': true},
        now: now,
        ownerReportedWorse: true,
      );
      expect(ticked.level, TriageLevel.emergency);
      expect(ticked.reasons.map((r) => r.code), [
        ReasonCode.redFlagTriggered,
        ReasonCode.ownerReportedWorse,
      ]);
    });

    test('a malformed interval is a format error', () {
      for (final bad in [0, -1, 'six']) {
        expect(
          () => RuleSet.fromJson(
            withFollowUp(bad, 'vet_approved'),
            mode: ContentMode.debug,
          ),
          throwsA(isA<ContentFormatException>()),
        );
      }
    });
  });
}
