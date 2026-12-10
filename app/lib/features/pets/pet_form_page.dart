import 'dart:async';

import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/avatar/coat_picker.dart';
import 'package:tancare/features/pets/pet_labels.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';

/// How the birth date is entered.
enum BirthInput {
  /// An exact date.
  date,

  /// An estimated age in years and months (F0.1 AC2).
  estimate,

  /// Not known.
  unknown,
}

/// Create or edit a pet (F0.1 AC1–AC2).
class PetFormPage extends ConsumerStatefulWidget {
  /// Creates the page; [petId] edits an existing pet.
  const new({super.key, this.petId});

  /// Pet to edit, or `null` to create one.
  final String? petId;

  @override
  ConsumerState<PetFormPage> createState() => _PetFormPageState();
}

class _PetFormPageState extends ConsumerState<PetFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _years = TextEditingController();
  final _months = TextEditingController();
  final _conditions = TextEditingController();
  final _allergies = TextEditingController();

  Species _species = Species.rabbit;
  HamsterKind? _hamsterKind;
  SizeClass? _sizeClass;
  EarType? _earType;
  Sex _sex = Sex.unknown;
  Neutered _neutered = Neutered.unknown;
  BirthInput _birthInput = BirthInput.unknown;
  DateTime? _birthDate;
  List<String> _coat = const [];
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final id = widget.petId;
    if (id != null) {
      _loading = true;
      unawaited(
        ref.read(petRepositoryProvider).find(id).then((pet) {
          if (!mounted) return;
          setState(() {
            if (pet != null) _fill(pet);
            _loading = false;
          });
        }),
      );
    }
  }

  void _fill(Pet pet) {
    final today = ref.read(idClockProvider).now();
    _name.text = pet.name;
    _species = pet.species;
    _hamsterKind = fromCode(HamsterKind.values, pet.subspeciesOrBreed);
    if (_hamsterKind == null) _breed.text = pet.subspeciesOrBreed ?? '';
    _sizeClass = pet.sizeClass;
    _earType = pet.earType;
    _sex = pet.sex;
    _neutered = pet.neutered;
    _conditions.text = pet.chronicConditions.join('\n');
    _allergies.text = pet.allergies ?? '';
    _coat = pet.coatColors;
    _birthDate = pet.birthDate;
    final birth = pet.birthDate;
    if (birth == null) {
      _birthInput = BirthInput.unknown;
    } else if (pet.birthDateEstimated) {
      final (:years, :months) = calendarAge(birth, today);
      _birthInput = BirthInput.estimate;
      _years.text = '$years';
      _months.text = '$months';
    } else {
      _birthInput = BirthInput.date;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _breed, _years, _months, _conditions, _allergies]) {
      c.dispose();
    }
    super.dispose();
  }

  PetDraft _draft() {
    final today = ref.read(idClockProvider).now();
    final (birthDate, estimated) = switch (_birthInput) {
      BirthInput.date => (_birthDate, false),
      BirthInput.estimate => (
        birthDateFromEstimatedAge(
          today,
          int.tryParse(_years.text) ?? 0,
          int.tryParse(_months.text) ?? 0,
        ),
        true,
      ),
      BirthInput.unknown => (null, false),
    };
    final rabbit = _species == Species.rabbit;
    return PetDraft(
      name: _name.text,
      species: _species,
      subspeciesOrBreed: _species == Species.hamster
          ? _hamsterKind?.code
          : _breed.text,
      sizeClass: rabbit ? _sizeClass : null,
      earType: rabbit ? _earType : null,
      birthDate: birthDate,
      birthDateEstimated: estimated,
      sex: _sex,
      neutered: _neutered,
      chronicConditions: [
        for (final line in _conditions.text.split('\n'))
          if (line.trim().isNotEmpty) line.trim(),
      ],
      allergies: _allergies.text,
      coatColors: _coat,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final repo = ref.read(petRepositoryProvider);
    final id = widget.petId;
    final savedId = id == null
        ? await repo.create(_draft())
        : await repo.update(id, _draft()).then((_) => id);
    if (mounted) context.go('/pets/$savedId');
  }

  Future<void> _pickDate() async {
    final today = ref.read(idClockProvider).now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? today,
      firstDate: DateTime.utc(today.year - 40),
      lastDate: today,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editing = widget.petId != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? l10n.petEditTitle : l10n.petAdd)),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [..._fields(l10n), const SizedBox(height: 24)],
                ),
              ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _saving || _loading ? null : _save,
            child: Text(l10n.save),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(AppLocalizations l10n) {
    const gap = SizedBox(height: 16);
    return [
      TextFormField(
        controller: _name,
        maxLength: 60,
        decoration: InputDecoration(labelText: l10n.petName),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? l10n.petNameRequired : null,
      ),
      gap,
      _dropdown<Species>(
        label: l10n.petSpecies,
        value: _species,
        values: Species.values,
        labelOf: l10n.species,
        onChanged: (v) => setState(() => _species = v ?? Species.other),
      ),
      if (!_species.supportedInCurrentPhase)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l10n.speciesNotSupportedNote),
        ),
      gap,
      if (_species == Species.hamster)
        _dropdown<HamsterKind>(
          label: l10n.petHamsterKind,
          value: _hamsterKind,
          values: HamsterKind.values,
          labelOf: l10n.hamsterKind,
          onChanged: (v) => setState(() => _hamsterKind = v),
        )
      else
        TextFormField(
          controller: _breed,
          maxLength: 60,
          decoration: InputDecoration(labelText: l10n.petBreed),
        ),
      if (_species == Species.rabbit) ...[
        gap,
        _dropdown<SizeClass>(
          label: l10n.petSizeClass,
          value: _sizeClass,
          values: SizeClass.values,
          labelOf: l10n.sizeClass,
          onChanged: (v) => setState(() => _sizeClass = v),
        ),
        gap,
        _dropdown<EarType>(
          label: l10n.petEarType,
          value: _earType,
          values: EarType.values,
          labelOf: l10n.earType,
          onChanged: (v) => setState(() => _earType = v),
        ),
      ],
      gap,
      Text(l10n.petBirth, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      SegmentedButton<BirthInput>(
        segments: [
          ButtonSegment(value: BirthInput.date, label: Text(l10n.birthDate)),
          ButtonSegment(
            value: BirthInput.estimate,
            label: Text(l10n.birthEstimate),
          ),
          ButtonSegment(
            value: BirthInput.unknown,
            label: Text(l10n.valueUnknown),
          ),
        ],
        selected: {_birthInput},
        onSelectionChanged: (s) => setState(() => _birthInput = s.first),
      ),
      const SizedBox(height: 8),
      ..._birthFields(l10n),
      gap,
      _dropdown<Sex>(
        label: l10n.petSex,
        value: _sex,
        values: Sex.values,
        labelOf: l10n.sex,
        onChanged: (v) => setState(() => _sex = v ?? Sex.unknown),
      ),
      gap,
      _dropdown<Neutered>(
        label: l10n.petNeutered,
        value: _neutered,
        values: Neutered.values,
        labelOf: l10n.neutered,
        onChanged: (v) => setState(() => _neutered = v ?? Neutered.unknown),
      ),
      gap,
      TextFormField(
        controller: _conditions,
        minLines: 2,
        maxLines: 6,
        decoration: InputDecoration(
          labelText: l10n.petChronicConditions,
          helperText: l10n.petChronicConditionsHelp,
          helperMaxLines: 3,
        ),
      ),
      gap,
      TextFormField(
        controller: _allergies,
        decoration: InputDecoration(labelText: l10n.petAllergies),
      ),
      const SizedBox(height: 24),
      CoatColorPicker(
        species: _species,
        earType: _species == Species.rabbit ? _earType : null,
        colors: _coat,
        onChanged: (colors) => setState(() => _coat = colors),
      ),
    ];
  }

  List<Widget> _birthFields(AppLocalizations l10n) {
    switch (_birthInput) {
      case BirthInput.date:
        final date = _birthDate;
        return [
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event),
            label: Text(
              date == null
                  ? l10n.birthDatePick
                  : MaterialLocalizations.of(context).formatCompactDate(date),
            ),
          ),
        ];
      case BirthInput.estimate:
        return [
          Row(
            children: [
              Expanded(child: _numberField(_years, l10n.ageYearsLabel, 40)),
              const SizedBox(width: 16),
              Expanded(child: _numberField(_months, l10n.ageMonthsLabel, 11)),
            ],
          ),
          const SizedBox(height: 8),
          Text(l10n.birthEstimateNote),
        ];
      case BirthInput.unknown:
        return const [];
    }
  }

  Widget _numberField(TextEditingController c, String label, int max) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: c,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        final n = int.tryParse(v ?? '') ?? 0;
        return n > max ? l10n.numberTooLarge(max) : null;
      },
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<T> values,
    required String Function(T) labelOf,
    required ValueChanged<T?> onChanged,
  }) => DropdownButtonFormField<T>(
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final v in values)
        DropdownMenuItem(value: v, child: Text(labelOf(v))),
    ],
    onChanged: onChanged,
  );
}
