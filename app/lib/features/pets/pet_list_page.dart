import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/avatar/pet_avatar.dart';
import 'package:tancare/features/pets/pet_labels.dart';
import 'package:tancare/features/triage/follow_up_card.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart' show ContentMode;

/// Home: the owner's pets (F0.1 AC1).
class PetListPage extends ConsumerWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pets = ref.watch(petsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.local_hospital_outlined),
            tooltip: l10n.clinicsTitle,
            onPressed: () => context.push('/clinics'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/pets/new'),
        icon: const Icon(Icons.add),
        label: Text(l10n.petAdd),
      ),
      body: SafeArea(
        child: switch (pets) {
          AsyncData(:final value) => _PetList(pets: value),
          AsyncError() => Center(child: Text(l10n.loadError)),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _PetList extends StatelessWidget {
  const new({required this.pets});

  final List<Pet> pets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final active = pets.where((p) => !p.archived).toList();
    final archived = pets.where((p) => p.archived).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        const InternalBuildBanner(),
        DueFollowUps(pets: pets),
        if (pets.isEmpty) ...[
          Text(l10n.homeTagline, style: textTheme.titleMedium),
          const SizedBox(height: 16),
          Text(l10n.petListEmpty, style: textTheme.bodyLarge),
        ],
        for (final pet in active) _PetTile(pet: pet),
        if (archived.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 8),
            child: Text(l10n.petArchivedSection, style: textTheme.titleSmall),
          ),
          for (final pet in archived) _PetTile(pet: pet),
        ],
        const SizedBox(height: 32),
        Text(l10n.disclaimer, style: textTheme.bodySmall),
      ],
    );
  }
}

class _PetTile extends StatelessWidget {
  const new({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = [
      l10n.species(pet.species),
      ?l10n.subspeciesOrBreed(pet.species, pet.subspeciesOrBreed),
    ].join(' · ');
    return Card(
      child: ListTile(
        leading: PetAvatar(pet: pet, size: 48),
        title: Text(pet.name),
        subtitle: Text(detail),
        trailing: pet.archived
            ? const Icon(Icons.chevron_right)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.flag_outlined),
                    tooltip: l10n.redFlagTitle(pet.name),
                    onPressed: () => context.go('/pets/${pet.id}/redflags'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_note),
                    tooltip: l10n.checkInTitle(pet.name),
                    onPressed: () => context.go('/pets/${pet.id}/checkin'),
                  ),
                ],
              ),
        onTap: () => context.go('/pets/${pet.id}'),
      ),
    );
  }
}

/// Marks the internal build, which carries draft clinical content (S6),
/// so it is never mistaken for the test build owners receive.
class InternalBuildBanner extends ConsumerWidget {
  /// Creates the banner.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(contentModeProvider) != ContentMode.debug) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.tertiaryContainer,
      child: ListTile(
        leading: Icon(
          Icons.science_outlined,
          color: scheme.onTertiaryContainer,
        ),
        title: Text(
          AppLocalizations.of(context).internalBuildBanner,
          style: TextStyle(color: scheme.onTertiaryContainer),
        ),
      ),
    );
  }
}
