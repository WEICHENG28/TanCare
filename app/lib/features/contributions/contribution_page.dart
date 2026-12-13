import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/app_info.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/features/avatar/pet_avatar.dart';
import 'package:tancare/features/contributions/contribution_sheet.dart';
import 'package:tancare/features/settings/settings_page.dart';
import 'package:tancare/features/timeline/timeline_page.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Photo contributions (M0.10, ADR 0010): consent, the queued photos, and
/// "pack and share". Nothing is uploaded; the owner sends the file.
class ContributionPage extends ConsumerStatefulWidget {
  /// Creates the page.
  const new({super.key});

  @override
  ConsumerState<ContributionPage> createState() => _ContributionPageState();
}

class _ContributionPageState extends ConsumerState<ContributionPage> {
  bool _busy = false;

  Future<void> _setConsent(bool granted, int queued) async {
    final repo = ref.read(contributionRepositoryProvider);
    if (granted) {
      await repo.grant();
      return;
    }
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.contributeWithdrawTitle),
        content: Text(l10n.contributeWithdrawBody(queued)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.contributeWithdraw),
          ),
        ],
      ),
    );
    if (ok ?? false) await repo.withdraw();
  }

  Future<void> _share(Map<String, String> stages) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final repo = ref.read(contributionRepositoryProvider);
      final package = await repo.build(
        appVersion: appVersion,
        lifeStages: stages,
      );
      if (package == null) return;
      final dir = await ref.read(exportDirProvider.future);
      final file = await repo.write(dir, package);
      await ref.read(shareFileProvider)(file);
      await repo.markSent(package);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.contributeShared(package.id))),
      );
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.contributeShareFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final consented =
        ref.watch(consentsProvider).value?[ConsentPurpose.photoDonation] ??
        false;
    final all = ref.watch(contributionsProvider).value ?? const [];
    final queued = [
      for (final c in all)
        if (c.status == 'queued') c,
    ];
    final sent = ref.watch(sentPackagesProvider).value ?? const [];
    final pets = ref.watch(petsProvider).value ?? const [];
    final stages = {
      for (final pet in pets) pet.id: petLifeStage(ref, pet).name,
    };
    final dateFormat = DateFormat.yMMMd(l10n.localeName);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.contributeTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.contributeIntro),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.contributeWeakLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: Text(l10n.contributeConsent),
              subtitle: Text(l10n.contributeConsentHelp),
              value: consented,
              onChanged: _busy ? null : (v) => _setConsent(v, queued.length),
            ),
            const Divider(),
            ListTile(
              title: Text(
                l10n.contributeQueued(queued.length),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (queued.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l10n.contributeEmpty),
              ),
            for (final item in queued) _QueuedTile(item: item),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: consented && queued.isNotEmpty && !_busy
                    ? () => _share(stages)
                    : null,
                icon: const Icon(Icons.ios_share),
                label: Text(l10n.contributeShare(queued.length)),
              ),
            ),
            if (sent.isNotEmpty) ...[
              const Divider(),
              ListTile(
                title: Text(
                  l10n.contributeSent,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(l10n.contributeSentHelp),
              ),
              for (final package in sent)
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: SelectableText(package.id),
                  subtitle: Text(
                    l10n.contributeSentItem(
                      dateFormat.format(package.sentAt.toLocal()),
                      package.count,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: MaterialLocalizations.of(context).copyButtonLabel,
                    icon: const Icon(Icons.copy),
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: package.id)),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QueuedTile extends ConsumerWidget {
  const new({required this.item});

  final PhotoContributionRow item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final photo = ref.watch(photoProvider(item.photoId)).value;
    return ListTile(
      leading: SizedBox.square(
        dimension: 56,
        child: photo == null
            ? const Icon(Icons.photo_outlined)
            : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  photo.bytes,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
      ),
      title: Text(
        item.vetSaid ?? l10n.contributeNoVetSaid,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: photo == null
          ? null
          : () => contributePhoto(context, ref, photo, existing: item),
      trailing: IconButton(
        tooltip: l10n.contributeRemove,
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: () =>
            ref.read(contributionRepositoryProvider).remove(item.id),
      ),
    );
  }
}
