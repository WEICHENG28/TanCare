import 'package:triage_engine/src/content.dart';

/// Life stage of a pet (F0.1 AC3).
enum LifeStage {
  /// Young animal.
  juvenile,

  /// Adult.
  adult,

  /// Senior.
  senior,

  /// Cannot be told: no age, no matching table entry, or the thresholds
  /// have not been set by the review panel.
  unknown,
}

/// The pet facts a life-stage lookup needs.
final class LifeStageQuery {
  /// Creates a query.
  const new({
    required this.species,
    required this.ageInDays,
    this.subspecies,
    this.sizeClass,
  });

  /// Species code, for example `rabbit`.
  final String species;

  /// Age in days, or `null` when the birth date is unknown.
  final int? ageInDays;

  /// Subspecies or breed code, for example `syrian`.
  final String? subspecies;

  /// Size class code (`small`, `medium`, `large`).
  final String? sizeClass;
}

/// The result of a lookup.
final class LifeStageResult {
  /// Creates a result.
  const new(this.stage, {required this.fromDraft});

  /// The life stage.
  final LifeStage stage;

  /// Whether the matching table is still a draft (shown as "pending
  /// veterinary review" in debug builds).
  final bool fromDraft;
}

/// Hamster subspecies codes that belong to the table's `dwarf` group:
/// the three *Phodopus* species. Chinese hamsters are not *Phodopus* and so
/// get no match (unknown) until the review panel adds an entry for them.
const Set<String> _phodopus = {'campbell', 'winter_white', 'roborovski'};

final class _Entry {
  const new({
    required this.species,
    required this.subspecies,
    required this.sizeClass,
    required this.adultFromMonths,
    required this.seniorFromYears,
  });

  final String species;
  final String? subspecies;
  final String? sizeClass;
  final num? adultFromMonths;
  final num? seniorFromYears;

  bool matches(LifeStageQuery q) {
    if (q.species != species) return false;
    if (sizeClass != null && sizeClass != q.sizeClass) return false;
    if (subspecies == null) return true;
    if (subspecies == q.subspecies) return true;
    return subspecies == 'dwarf' && _phodopus.contains(q.subspecies);
  }
}

/// The life-stage table from `clinical/species/life_stages.json`.
final class LifeStageTable {
  const new _(this._entries, {required this.fromDraft});

  /// Parses decoded JSON (see `clinical/schema/life_stages.schema.json`).
  ///
  /// In [ContentMode.release] a table that is not `vet_approved` is treated
  /// as empty (S6), so every lookup returns [LifeStage.unknown].
  ///
  /// Throws [ContentFormatException] when the shape is wrong.
  factory fromJson(Object? json, {required ContentMode mode}) {
    if (json is! Map<String, Object?>) {
      throw const ContentFormatException('life-stage table must be an object');
    }
    final status = json['review_status'];
    final usable =
        status == ReviewStatus.vetApproved.code ||
        (status == ReviewStatus.draft.code && mode == ContentMode.debug);
    final rawEntries = json['entries'];
    if (rawEntries is! List<Object?>) {
      throw const ContentFormatException('entries must be a list');
    }
    final entries = <_Entry>[];
    for (final raw in rawEntries) {
      if (raw is! Map<String, Object?>) {
        throw const ContentFormatException('entry must be an object');
      }
      final group = raw['group'];
      final species = raw['species'];
      if (species is! String || group is! Map<String, Object?>) {
        throw const ContentFormatException('entry needs species and group');
      }
      entries.add(
        _Entry(
          species: species,
          subspecies: _optionalString(group['subspecies']),
          sizeClass: _optionalString(group['size_class']),
          adultFromMonths: _optionalNum(raw['adult_from_months']),
          seniorFromYears: _optionalNum(raw['senior_from_years']),
        ),
      );
    }
    return LifeStageTable._(
      usable ? List.unmodifiable(entries) : const [],
      fromDraft: status == ReviewStatus.draft.code,
    );
  }

  final List<_Entry> _entries;

  /// Whether the table is still a draft.
  final bool fromDraft;

  /// Looks up the life stage for [query].
  ///
  /// Returns [LifeStage.unknown] when the age is unknown or negative, no
  /// entry matches, or a threshold needed for the decision is not set.
  LifeStageResult lookup(LifeStageQuery query) {
    LifeStageResult result(LifeStage stage) =>
        LifeStageResult(stage, fromDraft: fromDraft);

    final days = query.ageInDays;
    if (days == null || days < 0) return result(LifeStage.unknown);
    final entry = _entries.where((e) => e.matches(query)).firstOrNull;
    if (entry == null) return result(LifeStage.unknown);

    final adultFrom = entry.adultFromMonths;
    if (adultFrom == null) return result(LifeStage.unknown);
    if (days / _daysPerMonth < adultFrom) return result(LifeStage.juvenile);

    final seniorFrom = entry.seniorFromYears;
    if (seniorFrom == null) return result(LifeStage.unknown);
    if (days / _daysPerYear >= seniorFrom) return result(LifeStage.senior);
    return result(LifeStage.adult);
  }
}

const double _daysPerYear = 365.25;
const double _daysPerMonth = _daysPerYear / 12;

String? _optionalString(Object? value) {
  if (value == null || value is String) return value as String?;
  throw const ContentFormatException('expected a string');
}

num? _optionalNum(Object? value) {
  if (value == null || value is num) return value as num?;
  throw const ContentFormatException('expected a number');
}
