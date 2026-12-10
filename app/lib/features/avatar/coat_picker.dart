import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/features/avatar/avatar_painter.dart';
import 'package:tancare/features/avatar/coat_colors.dart';
import 'package:tancare/features/timeline/timeline_page.dart'
    show choosePhotoSource;
import 'package:tancare/l10n/gen/app_localizations.dart';

/// Reads coat colours from photo bytes off the UI thread. Tests replace it.
final coatExtractorProvider =
    Provider<Future<List<String>?> Function(Uint8List)>(
      (ref) =>
          (bytes) => compute(extractCoatColors, bytes),
    );

/// The coat colour section of the pet form (F0.7 AC1).
class CoatColorPicker extends ConsumerStatefulWidget {
  /// Creates the picker.
  const new({
    required this.species,
    required this.colors,
    required this.onChanged,
    this.earType,
    super.key,
  });

  /// For the preview.
  final Species species;

  /// For the preview.
  final EarType? earType;

  /// Main colour, then an optional patch colour, as `#RRGGBB`.
  final List<String> colors;

  /// Called with the new colours.
  final ValueChanged<List<String>> onChanged;

  @override
  ConsumerState<CoatColorPicker> createState() => _CoatColorPickerState();
}

class _CoatColorPickerState extends ConsumerState<CoatColorPicker> {
  bool _reading = false;

  String? get _main => widget.colors.firstOrNull;
  String? get _patch => widget.colors.elementAtOrNull(1);

  void _set({required String? main, required String? patch}) {
    widget.onChanged([?main, if (main != null && patch != null) patch]);
  }

  Future<void> _fromPhoto() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final source = await choosePhotoSource(context);
    if (source == null || !mounted) return;
    final photo = await ref.read(photoPickerProvider).pick(source);
    if (photo == null || !mounted) return;
    setState(() => _reading = true);
    // The bytes go out of scope here: the photo is never stored (S8).
    final colors = await ref.read(coatExtractorProvider)(photo.bytes);
    if (!mounted) return;
    setState(() => _reading = false);
    if (colors == null || colors.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.petCoatPhotoFailed)));
      return;
    }
    _set(main: colors.first, patch: colors.elementAtOrNull(1));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final look = AvatarLook(
      species: widget.species,
      main: colorFromHex(_main) ?? defaultCoat(widget.species),
      patch: colorFromHex(_patch),
      earType: widget.earType,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.petCoatTitle, style: text.titleSmall),
        const SizedBox(height: 4),
        Text(l10n.petCoatHelp),
        const SizedBox(height: 12),
        Center(
          child: Semantics(
            label: l10n.petCoatPreview,
            image: true,
            child: ExcludeSemantics(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: CustomPaint(painter: AvatarPainter(look)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(l10n.petCoatMain, style: text.labelLarge),
        const SizedBox(height: 8),
        _Swatches(
          selected: _main,
          noneLabel: l10n.petCoatDefault,
          noneColor: defaultCoat(widget.species),
          onSelected: (hex) => _set(main: hex, patch: _patch),
        ),
        const SizedBox(height: 12),
        Text(l10n.petCoatPatch, style: text.labelLarge),
        const SizedBox(height: 8),
        _Swatches(
          selected: _patch,
          noneLabel: l10n.petCoatNone,
          onSelected: (hex) => _set(
            main: _main ?? hexFromColor(defaultCoat(widget.species)),
            patch: hex,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _reading ? null : _fromPhoto,
          icon: _reading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.colorize_outlined),
          label: Text(l10n.petCoatFromPhoto),
        ),
        const SizedBox(height: 4),
        Text(l10n.petCoatFromPhotoNote, style: text.bodySmall),
      ],
    );
  }
}

/// A row of colour circles; the first is "none" ([noneLabel]).
class _Swatches extends StatelessWidget {
  const new({
    required this.selected,
    required this.noneLabel,
    required this.onSelected,
    this.noneColor,
  });

  final String? selected;
  final String noneLabel;
  final Color? noneColor;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final custom = selected != null && presetCode(selected!) == null;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Swatch(
          label: noneLabel,
          color: noneColor,
          selected: selected == null,
          onTap: () => onSelected(null),
        ),
        if (custom)
          _Swatch(
            label: l10n.petCoatPhotoColor,
            color: colorFromHex(selected),
            selected: true,
            onTap: () {},
          ),
        for (final (code, color) in coatPresets)
          _Swatch(
            label: l10n.coatName(code),
            color: color,
            selected: selected == hexFromColor(color),
            onTap: () => onSelected(hexFromColor(color)),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const new({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;

  /// `null` draws an empty, crossed circle.
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = color;
    final light = fill == null || fill.computeLuminance() > 0.5;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: fill ?? scheme.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outline,
                width: selected ? 3 : 1,
              ),
            ),
            child: selected
                ? Icon(Icons.check, color: light ? Colors.black : Colors.white)
                : fill == null
                ? Icon(Icons.block, color: scheme.outline, size: 20)
                : null,
          ),
        ),
      ),
    );
  }
}

/// Names for the preset coat colours.
extension CoatLabels on AppLocalizations {
  /// The name of preset [code].
  String coatName(String code) => switch (code) {
    'white' => coatWhite,
    'cream' => coatCream,
    'fawn' => coatFawn,
    'orange' => coatOrange,
    'golden' => coatGolden,
    'agouti' => coatAgouti,
    'chocolate' => coatChocolate,
    'lilac' => coatLilac,
    'grey' => coatGrey,
    'black' => coatBlack,
    'green' => coatGreen,
    _ => coatBlue,
  };
}
