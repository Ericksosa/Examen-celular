import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/curriculum/data/curriculum_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  // Import the bundled curriculum modules in the background (first launch or
  // a new module version); queries wait for it.
  container.read(curriculumLoadProvider.future).ignore();
  runApp(
    UncontrolledProviderScope(container: container, child: const ExamenApp()),
  );
}
