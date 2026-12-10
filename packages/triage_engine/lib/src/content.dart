import 'package:triage_engine/src/level.dart';
import 'package:triage_engine/src/refs.dart';

/// Review state of a piece of clinical content (SAFETY section 4).
enum ReviewStatus {
  /// Drafted, not yet reviewed. Debug builds and internal testing only.
  draft('draft'),

  /// Approved by the veterinary review panel.
  vetApproved('vet_approved'),

  /// Withdrawn. Never used.
  deprecated('deprecated');

  new(this.code);

  /// The code used in clinical JSON.
  final String code;
}

/// Which content a build may use.
enum ContentMode {
  /// Debug and internal builds: draft and approved content.
  debug,

  /// Release builds: approved content only (S6). This is a second line of
  /// defence; CI's release gate already refuses to package drafts.
  release,
}

/// The kind of rule file.
enum RuleKind {
  /// One-page red-flag checklist (F0.4).
  redFlags('red_flags'),

  /// Daily anomaly rules over check-ins and baselines (F0.3).
  anomaly('anomaly');

  new(this.code);

  /// The code used in clinical JSON.
  final String code;
}

/// How a rule decides whether it is triggered.
enum ConditionType {
  /// The owner answered yes to the rule's question.
  ownerAnswerYes('owner_answer_yes'),

  /// A metric was zero for a number of hours.
  absoluteZeroForHours('absolute_zero_for_hours'),

  /// A metric dropped by a share of the pet's own baseline.
  relativeDropVsBaseline('relative_drop_vs_baseline'),

  /// Weight fell by a share over a number of days.
  weightLossOverDays('weight_loss_over_days');

  new(this.code);

  /// The code used in clinical JSON.
  final String code;
}

/// Thrown when clinical content does not have the expected shape.
///
/// Callers must treat this as "content unavailable" and fall back towards
/// more care (S3), never towards less.
final class ContentFormatException implements Exception {
  /// Creates the exception with a short [message].
  const new(this.message);

  /// What was wrong.
  final String message;

  @override
  String toString() => 'ContentFormatException: $message';
}

/// One clinical rule, as loaded from `clinical/rules/*.json`.
final class ClinicalRule {
  const new _({
    required this.id,
    required this.version,
    required this.conditionType,
    required this.level,
    required this.reviewStatus,
    required this.params,
    this.metric,
    this.question = const {},
    this.rationale = const {},
    this.ownerGuidance = const {},
  });

  /// Rule ID, for example `rf.rabbit.bloat`.
  final String id;

  /// Semantic version.
  final String version;

  /// How the rule is evaluated.
  final ConditionType conditionType;

  /// Level produced when the rule is triggered.
  final TriageLevel level;

  /// Review state.
  final ReviewStatus reviewStatus;

  /// Clinical numbers. A `null` value has not been set by the review panel.
  final Map<String, num?> params;

  /// Observed metric, for rules that read check-in data.
  final String? metric;

  /// Red-flag question by language tag (`zh-TW`, `en`). Reviewed content,
  /// shown as written; may contain `{param}` placeholders.
  final Map<String, String> question;

  /// Why the rule matters, by language tag.
  final Map<String, String> rationale;

  /// What to tell the owner, by language tag. Never drug names, doses or
  /// home treatment (S2; CI's copy check enforces this).
  final Map<String, String> ownerGuidance;

  /// Reference used for logging (S7).
  RuleRef get ref => RuleRef(id, version);

  /// Whether every clinical number has been set.
  bool get hasAllParams => params.values.every((value) => value != null);
}

/// The rules of one `clinical/rules/{species}.{kind}.json` file that the
/// current build may use.
final class RuleSet {
  const new _({
    required this.fileId,
    required this.species,
    required this.kind,
    required this.rules,
    required this.mode,
    this.followUpHours,
  });

  /// Parses decoded JSON (see `clinical/schema/rule.schema.json`).
  ///
  /// Deprecated rules are always dropped. In [ContentMode.release] every
  /// rule that is not `vet_approved` is dropped too (S6).
  ///
  /// Throws [ContentFormatException] when the shape is wrong.
  factory fromJson(Object? json, {required ContentMode mode}) {
    final root = _map(json, 'rule file');
    final kind = _enumByCode(RuleKind.values, root['kind'], (k) => k.code);
    final rawRules = root['rules'];
    if (rawRules is! List<Object?> || rawRules.isEmpty) {
      throw const ContentFormatException('rules must be a non-empty list');
    }
    final rules = <ClinicalRule>[];
    for (final raw in rawRules) {
      final rule = _parseRule(raw);
      if (kind == RuleKind.redFlags &&
          rule.conditionType != ConditionType.ownerAnswerYes) {
        throw ContentFormatException(
          '${rule.id}: red-flag rules must use owner_answer_yes',
        );
      }
      if (_usable(rule.reviewStatus, mode)) rules.add(rule);
    }
    return RuleSet._(
      fileId: _string(root['file_id'], 'file_id'),
      species: _string(root['species'], 'species'),
      kind: kind,
      rules: List.unmodifiable(rules),
      mode: mode,
      followUpHours: _followUpHours(root['follow_up'], mode),
    );
  }

  /// The file's ID, for example `rabbit.red_flags`.
  final String fileId;

  /// Species code, for example `rabbit`.
  final String species;

  /// Kind of rules in this file.
  final RuleKind kind;

  /// Rules this build may use, in file order.
  final List<ClinicalRule> rules;

  /// The build mode the file was loaded for.
  final ContentMode mode;

  /// Red-flag files: hours until the owner checks again when nothing is
  /// ticked (W3). `null` while not set by the review panel, or in a
  /// release build while the entry is not `vet_approved`.
  final num? followUpHours;
}

num? _followUpHours(Object? raw, ContentMode mode) {
  if (raw == null) return null;
  final entry = _map(raw, 'follow_up');
  final status = _enumByCode(
    ReviewStatus.values,
    entry['review_status'],
    (s) => s.code,
  );
  if (!_usable(status, mode)) return null;
  final hours = entry['hours'];
  if (hours == null) return null;
  if (hours is! num || hours <= 0) {
    throw const ContentFormatException('follow_up hours must be above 0');
  }
  return hours;
}

bool _usable(ReviewStatus status, ContentMode mode) => switch (status) {
  ReviewStatus.deprecated => false,
  ReviewStatus.vetApproved => true,
  ReviewStatus.draft => mode == ContentMode.debug,
};

ClinicalRule _parseRule(Object? raw) {
  final rule = _map(raw, 'rule');
  final id = _string(rule['id'], 'rule id');
  final condition = _map(rule['condition'], '$id condition');
  final rawParams = condition['params'];
  final params = <String, num?>{};
  if (rawParams != null) {
    for (final MapEntry(:key, :value) in _map(
      rawParams,
      '$id params',
    ).entries) {
      if (value != null && value is! num) {
        throw ContentFormatException('$id: param $key must be a number');
      }
      params[key] = value as num?;
    }
  }
  final metric = condition['metric'];
  return ClinicalRule._(
    id: id,
    version: _string(rule['version'], '$id version'),
    conditionType: _enumByCode(
      ConditionType.values,
      condition['type'],
      (c) => c.code,
    ),
    level: _enumByCode(TriageLevel.values, rule['level'], (l) => l.code),
    reviewStatus: _enumByCode(
      ReviewStatus.values,
      rule['review_status'],
      (s) => s.code,
    ),
    params: Map.unmodifiable(params),
    metric: metric == null ? null : _string(metric, '$id metric'),
    question: _text(rule['question'], '$id question'),
    rationale: _text(rule['rationale'], '$id rationale'),
    ownerGuidance: _text(rule['owner_guidance'], '$id owner_guidance'),
  );
}

Map<String, String> _text(Object? value, String what) {
  if (value == null) return const {};
  return Map.unmodifiable({
    for (final MapEntry(:key, :value) in _map(value, what).entries)
      key: _string(value, '$what.$key'),
  });
}

Map<String, Object?> _map(Object? value, String what) {
  if (value is Map<String, Object?>) return value;
  throw ContentFormatException('$what must be an object');
}

String _string(Object? value, String what) {
  if (value is String && value.isNotEmpty) return value;
  throw ContentFormatException('$what must be a non-empty string');
}

T _enumByCode<T>(List<T> values, Object? code, String Function(T) codeOf) {
  for (final value in values) {
    if (codeOf(value) == code) return value;
  }
  throw ContentFormatException('unknown code $code');
}
