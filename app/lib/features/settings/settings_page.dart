import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:tancare/widgets/confirm.dart';

/// Folder for export archives (inside the app's temporary directory, which
/// "delete all data" also empties).
final exportDirProvider = FutureProvider<Directory>((ref) async {
  final tmp = await getTemporaryDirectory();
  return Directory(p.join(tmp.path, 'exports'))..createSync(recursive: true);
});

/// Hands an export file to the system share sheet. Overridden in tests.
final shareFileProvider = Provider<Future<void> Function(File file)>(
  (ref) => (file) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  },
);

/// Settings and data sovereignty (F0.8).
class SettingsPage extends ConsumerStatefulWidget {
  /// Creates the page.
  const new({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _busy = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final dir = await ref.read(exportDirProvider.future);
      final now = ref.read(idClockProvider).now();
      final file = await ref.read(exportServiceProvider).writeArchive(dir, now);
      await ref.read(shareFileProvider)(file);
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportDone)));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAll() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmTwice(
      context,
      firstTitle: l10n.deleteAllTitle,
      firstBody: l10n.deleteAllBody,
      secondTitle: l10n.deleteAllFinalTitle,
      secondBody: l10n.deleteAllFinalBody,
      confirmLabel: l10n.deletePermanently,
    );
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    await ref.read(databaseProvider).deleteEverything();
    final dir = await ref.read(exportDirProvider.future);
    for (final entry in dir.listSync()) {
      entry.deleteSync(recursive: true);
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAllDone)));
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final choice = ref.watch(languageProvider).value ?? LanguageChoice.system;
    final labels = {
      LanguageChoice.system: l10n.languageSystem,
      LanguageChoice.zhTw: l10n.languageZhTw,
      LanguageChoice.en: l10n.languageEn,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            _Header(l10n.languageTitle),
            RadioGroup<LanguageChoice>(
              groupValue: choice,
              onChanged: (v) {
                if (v != null) {
                  unawaited(
                    ref.read(settingsRepositoryProvider).setLanguage(v),
                  );
                }
              },
              child: Column(
                children: [
                  for (final c in LanguageChoice.values)
                    RadioListTile<LanguageChoice>(
                      value: c,
                      title: Text(labels[c]!),
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.format_size),
              title: Text(l10n.textSizeTitle),
              subtitle: Text(l10n.textSizeFollowsSystem),
            ),
            const Divider(),
            _Header(l10n.privacyTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(l10n.privacySummary, style: textTheme.bodyMedium),
            ),
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: Text(l10n.consentTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/settings/consent'),
            ),
            const Divider(),
            _Header(l10n.dataTitle),
            ListTile(
              leading: const Icon(Icons.ios_share),
              title: Text(l10n.exportTitle),
              subtitle: Text(l10n.exportHelp),
              enabled: !_busy,
              onTap: _export,
            ),
            ListTile(
              leading: Icon(
                Icons.delete_forever_outlined,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(l10n.deleteAllTitle),
              subtitle: Text(l10n.deleteAllHelp),
              enabled: !_busy,
              onTap: _deleteAll,
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}
