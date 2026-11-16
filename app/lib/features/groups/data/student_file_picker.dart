import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// A file chosen by the teacher, already read into memory (works on web too).
class PickedStudentFile {
  const PickedStudentFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

typedef StudentFilePicker = Future<PickedStudentFile?> Function();

/// Opens the platform file picker for .xlsx/.csv. Null when cancelled.
Future<PickedStudentFile?> pickStudentFile() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['xlsx', 'csv'],
  );
  if (file == null) return null;
  return PickedStudentFile(name: file.name, bytes: await file.readAsBytes());
}
