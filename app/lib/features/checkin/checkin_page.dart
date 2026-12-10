import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/checkin_items.dart';
import 'package:tancare/data/checkin_repository.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/checkin/checkin_labels.dart';
import 'package:tancare/features/checkin/feces_pictures.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// Daily check-in (F0.2). Every item is a tap; weight is optional.
class CheckInPage extends ConsumerWidget {
  /// Creates the page.
  const new({required this.petId, super.key});

  /// The pet's ID.
  final String petId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(petProvider(petId))) {
      AsyncData(value: final Pet pet) => _CheckInForm(pet: pet),
      AsyncData() => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.petNotFound)),
      ),
      AsyncError() => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.loadError)),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _CheckInForm extends ConsumerStatefulWidget {
  const new({required this.pet});

  final Pet pet;

  @override
  ConsumerState<_CheckInForm> createState() => _CheckInFormState();
}

class _CheckInFormState extends ConsumerState<_CheckInForm> {
  final Map<CheckInItem, int> _choices = {};
  RabbitFecesForm? _form;
  final _weight = TextEditingController();
  bool _backfill = false;
  DateTime? _observedAt;
  String? _error;
  String? _weightError;
  bool _saving = false;

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  DateTime _now() => ref.read(idClockProvider).now().toLocal();

  Future<void> _pickTime() async {
    final now = _now();
    final earliest = now.subtract(backfillLimit);
    final current = _observedAt ?? now.subtract(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(earliest.year, earliest.month, earliest.day),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;
    setState(() {
      _observedAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  List<ObservationInput>? _inputs(AppLocalizations l10n) {
    final inputs = [
      for (final MapEntry(key: item, :value) in _choices.entries)
        ObservationInput(
          item.kind,
          valueNum: value.toDouble(),
          unit: item.unit,
        ),
      if (_form case final form?)
        ObservationInput(ObservationKind.fecesForm, valueCode: form.code),
    ];
    final weightText = _weight.text.trim();
    _weightError = null;
    if (weightText.isNotEmpty) {
      final grams = double.tryParse(weightText);
      if (grams == null || grams < 1 || grams > 20000) {
        _weightError = l10n.checkInWeightInvalid;
        return null;
      }
      inputs.add(
        ObservationInput(
          ObservationKind.weight,
          valueNum: grams,
          unit: ObservationUnit.grams,
        ),
      );
    }
    return inputs;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final inputs = _inputs(l10n);
    if (inputs == null) {
      setState(() => _error = null);
      return;
    }
    if (inputs.isEmpty) {
      setState(() => _error = l10n.checkInNothingSelected);
      return;
    }
    DateTime? backfilledAt;
    if (_backfill) {
      final now = _now();
      final at = _observedAt ?? now.subtract(const Duration(days: 1));
      if (at.isAfter(now) || at.isBefore(now.subtract(backfillLimit))) {
        setState(() => _error = l10n.checkInBackfillOutOfRange);
        return;
      }
      backfilledAt = at;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    final pet = widget.pet;
    final evaluate = pet.species.supportedInCurrentPhase;
    final rules = evaluate
        ? await ref.read(ruleSetProvider('${pet.species.code}.anomaly').future)
        : null;
    final outcome = await ref
        .read(checkInRepositoryProvider)
        .save(
          petId: pet.id,
          values: inputs,
          evaluate: evaluate,
          rules: rules,
          backfilledAt: backfilledAt,
        );
    if (!mounted) return;
    final emergency = outcome.newAlerts
        .where((a) => a.level == TriageLevel.emergency.code)
        .firstOrNull;
    if (emergency != null) {
      context.go('/pets/${pet.id}/alerts/${emergency.id}');
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.checkInSaved)));
    context.go('/pets/${pet.id}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final pet = widget.pet;
    final localizations = MaterialLocalizations.of(context);
    final shownTime = _observedAt ?? _now().subtract(const Duration(days: 1));
    final shownTimeOfDay = TimeOfDay.fromDateTime(shownTime);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkInTitle(pet.name))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final item in dailyItems(pet.species)) ...[
              Text(l10n.checkInItem(item), style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (item == CheckInItem.fecesForm)
                _FecesFormPicker(
                  selected: _form,
                  onSelected: (f) => setState(() => _form = f),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final value in item.choices)
                      ChoiceChip(
                        label: Text(l10n.choice(item, value)),
                        selected: _choices[item] == value,
                        onSelected: (on) => setState(() {
                          if (on) {
                            _choices[item] = value;
                          } else {
                            _choices.remove(item);
                          }
                        }),
                      ),
                  ],
                ),
              const SizedBox(height: 20),
            ],
            TextField(
              controller: _weight,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.checkInWeight,
                errorText: _weightError,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.checkInBackfill),
              subtitle: Text(l10n.checkInBackfillHelp),
              value: _backfill,
              onChanged: (v) => setState(() => _backfill = v),
            ),
            if (_backfill)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule),
                title: Text(l10n.checkInObservedAt),
                subtitle: Text(
                  '${localizations.formatShortDate(shownTime)} '
                  '${localizations.formatTimeOfDay(shownTimeOfDay)}',
                ),
                onTap: _pickTime,
              ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _FecesFormPicker extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  final RabbitFecesForm? selected;
  final ValueChanged<RabbitFecesForm?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final form in RabbitFecesForm.values)
              Semantics(
                button: true,
                selected: form == selected,
                label: l10n.fecesForm(form),
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onSelected(form == selected ? null : form),
                  child: Container(
                    width: 104,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: form == selected
                            ? scheme.primary
                            : scheme.outlineVariant,
                        width: form == selected ? 3 : 1,
                      ),
                      color: form == selected ? scheme.primaryContainer : null,
                    ),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            FecesSketch(form),
                            if (form == selected)
                              Icon(Icons.check_circle, color: scheme.primary),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(l10n.fecesForm(form), textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.fecesPictureNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
