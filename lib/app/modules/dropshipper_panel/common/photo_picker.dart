import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Chooses a photo from the phone. Replaced in tests.
class PhotoPicker {
  const PhotoPicker();

  /// Null when nothing was chosen. Big photos are made smaller, so they can be
  /// sent on a slow connection.
  Future<Uint8List?> pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 85,
    );
    return file?.readAsBytes();
  }
}
