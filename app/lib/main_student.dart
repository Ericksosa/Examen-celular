import 'package:flutter/material.dart';

import 'features/student/data/student_client.dart';
import 'features/student/data/student_platform.dart';
import 'features/student/presentation/student_app.dart';

/// Entry point of the student web build (Modo Aula), served by the
/// teacher's device: `tool/build_student_web.sh`. Imports nothing with ads,
/// analytics, camera or database.
void main() {
  final client = StudentClient.fromPage(StudentPlatform.pageUri)..start();
  runApp(StudentApp(client: client));
}
