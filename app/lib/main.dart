import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/preferences/preferences_repository.dart';
import 'features/curriculum/data/curriculum_repository.dart';
import 'features/subscription/data/purchase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  // Import the bundled curriculum modules in the background (first launch or
  // a new module version); queries wait for it.
  container.listen(curriculumLoadProvider, (_, _) {});
  // The router needs to know whether to show the onboarding (a local read).
  // Keep a listener: Riverpod pauses providers nobody listens to, and the
  // future would never complete. Never block the start for long.
  container.listen(preferencesProvider, (_, _) {});
  try {
    await container
        .read(preferencesProvider.future)
        .timeout(const Duration(seconds: 3));
  } on Object {
    // Start anyway; the router redirects when the preferences arrive.
  }
  // Store purchases and renewals arrive at any time (no blocking).
  container.read(purchaseServiceProvider).start().ignore();
  runApp(
    UncontrolledProviderScope(container: container, child: const ExamenApp()),
  );
}
