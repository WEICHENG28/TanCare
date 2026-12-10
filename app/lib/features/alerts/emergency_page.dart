import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/alerts/alert_widgets.dart';
import 'package:tancare/features/checkin/checkin_labels.dart';
import 'package:tancare/features/pets/pet_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// Full-screen "see a vet now" warning (S5, F0.3 AC3). Text only, with a
/// way to find a clinic. M0.6 reuses it for the red-flag check (F0.4).
class EmergencyPage extends ConsumerWidget {
  /// Creates the page.
  const new({required this.petId, required this.alertId, super.key});

  /// The pet.
  final String petId;

  /// The alert.
  final String alertId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pet = ref.watch(petProvider(petId));
    final alert = ref.watch(alertProvider(alertId));
    return switch ((pet, alert)) {
      (AsyncData(value: final Pet p), AsyncData(value: final AlertRow a)) =>
        _Warning(pet: p, alert: a),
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

class _Warning extends ConsumerWidget {
  const new({required this.pet, required this.alert});

  final Pet pet;
  final AlertRow alert;

  Future<void> _findClinic(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final query = l10n.clinicSearchQuery(l10n.species(pet.species));
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
    var opened = false;
    try {
      opened = await ref.read(openUrlProvider)(uri);
    } on Object {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.emergencyMapError)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final rule = ruleFor(ref, pet, alert);
    final lang = ruleLanguage(context);
    final onColor = scheme.onErrorContainer;
    return Scaffold(
      backgroundColor: scheme.errorContainer,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(Icons.emergency, size: 56, color: onColor),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.level(TriageLevel.emergency),
                style: textTheme.headlineLarge?.copyWith(
                  color: onColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.emergencyIntro(pet.name),
              style: textTheme.titleMedium?.copyWith(color: onColor),
            ),
            const SizedBox(height: 12),
            if (rule == null)
              Text(l10n.alertRuleTextMissing, style: TextStyle(color: onColor))
            else ...[
              if (rule.rationale[lang] case final why?)
                Text(why, style: textTheme.bodyLarge?.copyWith(color: onColor)),
              if (rule.ownerGuidance[lang] case final advice?) ...[
                const SizedBox(height: 8),
                Text(
                  advice,
                  style: textTheme.titleMedium?.copyWith(color: onColor),
                ),
              ],
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => _findClinic(context, ref),
              icon: const Icon(Icons.local_hospital),
              label: Text(l10n.emergencyFindClinic),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: onColor,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () async {
                await ref.read(checkInRepositoryProvider).acknowledge(alert.id);
                if (context.mounted) context.go('/pets/${pet.id}');
              },
              child: Text(l10n.alertAcknowledge),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.emergencyBasis,
              style: textTheme.bodySmall?.copyWith(color: onColor),
            ),
          ],
        ),
      ),
    );
  }
}
