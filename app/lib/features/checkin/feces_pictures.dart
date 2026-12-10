import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tancare/data/checkin_items.dart';

/// Placeholder sketch of a dropping type (F0.2 AC2: design placeholders
/// until reference photos exist). Simple original shapes, no photos.
class FecesSketch extends StatelessWidget {
  /// Creates a sketch of [form].
  const new(this.form, {super.key, this.size = 72});

  /// The dropping type.
  final RabbitFecesForm form;

  /// Width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _FecesPainter(
          form,
          ink: scheme.onSurface,
          accent: scheme.tertiary,
        ),
      ),
    );
  }
}

class _FecesPainter extends CustomPainter {
  new(this.form, {required this.ink, required this.accent});

  final RabbitFecesForm form;
  final Color ink;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final fill = Paint()..color = ink.withValues(alpha: 0.75);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.03;
    final mucus = Paint()..color = accent.withValues(alpha: 0.35);

    void pellet(Offset c, double r) => canvas.drawCircle(c, r, fill);

    switch (form) {
      case RabbitFecesForm.normalRound:
        for (final (x, y) in [(0.3, 0.35), (0.65, 0.4), (0.45, 0.68)]) {
          pellet(Offset(s * x, s * y), s * 0.14);
        }
      case RabbitFecesForm.smallDry:
        for (final (x, y) in [(0.3, 0.4), (0.55, 0.35), (0.42, 0.62)]) {
          pellet(Offset(s * x, s * y), s * 0.07);
        }
      case RabbitFecesForm.stringOfPearls:
        final points = [
          for (var i = 0; i < 5; i++)
            Offset(s * (0.15 + i * 0.17), s * (0.5 + 0.1 * math.sin(i))),
        ];
        for (var i = 0; i < points.length - 1; i++) {
          canvas.drawLine(points[i], points[i + 1], line);
        }
        for (final p in points) {
          pellet(p, s * 0.08);
        }
      case RabbitFecesForm.mucus:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.5),
            width: s * 0.85,
            height: s * 0.6,
          ),
          mucus,
        );
        for (final (x, y) in [(0.35, 0.45), (0.6, 0.5)]) {
          pellet(Offset(s * x, s * y), s * 0.1);
        }
      case RabbitFecesForm.softUnformed:
        final path = Path()
          ..moveTo(s * 0.15, s * 0.6)
          ..quadraticBezierTo(s * 0.3, s * 0.25, s * 0.55, s * 0.4)
          ..quadraticBezierTo(s * 0.9, s * 0.45, s * 0.8, s * 0.7)
          ..quadraticBezierTo(s * 0.5, s * 0.85, s * 0.15, s * 0.6)
          ..close();
        canvas.drawPath(path, fill);
      case RabbitFecesForm.cecotropesUneaten:
        for (var i = 0; i < 9; i++) {
          final row = i ~/ 3;
          final col = i % 3;
          pellet(
            Offset(
              s * (0.32 + col * 0.18 + row * 0.04),
              s * (0.3 + row * 0.18),
            ),
            s * 0.09,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_FecesPainter old) =>
      old.form != form || old.ink != ink || old.accent != accent;
}
