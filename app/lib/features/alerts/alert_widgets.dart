import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/checkin/checkin_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a URL outside the app. Overridden in tests.
final openUrlProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// The rule text language for the current locale.
String ruleLanguage(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'zh-TW';

/// The reviewed rule behind [alert], from the pet's bundled rules.
ClinicalRule? ruleFor(WidgetRef ref, Pet pet, AlertRow alert) {
  final rules = ref.watch(ruleSetProvider('${pet.species.code}.anomaly')).value;
  return rules?.rules.where((r) => r.id == alert.ruleId).firstOrNull;
}

/// An unacknowledged alert on the pet page (F0.3 AC3).
class AlertCard extends ConsumerWidget {
  /// Creates the card.
  const new({required this.pet, required this.alert, super.key});

  /// The pet.
  final Pet pet;

  /// The alert.
  final AlertRow alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final level = TriageLevel.parse(alert.level);
    final rule = ruleFor(ref, pet, alert);
    final lang = ruleLanguage(context);
    final emergency = level == TriageLevel.emergency;
    return Card(
      color: emergency ? scheme.errorContainer : scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  emergency ? Icons.emergency : Icons.warning_amber_rounded,
                  color: emergency ? scheme.onErrorContainer : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.level(level), style: textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (rule == null)
              Text(l10n.alertRuleTextMissing)
            else ...[
              if (rule.rationale[lang] case final why?) Text(why),
              if (rule.ownerGuidance[lang] case final advice?) ...[
                const SizedBox(height: 4),
                Text(advice, style: textTheme.bodyLarge),
              ],
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (emergency)
                  FilledButton(
                    onPressed: () =>
                        context.go('/pets/${pet.id}/alerts/${alert.id}'),
                    child: Text(l10n.alertOpen),
                  )
                else ...[
                  FilledButton.tonal(
                    onPressed: () => context.go(
                      '/pets/${pet.id}/redflags?entry=alert&alert=${alert.id}',
                    ),
                    child: Text(l10n.alertDoRedFlag),
                  ),
                  OutlinedButton(
                    onPressed: () => ref
                        .read(checkInRepositoryProvider)
                        .acknowledge(alert.id),
                    child: Text(l10n.alertAcknowledge),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
