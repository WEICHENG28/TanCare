import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/core/providers.dart';
import 'package:tancare/data/avatar_status.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/avatar/avatar_painter.dart';
import 'package:tancare/features/avatar/coat_colors.dart';
import 'package:tancare/l10n/gen/app_localizations.dart';
import 'package:triage_engine/triage_engine.dart';

/// Whether avatars animate. Tests turn it off so frames settle; the
/// system's reduce-motion setting turns it off too.
final avatarMotionProvider = Provider<bool>((ref) => true);

/// One animation loop.
const avatarLoop = Duration(seconds: 4);

/// [pet]'s life stage today, or unknown without a table or birth date.
LifeStage petLifeStage(WidgetRef ref, Pet pet) {
  final table = ref.watch(lifeStageTableProvider).value;
  final days = pet.ageInDays(ref.watch(idClockProvider).now());
  return table
          ?.lookup(
            LifeStageQuery(
              species: pet.species.code,
              ageInDays: days,
              subspecies: pet.subspeciesOrBreed,
              sizeClass: pet.sizeClass?.code,
            ),
          )
          .stage ??
      LifeStage.unknown;
}

/// How [pet] looks in [mood], for [stage].
AvatarLook avatarLookFor(
  Pet pet,
  AvatarMood mood,
  LifeStage stage,
) => AvatarLook(
  species: pet.species,
  main: colorFromHex(pet.coatColors.firstOrNull) ?? defaultCoat(pet.species),
  patch: colorFromHex(pet.coatColors.elementAtOrNull(1)),
  earType: pet.earType,
  lifeStage: stage,
  pose: mood == AvatarMood.unwell ? AvatarPose.resting : AvatarPose.standing,
  bandage: mood == AvatarMood.recovering,
  glow: mood == AvatarMood.attention,
);

/// Labels for avatar moods.
extension AvatarLabels on AppLocalizations {
  /// A short name for [mood].
  String avatarMood(AvatarMood mood) => switch (mood) {
    AvatarMood.normal => avatarMoodNormal,
    AvatarMood.recovering => avatarMoodRecovering,
    AvatarMood.attention => avatarMoodAttention,
    AvatarMood.unwell => avatarMoodUnwell,
    AvatarMood.emergency => avatarMoodEmergency,
  };
}

/// [pet]'s avatar in its current mood (F0.7). For a see-a-vet-now result
/// no character is drawn: a still warning badge stands in (S5).
class PetAvatar extends ConsumerWidget {
  /// Creates the avatar.
  const new({required this.pet, this.size = 96, super.key});

  /// The pet.
  final Pet pet;

  /// Width and height.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(avatarStatusProvider(pet.id)).value;
    if (status == null) return SizedBox.square(dimension: size);
    final label = l10n.avatarSemantics(pet.name, l10n.avatarMood(status.mood));
    if (status.mood == AvatarMood.emergency) {
      final scheme = Theme.of(context).colorScheme;
      return Semantics(
        label: label,
        child: ExcludeSemantics(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.warning_amber_rounded,
              size: size * 0.55,
              color: scheme.onErrorContainer,
            ),
          ),
        ),
      );
    }
    return AvatarFigure(
      look: avatarLookFor(pet, status.mood, petLifeStage(ref, pet)),
      size: size,
      framed: status.mood == AvatarMood.unwell,
      semanticLabel: label,
    );
  }
}

/// Draws a look, animated unless motion is off.
class AvatarFigure extends ConsumerStatefulWidget {
  /// Creates the figure.
  const new({
    required this.look,
    required this.semanticLabel,
    this.size = 96,
    this.framed = false,
    super.key,
  });

  /// What to draw.
  final AvatarLook look;

  /// Screen reader description.
  final String semanticLabel;

  /// Width and height.
  final double size;

  /// A red frame (24-hour and could-not-assess results).
  final bool framed;

  @override
  ConsumerState<AvatarFigure> createState() => _AvatarFigureState();
}

class _AvatarFigureState extends ConsumerState<AvatarFigure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: avatarLoop,
  );

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final moving =
        ref.watch(avatarMotionProvider) &&
        !MediaQuery.disableAnimationsOf(context);
    if (moving && !_loop.isAnimating) {
      _loop.repeat();
    } else if (!moving && _loop.isAnimating) {
      _loop
        ..stop()
        ..value = 0;
    }
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: widget.semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
            border: widget.framed
                ? Border.all(color: scheme.error, width: widget.size / 32 + 1)
                : null,
          ),
          child: ClipOval(
            child: AnimatedBuilder(
              animation: _loop,
              builder: (context, _) => CustomPaint(
                painter: AvatarPainter(widget.look, phase: _loop.value),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The avatar with its mood on the pet's profile; opens the avatar page.
class AvatarHeader extends ConsumerWidget {
  /// Creates the header.
  const new({required this.pet, super.key});

  /// The pet.
  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final mood = ref.watch(avatarStatusProvider(pet.id)).value?.mood;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/pets/${pet.id}/avatar'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              PetAvatar(pet: pet, size: 88),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (mood != null)
                      Text(l10n.avatarMood(mood), style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(l10n.avatarOnlyRecords, style: text.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
