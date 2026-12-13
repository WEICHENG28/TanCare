import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tancare/core/app_info.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/features/alerts/alert_widgets.dart'
    show openUrlProvider;
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:tancare/widgets/confirm.dart';
import 'package:triage_engine/triage_engine.dart' show ContentMode;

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
    try {
      await ref.read(reminderSchedulerProvider).cancelAll();
    } on Object {
      // The data is gone either way; a stale notice only says "check in".
    }
    final dir = await ref.read(exportDirProvider.future);
    for (final entry in dir.listSync()) {
      entry.deleteSync(recursive: true);
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAllDone)));
    if (mounted) context.go('/');
  }

  Future<void> _setReminder(ReminderSetting setting) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final scheduler = ref.read(reminderSchedulerProvider);
    var next = setting;
    try {
      if (setting.enabled) {
        if (!await scheduler.requestPermission()) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.reminderPermissionDenied)),
          );
          next = ReminderSetting(
            enabled: false,
            hour: setting.hour,
            minute: setting.minute,
          );
        } else {
          await scheduler.scheduleDaily(
            hour: setting.hour,
            minute: setting.minute,
            title: l10n.reminderNotificationTitle,
            body: l10n.reminderNotificationBody,
          );
        }
      }
      if (!next.enabled) await scheduler.cancel();
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.reminderPermissionDenied)),
      );
      next = ReminderSetting(
        enabled: false,
        hour: setting.hour,
        minute: setting.minute,
      );
    }
    await ref.read(settingsRepositoryProvider).setReminder(next);
  }

  Future<void> _pickReminderTime(ReminderSetting current) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (time == null || !mounted) return;
    await _setReminder(
      ReminderSetting(
        enabled: current.enabled,
        hour: time.hour,
        minute: time.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final internal = ref.watch(contentModeProvider) == ContentMode.debug;
    final reminder = ref.watch(reminderProvider).value ?? ReminderSetting.off;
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
            _Header(l10n.reminderTitle),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: Text(l10n.reminderTitle),
              subtitle: Text(l10n.reminderHelp),
              value: reminder.enabled,
              onChanged: (on) => _setReminder(
                ReminderSetting(
                  enabled: on,
                  hour: reminder.hour,
                  minute: reminder.minute,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(l10n.reminderTime),
              subtitle: Text(
                MaterialLocalizations.of(context).formatTimeOfDay(
                  TimeOfDay(hour: reminder.hour, minute: reminder.minute),
                ),
              ),
              onTap: () => _pickReminderTime(reminder),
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
            ListTile(
              leading: const Icon(Icons.volunteer_activism_outlined),
              title: Text(l10n.settingsContribute),
              subtitle: Text(l10n.settingsContributeHelp),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/settings/contributions'),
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
            const Divider(),
            _Header(l10n.aboutTitle),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.aboutVersion(appVersion)),
              subtitle: Text(
                internal ? l10n.aboutBuildInternal : l10n.aboutBuildTest,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.feedback_outlined),
              title: Text(l10n.feedbackTitle),
              subtitle: Text(l10n.feedbackHelp),
              onTap: () => ref.read(openUrlProvider)(feedbackUri),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.licensesTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: appVersion,
                applicationLegalese: l10n.licensesLegalese,
              ),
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
