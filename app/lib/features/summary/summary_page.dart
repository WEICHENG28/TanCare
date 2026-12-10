import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:tancare/core/providers.dart';
import 'package:tancare/features/settings/settings_page.dart';
import 'package:tancare/features/summary/visit_summary.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Makes the visit summary PDF on the phone and hands it to the share
/// sheet (F0.5 AC3, AC4). Nothing is uploaded by the app.
class SummaryPage extends ConsumerStatefulWidget {
  /// Creates the page.
  const new({required this.petId, super.key});

  /// The pet.
  final String petId;

  @override
  ConsumerState<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends ConsumerState<SummaryPage> {
  bool _busy = false;

  Future<void> _make() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final pet = await ref.read(petProvider(widget.petId).future);
      if (pet == null) throw StateError('no pet');
      final now = ref.read(idClockProvider).now();
      final data = await loadSummaryData(ref.read(databaseProvider), pet, now);
      final font = await ref.read(pdfFontProvider.future);
      final bytes = await buildSummaryPdf(data, l10n, font);
      final dir = await ref.read(exportDirProvider.future);
      final stamp = now
          .toUtc()
          .toIso8601String()
          .replaceAll(RegExp('[-:]'), '')
          .split('.')
          .first;
      final file = File(p.join(dir.path, 'tancare-summary-$stamp.pdf'));
      await file.writeAsBytes(bytes, flush: true);
      await ref.read(shareFileProvider)(file);
      messenger.showSnackBar(SnackBar(content: Text(l10n.summaryDone)));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.summaryFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pet = ref.watch(petProvider(widget.petId)).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.summaryTitle(pet?.name ?? ''))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.summaryIntro),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy || pet == null ? null : _make,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(_busy ? l10n.summaryWorking : l10n.summaryShare),
          ),
        ],
      ),
    );
  }
}
