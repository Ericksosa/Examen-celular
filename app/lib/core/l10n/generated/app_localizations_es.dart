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

  @override
  String get homeOpenAnswerSheet => 'Hoja de respuestas (prueba)';

  @override
  String get homeOpenScanner => 'Escanear hoja (prueba)';

  @override
  String get answerSheetTitle => 'Hoja de respuestas';

  @override
  String answerSheetInfo(String exam, String version, String student) {
    return '$exam · Versión $version · Estudiante $student';
  }

  @override
  String get answerSheetNameLabel => 'Nombre:';

  @override
  String get answerSheetInstructions =>
      'Rellena por completo un solo círculo por pregunta, con lápiz o bolígrafo oscuro. Si te equivocas, borra bien.';

  @override
  String get answerSheetSampleExam => 'Examen de prueba';

  @override
  String get answerSheetPreviewTitle => 'Hoja de respuestas';

  @override
  String get scannerTitle => 'Escanear hoja';

  @override
  String get scannerHint =>
      'Encuadra la hoja completa: que se vean las 4 esquinas.';

  @override
  String get scannerCapture => 'Tomar foto';

  @override
  String get scannerProcessing => 'Leyendo la hoja…';

  @override
  String get scannerPermissionDenied =>
      'Sin permiso de cámara no podemos leer las hojas. Actívalo en los ajustes del teléfono.';

  @override
  String get scannerNoCamera =>
      'No encontramos una cámara en este dispositivo.';

  @override
  String get scannerUnsupported =>
      'El escáner todavía no está disponible en esta plataforma.';

  @override
  String get scanErrorSheetNotFound =>
      'No encontramos la hoja. Asegúrate de que se vean las 4 esquinas y vuelve a intentarlo.';

  @override
  String get scanReviewTitle => 'Revisar respuestas';

  @override
  String scanReviewSheetInfo(String examId, String version, String studentId) {
    return 'Examen $examId · Versión $version · Estudiante $studentId';
  }

  @override
  String get scanReviewQrMissing =>
      'No se pudo leer el código QR. Tendrás que indicar el estudiante a mano.';

  @override
  String scanReviewDoubtfulCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respuestas dudosas: revísalas',
      one: '1 respuesta dudosa: revísala',
      zero: 'Sin respuestas dudosas',
    );
    return '$_temp0';
  }

  @override
  String get scanReasonMultiple => 'Más de una marca';

  @override
  String get scanReasonUncertain => 'Marca débil o borrada';

  @override
  String get scanReasonBlank => 'En blanco';

  @override
  String get scanReviewEdited => 'Corregida a mano';

  @override
  String get scanReviewTapHint => 'Toca una burbuja para corregirla.';

  @override
  String get scanAgain => 'Escanear otra hoja';

  @override
  String scanReadTime(int ms) {
    return 'Leída en $ms ms';
  }
}
