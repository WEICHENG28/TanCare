import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/triage_repository.dart';
import 'package:tancare/features/triage/triage_result_page.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Follow-ups that are due, pinned to the top of the home screen until the
/// owner answers or closes them (W3).
class DueFollowUps extends ConsumerWidget {
  /// Creates the list.
  const new({required this.pets, super.key});

  /// All pets, to show names.
  final List<Pet> pets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(idClockProvider).now();
    final open = ref.watch(openFollowUpsProvider).value ?? const [];
    final byId = {for (final p in pets) p.id: p};
    final due = [
      for (final s in open)
        if (s.followUpAt case final at? when !at.isAfter(now))
          if (byId[s.petId] case final pet? when !pet.archived) (s, pet),
    ];
    return Column(
      children: [
        for (final (session, pet) in due)
          FollowUpCard(session: session, pet: pet),
      ],
    );
  }
}

/// Asks how the pet is doing since a `monitor` result (W3).
class FollowUpCard extends ConsumerWidget {
  /// Creates the card.
  const new({required this.session, required this.pet, super.key});

  /// The session being followed up.
  final TriageSessionRow session;

  /// The pet.
  final Pet pet;

  Future<void> _answer(
    BuildContext context,
    WidgetRef ref,
    FollowUpOutcome outcome,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(redFlagWorkflowProvider).reportFollowUp(session.id, outcome);
    if (!context.mounted) return;
    switch (outcome) {
      case FollowUpOutcome.improved || FollowUpOutcome.dismissed:
        messenger.showSnackBar(SnackBar(content: Text(l10n.followUpClosed)));
      case FollowUpOutcome.same:
        context.go('/pets/${pet.id}/redflags?entry=follow_up');
      case FollowUpOutcome.worse:
        context.go('/pets/${pet.id}/redflags?entry=follow_up&worse=1');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event_repeat),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.followUpDueTitle(pet.name),
                    style: textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.followUpDismiss,
                  onPressed: () =>
                      _answer(context, ref, FollowUpOutcome.dismissed),
                ),
              ],
            ),
            Text(
              l10n.followUpDueBody(formatLocalTime(context, session.createdAt)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () =>
                      _answer(context, ref, FollowUpOutcome.improved),
                  child: Text(l10n.followUpBetter),
                ),
                FilledButton.tonal(
                  onPressed: () => _answer(context, ref, FollowUpOutcome.same),
                  child: Text(l10n.followUpSame),
                ),
                FilledButton(
                  onPressed: () => _answer(context, ref, FollowUpOutcome.worse),
                  child: Text(l10n.followUpWorse),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
