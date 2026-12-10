import 'package:tancare/core/reminders.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:triage_engine/triage_engine.dart';

/// Second follow-up notice when there is still no answer (W3).
const Duration followUpRenotifyAfter = Duration(hours: 2);

/// Notification text for follow-ups, in the owner's language.
typedef FollowUpTexts = ({String title, String body});

/// Outcome of one red-flag check.
typedef RedFlagRun = ({TriageSessionRow session, bool followUpScheduled});

/// W1 step S1 (red-flag check) and the W3 follow-up skeleton.
///
/// The level always comes from `triage_engine` (S1); this class only
/// records the session (S7) and schedules the follow-up.
class RedFlagWorkflow {
  /// Creates the workflow.
  const new(this._triage, this._scheduler, this._clock);

  final TriageRepository _triage;
  final ReminderScheduler _scheduler;
  final IdClock _clock;

  /// Runs the check for [petId] with the owner's [answers].
  ///
  /// A `monitor` result schedules two notifications: at the follow-up time
  /// and [followUpRenotifyAfter] later. If notifications are not allowed
  /// or fail, `followUpScheduled` is false and the result page tells the
  /// owner the time to check again themselves (W1 S7 failure handling).
  Future<RedFlagRun> run({
    required String petId,
    required RuleSet? rules,
    required Map<String, bool> answers,
    required TriageEntry entry,
    required FollowUpTexts texts,
    bool ownerReportedWorse = false,
    String? alertId,
  }) async {
    final result = screenRedFlagChecklist(
      rules,
      answers,
      now: _clock.now(),
      ownerReportedWorse: ownerReportedWorse,
    );
    final session = await _triage.record(
      petId: petId,
      entry: entry,
      answers: answers,
      result: result,
      alertId: alertId,
    );
    var scheduled = false;
    final at = result.followUpAt;
    if (result.level == TriageLevel.monitor && at != null) {
      try {
        if (await _scheduler.requestPermission()) {
          final (first, second) = followUpNotificationIds(session.id);
          await _scheduler.scheduleOnce(
            id: first,
            at: at,
            title: texts.title,
            body: texts.body,
          );
          await _scheduler.scheduleOnce(
            id: second,
            at: at.add(followUpRenotifyAfter),
            title: texts.title,
            body: texts.body,
          );
          scheduled = true;
        }
      } on Object {
        scheduled = false;
      }
    }
    return (session: session, followUpScheduled: scheduled);
  }

  /// Records the owner's follow-up answer and cancels its notifications.
  Future<void> reportFollowUp(String sessionId, FollowUpOutcome outcome) async {
    await _triage.reportFollowUp(sessionId, outcome);
    final (first, second) = followUpNotificationIds(sessionId);
    try {
      await _scheduler.cancelOnce(first);
      await _scheduler.cancelOnce(second);
    } on Object {
      // A leftover notice only asks the owner to check again.
    }
  }
}
