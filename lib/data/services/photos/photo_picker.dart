import 'package:image_picker/image_picker.dart';

abstract interface class PhotoPicker {
  /// The system photo picker; a temporary JPEG no larger than [maxSize]
  /// pixels on its longer side, or null when cancelled.
  Future<String?> pick({required double maxSize});
}

final class PhotoPickerSystem implements PhotoPicker {
  PhotoPickerSystem([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// JPEG quality for a face that is never shown larger than the sphere.
  static const _quality = 85;

  @override
  Future<String?> pick({required double maxSize}) async =>
      (await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxSize,
        maxHeight: maxSize,
        imageQuality: _quality,
        requestFullMetadata: false,
      ))?.path;
}
