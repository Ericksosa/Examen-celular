import 'package:examen_app/core/l10n/l10n.dart';
import 'package:examen_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Wraps [child] in a localized app with the real theme.
Widget harness(Widget child, {bool dark = false, double textScale = 1}) {
  return MaterialApp(
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: app!,
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: child,
      ),
    ),
  );
}
