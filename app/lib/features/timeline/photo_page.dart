import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/features/contributions/contribution_sheet.dart';
import 'package:tancare/features/timeline/timeline_page.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// One stored photo, full size, with delete.
class PhotoPage extends ConsumerWidget {
  /// Creates the page.
  const new({required this.photoId, super.key});

  /// The photo.
  final String photoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final photo = ref.watch(photoProvider(photoId));
    final contribution = ref.watch(contributionForPhotoProvider(photoId)).value;
    // Loaded here so the contribute button knows the consent at once.
    ref.watch(consentsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.timelinePhoto),
        actions: [
          if (photo.value != null)
            IconButton(
              tooltip: l10n.photoDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref),
            ),
        ],
      ),
      body: switch (photo) {
        AsyncData(value: final row?) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InteractiveViewer(
              child: Image.memory(row.bytes, semanticLabel: row.caption),
            ),
            if (row.caption case final caption?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(caption),
              ),
            const SizedBox(height: 16),
            switch (contribution) {
              null => OutlinedButton.icon(
                onPressed: () => contributePhoto(context, ref, row),
                icon: const Icon(Icons.volunteer_activism_outlined),
                label: Text(l10n.contributePhoto),
              ),
              PhotoContributionRow(status: 'sent', :final packageId) =>
                ListTile(
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(l10n.contributePhotoSent(packageId ?? '')),
                ),
              final queued => ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(l10n.contributePhotoQueued),
                trailing: TextButton(
                  onPressed: () =>
                      contributePhoto(context, ref, row, existing: queued),
                  child: Text(l10n.contributeEdit),
                ),
              ),
            },
          ],
        ),
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
        _ => Center(child: Text(l10n.visitNotFound)),
      },
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.photoDelete),
        content: Text(l10n.photoDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deletePermanently),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(visitRepositoryProvider).deletePhoto(photoId);
    ref.invalidate(photoProvider(photoId));
    messenger.showSnackBar(SnackBar(content: Text(l10n.photoDeleted)));
    router.pop();
  }
}
