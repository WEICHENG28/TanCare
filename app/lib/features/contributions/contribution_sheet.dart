import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/contribution_repository.dart';
import 'package:tancare/data/database.dart';
import 'package:tancare/data/settings_repository.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Adds [photo] to the contribution list, or edits its vet statement when
/// [existing] is given (M0.10, ADR 0010). Without `photo_donation` consent
/// it explains where to agree instead (S8).
Future<void> contributePhoto(
  BuildContext context,
  WidgetRef ref,
  PhotoRow photo, {
  PhotoContributionRow? existing,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final consented =
      ref.read(consentsProvider).value?[ConsentPurpose.photoDonation] ?? false;
  if (!consented) {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.contributePhoto),
        content: Text(l10n.contributeNeedConsent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.contributeOpenSettings),
          ),
        ],
      ),
    );
    if (open ?? false) await router.push('/settings/contributions');
    return;
  }
  var initial = existing?.vetSaid;
  if (existing == null && photo.visitId != null) {
    final visit = await ref.read(visitRepositoryProvider).load(photo.visitId!);
    initial = visit?.row.ownerReportedDiagnosis ?? visit?.row.vetExplanation;
  }
  if (!context.mounted) return;
  final vetSaid = await showDialog<String>(
    context: context,
    builder: (context) =>
        _ContributionDialog(initial: initial, editing: existing != null),
  );
  if (vetSaid == null) return;
  final repo = ref.read(contributionRepositoryProvider);
  if (existing != null) {
    await repo.updateStatement(
      existing.id,
      visitId: existing.visitId,
      vetSaid: vetSaid,
    );
  } else {
    await repo.add(photo.id, vetSaid: vetSaid);
    messenger.showSnackBar(SnackBar(content: Text(l10n.contributeAdded)));
  }
}

class _ContributionDialog extends StatefulWidget {
  const new({required this.initial, required this.editing});

  final String? initial;
  final bool editing;

  @override
  State<_ContributionDialog> createState() => _ContributionDialogState();
}

class _ContributionDialogState extends State<_ContributionDialog> {
  late final TextEditingController _text = TextEditingController(
    text: scrubPersonalText(widget.initial) ?? '',
  );
  late bool _confirmed = widget.editing;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.editing ? l10n.contributeEdit : l10n.contributePhoto),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.editing)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _confirmed,
                title: Text(l10n.contributeNoPersonalInfo),
                onChanged: (value) =>
                    setState(() => _confirmed = value ?? false),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _text,
              maxLength: maxVetSaidLength,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: l10n.contributeVetSaid,
                helperText: l10n.contributeVetSaidHelp,
                helperMaxLines: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _confirmed
              ? () => Navigator.pop(context, _text.text)
              : null,
          child: Text(widget.editing ? l10n.save : l10n.contributeAdd),
        ),
      ],
    );
  }
}
