/// What each species records in a check-in (F0.2 AC1, planning section 6).
///
/// These are recording choices, not clinical thresholds. Values use small
/// fixed scales so the owner taps instead of typing.
library;

import 'package:tancare/data/pet_fields.dart';

/// Observation kinds (DATA_MODEL `Observation.kind`).
abstract final class ObservationKind {
  static const food = 'food_intake';
  static const fecesCount = 'feces_count';
  static const fecesForm = 'feces_form';
  static const activity = 'activity';
  static const weight = 'weight_g';
}

/// Units (DATA_MODEL `Observation.unit`).
abstract final class ObservationUnit {
  /// 0 none, 1 less than usual, 2 usual.
  static const scale3 = 'scale3';

  /// 1 yes, 0 no.
  static const yesNo = 'yes_no';

  /// Grams.
  static const grams = 'g';
}

/// Rabbit dropping reference pictures (F0.2 AC2). Codes are stored as
/// `Observation.value_code`.
enum RabbitFecesForm implements Coded {
  normalRound('rabbit_feces.normal_round'),
  smallDry('rabbit_feces.small_dry'),
  stringOfPearls('rabbit_feces.string_of_pearls'),
  mucus('rabbit_feces.mucus'),
  softUnformed('rabbit_feces.soft_unformed'),
  cecotropesUneaten('rabbit_feces.cecotropes_uneaten');

  new(this.code);

  @override
  final String code;
}

/// One thing to record.
enum CheckInItem {
  /// How much food was eaten: none, less than usual, usual.
  food(ObservationKind.food, ObservationUnit.scale3, [2, 1, 0]),

  /// How many droppings: none, fewer than usual, usual.
  fecesAmount(ObservationKind.fecesCount, ObservationUnit.scale3, [2, 1, 0]),

  /// Dropping shape, picked from reference pictures (rabbits).
  fecesForm(ObservationKind.fecesForm, null, []),

  /// Alertness and activity: poor, less than usual, usual.
  activity(ObservationKind.activity, ObservationUnit.scale3, [2, 1, 0]),

  /// Whether a hamster came out to be active.
  cameOut(ObservationKind.activity, ObservationUnit.yesNo, [1, 0]),

  /// Body weight in grams (weekly is enough).
  weight(ObservationKind.weight, ObservationUnit.grams, []);

  new(this.kind, this.unit, this.choices);

  /// Observation kind.
  final String kind;

  /// Unit, or `null` for picture codes.
  final String? unit;

  /// Tap choices in display order, best first; empty for pictures or
  /// typed numbers.
  final List<int> choices;
}

/// Items for a daily check-in, in display order. Weight is optional and
/// shown separately.
List<CheckInItem> dailyItems(Species species) => switch (species) {
  Species.rabbit => const [
    CheckInItem.food,
    CheckInItem.fecesAmount,
    CheckInItem.fecesForm,
    CheckInItem.activity,
  ],
  Species.hamster => const [CheckInItem.cameOut, CheckInItem.food],
  _ => const [CheckInItem.food, CheckInItem.fecesAmount, CheckInItem.activity],
};

/// How far back a check-in may be entered (F0.2 AC3).
const Duration backfillLimit = Duration(hours: 48);
