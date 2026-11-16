// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Examen en Celular';

  @override
  String get homeWelcome =>
      'Aquí vas a crear, imprimir y corregir tus exámenes, incluso sin internet.';

  @override
  String get pageNotFound => 'No encontramos esta página.';

  @override
  String get goHome => 'Ir al inicio';
}
