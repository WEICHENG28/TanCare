import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/avatar_status.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/avatar/pet_avatar.dart';
import 'package:tancare/features/clinics/clinic_list_page.dart';
import 'package:tancare/features/pets/pet_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// A pet's avatar, what it is showing and why (F0.7).
class AvatarPage extends ConsumerWidget {
  /// Creates the page.
  const new({required this.petId, super.key});

  /// The pet.
  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final petState = ref.watch(petProvider(petId));
    final pet = petState.value;
    final status = ref.watch(avatarStatusProvider(petId)).value;
    return Scaffold(
      appBar: AppBar(
        title: Text(pet == null ? '' : l10n.avatarTitle(pet.name)),
      ),
      body: SafeArea(
        child: petState is AsyncData && pet == null
            ? Center(child: Text(l10n.petNotFound))
            : pet == null || status == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _RecordsOnly(pet: pet),
                  const SizedBox(height: 16),
                  if (status.mood == AvatarMood.emergency)
                    _EmergencyCard(pet: pet, status: status)
                  else ...[
                    Center(child: PetAvatar(pet: pet, size: 220)),
                    const SizedBox(height: 16),
                    _Explanation(pet: pet, status: status),
                  ],
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/pets/${pet.id}/edit'),
                    icon: const Icon(Icons.palette_outlined),
                    label: Text(l10n.avatarChangeCoat),
                  ),
                ],
              ),
      ),
    );
  }
}

/// AC3: the avatar only reflects the owner's records.
class _RecordsOnly extends StatelessWidget {
  const new({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.avatarOnlyRecords,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.avatarNotAGuarantee(pet.name)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _source(AppLocalizations l10n, AvatarStatus status) =>
    status.alert != null ? l10n.avatarSourceAlert : l10n.avatarSourceCheck;

/// The record behind the mood, when there is one to open.
String? _resultRoute(Pet pet, AvatarStatus status) => switch (status) {
  AvatarStatus(session: final s?) => '/pets/${pet.id}/triage/${s.id}',
  AvatarStatus(alert: final a?) when status.mood == AvatarMood.emergency =>
    '/pets/${pet.id}/alerts/${a.id}',
  _ => null,
};

/// S5: no character; the whole area belongs to the warning.
class _EmergencyCard extends StatelessWidget {
  const new({required this.pet, required this.status});

  final Pet pet;
  final AvatarStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final route = _resultRoute(pet, status);
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 40,
                  color: scheme.onErrorContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.levelEmergency,
                    style: text.headlineSmall?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.avatarEmergencyBody(_source(l10n, status)),
              style: text.bodyLarge?.copyWith(color: scheme.onErrorContainer),
            ),
            const SizedBox(height: 16),
            EmergencyClinics(species: pet.species),
            if (route != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => context.push(route),
                child: Text(l10n.avatarViewResult),
              ),
            ],
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => context.push('/pets/${pet.id}/visits/new'),
              icon: const Icon(Icons.local_hospital_outlined),
              label: Text(l10n.addVisit),
            ),
          ],
        ),
      ),
    );
  }
}

class _Explanation extends StatelessWidget {
  const new({required this.pet, required this.status});

  final Pet pet;
  final AvatarStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    final route = _resultRoute(pet, status);
    final species = l10n.species(pet.species);
    final body = switch (status.mood) {
      AvatarMood.normal => l10n.avatarNormalBody(pet.name),
      AvatarMood.recovering => l10n.avatarRecoveringBody(
        dates.formatMediumDate(status.visit!.visitedAt.toLocal()),
      ),
      AvatarMood.attention when status.session != null =>
        l10n.avatarAttentionCheck(pet.name),
      AvatarMood.attention => l10n.avatarAttentionAlert(pet.name),
      AvatarMood.unwell when status.level == TriageLevel.unable =>
        l10n.avatarUnableBody(species),
      AvatarMood.unwell => l10n.avatarUnwellBody(_source(l10n, status)),
      AvatarMood.emergency => '',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.avatarMood(status.mood),
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(body, style: text.bodyLarge),
        if (status.mood == AvatarMood.unwell) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () =>
                context.push('/clinics?species=${pet.species.code}'),
            icon: const Icon(Icons.local_hospital_outlined),
            label: Text(l10n.avatarFindClinic),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.push('/pets/${pet.id}/visits/new'),
            child: Text(l10n.addVisit),
          ),
        ],
        if (route != null) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.push(route),
            child: Text(l10n.avatarViewResult),
          ),
        ],
        if (status.visit case final visit?) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => context.push('/pets/${pet.id}/visits/${visit.id}'),
            child: Text(l10n.avatarViewVisit),
          ),
        ],
      ],
    );
  }
}
