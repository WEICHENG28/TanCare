import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// One switch per data use, each revocable (F0.8 AC4, S8, PRIVACY §2).
class ConsentPage extends ConsumerWidget {
  /// Creates the page.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final consents = ref.watch(consentsProvider).value ?? const {};
    final texts = {
      ConsentPurpose.photoDonation: (
        l10n.consentPhotoDonation,
        l10n.consentPhotoDonationHelp,
      ),
      ConsentPurpose.caseSharing: (
        l10n.consentCaseSharing,
        l10n.consentCaseSharingHelp,
      ),
      ConsentPurpose.cloudBackup: (
        l10n.consentCloudBackup,
        l10n.consentCloudBackupHelp,
      ),
      ConsentPurpose.llmCloud: (l10n.consentLlmCloud, l10n.consentLlmCloudHelp),
      ConsentPurpose.crashReports: (
        l10n.consentCrashReports,
        l10n.consentCrashReportsHelp,
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.consentTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.consentIntro),
            ),
            for (final purpose in ConsentPurpose.values)
              SwitchListTile(
                title: Text(texts[purpose]!.$1),
                subtitle: Text(texts[purpose]!.$2),
                value: consents[purpose] ?? false,
                onChanged: (granted) =>
                    purpose == ConsentPurpose.photoDonation && !granted
                    // Withdrawing also deletes queued contributions (S8).
                    ? ref.read(contributionRepositoryProvider).withdraw()
                    : ref
                          .read(settingsRepositoryProvider)
                          .setConsent(purpose, granted: granted),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.consentPolicyVersion(privacyPolicyVersion),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
