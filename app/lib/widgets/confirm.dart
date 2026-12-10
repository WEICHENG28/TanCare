import 'package:material_ui/material_ui.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Two separate confirmations before an irreversible action
/// (F0.1 AC4, F0.8 AC2). Returns `true` only if both are accepted.
Future<bool> confirmTwice(
  BuildContext context, {
  required String firstTitle,
  required String firstBody,
  required String secondTitle,
  required String secondBody,
  required String confirmLabel,
}) async {
  final l10n = AppLocalizations.of(context);
  final first = await _ask(
    context,
    title: firstTitle,
    body: firstBody,
    confirm: l10n.continueAction,
    cancel: l10n.cancel,
  );
  if (!first || !context.mounted) return false;
  return await _ask(
    context,
    title: secondTitle,
    body: secondBody,
    confirm: confirmLabel,
    cancel: l10n.cancel,
    destructive: true,
  );
}

Future<bool> _ask(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
  required String cancel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  )
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirm),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
