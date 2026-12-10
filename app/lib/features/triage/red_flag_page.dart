import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/features/alerts/alert_widgets.dart';
import 'package:tancare/features/pets/pet_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// A red-flag question with its `{param}` placeholders filled in. A number
/// the review panel has not set reads "(to be set by vets)"; this can only
/// happen in debug builds, because release builds load approved rules only.
String renderQuestion(BuildContext context, ClinicalRule rule) {
  final l10n = AppLocalizations.of(context);
  final text = rule.question[ruleLanguage(context)] ?? rule.id;
  return text.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
    final value = rule.params[m[1]];
    if (value == null) return l10n.redFlagParamPending;
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toString();
  });
}

/// The one-page red-flag checklist (F0.4 AC1, W1 step S1).
class RedFlagPage extends ConsumerWidget {
  /// Creates the page.
  const new({
    required this.petId,
    this.entry = TriageEntry.redFlag,
    this.alertId,
    this.ownerReportedWorse = false,
    super.key,
  });

  /// The pet.
  final String petId;

  /// How the check was started.
  final TriageEntry entry;

  /// The alert that led here, if any.
  final String? alertId;

  /// Whether the owner just reported "worse" at a follow-up (W3).
  final bool ownerReportedWorse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pet = ref.watch(petProvider(petId));
    return switch (pet) {
      AsyncData(value: final Pet pet) => _Checklist(
        pet: pet,
        entry: entry,
        alertId: alertId,
        ownerReportedWorse: ownerReportedWorse,
      ),
      AsyncData() => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.petNotFound)),
      ),
      AsyncError() => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.loadError)),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Checklist extends ConsumerStatefulWidget {
  const new({
    required this.pet,
    required this.entry,
    required this.alertId,
    required this.ownerReportedWorse,
  });

  final Pet pet;
  final TriageEntry entry;
  final String? alertId;
  final bool ownerReportedWorse;

  @override
  ConsumerState<_Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends ConsumerState<_Checklist> {
  final Set<String> _ticked = {};
  bool _busy = false;

  Future<void> _submit(RuleSet? rules) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    // Every rule shown gets an answer: ticked → yes, unticked → no.
    final answers = {
      for (final rule in rules?.rules ?? const <ClinicalRule>[])
        rule.id: _ticked.contains(rule.id),
    };
    final run = await ref
        .read(redFlagWorkflowProvider)
        .run(
          petId: widget.pet.id,
          rules: rules,
          answers: answers,
          entry: widget.entry,
          alertId: widget.alertId,
          ownerReportedWorse: widget.ownerReportedWorse,
          texts: (
            title: l10n.followUpNotificationTitle,
            body: l10n.followUpNotificationBody,
          ),
        );
    if (!mounted) return;
    final notified = run.followUpScheduled ? '?notified=1' : '';
    context.go('/pets/${widget.pet.id}/triage/${run.session.id}$notified');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final pet = widget.pet;
    final rules = ref.watch(ruleSetProvider('${pet.species.code}.red_flags'));
    if (rules.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final set = rules.value;
    final usable = set != null && set.rules.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.redFlagTitle(pet.name))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (usable) ...[
              Text(l10n.redFlagIntro, style: textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final rule in set.rules)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _ticked.contains(rule.id),
                  title: Text(renderQuestion(context, rule)),
                  onChanged: (v) => setState(() {
                    if (v ?? false) {
                      _ticked.add(rule.id);
                    } else {
                      _ticked.remove(rule.id);
                    }
                  }),
                ),
            ] else
              Text(
                // The test build ships approved content only (S6): before
                // vet review there is no list, by design, not by error.
                ref.watch(contentModeProvider) == ContentMode.release
                    ? l10n.redFlagPendingReview(l10n.species(pet.species))
                    : l10n.redFlagUnavailable,
                style: textTheme.titleMedium,
              ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: _busy ? null : () => _submit(set),
              child: Text(
                usable ? l10n.redFlagDone : l10n.redFlagUnavailableAction,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
