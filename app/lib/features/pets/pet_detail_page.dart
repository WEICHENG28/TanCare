import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/avatar/pet_avatar.dart';
import 'package:tancare/features/checkin/pet_health_section.dart';
import 'package:tancare/features/pets/pet_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:tancare/widgets/confirm.dart';
import 'package:triage_engine/triage_engine.dart';

/// A pet's profile (F0.1 AC3–AC4).
class PetDetailPage extends ConsumerWidget {
  /// Creates the page.
  const new({required this.petId, super.key});

  /// The pet's ID.
  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pet = ref.watch(petProvider(petId));
    return switch (pet) {
      AsyncData(value: final Pet pet) => _Profile(pet: pet),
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

class _Profile extends ConsumerWidget {
  const new({required this.pet});

  final Pet pet;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmTwice(
      context,
      firstTitle: l10n.petDeleteTitle(pet.name),
      firstBody: l10n.petDeleteBody,
      secondTitle: l10n.petDeleteFinalTitle,
      secondBody: l10n.petDeleteFinalBody(pet.name),
      confirmLabel: l10n.deletePermanently,
    );
    if (!confirmed) return;
    await ref.read(petRepositoryProvider).delete(pet.id);
    if (context.mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final today = ref.watch(idClockProvider).now();
    final days = pet.ageInDays(today);
    final table = ref.watch(lifeStageTableProvider).value;
    final stage = table?.lookup(
      LifeStageQuery(
        species: pet.species.code,
        ageInDays: days,
        subspecies: pet.subspeciesOrBreed,
        sizeClass: pet.sizeClass?.code,
      ),
    );
    final showDraftTag = !kReleaseMode && (stage?.fromDraft ?? false);

    final rows = <(String, String)>[
      (l10n.petSpecies, l10n.species(pet.species)),
      if (l10n.subspeciesOrBreed(pet.species, pet.subspeciesOrBreed)
          case final breed?)
        (
          pet.species == Species.hamster ? l10n.petHamsterKind : l10n.petBreed,
          breed,
        ),
      if (pet.species == Species.rabbit) ...[
        (l10n.petSizeClass, l10n.sizeClass(pet.sizeClass)),
        (l10n.petEarType, l10n.earType(pet.earType)),
      ],
      (
        l10n.petAge,
        switch (pet.birthDate) {
          final birth? => l10n.age(
            birth,
            today,
            estimated: pet.birthDateEstimated,
          ),
          null => l10n.valueUnknown,
        },
      ),
      (l10n.petSex, l10n.sex(pet.sex)),
      (l10n.petNeutered, l10n.neutered(pet.neutered)),
      if (pet.chronicConditions.isNotEmpty)
        (l10n.petChronicConditions, pet.chronicConditions.join('、')),
      if (pet.allergies case final allergies?) (l10n.petAllergies, allergies),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(pet.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.petEditTitle,
            onPressed: () => context.go('/pets/${pet.id}/edit'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AvatarHeader(pet: pet),
            const SizedBox(height: 8),
            PetCheckInHeader(pet: pet),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.petLifeStage, style: textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(
                      l10n.lifeStage(stage?.stage ?? LifeStage.unknown),
                      style: textTheme.headlineSmall,
                    ),
                    if (showDraftTag) ...[
                      const SizedBox(height: 8),
                      Chip(
                        avatar: const Icon(Icons.pending_outlined),
                        label: Text(l10n.pendingVetReview),
                      ),
                    ],
                    if (stage?.stage == LifeStage.unknown || stage == null) ...[
                      const SizedBox(height: 8),
                      Text(l10n.lifeStageUnknownHelp),
                    ],
                  ],
                ),
              ),
            ),
            if (!pet.species.supportedInCurrentPhase)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(l10n.speciesNotSupportedNote),
              ),
            const SizedBox(height: 8),
            for (final (label, value) in rows)
              ListTile(title: Text(label), subtitle: Text(value)),
            const SizedBox(height: 8),
            PetHealthDetails(pet: pet),
            const Divider(height: 32),
            SwitchListTile(
              title: Text(l10n.petArchive),
              subtitle: Text(l10n.petArchiveHelp),
              value: pet.archived,
              onChanged: (v) => ref
                  .read(petRepositoryProvider)
                  .setArchived(pet.id, archived: v),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => _delete(context, ref),
              icon: const Icon(Icons.delete_forever_outlined),
              label: Text(l10n.petDelete),
            ),
          ],
        ),
      ),
    );
  }
}
