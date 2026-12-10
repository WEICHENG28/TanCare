import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:tancare/data/pet_repository.dart';
import 'package:tancare/features/avatar/coat_colors.dart';

Uint8List png(int width, int height, img.Color Function(int x, int y) at) {
  final image = img.Image(width: width, height: height, numChannels: 4);
  for (final pixel in image) {
    pixel.set(at(pixel.x, pixel.y));
  }
  return img.encodePng(image);
}

final brown = img.ColorRgba8(150, 100, 60, 255);
final white = img.ColorRgba8(245, 243, 238, 255);

void main() {
  test('hex helpers', () {
    expect(colorFromHex('#d98c4a'), const Color(0xFFD98C4A));
    expect(colorFromHex('D98C4A'), isNull);
    expect(colorFromHex(null), isNull);
    expect(hexFromColor(const Color(0xFF0A0B0C)), '#0A0B0C');
    expect(presetCode('#d98c4a'), 'orange');
    expect(presetCode('#123456'), isNull);
    for (final (_, color) in coatPresets) {
      expect(colorFromHex(hexFromColor(color)), color);
    }
  });

  test('stored coat colours are cleaned, never fatal', () {
    expect(decodeCoatColors('["#d98c4a", "red", 3, "#FFFFFF", "#000000"]'), [
      '#D98C4A',
      '#FFFFFF',
    ]);
    expect(decodeCoatColors('not json'), isEmpty);
    expect(decodeCoatColors('{"a": 1}'), isEmpty);
    expect(encodeCoatColors(['#abcdef', 'x']), '["#ABCDEF"]');
  });

  group('extractCoatColors', () {
    test('one colour', () {
      expect(extractCoatColors(png(40, 30, (x, y) => brown)), ['#96643C']);
    });

    test('a clear second colour becomes the patch', () {
      final colors = extractCoatColors(
        png(50, 50, (x, y) => y < 28 ? brown : white),
      );
      expect(colors, ['#96643C', '#F5F3EE']);
    });

    test('a few stray pixels are not a patch', () {
      final colors = extractCoatColors(
        png(50, 50, (x, y) => x == 25 && y < 25 ? white : brown),
      );
      expect(colors, ['#96643C']);
    });

    test('only the middle of the picture counts', () {
      // A white frame around a brown middle.
      final colors = extractCoatColors(
        png(
          100,
          100,
          (x, y) => x < 20 || x >= 80 || y < 20 || y >= 80 ? white : brown,
        ),
      );
      expect(colors, ['#96643C']);
    });

    test('nearly the same shades merge', () {
      final colors = extractCoatColors(
        png(
          40,
          40,
          (x, y) => x.isEven ? brown : img.ColorRgba8(160, 108, 66, 255),
        ),
      );
      expect(colors, hasLength(1));
    });

    test('unreadable or see-through pictures give nothing', () {
      expect(extractCoatColors(Uint8List.fromList([1, 2, 3])), isNull);
      expect(
        extractCoatColors(png(10, 10, (x, y) => img.ColorRgba8(0, 0, 0, 0))),
        isNull,
      );
    });
  });
}
