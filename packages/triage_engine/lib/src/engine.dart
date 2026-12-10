import 'package:meta/meta.dart';
import 'package:triage_engine/src/content.dart';
import 'package:triage_engine/src/level.dart';
import 'package:triage_engine/src/refs.dart';

/// Version of the engine's decision logic, logged with every result (S7).
const String engineVersion = '0.1.0';

/// Why a result has its level. The app maps each code to an ARB string;
/// the engine itself holds no user-facing text.
enum ReasonCode {
  /// A red-flag rule was answered yes. [TriageReason.rule] names it.
  redFlagTriggered,

  /// Every red-flag rule was answered no.
  noRedFlagTriggered,

  /// No usable clinical content for this step (missing, malformed, or no
  /// approved rules in a release build).
  contentUnavailable,

  /// A rule had no answer. [TriageReason.rule] names it.
  missingAnswer,

  /// An unexpected error inside the engine.
  engineError,

  /// At a follow-up the owner said the pet got worse (W3): at least
  /// `urgent`.
  ownerReportedWorse,
}

/// One reason behind a result.
@immutable
final class TriageReason {
  /// Creates a reason with an optional [rule].
  const new(this.code, {this.rule});

  /// What happened.
  final ReasonCode code;

  /// The rule involved, if any.
  final RuleRef? rule;

  @override
  bool operator ==(Object other) =>
      other is TriageReason && other.code == code && other.rule == rule;

  @override
  int get hashCode => Object.hash(code, rule);

  @override
  String toString() => rule == null ? code.name : '${code.name}($rule)';
}

/// How well a possible condition fits. Never a single confirmed answer.
enum Likelihood {
  /// Less consistent with the inputs.
  low,

  /// Somewhat consistent.
  medium,

  /// More consistent.
  high,
}

/// A possible condition with its likelihood band (Phase 1 modules).
final class Candidate {
  /// Creates a candidate.
  const new(this.conditionId, this.likelihood);

  /// Condition ID from clinical content.
  final String conditionId;

  /// How well it fits.
  final Likelihood likelihood;
}

/// The outcome of one triage step.
///
/// The constructor is private to this library: only the engine's own
/// functions can produce a result (S1). LLM output and UI code can read a
/// result but never build or change one.
final class TriageResult {
  new _({
    required this.level,
    required List<TriageReason> reasons,
    required List<RuleRef> ruleRefs,
    this.followUpAt,
    this.followUpProvisional = false,
  }) : reasons = List.unmodifiable(reasons),
       ruleRefs = List.unmodifiable(ruleRefs);

  new _unable(ReasonCode code)
    : this._(
        level: TriageLevel.unable,
        reasons: [TriageReason(code)],
        ruleRefs: const [],
      );

  /// Care level.
  final TriageLevel level;

  /// Possible conditions. Empty until validated modules exist (S4).
  final List<Candidate> candidates = const [];

  /// Why the level was chosen.
  final List<TriageReason> reasons;

  /// Every rule consulted, triggered or not (S7).
  final List<RuleRef> ruleRefs;

  /// Every module consulted (S7). Empty until modules exist.
  final List<ModuleRef> moduleRefs = const [];

  /// When to re-check. Every function that returns [TriageLevel.monitor]
  /// sets it (DATA_MODEL: `follow_up_at` is required for monitor); tests
  /// assert this for each one.
  final DateTime? followUpAt;

  /// Whether [followUpAt] uses [provisionalFollowUp] because the review
  /// panel has not set the interval yet. Only possible in debug builds;
  /// the app must label the time as provisional.
  final bool followUpProvisional;

  /// Engine version that produced this result (S7).
  String get engineVersionUsed => engineVersion;
}

/// Runs [step] and turns any exception or error into an `unable` result,
/// so a failure can never make the result less cautious (S3).
TriageResult guardedTriage(TriageResult Function() step) {
  try {
    return step();
  } on Object {
    return TriageResult._unable(ReasonCode.engineError);
  }
}

/// Evaluates a red-flag checklist (W1 step S1, F0.4).
///
/// [answers] maps rule IDs to the owner's yes/no. The UI must pass `false`
/// for every unticked item; a rule with no entry counts as missing.
///
/// - [rules] is `null`, is not a red-flag set, or has no usable rules →
///   `unable` with [ReasonCode.contentUnavailable].
/// - Any rule answered yes → that rule's level (combined, most severe wins).
/// - Any rule missing an answer → at least `unable`.
/// - Every rule answered no → `monitor`, re-check at [nextCheckAt].
TriageResult screenRedFlags(
  RuleSet? rules,
  Map<String, bool> answers, {
  required DateTime nextCheckAt,
}) => guardedTriage(() => _screen(rules, answers, nextCheckAt, false));

/// Re-check interval used while the review panel has not set
/// `follow_up.hours`, in debug builds only. It matches the daily check-in
/// rhythm; it is not a clinical value, and results using it are marked
/// [TriageResult.followUpProvisional].
const Duration provisionalFollowUp = Duration(hours: 24);

/// [screenRedFlags] with the re-check time taken from the rule file's
/// reviewed `follow_up.hours`, counted from [now] (F0.4 AC3, W3).
///
/// When the interval is not set: debug builds use [provisionalFollowUp]
/// and mark the result; release builds return `unable` with
/// [ReasonCode.contentUnavailable], because a `monitor` result must always
/// carry a reviewed re-check time.
///
/// [ownerReportedWorse]: the screening follows a follow-up where the owner
/// said the pet got worse. The result is then at least `urgent` (W3).
TriageResult screenRedFlagChecklist(
  RuleSet? rules,
  Map<String, bool> answers, {
  required DateTime now,
  bool ownerReportedWorse = false,
}) => guardedTriage(() {
  final result = _checklist(rules, answers, now);
  if (!ownerReportedWorse) return result;
  return TriageResult._(
    level: result.level.combine(TriageLevel.urgent),
    reasons: [
      for (final r in result.reasons)
        if (r.code != ReasonCode.noRedFlagTriggered) r,
      const TriageReason(ReasonCode.ownerReportedWorse),
    ],
    ruleRefs: result.ruleRefs,
  );
});

TriageResult _checklist(
  RuleSet? rules,
  Map<String, bool> answers,
  DateTime now,
) {
  final hours = rules?.followUpHours;
  if (hours != null) {
    final next = now.add(Duration(minutes: (hours * 60).round()));
    return _screen(rules, answers, next, false);
  }
  if (rules == null || rules.mode == ContentMode.release) {
    return TriageResult._unable(ReasonCode.contentUnavailable);
  }
  return _screen(rules, answers, now.add(provisionalFollowUp), true);
}

TriageResult _screen(
  RuleSet? rules,
  Map<String, bool> answers,
  DateTime nextCheckAt,
  bool provisional,
) {
  if (rules == null || rules.kind != RuleKind.redFlags || rules.rules.isEmpty) {
    return TriageResult._unable(ReasonCode.contentUnavailable);
  }
  var level = TriageLevel.monitor;
  final reasons = <TriageReason>[];
  for (final rule in rules.rules) {
    switch (answers[rule.id]) {
      case true:
        level = level.combine(rule.level);
        reasons.add(TriageReason(ReasonCode.redFlagTriggered, rule: rule.ref));
      case false:
        break;
      case null:
        level = level.combine(TriageLevel.unable);
        reasons.add(TriageReason(ReasonCode.missingAnswer, rule: rule.ref));
    }
  }
  final refs = [for (final rule in rules.rules) rule.ref];
  if (level == TriageLevel.monitor) {
    return TriageResult._(
      level: level,
      reasons: const [TriageReason(ReasonCode.noRedFlagTriggered)],
      ruleRefs: refs,
      followUpAt: nextCheckAt,
      followUpProvisional: provisional,
    );
  }
  return TriageResult._(level: level, reasons: reasons, ruleRefs: refs);
}
