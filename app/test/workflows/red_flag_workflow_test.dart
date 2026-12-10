import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tancare/core/reminders.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/workflows/red_flag_workflow.dart';
import 'package:triage_engine/triage_engine.dart';

import '../helpers.dart';

/// Red-flag rules with test content (not clinical): one emergency rule.
RuleSet testRedFlags({Object? followUpHours}) => RuleSet.fromJson({
  'file_id': 'rabbit.red_flags',
  'species': 'rabbit',
  'kind': 'red_flags',
  'follow_up': {'hours': followUpHours, 'review_status': 'draft'},
  'rules': [
    {
      'id': 'rf.rabbit.t_a',
      'version': '9.9.9',
      'question': {'zh-TW': '測試問題？', 'en': 'Test question?'},
      'condition': {'type': 'owner_answer_yes'},
      'level': 'emergency',
      'review_status': 'draft',
    },
  ],
}, mode: ContentMode.debug);

const FollowUpTexts texts = (title: 'T', body: 'B');

void main() {
  late AppDatabase db;
  late FakeIdClock clock;
  late FakeReminderScheduler scheduler;
  late RedFlagWorkflow workflow;
  late TriageRepository triage;
  late String petId;

  setUp(() async {
    db = memoryDatabase();
    clock = FakeIdClock(DateTime.utc(2026, 12, 10, 12));
    scheduler = FakeReminderScheduler();
    triage = TriageRepository(db, clock);
    workflow = RedFlagWorkflow(triage, scheduler, clock);
    petId = await PetRepository(
      db,
      clock,
    ).create(const PetDraft(name: '麻糬', species: Species.rabbit));
  });
  tearDown(() => db.close());

  Future<RedFlagRun> run(
    Map<String, bool> answers, {
    RuleSet? rules,
    bool worse = false,
    String? alertId,
    TriageEntry entry = TriageEntry.redFlag,
  }) => workflow.run(
    petId: petId,
    rules: rules ?? testRedFlags(),
    answers: answers,
    entry: entry,
    texts: texts,
    ownerReportedWorse: worse,
    alertId: alertId,
  );

  test(
    'nothing ticked: monitor session with follow-up notices (S7, W3)',
    () async {
      final r = await run({'rf.rabbit.t_a': false});
      final s = r.session;
      expect(s.resultLevel, 'monitor');
      expect(s.workflowVersion, redFlagWorkflowVersion);
      expect(s.engineVersion, engineVersion);
      expect(s.entry, 'red_flag');
      expect(jsonDecode(s.ruleRefs), [
        {'id': 'rf.rabbit.t_a', 'version': '9.9.9'},
      ]);
      expect(sessionAnswers(s), {'rf.rabbit.t_a': false});
      expect(sessionReasonCodes(s), ['noRedFlagTriggered']);
      expect(s.followUpProvisional, isTrue);
      final at = clock.now().add(provisionalFollowUp);
      expect(s.followUpAt, at);

      expect(r.followUpScheduled, isTrue);
      final (first, second) = followUpNotificationIds(s.id);
      expect(scheduler.once[first], (at, 'T', 'B'));
      expect(scheduler.once[second]!.$1, at.add(followUpRenotifyAfter));

      expect(await triage.watchOpenFollowUps(petId: petId).first, hasLength(1));
      await workflow.reportFollowUp(s.id, FollowUpOutcome.improved);
      expect(scheduler.once, isEmpty);
      expect(await triage.watchOpenFollowUps().first, isEmpty);
      final done = (await triage.watch(s.id).first)!;
      expect(jsonDecode(done.outcome!), {
        'follow_up': 'improved',
        'at': clock.now().toIso8601String(),
      });
    },
  );

  test('a reviewed interval is used and is not provisional', () async {
    final r = await run({
      'rf.rabbit.t_a': false,
    }, rules: testRedFlags(followUpHours: 6));
    expect(r.session.followUpAt, clock.now().add(const Duration(hours: 6)));
    expect(r.session.followUpProvisional, isFalse);
  });

  test('no permission or a failing scheduler: not scheduled', () async {
    scheduler.allow = false;
    expect((await run({'rf.rabbit.t_a': false})).followUpScheduled, isFalse);
    scheduler
      ..allow = true
      ..fail = true;
    expect((await run({'rf.rabbit.t_a': false})).followUpScheduled, isFalse);
    expect(scheduler.once, isEmpty);
  });

  test('ticked: emergency, no follow-up, alert linked', () async {
    await db
        .into(db.alerts)
        .insert(
          AlertRow(
            id: 'alert-1',
            petId: petId,
            ruleId: 'an.rabbit.x',
            ruleVersion: '1.0.0',
            engineVersion: '0.1.0',
            level: 'urgent',
            triggeredAt: clock.now(),
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        );
    final r = await run(
      {'rf.rabbit.t_a': true},
      alertId: 'alert-1',
      entry: TriageEntry.alert,
    );
    expect(r.session.resultLevel, 'emergency');
    expect(r.session.followUpAt, isNull);
    expect(r.followUpScheduled, isFalse);
    expect(scheduler.once, isEmpty);
    expect(
      (await db.select(db.alerts).getSingle()).triageSessionId,
      r.session.id,
    );
  });

  test('"worse" at a follow-up gives at least urgent', () async {
    final r = await run(
      {'rf.rabbit.t_a': false},
      worse: true,
      entry: TriageEntry.followUp,
    );
    expect(r.session.resultLevel, 'urgent');
    expect(r.session.entry, 'follow_up');
    expect(sessionReasonCodes(r.session), ['ownerReportedWorse']);
  });

  test('missing rules: unable, recorded without rule refs', () async {
    final r = await workflow.run(
      petId: petId,
      rules: null,
      answers: const {},
      entry: TriageEntry.redFlag,
      texts: texts,
    );
    expect(r.session.resultLevel, 'unable');
    expect(r.session.ruleRefs, '[]');
  });

  test('the database refuses a monitor session without a time (S7)', () async {
    final s = (await run({'rf.rabbit.t_a': true})).session;
    await expectLater(
      db
          .into(db.triageSessions)
          .insert(s.copyWith(id: 'bad', resultLevel: 'monitor')),
      throwsA(anything),
    );
  });

  test('notification IDs are stable, paired and never 1', () {
    final a = followUpNotificationIds('session-a');
    expect(followUpNotificationIds('session-a'), a);
    expect(a.$2, a.$1 + 1);
    expect(a.$1, greaterThan(1));
    expect(followUpNotificationIds('session-b'), isNot(a));
  });

  test('sessions with no steps decode to nothing', () async {
    final s = (await run({'rf.rabbit.t_a': true})).session
        .copyWith(steps: '[]');
    expect(sessionAnswers(s), isEmpty);
    expect(sessionReasonCodes(s), isEmpty);
  });
}
