import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:tancare/features/avatar/avatar_painter.dart';
import 'package:triage_engine/triage_engine.dart' show LifeStage;

/// Locks the look of every base model and state (F0.7, ADR 0008).
void main() {
  Future<void> grid(
    WidgetTester tester,
    List<AvatarLook> looks,
    String file, {
    double phase = 0,
  }) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: const Key('grid'),
            child: ColoredBox(
              color: const Color(0xFFF4F1EC),
              child: Wrap(
                children: [
                  for (final look in looks)
                    SizedBox.square(
                      dimension: 160,
                      child: CustomPaint(
                        painter: AvatarPainter(look, phase: phase),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(find.byKey(const Key('grid')), matchesGoldenFile(file));
  }

  testWidgets('every base model', (tester) async {
    await grid(tester, [
      for (final species in Species.values)
        AvatarLook(species: species, main: defaultCoat(species)),
      const AvatarLook(
        species: Species.rabbit,
        main: Color(0xFFF5F3EE),
        patch: Color(0xFF2E2B2A),
        earType: EarType.lop,
      ),
      const AvatarLook(
        species: Species.guineaPig,
        main: Color(0xFFEFE0C2),
        patch: Color(0xFFD98C4A),
      ),
    ], 'goldens/avatar_species.png');
  });

  testWidgets('states and life stages', (tester) async {
    const rabbit = AvatarLook(species: Species.rabbit, main: Color(0xFF9A7353));
    await grid(tester, [
      rabbit,
      const AvatarLook(
        species: Species.rabbit,
        main: Color(0xFF9A7353),
        glow: true,
      ),
      const AvatarLook(
        species: Species.rabbit,
        main: Color(0xFF9A7353),
        pose: AvatarPose.resting,
      ),
      const AvatarLook(
        species: Species.rabbit,
        main: Color(0xFF9A7353),
        bandage: true,
      ),
      const AvatarLook(
        species: Species.rabbit,
        main: Color(0xFF9A7353),
        lifeStage: LifeStage.juvenile,
      ),
      const AvatarLook(
        species: Species.rabbit,
        main: Color(0xFF9A7353),
        lifeStage: LifeStage.senior,
        patch: Color(0xFF2E2B2A),
      ),
      for (final species in [
        Species.hamster,
        Species.guineaPig,
        Species.tortoise,
        Species.parrot,
        Species.other,
      ]) ...[
        AvatarLook(
          species: species,
          main: defaultCoat(species),
          pose: AvatarPose.resting,
          bandage: true,
          lifeStage: LifeStage.juvenile,
        ),
      ],
    ], 'goldens/avatar_states.png');
  });

  testWidgets('an animation frame: blinking with a twitching ear', (
    tester,
  ) async {
    await grid(
      tester,
      [
        const AvatarLook(species: Species.rabbit, main: Color(0xFF9A7353)),
        const AvatarLook(
          species: Species.rabbit,
          main: Color(0xFF9A7353),
          earType: EarType.lop,
          glow: true,
        ),
        const AvatarLook(species: Species.parrot, main: Color(0xFF4F86C6)),
      ],
      'goldens/avatar_frame.png',
      phase: 0.65,
    );
    // Blink frame.
    final blink = AvatarPainter(
      const AvatarLook(species: Species.hamster, main: Color(0xFFD98C4A)),
      phase: 0.92,
    );
    expect(blink.shouldRepaint(AvatarPainter(blink.look)), isTrue);
    expect(
      blink.shouldRepaint(AvatarPainter(blink.look, phase: 0.92)),
      isFalse,
    );
  });
}
