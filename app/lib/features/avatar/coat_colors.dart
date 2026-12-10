import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

/// Preset coat colours offered in the pet form (ADR 0008). The code names
/// the ARB label.
const coatPresets = <(String, Color)>[
  ('white', Color(0xFFF5F3EE)),
  ('cream', Color(0xFFEFE0C2)),
  ('fawn', Color(0xFFD9B98A)),
  ('orange', Color(0xFFD98C4A)),
  ('golden', Color(0xFFC9A040)),
  ('agouti', Color(0xFF9A7353)),
  ('chocolate', Color(0xFF5E4030)),
  ('lilac', Color(0xFFB7AFB5)),
  ('grey', Color(0xFF8C8C8C)),
  ('black', Color(0xFF2E2B2A)),
  ('green', Color(0xFF5FA35A)),
  ('blue', Color(0xFF4F86C6)),
];

/// `#RRGGBB` as a colour, or `null` when [hex] is not one.
Color? colorFromHex(String? hex) {
  if (hex == null || !RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}

/// [color] as `#RRGGBB`.
String hexFromColor(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// The preset code of [hex], or `null` for a colour taken from a photo.
String? presetCode(String hex) {
  for (final (code, color) in coatPresets) {
    if (hexFromColor(color) == hex.toUpperCase()) return code;
  }
  return null;
}

/// A second colour must cover at least this share of the sampled pixels to
/// count as a patch.
const double _patchShare = 0.12;

/// Squared RGB distance below which two colours count as the same.
const int _sameColor = 60 * 60;

/// The main coat colour and, when there is a clear second one, the patch
/// colour from a photo, as `#RRGGBB`. Looks only at the middle of the
/// picture, where the pet usually is. Returns `null` for an unreadable
/// image. Runs in memory: the photo is never stored (S8).
List<String>? extractCoatColors(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final upright = img.bakeOrientation(decoded);
  final cropW = (upright.width * 0.6).round().clamp(1, upright.width);
  final cropH = (upright.height * 0.6).round().clamp(1, upright.height);
  final middle = img.copyCrop(
    upright,
    x: (upright.width - cropW) ~/ 2,
    y: (upright.height - cropH) ~/ 2,
    width: cropW,
    height: cropH,
  );
  final small = img.copyResize(middle, width: 48, height: 48);
  // Buckets of 16 levels per channel; each keeps a running sum so the
  // result is the true average, not the bucket corner.
  final sums = <int, List<int>>{};
  var total = 0;
  for (final pixel in small) {
    if (pixel.a < 128) continue;
    final r = pixel.r.toInt();
    final g = pixel.g.toInt();
    final b = pixel.b.toInt();
    final key = (r >> 4) << 8 | (g >> 4) << 4 | (b >> 4);
    final sum = sums.putIfAbsent(key, () => [0, 0, 0, 0]);
    sum[0] += r;
    sum[1] += g;
    sum[2] += b;
    sum[3]++;
    total++;
  }
  if (total == 0) return null;
  // Merge neighbouring buckets of nearly the same colour.
  final groups = <List<int>>[];
  final byCount = sums.values.toList()..sort((a, b) => b[3].compareTo(a[3]));
  for (final bucket in byCount) {
    final colour = [for (var i = 0; i < 3; i++) bucket[i] ~/ bucket[3]];
    final home = groups.where((g) {
      final mean = [for (var i = 0; i < 3; i++) g[i] ~/ g[3]];
      return _distance(mean, colour) < _sameColor;
    }).firstOrNull;
    if (home == null) {
      groups.add([...bucket]);
    } else {
      for (var i = 0; i < 4; i++) {
        home[i] += bucket[i];
      }
    }
  }
  groups.sort((a, b) => b[3].compareTo(a[3]));
  String hexOf(List<int> g) => hexFromColor(
    Color.fromARGB(255, g[0] ~/ g[3], g[1] ~/ g[3], g[2] ~/ g[3]),
  );
  return [
    hexOf(groups.first),
    if (groups.length > 1 && groups[1][3] / total >= _patchShare)
      hexOf(groups[1]),
  ];
}

int _distance(List<int> a, List<int> b) {
  var d = 0;
  for (var i = 0; i < 3; i++) {
    d += (a[i] - b[i]) * (a[i] - b[i]);
  }
  return d;
}
