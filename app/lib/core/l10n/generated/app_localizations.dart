import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// Nombre de la app (nombre de trabajo).
  ///
  /// In es, this message translates to:
  /// **'Examen en Celular'**
  String get appTitle;

  /// Texto de bienvenida en la pantalla de inicio provisional.
  ///
  /// In es, this message translates to:
  /// **'Aquí vas a crear, imprimir y corregir tus exámenes, incluso sin internet.'**
  String get homeWelcome;

  /// Mensaje cuando el router no encuentra la ruta.
  ///
  /// In es, this message translates to:
  /// **'No encontramos esta página.'**
  String get pageNotFound;

  /// Botón para volver a la pantalla de inicio.
  ///
  /// In es, this message translates to:
  /// **'Ir al inicio'**
  String get goHome;

  /// Botón provisional en el inicio para ver la hoja de respuestas de ejemplo.
  ///
  /// In es, this message translates to:
  /// **'Hoja de respuestas (prueba)'**
  String get homeOpenAnswerSheet;

  /// Botón provisional en el inicio para abrir el escáner.
  ///
  /// In es, this message translates to:
  /// **'Escanear hoja (prueba)'**
  String get homeOpenScanner;

  /// Título impreso en la hoja de respuestas.
  ///
  /// In es, this message translates to:
  /// **'Hoja de respuestas'**
  String get answerSheetTitle;

  /// Línea impresa bajo el título con el examen, la versión y el número del estudiante.
  ///
  /// In es, this message translates to:
  /// **'{exam} · Versión {version} · Estudiante {student}'**
  String answerSheetInfo(String exam, String version, String student);

  /// Etiqueta del campo para escribir el nombre a mano.
  ///
  /// In es, this message translates to:
  /// **'Nombre:'**
  String get answerSheetNameLabel;

  /// Instrucciones impresas en la hoja de respuestas.
  ///
  /// In es, this message translates to:
  /// **'Rellena por completo un solo círculo por pregunta, con lápiz o bolígrafo oscuro. Si te equivocas, borra bien.'**
  String get answerSheetInstructions;

  /// Nombre del examen de ejemplo en la vista previa del prototipo.
  ///
  /// In es, this message translates to:
  /// **'Examen de prueba'**
  String get answerSheetSampleExam;

  /// Título de la pantalla de vista previa de la hoja.
  ///
  /// In es, this message translates to:
  /// **'Hoja de respuestas'**
  String get answerSheetPreviewTitle;

  /// Título de la pantalla del escáner.
  ///
  /// In es, this message translates to:
  /// **'Escanear hoja'**
  String get scannerTitle;

  /// Guía sobre la vista de la cámara.
  ///
  /// In es, this message translates to:
  /// **'Encuadra la hoja completa: que se vean las 4 esquinas.'**
  String get scannerHint;

  /// Botón para tomar la foto manualmente.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get scannerCapture;

  /// Mensaje mientras se procesa la foto.
  ///
  /// In es, this message translates to:
  /// **'Leyendo la hoja…'**
  String get scannerProcessing;

  /// Error cuando se niega el permiso de cámara.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso de cámara no podemos leer las hojas. Actívalo en los ajustes del teléfono.'**
  String get scannerPermissionDenied;

  /// Error cuando no hay cámara.
  ///
  /// In es, this message translates to:
  /// **'No encontramos una cámara en este dispositivo.'**
  String get scannerNoCamera;

  /// Mensaje en plataformas sin escáner (por ejemplo, web).
  ///
  /// In es, this message translates to:
  /// **'El escáner todavía no está disponible en esta plataforma.'**
  String get scannerUnsupported;

  /// Error cuando no se detectan los marcadores de la hoja.
  ///
  /// In es, this message translates to:
  /// **'No encontramos la hoja. Asegúrate de que se vean las 4 esquinas y vuelve a intentarlo.'**
  String get scanErrorSheetNotFound;

  /// Título de la pantalla de revisión.
  ///
  /// In es, this message translates to:
  /// **'Revisar respuestas'**
  String get scanReviewTitle;

  /// Datos leídos del código QR.
  ///
  /// In es, this message translates to:
  /// **'Examen {examId} · Versión {version} · Estudiante {studentId}'**
  String scanReviewSheetInfo(String examId, String version, String studentId);

  /// Aviso cuando el QR no se pudo leer.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el código QR. Tendrás que indicar el estudiante a mano.'**
  String get scanReviewQrMissing;

  /// Resumen de respuestas dudosas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin respuestas dudosas} =1{1 respuesta dudosa: revísala} other{{count} respuestas dudosas: revísalas}}'**
  String scanReviewDoubtfulCount(int count);

  /// Motivo de duda: varias burbujas marcadas.
  ///
  /// In es, this message translates to:
  /// **'Más de una marca'**
  String get scanReasonMultiple;

  /// Motivo de duda: marca tenue o borrada a medias.
  ///
  /// In es, this message translates to:
  /// **'Marca débil o borrada'**
  String get scanReasonUncertain;

  /// Pregunta sin respuesta.
  ///
  /// In es, this message translates to:
  /// **'En blanco'**
  String get scanReasonBlank;

  /// Indica que el maestro cambió la respuesta.
  ///
  /// In es, this message translates to:
  /// **'Corregida a mano'**
  String get scanReviewEdited;

  /// Ayuda en la pantalla de revisión.
  ///
  /// In es, this message translates to:
  /// **'Toca una burbuja para corregirla.'**
  String get scanReviewTapHint;

  /// Botón para volver al escáner.
  ///
  /// In es, this message translates to:
  /// **'Escanear otra hoja'**
  String get scanAgain;

  /// Tiempo que tomó leer la hoja.
  ///
  /// In es, this message translates to:
  /// **'Leída en {ms} ms'**
  String scanReadTime(int ms);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
