import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

/// Longest side of stored question images, in pixels.
const int maxQuestionImageSide = 1600;

class PickedImage {
  const PickedImage(this.bytes, this.mimeType);

  final Uint8List bytes;
  final String mimeType;
}

/// Picks an image from the gallery or the camera and keeps it small.
class QuestionImagePicker {
  QuestionImagePicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Camera capture is only offered where the platform supports it
  /// (Android, iOS); desktop and web pick from files.
  bool get supportsCamera => _picker.supportsImageSource(ImageSource.camera);

  Future<PickedImage?> pick({required bool camera}) async {
    final file = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: maxQuestionImageSide.toDouble(),
      maxHeight: maxQuestionImageSide.toDouble(),
      imageQuality: 85,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return downscale(bytes, file.mimeType ?? _mimeFromName(file.name));
  }

  /// Some platforms (Windows) ignore maxWidth/maxHeight: shrink here if the
  /// image is still larger, re-encoding as PNG (the only encoder in dart:ui).
  static Future<PickedImage> downscale(Uint8List bytes, String mimeType) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final w = descriptor.width, h = descriptor.height;
    if (w <= maxQuestionImageSide && h <= maxQuestionImageSide) {
      descriptor.dispose();
      buffer.dispose();
      return PickedImage(bytes, mimeType);
    }
    final scale = maxQuestionImageSide / (w > h ? w : h);
    final codec = await descriptor.instantiateCodec(
      targetWidth: (w * scale).round(),
      targetHeight: (h * scale).round(),
    );
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    codec.dispose();
    descriptor.dispose();
    buffer.dispose();
    return PickedImage(data!.buffer.asUint8List(), 'image/png');
  }

  static String _mimeFromName(String name) {
    final n = name.toLowerCase();
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.webp')) return 'image/webp';
    if (n.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }
}
