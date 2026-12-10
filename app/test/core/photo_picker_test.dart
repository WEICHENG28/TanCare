import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:tancare/core/photo_picker.dart';

void main() {
  test('removes GPS and other metadata, applying the rotation first (S8)', () {
    final photo = img.Image(width: 40, height: 20)
      ..clear(img.ColorRgb8(10, 20, 30));
    photo.exif.imageIfd.orientation = 6; // Rotated 90° on the camera.
    photo.exif.gpsIfd.data[0x0001] = img.IfdValueAscii('N');
    photo.exif.gpsIfd.data[0x0002] = img.IfdValueRational(25, 1);
    final withGps = img.encodeJpg(photo);
    expect(img.decodeJpg(withGps)!.exif.gpsIfd.isEmpty, isFalse);

    final cleaned = cleanPhoto(withGps)!;
    final out = img.decodeJpg(cleaned)!;
    expect(out.exif.isEmpty, isTrue);
    expect((out.width, out.height), (20, 40));
  });

  test('keeps at most $photoMaxSide pixels on the longest side', () {
    final wide = img.encodeJpg(img.Image(width: 3200, height: 100));
    final out = img.decodeJpg(cleanPhoto(wide)!)!;
    expect((out.width, out.height), (photoMaxSide, 50));
    final tall = img.encodeJpg(img.Image(width: 100, height: 3200));
    expect(img.decodeJpg(cleanPhoto(tall)!)!.height, photoMaxSide);
    final small = img.encodeJpg(img.Image(width: 30, height: 30));
    expect(img.decodeJpg(cleanPhoto(small)!)!.width, 30);
  });

  test('not an image → null', () {
    expect(cleanPhoto(Uint8List.fromList([1, 2, 3])), isNull);
  });
}
