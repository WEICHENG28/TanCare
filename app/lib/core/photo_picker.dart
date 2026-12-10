import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:tancare/data/visit_repository.dart';

/// Where a photo comes from.
enum PhotoSource {
  /// Take one with the camera.
  camera,

  /// Pick one from the gallery.
  gallery,
}

/// Gets one photo from the owner, or null when they cancel.
abstract interface class PhotoPicker {
  /// Picks a photo from [source].
  Future<PhotoDraft?> pick(PhotoSource source);
}

/// Longest side kept, in pixels: enough for a vet to read a label.
const int photoMaxSide = 1600;

/// Re-encodes [bytes] as a JPEG of at most [photoMaxSide] pixels, with the
/// EXIF rotation applied and every metadata field (GPS location, camera,
/// time) removed (S8). Returns null when the bytes are not an image.
Uint8List? cleanPhoto(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  var image = img.bakeOrientation(decoded);
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > photoMaxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: photoMaxSide)
        : img.copyResize(image, height: photoMaxSide);
  }
  image.exif = img.ExifData();
  return img.encodeJpg(image, quality: 80);
}

/// [PhotoPicker] on the device (image_picker). The picker's temporary copy
/// is deleted once read; the cleaned photo lives only in the encrypted
/// database (S8).
class DevicePhotoPicker implements PhotoPicker {
  /// Creates the picker.
  const new();

  @override
  Future<PhotoDraft?> pick(PhotoSource source) async {
    final file = await ImagePicker().pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    final raw = await file.readAsBytes();
    try {
      await File(file.path).delete();
    } on Object {
      // The temporary copy is in the app's cache; the OS clears it later.
    }
    final cleaned = await compute(cleanPhoto, raw);
    return cleaned == null ? null : PhotoDraft(cleaned);
  }
}
