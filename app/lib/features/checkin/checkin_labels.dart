import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// Labels for check-in items and values.
extension CheckInLabels on AppLocalizations {
  /// The question for [item].
  String checkInItem(CheckInItem item) => switch (item) {
    CheckInItem.food => checkInFood,
    CheckInItem.fecesAmount => checkInFecesAmount,
    CheckInItem.fecesForm => checkInFecesForm,
    CheckInItem.activity => checkInActivity,
    CheckInItem.cameOut => checkInCameOut,
    CheckInItem.weight => checkInWeight,
  };

  /// The label for choice [value] of [item].
  String choice(CheckInItem item, int value) => switch ((item, value)) {
    (CheckInItem.activity, 2) => activityUsual,
    (CheckInItem.activity, 1) => activityLess,
    (CheckInItem.activity, _) => activityPoor,
    (CheckInItem.cameOut, 1) => answerYes,
    (CheckInItem.cameOut, _) => answerNo,
    (_, 2) => amountUsual,
    (_, 1) => amountLess,
    _ => amountNone,
  };

  /// The label for a dropping picture.
  String fecesForm(RabbitFecesForm form) => switch (form) {
    RabbitFecesForm.normalRound => fecesNormalRound,
    RabbitFecesForm.smallDry => fecesSmallDry,
    RabbitFecesForm.stringOfPearls => fecesStringOfPearls,
    RabbitFecesForm.mucus => fecesMucus,
    RabbitFecesForm.softUnformed => fecesSoftUnformed,
    RabbitFecesForm.cecotropesUneaten => fecesCecotropesUneaten,
  };

  /// The metric name for a baseline row.
  String metric(String kind) => switch (kind) {
    ObservationKind.food => metricFood,
    ObservationKind.fecesCount => metricFeces,
    ObservationKind.activity => metricActivity,
    ObservationKind.weight => metricWeight,
    _ => kind,
  };

  /// Owner-facing name of a care level. `unable` never comes from anomaly
  /// rules; it reads as "see a vet within 24 hours" (S3).
  String level(TriageLevel level) => switch (level) {
    TriageLevel.emergency => levelEmergency,
    TriageLevel.urgent || TriageLevel.unable => levelUrgent,
    TriageLevel.monitor => levelMonitor,
  };
}
