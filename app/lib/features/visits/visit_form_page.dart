import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/clinics.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/data/visit_repository.dart';
import 'package:tancare/features/clinics/clinic_list_page.dart';
import 'package:tancare/features/timeline/timeline_page.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Records or edits a vet visit (F0.5 AC2). Everything is the owner's own
/// account; the app adds no assessment or medicine information (S2, S9).
class VisitFormPage extends ConsumerStatefulWidget {
  /// Creates the page; [visitId] null records a new visit.
  const new({required this.petId, this.visitId, super.key});

  /// The pet.
  final String petId;

  /// The visit being edited.
  final String? visitId;

  @override
  ConsumerState<VisitFormPage> createState() => _VisitFormPageState();
}

class _MedFields {
  new([String name = '', String instructions = ''])
    : name = TextEditingController(text: name),
      instructions = TextEditingController(text: instructions);

  final TextEditingController name;
  final TextEditingController instructions;

  void dispose() {
    name.dispose();
    instructions.dispose();
  }
}

class _VisitFormPageState extends ConsumerState<VisitFormPage> {
  final _clinic = TextEditingController();
  final _vet = TextEditingController();
  final _reason = TextEditingController();
  final _explanation = TextEditingController();
  final _vetSaid = TextEditingController();
  final List<_MedFields> _meds = [];
  final List<String> _keptPhotoIds = [];
  final List<String> _removedPhotoIds = [];
  final List<PhotoDraft> _newPhotos = [];
  late DateTime _date;
  Clinic? _pickedClinic;
  bool _loading = true;
  bool _missing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _date = ref.read(idClockProvider).now().toLocal();
    unawaited(_load());
  }

  Future<void> _load() async {
    final id = widget.visitId;
    if (id != null) {
      final visit = await ref.read(visitRepositoryProvider).load(id);
      if (!mounted) return;
      if (visit == null) {
        setState(() {
          _missing = true;
          _loading = false;
        });
        return;
      }
      final row = visit.row;
      _date = row.visitedAt.toLocal();
      _clinic.text = row.clinicName ?? '';
      _vet.text = row.vetName ?? '';
      _reason.text = row.reason ?? '';
      _explanation.text = row.vetExplanation ?? '';
      _vetSaid.text = row.ownerReportedDiagnosis ?? '';
      if (row.clinicId case final clinicId?) {
        final list = await ref.read(clinicListProvider.future);
        _pickedClinic = list?.clinics
            .where((c) => c.id == clinicId)
            .firstOrNull;
      }
      for (final m in visit.medications) {
        _meds.add(_MedFields(m.nameAsPrescribed, m.instructionsAsGiven ?? ''));
      }
      _keptPhotoIds.addAll(visit.photos.map((p) => p.id));
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in [_clinic, _vet, _reason, _explanation, _vetSaid]) {
      c.dispose();
    }
    for (final m in _meds) {
      m.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pet = ref.watch(petProvider(widget.petId)).value;
    final editing = widget.visitId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? l10n.visitTitleEdit : l10n.visitTitleNew),
        actions: [
          if (editing && !_missing)
            IconButton(
              tooltip: l10n.visitDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _missing
          ? Center(child: Text(l10n.visitNotFound))
          : _form(context, l10n, pet),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, Pet? pet) {
    final dates = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.visitIntro),
        const SizedBox(height: 16),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event),
          title: Text(l10n.visitDate),
          subtitle: Text(dates.formatMediumDate(_date)),
          onTap: _pickDate,
        ),
        TextField(
          controller: _clinic,
          decoration: InputDecoration(labelText: l10n.visitClinic),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: pet == null ? null : () => _pickClinic(pet),
            icon: const Icon(Icons.local_hospital_outlined),
            label: Text(l10n.visitPickClinic),
          ),
        ),
        TextField(
          controller: _vet,
          decoration: InputDecoration(labelText: l10n.visitVet),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _reason,
          decoration: InputDecoration(labelText: l10n.visitReason),
          maxLines: null,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _explanation,
          decoration: InputDecoration(labelText: l10n.visitExplanation),
          maxLines: null,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _vetSaid,
          decoration: InputDecoration(labelText: l10n.visitVetSaid),
          maxLines: null,
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(l10n.visitMeds, style: text.titleMedium),
        ),
        Text(l10n.visitMedsNote, style: text.bodySmall),
        for (final (i, med) in _meds.indexed) ...[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    TextField(
                      controller: med.name,
                      decoration: InputDecoration(labelText: l10n.visitMedName),
                    ),
                    TextField(
                      controller: med.instructions,
                      decoration: InputDecoration(
                        labelText: l10n.visitMedInstructions,
                      ),
                      maxLines: null,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.visitRemoveMed,
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _meds.removeAt(i).dispose()),
              ),
            ],
          ),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => setState(() => _meds.add(_MedFields())),
            icon: const Icon(Icons.add),
            label: Text(l10n.visitAddMed),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(l10n.visitPhotos, style: text.titleMedium),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final id in _keptPhotoIds)
              _removable(
                l10n,
                PhotoThumbnail(photoId: id, size: 96),
                () => setState(() {
                  _keptPhotoIds.remove(id);
                  _removedPhotoIds.add(id);
                }),
              ),
            for (final photo in _newPhotos)
              _removable(
                l10n,
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    photo.bytes,
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                  ),
                ),
                () => setState(() => _newPhotos.remove(photo)),
              ),
            OutlinedButton.icon(
              onPressed: _addPhoto,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(l10n.addPhoto),
            ),
          ],
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l10n.save)),
      ],
    );
  }

  Widget _removable(AppLocalizations l10n, Widget child, VoidCallback remove) =>
      Stack(
        children: [
          child,
          PositionedDirectional(
            top: 0,
            end: 0,
            child: IconButton.filledTonal(
              tooltip: l10n.visitRemovePhoto,
              iconSize: 18,
              icon: const Icon(Icons.close),
              onPressed: remove,
            ),
          ),
        ],
      );

  Future<void> _pickDate() async {
    final now = ref.read(idClockProvider).now().toLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked != null) {
      setState(
        () => _date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _date.hour,
          _date.minute,
        ),
      );
    }
  }

  Future<void> _pickClinic(Pet pet) async {
    final list = await ref.read(clinicListProvider.future);
    if (!mounted || list == null) return;
    final clinics = matchingClinics(list.clinics, species: pet.species);
    final picked = await showModalBottomSheet<Clinic>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final c in clinics)
              ListTile(
                title: Text(c.name),
                subtitle: Text(c.address),
                onTap: () => Navigator.pop(context, c),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    setState(() {
      _pickedClinic = picked;
      _clinic.text = picked.name;
    });
  }

  Future<void> _addPhoto() async {
    final source = await choosePhotoSource(context);
    if (source == null) return;
    final photo = await ref.read(photoPickerProvider).pick(source);
    if (photo == null || !mounted) return;
    setState(() => _newPhotos.add(photo));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final picked = _pickedClinic;
    await ref
        .read(visitRepositoryProvider)
        .save(
          petId: widget.petId,
          id: widget.visitId,
          draft: VisitDraft(
            visitedAt: _date,
            clinicId: picked != null && picked.name == _clinic.text.trim()
                ? picked.id
                : null,
            clinicName: _clinic.text,
            vetName: _vet.text,
            reason: _reason.text,
            vetExplanation: _explanation.text,
            ownerReportedDiagnosis: _vetSaid.text,
            medications: [
              for (final m in _meds)
                MedicationDraft(
                  nameAsPrescribed: m.name.text,
                  instructionsAsGiven: m.instructions.text,
                ),
            ],
          ),
          addPhotos: _newPhotos,
          removePhotoIds: _removedPhotoIds,
        );
    for (final id in _removedPhotoIds) {
      ref.invalidate(photoProvider(id));
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.visitSaved)));
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.visitDelete),
        content: Text(l10n.visitDeleteConfirm),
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
    await ref.read(visitRepositoryProvider).deleteVisit(widget.visitId!);
    messenger.showSnackBar(SnackBar(content: Text(l10n.visitDeleted)));
    if (mounted) context.pop();
  }
}
