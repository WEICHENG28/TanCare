import 'package:test/test.dart';
import 'package:triage_engine/src/baseline.dart' show median;
import 'package:triage_engine/triage_engine.dart';

final now = DateTime(2026, 12, 31, 20);

/// One point per day for [days] days ending the day of [now], values from
/// [valueOf] (day 0 is today).
List<MetricPoint> daily(
  int days,
  double Function(int day) valueOf, {
  String metric = 'food_intake',
  String? unit = 'g',
}) => [
  for (var d = 0; d < days; d++)
    MetricPoint(
      metric,
      valueOf(d),
      DateTime(now.year, now.month, now.day - d, 9),
      unit: unit,
    ),
];

Baseline base(
  List<MetricPoint> points, {
  String metric = 'food_intake',
  String? unit = 'g',
  List<TimeRange> excluded = const [],
}) => computeBaseline(
  points,
  metric: metric,
  unit: unit,
  now: now,
  excluded: excluded,
);

void main() {
  test('median handles odd and even lengths without sorting the input', () {
    final input = <double>[3, 1, 2];
    expect(median(input), 2);
    expect(input, [3, 1, 2]);
    expect(median([4, 1, 3, 2]), 2.5);
  });

  test('fewer than 14 days with data is still building', () {
    final b = base(daily(13, (d) => 100));
    expect(b.status, BaselineStatus.building);
    expect(b.sampleDays, 13);
    expect(b.median, isNull);
    expect(b.low, isNull);
    expect(b.high, isNull);
    expect(b.latestSampleAt, DateTime(2026, 12, 31, 9));
    expect(b.computedAt, now);
    expect(b.windowDays, baselineWindowDays);
    expect(b.algorithmVersion, baselineAlgorithmVersion);
  });

  test('14 days gives median and 10th/90th percentile range', () {
    // Values 1..20 over 20 days.
    final b = base(daily(20, (d) => d + 1.0));
    expect(b.status, BaselineStatus.ready);
    expect(b.sampleDays, 20);
    expect(b.median, 10.5);
    expect(b.low, 2); // rank ceil(0.1 * 20) = 2
    expect(b.high, 18); // rank ceil(0.9 * 20) = 18
    expect(b.metric, 'food_intake');
    expect(b.unit, 'g');
  });

  test('several points on one day count as one day (their median)', () {
    final points = [
      ...daily(14, (d) => 10),
      MetricPoint('food_intake', 40, DateTime(2026, 12, 31, 18), unit: 'g'),
      MetricPoint('food_intake', 70, DateTime(2026, 12, 31, 19), unit: 'g'),
    ];
    final b = base(points);
    expect(b.sampleDays, 14);
    // Today's value is median(10, 40, 70) = 40; the other 13 days are 10.
    expect(b.median, 10);
    // 13 of 14 days are 10, so even the 90th percentile is 10.
    expect(b.high, 10);
    expect(b.latestSampleAt, DateTime(2026, 12, 31, 19));
  });

  test('other metrics, other units, the future and old data are ignored', () {
    final points = [
      ...daily(13, (d) => 10),
      ...daily(20, (d) => 99, metric: 'water'),
      ...daily(20, (d) => 2, unit: 'scale3'),
      MetricPoint('food_intake', 10, now.add(const Duration(hours: 1))),
      MetricPoint(
        'food_intake',
        10,
        now.subtract(const Duration(days: baselineWindowDays)),
        unit: 'g',
      ),
    ];
    expect(base(points).sampleDays, 13);
  });

  test('excluded periods (marked ill) are left out', () {
    final points = daily(20, (d) => d < 5 ? 1 : 10);
    final ill = TimeRange(DateTime(2026, 12, 27), DateTime(2027));
    expect(ill.contains(DateTime(2026, 12, 27)), isTrue);
    expect(ill.contains(DateTime(2027)), isFalse);
    final b = base(points, excluded: [ill]);
    expect(b.sampleDays, 15);
    expect(b.median, 10);
  });

  test('same input, same output (F0.3 AC4)', () {
    final points = daily(18, (d) => (d * 7 % 5).toDouble());
    final a = base(points);
    final b = base(points.reversed.toList());
    expect(
      [a.median, a.low, a.high, a.sampleDays],
      [b.median, b.low, b.high, b.sampleDays],
    );
  });

  test('stale when the newest data is older than baselineStaleAfter', () {
    final b = base(daily(14, (d) => 10));
    final newest = b.latestSampleAt!;
    expect(b.isStale(newest.add(baselineStaleAfter)), isFalse);
    expect(
      b.isStale(newest.add(baselineStaleAfter + const Duration(minutes: 1))),
      isTrue,
    );
    expect(base(const []).isStale(now), isTrue);
  });
}
