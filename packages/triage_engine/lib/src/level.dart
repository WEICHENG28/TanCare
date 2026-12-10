/// Care levels, ordered from least to most care needed.
///
/// The declaration order is the severity order used by [combine]
/// (docs/AI_WORKFLOWS.md section 0): `emergency > urgent > unable > monitor`.
/// Do not reorder these values.
enum TriageLevel {
  /// Observe at home. Always paired with a scheduled re-check.
  monitor('monitor'),

  /// Not enough data, or outside the validated scope. Shown with the same
  /// advice as [urgent] plus the reason.
  unable('unable'),

  /// See a vet within 24 hours.
  urgent('urgent'),

  /// Contact a clinic now. Shown as a full-screen alert (S5).
  emergency('emergency');

  new(this.code);

  /// The code used in clinical JSON and in the local database.
  final String code;

  /// Parses a code such as `emergency`.
  ///
  /// Throws [FormatException] for an unknown code.
  static TriageLevel parse(String code) {
    for (final level in values) {
      if (level.code == code) return level;
    }
    throw FormatException('Unknown triage level', code);
  }

  /// The more severe of this level and [other] (S3: results only ever move
  /// towards more care).
  TriageLevel combine(TriageLevel other) => other.index > index ? other : this;
}
