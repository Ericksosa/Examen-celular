import 'package:examen_app/core/design_catalog/design_catalog_screen.dart';
import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpCatalog(
  WidgetTester tester, {
  required Size size,
  required bool dark,
  required double scale,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DesignCatalogScreen(dark: dark, textScale: scale),
    ),
  );
  await tester.pump();
}

void main() {
  for (final size in const [Size(360, 800), Size(1280, 800)]) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        final theme = dark ? 'dark' : 'light';
        final label =
            'catalog ${size.width.toInt()} px, $theme, '
            '${(scale * 100).toInt()} % text: no overflow';
        testWidgets(label, (tester) async {
          await _pumpCatalog(tester, size: size, dark: dark, scale: scale);
          final scrollable = find.byType(Scrollable).first;
          // Scroll through the whole catalog so every section lays out. Any
          // overflow or layout error fails the test with its full report.
          for (var i = 0; i < 60; i++) {
            await tester.drag(scrollable, const Offset(0, -600));
            await tester.pump();
          }
        });
      }
    }
  }
}
