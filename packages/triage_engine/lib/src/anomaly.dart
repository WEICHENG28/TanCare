import 'package:meta/meta.dart';
import 'package:triage_engine/src/baseline.dart';
import 'package:triage_engine/src/content.dart';
import 'package:triage_engine/src/engine.dart' show engineVersion;
import 'package:triage_engine/src/level.dart';
import 'package:triage_engine/src/refs.dart';

/// What happened to one anomaly rule.
enum AnomalyStatus {
  /// The rule's condition holds.
  triggered,

  /// Evaluated; the condition does not hold.
  notTriggered,

  /// The review panel has not set the rule's numbers yet, so it cannot be
  /// evaluated. The app must say so rather than imply "no problem".
  paramsPending,

  /// A relative rule, but the pet's baseline is still building. Only
  /// absolute rules apply then (W4).
  baselineNotReady,

  /// No recorded data for the rule's metric in the time it looks at.
  noData,
}

/// The outcome for one rule.
@immutable
final class AnomalyFinding {
  const new _(this.rule, this.status, this.level);

  /// The rule (S7).
  final RuleRef rule;

  /// What happened.
  final AnomalyStatus status;

  /// The rule's level, only when [status] is [AnomalyStatus.triggered].
  final TriageLevel? level;
}

/// Why anomaly detection could not run at all.
enum AnomalyUnavailable {
  /// No usable rules (missing, malformed, wrong kind, or none approved in
  /// a release build).
  contentUnavailable,

  /// An unexpected error inside the engine.
  engineError,
}

/// The outcome of daily anomaly detection (W4, F0.3).
///
/// Built only by [evaluateAnomalies] (S1).
final class AnomalyReport {
  new _(List<AnomalyFinding> findings, {this.unavailable})
    : findings = List.unmodifiable(findings);

  /// One finding per usable rule, in file order.
  final List<AnomalyFinding> findings;

  /// Set when detection could not run. The app must then tell the owner
  /// that automatic alerts are off and point to the red-flag check (S3).
  final AnomalyUnavailable? unavailable;

  /// Findings whose rule triggered.
  List<AnomalyFinding> get triggered => [
    for (final f in findings)
      if (f.status == AnomalyStatus.triggered) f,
  ];

  /// Most severe level among triggered rules, or `null` when none.
  TriageLevel? get level {
    TriageLevel? result;
    for (final f in triggered) {
      result = result == null ? f.level : result.combine(f.level!);
    }
    return result;
  }

  /// Every rule consulted (S7).
  List<RuleRef> get ruleRefs => [for (final f in findings) f.rule];

  /// Engine version (S7).
  String get engineVersionUsed => engineVersion;
}

/// Applies the anomaly [rules] to a pet's recorded [points] at [now] (W4).
///
/// Conditions (the numbers come from the rule's reviewed `params`):
/// - `absolute_zero_for_hours`: every value of the metric recorded in the
///   last `hours` hours is 0, and there is at least one.
/// - `relative_drop_vs_baseline`: the newest `consecutive_checkins` values
///   (in the newest value's unit) are each at or below
///   `median × (1 − drop_percent / 100)`. The baseline comes from data
///   before those values, so the drop does not hide itself. Needs a ready
///   baseline with a median above 0.
/// - `weight_loss_over_days`: the newest weight is at least `loss_percent`
///   below the highest weight recorded in the `days` days before it.
///
/// A rule with any number still `null` is reported as
/// [AnomalyStatus.paramsPending] and never evaluated. Any error makes the
/// whole report unavailable rather than quietly reassuring (S3).
AnomalyReport evaluateAnomalies(
  RuleSet? rules,
  List<MetricPoint> points, {
  required DateTime now,
  List<TimeRange> excluded = const [],
}) {
  if (rules == null || rules.kind != RuleKind.anomaly || rules.rules.isEmpty) {
    return AnomalyReport._(
      const [],
      unavailable: AnomalyUnavailable.contentUnavailable,
    );
  }
  try {
    return AnomalyReport._([
      for (final rule in rules.rules) _evaluate(rule, points, now, excluded),
    ]);
  } on Object {
    return AnomalyReport._(
      const [],
      unavailable: AnomalyUnavailable.engineError,
    );
  }
}

AnomalyFinding _evaluate(
  ClinicalRule rule,
  List<MetricPoint> all,
  DateTime now,
  List<TimeRange> excluded,
) {
  AnomalyFinding finding(AnomalyStatus status) => AnomalyFinding._(
    rule.ref,
    status,
    status == AnomalyStatus.triggered ? rule.level : null,
  );
  if (!rule.hasAllParams) return finding(AnomalyStatus.paramsPending);
  final metric = rule.metric;
  if (metric == null) {
    throw ContentFormatException('${rule.id}: metric is required');
  }
  final points = [
    for (final p in all)
      if (p.metric == metric && !p.observedAt.isAfter(now)) p,
  ]..sort((a, b) => a.observedAt.compareTo(b.observedAt));
  final status = switch (rule.conditionType) {
    ConditionType.absoluteZeroForHours => _zeroForHours(rule, points, now),
    ConditionType.relativeDropVsBaseline => _relativeDrop(
      rule,
      points,
      excluded,
    ),
    ConditionType.weightLossOverDays => _weightLoss(rule, points),
    ConditionType.ownerAnswerYes => throw ContentFormatException(
      '${rule.id}: owner_answer_yes is not an anomaly condition',
    ),
  };
  return finding(status);
}

num _param(ClinicalRule rule, String name) {
  final value = rule.params[name];
  if (value == null || value < 0) {
    throw ContentFormatException('${rule.id}: $name must be a number >= 0');
  }
  return value;
}

AnomalyStatus _zeroForHours(
  ClinicalRule rule,
  List<MetricPoint> points,
  DateTime now,
) {
  final hours = _param(rule, 'hours');
  final since = now.subtract(Duration(minutes: (hours * 60).round()));
  final recent = [
    for (final p in points)
      if (!p.observedAt.isBefore(since)) p,
  ];
  if (recent.isEmpty) return AnomalyStatus.noData;
  return recent.every((p) => p.value == 0)
      ? AnomalyStatus.triggered
      : AnomalyStatus.notTriggered;
}

AnomalyStatus _relativeDrop(
  ClinicalRule rule,
  List<MetricPoint> points,
  List<TimeRange> excluded,
) {
  final dropPercent = _param(rule, 'drop_percent');
  final count = _param(rule, 'consecutive_checkins');
  if (count < 1 || count != count.roundToDouble()) {
    throw ContentFormatException(
      '${rule.id}: consecutive_checkins must be a whole number >= 1',
    );
  }
  if (points.isEmpty) return AnomalyStatus.noData;
  final unit = points.last.unit;
  final sameUnit = [
    for (final p in points)
      if (p.unit == unit) p,
  ];
  if (sameUnit.length < count) return AnomalyStatus.noData;
  final newest = sameUnit.sublist(sameUnit.length - count.toInt());
  final before = newest.first.observedAt.subtract(
    const Duration(microseconds: 1),
  );
  final baseline = computeBaseline(
    sameUnit,
    metric: rule.metric!,
    unit: unit,
    now: before,
    excluded: excluded,
  );
  final median = baseline.median;
  if (baseline.status != BaselineStatus.ready || median == null) {
    return AnomalyStatus.baselineNotReady;
  }
  if (median <= 0) return AnomalyStatus.notTriggered;
  final limit = median * (1 - dropPercent / 100);
  return newest.every((p) => p.value <= limit)
      ? AnomalyStatus.triggered
      : AnomalyStatus.notTriggered;
}

AnomalyStatus _weightLoss(ClinicalRule rule, List<MetricPoint> points) {
  final lossPercent = _param(rule, 'loss_percent');
  final days = _param(rule, 'days');
  if (points.isEmpty) return AnomalyStatus.noData;
  final latest = points.last;
  final since = latest.observedAt.subtract(
    Duration(minutes: (days * 24 * 60).round()),
  );
  final earlier = [
    for (final p in points)
      if (p.unit == latest.unit &&
          !p.observedAt.isBefore(since) &&
          p.observedAt.isBefore(latest.observedAt))
        p.value,
  ];
  if (earlier.isEmpty) return AnomalyStatus.noData;
  final reference = earlier.reduce((a, b) => a > b ? a : b);
  if (reference <= 0) return AnomalyStatus.notTriggered;
  final loss = (reference - latest.value) / reference * 100;
  return loss >= lossPercent
      ? AnomalyStatus.triggered
      : AnomalyStatus.notTriggered;
}
