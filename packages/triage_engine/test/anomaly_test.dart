// The numbers in these rules are test fixtures, not clinical values. Real
// thresholds come only from the veterinary review panel (B3).
import 'package:test/test.dart';
import 'package:triage_engine/triage_engine.dart';

final now = DateTime(2026, 12, 31, 20);

Map<String, Object?> rule(
  String id,
  String type,
  String metric,
  Map<String, Object?> params, {
  String level = 'urgent',
  String status = 'draft',
}) => {
  'id': id,
  'version': '0.1.0',
  'condition': {'type': type, 'metric': metric, 'params': params},
  'level': level,
  'review_status': status,
  'rationale': {'zh-TW': '說明', 'en': 'Why'},
  'owner_guidance': {'zh-TW': '建議', 'en': 'Advice'},
};

RuleSet rules(
  List<Map<String, Object?>> list, {
  String kind = 'anomaly',
  ContentMode mode = ContentMode.debug,
}) => RuleSet.fromJson({
  'file_id': 'test.anomaly',
  'species': 'rabbit',
  'kind': kind,
  'rules': list,
}, mode: mode);

final Map<String, Object?> zeroFood = rule(
  'an.rabbit.food_zero',
  'absolute_zero_for_hours',
  'food_intake',
  {'hours': 12},
  level: 'emergency',
);
final Map<String, Object?> foodDrop = rule(
  'an.rabbit.food_drop',
  'relative_drop_vs_baseline',
  'food_intake',
  {'drop_percent': 50, 'consecutive_checkins': 2},
);
final Map<String, Object?> weightLoss = rule(
  'an.rabbit.weight_loss',
  'weight_loss_over_days',
  'weight_g',
  {'loss_percent': 10, 'days': 7},
);

MetricPoint food(double v, DateTime t, {String unit = 'scale3'}) =>
    MetricPoint('food_intake', v, t, unit: unit);

MetricPoint weight(double v, DateTime t) =>
    MetricPoint('weight_g', v, t, unit: 'g');

/// [days] days of normal food (2 on the 3-step scale), one per day,
/// ending yesterday.
List<MetricPoint> history(int days, {double value = 2}) => [
  for (var d = 1; d <= days; d++)
    food(value, DateTime(now.year, now.month, now.day - d, 9)),
];

AnomalyStatus statusOf(AnomalyReport r, String id) =>
    r.findings.singleWhere((f) => f.rule.id == id).status;

void main() {
  group('availability', () {
    test('no rules, wrong kind or nothing usable → unavailable', () {
      expect(
        evaluateAnomalies(null, const [], now: now).unavailable,
        AnomalyUnavailable.contentUnavailable,
      );
      final redFlags = RuleSet.fromJson({
        'file_id': 'x.red_flags',
        'species': 'rabbit',
        'kind': 'red_flags',
        'rules': [
          {
            'id': 'rf.rabbit.x',
            'version': '1.0.0',
            'condition': {'type': 'owner_answer_yes'},
            'level': 'emergency',
            'review_status': 'draft',
          },
        ],
      }, mode: ContentMode.debug);
      expect(
        evaluateAnomalies(redFlags, const [], now: now).unavailable,
        AnomalyUnavailable.contentUnavailable,
      );
      // Draft rules are dropped in release builds (S6).
      final release = rules([zeroFood], mode: ContentMode.release);
      final report = evaluateAnomalies(release, const [], now: now);
      expect(report.unavailable, AnomalyUnavailable.contentUnavailable);
      expect(report.findings, isEmpty);
      expect(report.level, isNull);
    });

    test('malformed numbers make the whole report unavailable (S3)', () {
      for (final bad in [
        rule('an.rabbit.a', 'absolute_zero_for_hours', 'food_intake', {
          'hours': -1,
        }),
        rule('an.rabbit.b', 'relative_drop_vs_baseline', 'food_intake', {
          'drop_percent': 50,
          'consecutive_checkins': 1.5,
        }),
        rule('an.rabbit.c', 'relative_drop_vs_baseline', 'food_intake', {
          'drop_percent': 50,
          'consecutive_checkins': 0,
        }),
        {
          ...zeroFood,
          'condition': {
            'type': 'absolute_zero_for_hours',
            'params': {'hours': 1},
          },
        },
      ]) {
        final report = evaluateAnomalies(rules([zeroFood, bad]), [
          food(0, now),
        ], now: now);
        expect(report.unavailable, AnomalyUnavailable.engineError);
        expect(report.findings, isEmpty);
      }
    });

    test('an owner_answer_yes rule in an anomaly file is an error', () {
      final report = evaluateAnomalies(
        rules([
          {
            'id': 'an.rabbit.q',
            'version': '1.0.0',
            'condition': {
              'type': 'owner_answer_yes',
              'metric': 'food_intake',
              'params': <String, Object?>{},
            },
            'level': 'urgent',
            'review_status': 'draft',
          },
        ]),
        [food(0, now)],
        now: now,
      );
      expect(report.unavailable, AnomalyUnavailable.engineError);
    });

    test('a rule with numbers still null is pending, never evaluated', () {
      final pending = rule(
        'an.rabbit.food_zero',
        'absolute_zero_for_hours',
        'food_intake',
        {'hours': null},
        level: 'emergency',
      );
      final report = evaluateAnomalies(rules([pending]), [
        food(0, now),
      ], now: now);
      expect(report.unavailable, isNull);
      expect(
        statusOf(report, 'an.rabbit.food_zero'),
        AnomalyStatus.paramsPending,
      );
      expect(report.triggered, isEmpty);
      expect(report.ruleRefs, [const RuleRef('an.rabbit.food_zero', '0.1.0')]);
      expect(report.engineVersionUsed, engineVersion);
    });

    test('rule text is loaded for the app', () {
      final r = rules([zeroFood]).rules.single;
      expect(r.rationale, {'zh-TW': '說明', 'en': 'Why'});
      expect(r.ownerGuidance['en'], 'Advice');
      expect(r.question, isEmpty);
    });
  });

  group('absolute_zero_for_hours', () {
    test('only zeros in the window triggers, with the rule level', () {
      final report = evaluateAnomalies(rules([zeroFood]), [
        food(2, now.subtract(const Duration(hours: 13))),
        food(0, now.subtract(const Duration(hours: 1))),
      ], now: now);
      final f = report.findings.single;
      expect(f.status, AnomalyStatus.triggered);
      expect(f.level, TriageLevel.emergency);
      expect(report.level, TriageLevel.emergency);
    });

    test('any non-zero value in the window does not trigger', () {
      final report = evaluateAnomalies(rules([zeroFood]), [
        food(1, now.subtract(const Duration(hours: 11))),
        food(0, now),
      ], now: now);
      expect(report.findings.single.status, AnomalyStatus.notTriggered);
      expect(report.findings.single.level, isNull);
      expect(report.level, isNull);
    });

    test('no data in the window, or only future data → noData', () {
      for (final points in [
        <MetricPoint>[],
        [food(0, now.subtract(const Duration(hours: 13)))],
        [food(0, now.add(const Duration(minutes: 1)))],
        [weight(0, now)],
      ]) {
        final report = evaluateAnomalies(rules([zeroFood]), points, now: now);
        expect(report.findings.single.status, AnomalyStatus.noData);
      }
    });
  });

  group('relative_drop_vs_baseline', () {
    test('baseline still building → baselineNotReady', () {
      final report = evaluateAnomalies(rules([foodDrop]), [
        ...history(13),
        food(0, now.subtract(const Duration(hours: 2))),
        food(0, now),
      ], now: now);
      expect(report.findings.single.status, AnomalyStatus.baselineNotReady);
    });

    test('the newest values all at or below the limit trigger', () {
      // Baseline median 2, drop 50% → limit 1.
      final report = evaluateAnomalies(rules([foodDrop]), [
        ...history(14),
        food(1, now.subtract(const Duration(hours: 2))),
        food(0, now),
      ], now: now);
      expect(report.findings.single.status, AnomalyStatus.triggered);
      expect(report.level, TriageLevel.urgent);
    });

    test('one value above the limit does not trigger', () {
      final report = evaluateAnomalies(rules([foodDrop]), [
        ...history(14),
        food(2, now.subtract(const Duration(hours: 2))),
        food(0, now),
      ], now: now);
      expect(report.findings.single.status, AnomalyStatus.notTriggered);
    });

    test('the drop itself is left out of the baseline', () {
      // 16 days of 2, then 3 days of 1: the baseline before the newest two
      // values must not include them.
      final report = evaluateAnomalies(rules([foodDrop]), [
        ...history(16),
        food(1, now.subtract(const Duration(hours: 2))),
        food(1, now),
      ], now: now);
      expect(report.findings.single.status, AnomalyStatus.triggered);
    });

    test('only values in the newest unit are compared', () {
      final report = evaluateAnomalies(rules([foodDrop]), [
        ...history(14),
        food(10, now.subtract(const Duration(hours: 2)), unit: 'g'),
        food(5, now, unit: 'g'),
      ], now: now);
      // Two gram values but no gram baseline.
      expect(report.findings.single.status, AnomalyStatus.baselineNotReady);
    });

    test('too few values, no values or a zero median', () {
      expect(
        evaluateAnomalies(rules([foodDrop]), [
          food(0, now),
        ], now: now).findings.single.status,
        AnomalyStatus.noData,
      );
      expect(
        evaluateAnomalies(
          rules([foodDrop]),
          const [],
          now: now,
        ).findings.single.status,
        AnomalyStatus.noData,
      );
      expect(
        evaluateAnomalies(rules([foodDrop]), [
          ...history(14, value: 0),
          food(0, now.subtract(const Duration(hours: 2))),
          food(0, now),
        ], now: now).findings.single.status,
        AnomalyStatus.notTriggered,
      );
    });

    test('ill periods are left out of the baseline', () {
      final points = [
        ...history(14),
        food(1, now.subtract(const Duration(hours: 2))),
        food(1, now),
      ];
      final ill = TimeRange(DateTime(2026, 11, 30), DateTime(2026, 12, 31));
      final report = evaluateAnomalies(
        rules([foodDrop]),
        points,
        now: now,
        excluded: [ill],
      );
      expect(report.findings.single.status, AnomalyStatus.baselineNotReady);
    });
  });

  group('weight_loss_over_days', () {
    test('loss from the highest recent weight at the limit triggers', () {
      final report = evaluateAnomalies(rules([weightLoss]), [
        weight(1500, now.subtract(const Duration(days: 8))),
        weight(2000, now.subtract(const Duration(days: 6))),
        weight(1900, now.subtract(const Duration(days: 3))),
        weight(1800, now),
      ], now: now);
      expect(report.findings.single.status, AnomalyStatus.triggered);
    });

    test('a smaller loss, or a gain, does not trigger', () {
      for (final latest in [1801.0, 2100.0]) {
        final report = evaluateAnomalies(rules([weightLoss]), [
          weight(2000, now.subtract(const Duration(days: 6))),
          weight(latest, now),
        ], now: now);
        expect(report.findings.single.status, AnomalyStatus.notTriggered);
      }
    });

    test('no earlier weight in the window, or none at all → noData', () {
      for (final points in [
        <MetricPoint>[],
        [weight(1800, now)],
        [weight(2000, now.subtract(const Duration(days: 8))), weight(1, now)],
      ]) {
        final report = evaluateAnomalies(rules([weightLoss]), points, now: now);
        expect(report.findings.single.status, AnomalyStatus.noData);
      }
    });

    test('a zero reference weight never triggers', () {
      final report = evaluateAnomalies(rules([weightLoss]), [
        weight(0, now.subtract(const Duration(days: 1))),
        weight(0, now),
      ], now: now);
      expect(report.findings.single.status, AnomalyStatus.notTriggered);
    });
  });

  test('several rules: the most severe triggered level wins', () {
    final report = evaluateAnomalies(rules([foodDrop, zeroFood, weightLoss]), [
      ...history(14),
      food(0, now.subtract(const Duration(hours: 2))),
      food(0, now),
      weight(2000, now.subtract(const Duration(days: 2))),
      weight(1000, now),
    ], now: now);
    expect(report.triggered.map((f) => f.rule.id), [
      'an.rabbit.food_drop',
      'an.rabbit.food_zero',
      'an.rabbit.weight_loss',
    ]);
    expect(report.level, TriageLevel.emergency);
  });

  test('same input, same output (F0.3 AC4)', () {
    final points = [...history(15), food(0, now)];
    final a = evaluateAnomalies(rules([zeroFood, foodDrop]), points, now: now);
    final b = evaluateAnomalies(
      rules([zeroFood, foodDrop]),
      points.reversed.toList(),
      now: now,
    );
    expect(
      [for (final f in a.findings) f.status],
      [for (final f in b.findings) f.status],
    );
  });
}
