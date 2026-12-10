import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/features/alerts/alert_widgets.dart';
import 'package:tancare/features/alerts/emergency_page.dart';
import 'package:tancare/features/checkin/checkin_labels.dart';
import 'package:tancare/features/triage/red_flag_page.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// Formats a UTC time in the device's time zone.
String formatLocalTime(BuildContext context, DateTime utc) {
  final local = utc.toLocal();
  final m = MaterialLocalizations.of(context);
  return '${m.formatShortDate(local)} '
      '${m.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
}

/// The result of one red-flag check (F0.4 AC2–AC3).
class TriageResultPage extends ConsumerWidget {
  /// Creates the page.
  const new({
    required this.petId,
    required this.sessionId,
    this.notified = false,
    super.key,
  });

  /// The pet.
  final String petId;

  /// The session.
  final String sessionId;

  /// Whether the follow-up notification was scheduled.
  final bool notified;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pet = ref.watch(petProvider(petId));
    final session = ref.watch(triageSessionProvider(sessionId));
    return switch ((pet, session)) {
      (
        AsyncData(value: final Pet p),
        AsyncData(value: final TriageSessionRow s),
      ) =>
        _Result(pet: p, session: s, notified: notified),
      (AsyncError(), _) || (_, AsyncError()) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.loadError)),
      ),
      (AsyncData(), AsyncData()) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.petNotFound)),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Result extends ConsumerWidget {
  const new({required this.pet, required this.session, required this.notified});

  final Pet pet;
  final TriageSessionRow session;
  final bool notified;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rules = ref
        .watch(ruleSetProvider('${pet.species.code}.red_flags'))
        .value;
    final byId = {for (final r in rules?.rules ?? <ClinicalRule>[]) r.id: r};
    final answers = sessionAnswers(session);
    final ticked = [
      for (final MapEntry(:key, :value) in answers.entries)
        if (value) key,
    ];
    final level = TriageLevel.parse(session.resultLevel);
    final lang = ruleLanguage(context);

    if (level == TriageLevel.emergency) {
      return EmergencyWarning(
        pet: pet,
        intro: l10n.emergencyRedFlagIntro(pet.name),
        details: [
          for (final id in ticked)
            if (byId[id] case final rule?)
              (
                l10n.redFlagYouTicked(renderQuestion(context, rule)),
                rule.ownerGuidance[lang],
              )
            else
              (l10n.alertRuleTextMissing, null),
        ],
        onAcknowledge: () async => context.go('/pets/${pet.id}'),
      );
    }
    final worse = sessionReasonCodes(session)
        .contains(ReasonCode.ownerReportedWorse.name);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.redFlagTitle(pet.name))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: switch (level) {
            TriageLevel.monitor => _monitor(context, byId.values),
            _ => _seeVetSoon(context, ref, worse: worse),
          },
        ),
      ),
    );
  }

  List<Widget> _monitor(
    BuildContext context,
    Iterable<ClinicalRule> watchList,
  ) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final followUpAt = session.followUpAt;
    return [
      Semantics(
        header: true,
        child: Text(l10n.resultNoRedFlagsTitle, style: textTheme.headlineSmall),
      ),
      const SizedBox(height: 8),
      Text(l10n.resultNoRedFlagsBody, style: textTheme.bodyLarge),
      const SizedBox(height: 16),
      if (followUpAt != null)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.event_repeat),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.resultNextCheck(
                          formatLocalTime(context, followUpAt),
                        ),
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  notified
                      ? l10n.resultNextCheckNotified
                      : l10n.resultNextCheckSelf,
                ),
                if (session.followUpProvisional) ...[
                  const SizedBox(height: 8),
                  Text(l10n.resultNextCheckProvisional),
                ],
              ],
            ),
          ),
        ),
      const SizedBox(height: 16),
      Text(l10n.resultWatchTitle, style: textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(l10n.resultWatchIntro),
      for (final rule in watchList)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.flag_outlined),
          title: Text(renderQuestion(context, rule)),
        ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.edit_note),
        title: Text(l10n.resultWatchCheckIn),
      ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: () => context.go('/pets/${pet.id}'),
        child: Text(l10n.backToProfile),
      ),
    ];
  }

  List<Widget> _seeVetSoon(
    BuildContext context,
    WidgetRef ref, {
    required bool worse,
  }) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return [
      Row(
        children: [
          const Icon(Icons.warning_amber_rounded, size: 32),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                l10n.level(TriageLevel.urgent),
                style: textTheme.headlineSmall,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        worse ? l10n.resultWorseBody : l10n.resultUnableBody,
        style: textTheme.bodyLarge,
      ),
      const SizedBox(height: 24),
      FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        onPressed: () => context.push('/clinics?species=${pet.species.code}'),
        icon: const Icon(Icons.local_hospital),
        label: Text(l10n.emergencyFindClinic),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: () => context.go('/pets/${pet.id}'),
        child: Text(l10n.backToProfile),
      ),
    ];
  }
}
