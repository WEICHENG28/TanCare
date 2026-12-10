import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/alerts/alert_widgets.dart';
import 'package:tancare/features/checkin/checkin_labels.dart';
import 'package:tancare/features/triage/follow_up_card.dart';
import 'package:tancare/features/triage/triage_result_page.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// Check-in button and open alerts, at the top of the pet page.
class PetCheckInHeader extends ConsumerWidget {
  /// Creates the header.
  const new({required this.pet, super.key});

  /// The pet.
  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final alerts = ref.watch(openAlertsProvider(pet.id)).value ?? const [];
    final now = ref.watch(idClockProvider).now();
    final followUps = [
      for (final s
          in ref.watch(openFollowUpsProvider).value ?? <TriageSessionRow>[])
        if (s.petId == pet.id && !pet.archived) s,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!pet.archived)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: () => context.go('/pets/${pet.id}/checkin'),
            icon: const Icon(Icons.edit_note),
            label: Text(l10n.checkInAction),
          ),
        if (!pet.archived) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () => context.go('/pets/${pet.id}/redflags'),
            icon: const Icon(Icons.flag_outlined),
            label: Text(l10n.redFlagAction),
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            TextButton.icon(
              onPressed: () => context.push('/pets/${pet.id}/timeline'),
              icon: const Icon(Icons.timeline),
              label: Text(l10n.timelineAction),
            ),
            TextButton.icon(
              onPressed: () => context.push('/pets/${pet.id}/summary'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.summaryAction),
            ),
            TextButton.icon(
              onPressed: () =>
                  context.push('/clinics?species=${pet.species.code}'),
              icon: const Icon(Icons.local_hospital_outlined),
              label: Text(l10n.clinicsAction),
            ),
          ],
        ),
        for (final s in followUps)
          if (s.followUpAt case final at?)
            if (!at.isAfter(now))
              FollowUpCard(session: s, pet: pet)
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_repeat),
                title: Text(
                  l10n.followUpScheduledFor(formatLocalTime(context, at)),
                ),
              ),
        if (alerts.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.alertsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final alert in alerts) AlertCard(pet: pet, alert: alert),
        ],
      ],
    );
  }
}

/// Baseline and recent check-ins, below the profile.
class PetHealthDetails extends StatelessWidget {
  /// Creates the section.
  const new({required this.pet, super.key});

  /// The pet.
  final Pet pet;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _BaselineCard(pet: pet),
      const SizedBox(height: 16),
      _RecentCheckIns(pet: pet),
    ],
  );
}

class _BaselineCard extends ConsumerWidget {
  const new({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final baselines = ref.watch(baselinesProvider(pet.id)).value ?? const [];
    final now = ref.watch(idClockProvider).now();
    final shown = [
      for (final b in baselines)
        if (_shownKinds.contains(b.kind)) b,
    ];
    final newest = baselines
        .map((b) => b.latestSampleAt)
        .whereType<DateTime>()
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    final stale = newest != null && now.difference(newest) > baselineStaleAfter;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.baselineTitle, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.baselineHelp, style: textTheme.bodySmall),
            if (stale) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.baselineStale)),
                ],
              ),
            ],
            for (final b in shown)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.metric(b.kind)),
                subtitle: Text(_describe(l10n, b)),
              ),
            if (pet.species.supportedInCurrentPhase) _AnomalyNotice(pet: pet),
          ],
        ),
      ),
    );
  }

  static const Set<String> _shownKinds = {
    ObservationKind.food,
    ObservationKind.fecesCount,
    ObservationKind.activity,
    ObservationKind.weight,
  };

  String _describe(AppLocalizations l10n, BaselineRow b) {
    final median = b.median;
    if (b.status != BaselineStatus.ready.name || median == null) {
      return l10n.baselineBuilding(b.sampleCount, baselineMinDays);
    }
    if (b.unit == ObservationUnit.grams) {
      String g(double? v) => v == null ? '–' : v.round().toString();
      return l10n.baselineUsualWeight(g(median), g(b.low), g(b.high));
    }
    final item = switch ((b.kind, b.unit)) {
      (ObservationKind.activity, ObservationUnit.yesNo) => CheckInItem.cameOut,
      (ObservationKind.activity, _) => CheckInItem.activity,
      _ => CheckInItem.food,
    };
    return l10n.baselineUsualLabel(l10n.choice(item, median.round()));
  }
}

/// Says when automatic alerts cannot run, so silence is never read as
/// "no problem" (S3).
class _AnomalyNotice extends ConsumerWidget {
  const new({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rules = ref.watch(ruleSetProvider('${pet.species.code}.anomaly'));
    if (rules.isLoading) return const SizedBox.shrink();
    final set = rules.value;
    final pending = set?.rules.where((r) => !r.hasAllParams).length ?? 0;
    final text = switch (set) {
      null => l10n.anomalyUnavailable,
      _ when set.rules.isEmpty => l10n.anomalyUnavailable,
      _ when pending > 0 => l10n.anomalyRulesPending(pending),
      _ => null,
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.pending_outlined),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _RecentCheckIns extends ConsumerWidget {
  const new({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    final recent = ref.watch(recentCheckInsProvider(pet.id)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.recentCheckIns, style: textTheme.titleMedium),
        if (recent.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.noCheckInsYet),
          ),
        for (final c in recent)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              [
                localizations.formatShortDate(c.row.observedAt.toLocal()),
                localizations.formatTimeOfDay(
                  TimeOfDay.fromDateTime(c.row.observedAt.toLocal()),
                ),
                if (c.row.isBackfilled) l10n.checkInBackfilledTag,
              ].join(' · '),
            ),
            subtitle: Text(_summary(l10n, c)),
          ),
      ],
    );
  }

  String _summary(AppLocalizations l10n, CheckIn c) => [
    for (final o in c.observations)
      if (_valueLabel(l10n, o) case final v?)
        l10n.summaryItem(_kindLabel(l10n, o), v),
  ].join(l10n.listSeparator);

  String _kindLabel(AppLocalizations l10n, ObservationRow o) => switch ((
    o.kind,
    o.unit,
  )) {
    (ObservationKind.fecesForm, _) => l10n.metricFecesForm,
    (ObservationKind.activity, ObservationUnit.yesNo) => l10n.checkInCameOut,
    _ => l10n.metric(o.kind),
  };

  String? _valueLabel(AppLocalizations l10n, ObservationRow o) {
    if (o.kind == ObservationKind.fecesForm) {
      final form = fromCode(RabbitFecesForm.values, o.valueCode);
      return form == null ? null : l10n.fecesForm(form);
    }
    final v = o.valueNum;
    if (v == null) return null;
    if (o.unit == ObservationUnit.grams) return '${v.round()} g';
    final item = CheckInItem.values.firstWhere(
      (i) => i.kind == o.kind && i.unit == o.unit,
      orElse: () => CheckInItem.food,
    );
    return l10n.choice(item, v.round());
  }
}
