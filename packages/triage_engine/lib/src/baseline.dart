import 'package:meta/meta.dart';

/// Version of the baseline algorithm, stored with every baseline
/// (DATA_MODEL `Baseline.algorithm_version`).
const String baselineAlgorithmVersion = '0.1.0';

/// Days with data needed before a baseline is used (PRD F0.3 AC1).
const int baselineMinDays = 14;

/// How far back a baseline looks (rolling window, W4).
const int baselineWindowDays = 28;

/// A baseline whose newest data is older than this is stale: the app says
/// "not enough recent data, alerts may be inaccurate" (F0.2 AC4). This is a
/// product setting about data freshness, not a clinical threshold.
const Duration baselineStaleAfter = Duration(days: 3);

/// One recorded value of a metric.
///
/// [observedAt] is used for calendar days as given: pass local time so a
/// "day" matches the owner's day.
@immutable
final class MetricPoint {
  /// Creates a point.
  const new(this.metric, this.value, this.observedAt, {this.unit});

  /// Metric code, for example `food_intake` (DATA_MODEL `Observation.kind`).
  final String metric;

  /// The value, in [unit].
  final double value;

  /// Unit or scale, for example `g` or `scale3`. Values in different units
  /// are never compared.
  final String? unit;

  /// When it was observed.
  final DateTime observedAt;
}

/// A time range, start inclusive and end exclusive.
@immutable
final class TimeRange {
  /// Creates a range.
  const new(this.start, this.end);

  /// First instant in the range.
  final DateTime start;

  /// First instant after the range.
  final DateTime end;

  /// Whether [t] is inside.
  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);
}

/// Whether a baseline can be used yet.
enum BaselineStatus {
  /// Fewer than [baselineMinDays] days with data ("建立基準中").
  building,

  /// Enough data.
  ready,
}

/// A pet's own usual range for one metric (F0.3 AC1).
@immutable
final class Baseline {
  const new _({
    required this.metric,
    required this.unit,
    required this.status,
    required this.sampleDays,
    required this.computedAt,
    this.median,
    this.low,
    this.high,
    this.latestSampleAt,
  });

  /// Metric code.
  final String metric;

  /// Unit or scale.
  final String? unit;

  /// Whether it can be used.
  final BaselineStatus status;

  /// Calendar days with data inside the window.
  final int sampleDays;

  /// Window length in days.
  int get windowDays => baselineWindowDays;

  /// Median of the daily values. `null` while building.
  final double? median;

  /// Low end of the usual range (10th percentile). `null` while building.
  final double? low;

  /// High end of the usual range (90th percentile). `null` while building.
  final double? high;

  /// Newest data point used, if any.
  final DateTime? latestSampleAt;

  /// The `now` it was computed for.
  final DateTime computedAt;

  /// Algorithm version (S7).
  String get algorithmVersion => baselineAlgorithmVersion;

  /// Whether the newest data is older than [baselineStaleAfter] at [now].
  /// A baseline with no data at all is stale.
  bool isStale(DateTime now) {
    final latest = latestSampleAt;
    return latest == null || now.difference(latest) > baselineStaleAfter;
  }
}

/// Computes the baseline for [metric] in [unit] at [now] (W4).
///
/// - Uses points observed in the [baselineWindowDays] days up to and
///   including [now], skipping those in [excluded] (periods marked as ill).
/// - Each calendar day contributes one value: the median of that day's
///   points, so a day with many check-ins does not outweigh others.
/// - Ready once [baselineMinDays] days have data. The median and the 10th
///   and 90th percentiles (nearest rank) of the daily values give the
///   usual value and range.
///
/// The same inputs always give the same output (F0.3 AC4).
Baseline computeBaseline(
  Iterable<MetricPoint> points, {
  required String metric,
  required String? unit,
  required DateTime now,
  List<TimeRange> excluded = const [],
}) {
  final windowStart = now.subtract(const Duration(days: baselineWindowDays));
  final byDay = <DateTime, List<double>>{};
  DateTime? latest;
  for (final p in points) {
    if (p.metric != metric || p.unit != unit) continue;
    final t = p.observedAt;
    if (!t.isAfter(windowStart) || t.isAfter(now)) continue;
    if (excluded.any((r) => r.contains(t))) continue;
    byDay.putIfAbsent(DateTime(t.year, t.month, t.day), () => []).add(p.value);
    if (latest == null || t.isAfter(latest)) latest = t;
  }
  final daily = [for (final values in byDay.values) median(values)]..sort();
  if (daily.length < baselineMinDays) {
    return Baseline._(
      metric: metric,
      unit: unit,
      status: BaselineStatus.building,
      sampleDays: daily.length,
      latestSampleAt: latest,
      computedAt: now,
    );
  }
  return Baseline._(
    metric: metric,
    unit: unit,
    status: BaselineStatus.ready,
    sampleDays: daily.length,
    median: median(daily),
    low: _nearestRank(daily, 0.1),
    high: _nearestRank(daily, 0.9),
    latestSampleAt: latest,
    computedAt: now,
  );
}

/// Median of a non-empty list (mean of the two middle values when even).
@visibleForTesting
double median(List<double> values) {
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) / 2;
}

double _nearestRank(List<double> sorted, double p) {
  final rank = (p * sorted.length).ceil().clamp(1, sorted.length);
  return sorted[rank - 1];
}
