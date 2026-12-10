import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tancare/data/pet_fields.dart';
import 'package:triage_engine/triage_engine.dart' show LifeStage;

/// The avatar's posture.
enum AvatarPose {
  /// Sitting up, as usual.
  standing,

  /// Lying down to rest (24-hour or could-not-assess results). Peaceful:
  /// never pain or death (S5).
  resting,
}

/// Everything the painter draws from (ADR 0008). Pure data: the painter
/// never reads records itself.
@immutable
class AvatarLook {
  /// Creates a look.
  const new({
    required this.species,
    required this.main,
    this.patch,
    this.earType,
    this.lifeStage = LifeStage.unknown,
    this.pose = AvatarPose.standing,
    this.bandage = false,
    this.glow = false,
  });

  /// Base model.
  final Species species;

  /// Main coat (or shell, or feather) colour.
  final Color main;

  /// Patch colour, if any.
  final Color? patch;

  /// Rabbits only; erect when unknown.
  final EarType? earType;

  /// Juveniles are rounder, seniors paler; unknown looks adult.
  final LifeStage lifeStage;

  /// Posture.
  final AvatarPose pose;

  /// A small plaster on the head (recovering).
  final bool bandage;

  /// A soft dot above the head (attention). Not tied to a body part in v0.
  final bool glow;

  @override
  bool operator ==(Object other) =>
      other is AvatarLook &&
      other.species == species &&
      other.main == main &&
      other.patch == patch &&
      other.earType == earType &&
      other.lifeStage == lifeStage &&
      other.pose == pose &&
      other.bandage == bandage &&
      other.glow == glow;

  @override
  int get hashCode => Object.hash(
    species,
    main,
    patch,
    earType,
    lifeStage,
    pose,
    bandage,
    glow,
  );
}

/// Default colours when the owner has not chosen any.
Color defaultCoat(Species species) => switch (species) {
  Species.rabbit => const Color(0xFFD9B98A),
  Species.hamster => const Color(0xFFD98C4A),
  Species.guineaPig => const Color(0xFF9A7353),
  Species.tortoise => const Color(0xFF8A6E45),
  Species.parrot => const Color(0xFF5FA35A),
  Species.other => const Color(0xFFB7AFB5),
};

/// Draws the original TanCare avatar on a 100 × 100 grid, scaled to fit.
/// [phase] runs from 0 to 1 over one animation loop: breathing, a blink
/// and an ear twitch. Phase 0 is the still frame.
class AvatarPainter extends CustomPainter {
  /// Creates a painter.
  new(this.look, {this.phase = 0});

  /// What to draw.
  final AvatarLook look;

  /// Animation position, 0–1.
  final double phase;

  bool get _resting => look.pose == AvatarPose.resting;

  Color get _coat => look.lifeStage == LifeStage.senior
      ? Color.lerp(look.main, Colors.white, 0.25)!
      : look.main;

  Color? get _patch => switch (look.patch) {
    final p? when look.lifeStage == LifeStage.senior => Color.lerp(
      p,
      Colors.white,
      0.25,
    ),
    final p => p,
  };

  Color get _line => _darken(_coat, 0.45);

  double get _breath =>
      math.sin(phase * 2 * math.pi) * (_resting ? 0.015 : 0.025);

  bool get _blinking => !_resting && phase > 0.9 && phase < 0.94;

  double get _twitch =>
      phase > 0.6 && phase < 0.7 ? math.sin((phase - 0.6) * 10 * math.pi) : 0;

  /// Juveniles get a bigger head on a smaller body.
  double get _headScale => look.lifeStage == LifeStage.juvenile ? 1.15 : 1;
  double get _bodyScale => look.lifeStage == LifeStage.juvenile ? 0.88 : 1;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 100;
    canvas
      ..save()
      ..translate((size.width - 100 * unit) / 2, (size.height - 100 * unit) / 2)
      ..scale(unit);
    _shadow(canvas);
    if (_resting) {
      // Lower and wider, as if lying down.
      canvas
        ..translate(50, 92)
        ..scale(1.12, 0.82)
        ..translate(-50, -92);
    }
    canvas
      ..translate(50, 92)
      ..scale(1, 1 + _breath)
      ..translate(-50, -92);
    switch (look.species) {
      case Species.rabbit:
        _rabbit(canvas);
      case Species.hamster:
        _hamster(canvas);
      case Species.guineaPig:
        _guineaPig(canvas);
      case Species.tortoise:
        _tortoise(canvas);
      case Species.parrot:
        _parrot(canvas);
      case Species.other:
        _other(canvas);
    }
    canvas.restore();
    if (look.glow) {
      canvas
        ..save()
        ..translate(
          (size.width - 100 * unit) / 2,
          (size.height - 100 * unit) / 2,
        )
        ..scale(unit);
      _glow(canvas);
      canvas.restore();
    }
  }

  // ---- shared parts ----------------------------------------------------

  Paint _fill(Color color) => Paint()..color = color;

  Paint get _stroke => Paint()
    ..color = _line
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  void _shape(Canvas canvas, Path path, Color color) {
    canvas
      ..drawPath(path, _fill(color))
      ..drawPath(path, _stroke);
  }

  Path _oval(double cx, double cy, double w, double h) =>
      Path()
        ..addOval(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h));

  void _shadow(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(50, 93),
        width: _resting ? 78 : 64,
        height: 8,
      ),
      _fill(const Color(0x22000000)),
    );
  }

  /// [path] filled with the coat, a patch clipped inside it, then outlined.
  void _furred(Canvas canvas, Path path, {Offset? patchAt}) {
    canvas.drawPath(path, _fill(_coat));
    final patch = _patch;
    if (patch != null && patchAt != null) {
      canvas
        ..save()
        ..clipPath(path)
        ..drawOval(
          Rect.fromCenter(center: patchAt, width: 26, height: 20),
          _fill(patch),
        )
        ..restore();
    }
    canvas.drawPath(path, _stroke);
  }

  void _eyes(Canvas canvas, double cx, double cy, double gap, double r) {
    for (final x in [cx - gap, cx + gap]) {
      if (_resting || _blinking) {
        // Closed, calm: a soft downward curve.
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(x, cy),
            width: r * 2.4,
            height: r * 1.6,
          ),
          0.15,
          math.pi - 0.3,
          false,
          Paint()
            ..color = const Color(0xFF2B211C)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas
          ..drawCircle(Offset(x, cy), r, _fill(const Color(0xFF2B211C)))
          ..drawCircle(
            Offset(x - r * 0.35, cy - r * 0.35),
            r * 0.35,
            _fill(Colors.white),
          );
      }
    }
  }

  void _cheeks(Canvas canvas, double cx, double cy, double gap) {
    for (final x in [cx - gap, cx + gap]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, cy), width: 7, height: 4),
        _fill(const Color(0x55F08A8A)),
      );
    }
  }

  void _nose(Canvas canvas, double cx, double cy) {
    final nose = Path()
      ..moveTo(cx - 2.2, cy - 1)
      ..lineTo(cx + 2.2, cy - 1)
      ..lineTo(cx, cy + 1.6)
      ..close();
    canvas.drawPath(nose, _fill(const Color(0xFFE38B97)));
  }

  void _bandage(Canvas canvas, Offset at) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(-0.5);
    final strip = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 16, height: 6),
      const Radius.circular(3),
    );
    canvas
      ..drawRRect(strip, _fill(const Color(0xFFF6E7D2)))
      ..drawRRect(
        strip,
        Paint()
          ..color = const Color(0xFFB59A7A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawRect(
        Rect.fromCenter(center: Offset.zero, width: 5, height: 6),
        _fill(const Color(0xFFE9D3B4)),
      )
      ..restore();
  }

  void _glow(Canvas canvas) {
    final pulse = 0.75 + 0.25 * math.sin(phase * 2 * math.pi);
    // Inside the circular crop, clear of the ears.
    const center = Offset(74, 22);
    canvas
      ..drawCircle(
        center,
        13 * pulse,
        Paint()
          ..shader = const RadialGradient(
            colors: [Color(0xCCFFD54F), Color(0x00FFD54F)],
          ).createShader(Rect.fromCircle(center: center, radius: 13)),
      )
      ..drawCircle(center, 4.5, _fill(const Color(0xFFFFC107)))
      ..drawCircle(
        center,
        4.5,
        Paint()
          ..color = const Color(0xFF8A6400)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
  }

  // ---- species ---------------------------------------------------------

  void _rabbit(Canvas canvas) {
    final hs = _headScale;
    final bs = _bodyScale;
    final headCenter = Offset(50, 48 + (hs - 1) * 10);
    final headR = 19 * hs;
    final lop = look.earType == EarType.lop;
    final inner = _fill(const Color(0xFFF2B8BE));
    // Ears behind the head.
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      if (lop) {
        final base = headCenter + Offset(side * headR * 0.75, -headR * 0.35);
        canvas
          ..translate(base.dx, base.dy)
          ..rotate(side * (0.35 + 0.05 * _twitch));
        final ear = _oval(side * 4, 14 * hs, 11 * hs, 30 * hs);
        _shape(canvas, ear, _coat);
        canvas.drawPath(_oval(side * 4, 15 * hs, 5 * hs, 20 * hs), inner);
      } else {
        final base = headCenter + Offset(side * headR * 0.42, -headR * 0.7);
        final relax = _resting ? 0.45 : 0.12;
        final wiggle = side > 0 ? 0.12 * _twitch : 0.0;
        canvas
          ..translate(base.dx, base.dy)
          ..rotate(side * relax + wiggle);
        // Ears keep their size on a juvenile's bigger head.
        final ear = _oval(0, -14, 11, 30);
        _shape(canvas, ear, _coat);
        canvas.drawPath(_oval(0, -14, 5, 21), inner);
      }
      canvas.restore();
    }
    final body = _oval(50, 74, 46 * bs, 34 * bs);
    _furred(canvas, body, patchAt: const Offset(60, 70));
    // Front paws and tail.
    for (final x in [42.0, 58.0]) {
      _shape(canvas, _oval(x, 88, 10, 6), _coat);
    }
    _shape(canvas, _oval(72, 80, 9, 9), Color.lerp(_coat, Colors.white, 0.6)!);
    final head = Path()
      ..addOval(Rect.fromCircle(center: headCenter, radius: headR));
    _furred(
      canvas,
      head,
      patchAt: headCenter + Offset(-headR * 0.5, -headR * 0.2),
    );
    if (lop) {
      // Lop ears hang over the sides of the head.
      for (final side in [-1.0, 1.0]) {
        final at = headCenter + Offset(side * headR * 0.95, headR * 0.1);
        _shape(canvas, _oval(at.dx, at.dy, 9 * hs, 22 * hs), _coat);
      }
    }
    _eyes(canvas, headCenter.dx, headCenter.dy - 1, 7.5 * hs, 2.6 * hs);
    _cheeks(canvas, headCenter.dx, headCenter.dy + 6, 11 * hs);
    _nose(canvas, headCenter.dx, headCenter.dy + 5);
    if (look.bandage) {
      _bandage(canvas, headCenter + Offset(headR * 0.55, -headR * 0.6));
    }
  }

  void _hamster(Canvas canvas) {
    final hs = _headScale;
    final bs = _bodyScale;
    final center = Offset(50, 64 - (hs - 1) * 8);
    final w = 60 * bs;
    final h = 52 * bs;
    for (final side in [-1.0, 1.0]) {
      final at = Offset(center.dx + side * w * 0.3, center.dy - h * 0.43);
      _shape(canvas, _oval(at.dx, at.dy, 11 * hs, 11 * hs), _coat);
      canvas.drawPath(
        _oval(at.dx, at.dy, 5.5 * hs, 5.5 * hs),
        _fill(const Color(0xFFF2B8BE)),
      );
    }
    final body = _oval(center.dx, center.dy, w, h);
    _furred(canvas, body, patchAt: center + const Offset(-14, -14));
    // Pale belly and cheek pouches.
    final belly = Color.lerp(_coat, Colors.white, 0.65)!;
    canvas
      ..save()
      ..clipPath(body)
      ..drawOval(
        Rect.fromCenter(
          center: center + Offset(0, h * 0.32),
          width: w * 0.62,
          height: h * 0.55,
        ),
        _fill(belly),
      )
      ..restore()
      ..drawPath(body, _stroke);
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center + Offset(side * 15 * hs, 2),
          width: 13 * hs,
          height: 10 * hs,
        ),
        _fill(belly),
      );
    }
    // Feet.
    for (final x in [-12.0, 12.0]) {
      _shape(canvas, _oval(center.dx + x, center.dy + h * 0.47, 10, 5), belly);
    }
    final face = center + const Offset(0, -6);
    _eyes(canvas, face.dx, face.dy - 2, 9 * hs, 2.8 * hs);
    _cheeks(canvas, face.dx, face.dy + 6, 14 * hs);
    _nose(canvas, face.dx, face.dy + 4);
    if (look.bandage) {
      _bandage(canvas, center + Offset(w * 0.18, -h * 0.38));
    }
  }

  void _guineaPig(Canvas canvas) {
    final hs = _headScale;
    final bs = _bodyScale;
    final body = _oval(50, 70, 70 * bs, 40 * bs);
    _furred(canvas, body, patchAt: const Offset(66, 64));
    final headCenter = Offset(50, 56 - (hs - 1) * 6);
    for (final side in [-1.0, 1.0]) {
      // Petal-shaped ears that droop a little.
      final at = headCenter + Offset(side * 16 * hs, -10 * hs);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(side * (0.6 + 0.08 * _twitch));
      _shape(canvas, _oval(0, 0, 12 * hs, 8 * hs), _darken(_coat, 0.12));
      canvas.restore();
    }
    final head = _oval(headCenter.dx, headCenter.dy, 40 * hs, 32 * hs);
    _furred(canvas, head, patchAt: headCenter + const Offset(-10, -4));
    for (final x in [38.0, 62.0]) {
      _shape(canvas, _oval(x, 89, 9, 5), _darken(_coat, 0.1));
    }
    _eyes(canvas, headCenter.dx, headCenter.dy - 1, 9 * hs, 2.8 * hs);
    _cheeks(canvas, headCenter.dx, headCenter.dy + 7, 12 * hs);
    _nose(canvas, headCenter.dx, headCenter.dy + 6);
    if (look.bandage) {
      _bandage(canvas, headCenter + Offset(11 * hs, -12 * hs));
    }
  }

  void _tortoise(Canvas canvas) {
    final hs = _headScale;
    final bs = _bodyScale;
    const skin = Color(0xFFB9B27A);
    final skinLine = _darken(skin, 0.45);
    final skinStroke = Paint()
      ..color = skinLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    // Legs.
    for (final x in [28.0, 72.0]) {
      final leg = _oval(x, 86, 14, 12);
      canvas
        ..drawPath(leg, _fill(skin))
        ..drawPath(leg, skinStroke);
    }
    // Head, in front of the shell.
    final headCenter = Offset(50, 66 - (hs - 1) * 4);
    final head = _oval(headCenter.dx, headCenter.dy + 8, 26 * hs, 22 * hs);
    // Shell dome.
    final shellRect = Rect.fromCenter(
      center: const Offset(50, 70),
      width: 82 * bs,
      height: 64 * bs,
    );
    final shell = Path()
      ..addArc(shellRect, math.pi, math.pi)
      ..close();
    canvas.drawPath(shell, _fill(_coat));
    final pattern = _patch ?? _darken(_coat, 0.2);
    canvas
      ..save()
      ..clipPath(shell);
    final scute = Paint()
      ..color = pattern
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    for (final (cx, cy) in [(50.0, 52.0), (32.0, 62.0), (68.0, 62.0)]) {
      final hex = Path();
      for (var i = 0; i < 6; i++) {
        final a = math.pi / 3 * i;
        final p = Offset(cx + 9 * math.cos(a), cy + 8 * math.sin(a));
        i == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
      }
      hex.close();
      canvas.drawPath(hex, scute);
    }
    canvas
      ..restore()
      ..drawPath(shell, _stroke)
      ..drawPath(head, _fill(skin))
      ..drawPath(head, skinStroke);
    final face = headCenter + const Offset(0, 8);
    _eyes(canvas, face.dx, face.dy - 2, 6 * hs, 2.2 * hs);
    _cheeks(canvas, face.dx, face.dy + 4, 8 * hs);
    if (look.bandage) {
      _bandage(canvas, const Offset(62, 46));
    }
  }

  void _parrot(Canvas canvas) {
    final hs = _headScale;
    final bs = _bodyScale;
    final wing = _patch ?? _darken(_coat, 0.18);
    // Tail.
    _shape(canvas, _oval(50, 88, 14, 18), wing);
    final body = _oval(50, 68, 40 * bs, 46 * bs);
    _furred(canvas, body);
    final belly = Color.lerp(_coat, Colors.white, 0.45)!;
    canvas
      ..save()
      ..clipPath(body)
      ..drawOval(
        Rect.fromCenter(center: const Offset(50, 76), width: 24, height: 30),
        _fill(belly),
      )
      ..restore();
    for (final side in [-1.0, 1.0]) {
      canvas
        ..save()
        ..translate(50 + side * 18 * bs, 66)
        ..rotate(side * (-0.15 - 0.06 * _twitch));
      _shape(canvas, _oval(0, 0, 13, 30 * bs), wing);
      canvas.restore();
    }
    for (final x in [44.0, 56.0]) {
      _shape(canvas, _oval(x, 91, 8, 4), const Color(0xFF9C8F86));
    }
    final headCenter = Offset(50, 38 - (hs - 1) * 4);
    final head = Path()
      ..addOval(Rect.fromCircle(center: headCenter, radius: 17 * hs));
    _furred(canvas, head);
    // Hooked beak.
    final beak = Path()
      ..moveTo(headCenter.dx - 5, headCenter.dy + 3)
      ..quadraticBezierTo(
        headCenter.dx + 7,
        headCenter.dy + 1,
        headCenter.dx + 3,
        headCenter.dy + 13,
      )
      ..quadraticBezierTo(
        headCenter.dx - 2,
        headCenter.dy + 9,
        headCenter.dx - 5,
        headCenter.dy + 3,
      )
      ..close();
    canvas
      ..drawPath(beak, _fill(const Color(0xFFE6B04A)))
      ..drawPath(
        beak,
        Paint()
          ..color = const Color(0xFF7A5A1E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    _eyes(canvas, headCenter.dx, headCenter.dy - 3, 8 * hs, 2.6 * hs);
    _cheeks(canvas, headCenter.dx, headCenter.dy + 3, 11 * hs);
    if (look.bandage) {
      _bandage(canvas, headCenter + Offset(9 * hs, -11 * hs));
    }
  }

  void _other(Canvas canvas) {
    final hs = _headScale;
    final bs = _bodyScale;
    for (final side in [-1.0, 1.0]) {
      _shape(canvas, _oval(50 + side * 17, 34, 12 * hs, 14 * hs), _coat);
    }
    final body = _oval(50, 62, 58 * bs, 58 * bs);
    _furred(canvas, body, patchAt: const Offset(36, 52));
    _eyes(canvas, 50, 56, 10 * hs, 3 * hs);
    _cheeks(canvas, 50, 64, 15 * hs);
    _nose(canvas, 50, 62);
    for (final x in [40.0, 60.0]) {
      _shape(canvas, _oval(x, 90, 11, 6), _coat);
    }
    if (look.bandage) {
      _bandage(canvas, const Offset(64, 40));
    }
  }

  @override
  bool shouldRepaint(AvatarPainter oldDelegate) =>
      oldDelegate.look != look || oldDelegate.phase != phase;
}

Color _darken(Color color, double amount) =>
    Color.lerp(color, Colors.black, amount)!;
