import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Lets the teacher choose where to save [bytes] (download on web).
/// Returns false when cancelled.
Future<bool> saveFileAs({
  required String fileName,
  required Uint8List bytes,
  required String mimeType,
}) async =>
    await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    ) !=
    null;

const String xlsxMime =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

/// File name without characters that file systems reject.
String safeFileName(String name) {
  final clean = name.replaceAll(RegExp(r'[\/:*?"<>|]'), ' ').trim();
  return clean.isEmpty ? 'examen' : clean;
}
