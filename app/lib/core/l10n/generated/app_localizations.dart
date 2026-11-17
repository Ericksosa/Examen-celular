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

  /// Botón del inicio para abrir la lista de grupos.
  ///
  /// In es, this message translates to:
  /// **'Mis grupos'**
  String get homeOpenGroups;

  /// Título de la lista de grupos activos.
  ///
  /// In es, this message translates to:
  /// **'Mis grupos'**
  String get groupsTitle;

  /// Título de la lista de grupos archivados.
  ///
  /// In es, this message translates to:
  /// **'Grupos archivados'**
  String get groupsArchivedTitle;

  /// Estado vacío de la lista de grupos.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes grupos. Crea uno para agregar a tus estudiantes.'**
  String get groupsEmpty;

  /// Estado vacío de la lista de grupos archivados.
  ///
  /// In es, this message translates to:
  /// **'No tienes grupos archivados.'**
  String get groupsArchivedEmpty;

  /// Acción para ver los grupos archivados.
  ///
  /// In es, this message translates to:
  /// **'Ver archivados'**
  String get groupsShowArchived;

  /// Botón y título para crear un grupo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo grupo'**
  String get groupNew;

  /// Acción y título para editar un grupo.
  ///
  /// In es, this message translates to:
  /// **'Editar grupo'**
  String get groupEdit;

  /// Campo del formulario de grupo.
  ///
  /// In es, this message translates to:
  /// **'Nombre del grupo'**
  String get groupFieldName;

  /// Ejemplo en el campo de nombre del grupo.
  ///
  /// In es, this message translates to:
  /// **'Ej.: 4to B'**
  String get groupFieldNameHint;

  /// Error de validación de un campo obligatorio.
  ///
  /// In es, this message translates to:
  /// **'Este campo es obligatorio.'**
  String get fieldRequired;

  /// Campo del formulario de grupo.
  ///
  /// In es, this message translates to:
  /// **'Grado'**
  String get groupFieldGrade;

  /// Campo del formulario de grupo.
  ///
  /// In es, this message translates to:
  /// **'Área o asignatura'**
  String get groupFieldSubjectArea;

  /// Campo del formulario de grupo.
  ///
  /// In es, this message translates to:
  /// **'Año escolar'**
  String get groupFieldSchoolYear;

  /// Botón genérico para guardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// Botón genérico para cancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// Botón genérico para eliminar.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// Acción para archivar un grupo.
  ///
  /// In es, this message translates to:
  /// **'Archivar'**
  String get groupArchive;

  /// Acción para volver a activar un grupo archivado.
  ///
  /// In es, this message translates to:
  /// **'Desarchivar'**
  String get groupUnarchive;

  /// Aviso en el detalle de un grupo archivado.
  ///
  /// In es, this message translates to:
  /// **'Este grupo está archivado.'**
  String get groupArchivedBanner;

  /// Acción para eliminar un grupo.
  ///
  /// In es, this message translates to:
  /// **'Eliminar grupo'**
  String get groupDelete;

  /// Confirmación antes de eliminar un grupo.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar el grupo «{name}» y todos sus estudiantes?'**
  String groupDeleteConfirm(String name);

  /// Cantidad de estudiantes de un grupo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin estudiantes} =1{1 estudiante} other{{count} estudiantes}}'**
  String groupStudentCount(int count);

  /// Estado vacío del detalle de un grupo.
  ///
  /// In es, this message translates to:
  /// **'Este grupo no tiene estudiantes. Agrégalos uno a uno o impórtalos desde Excel o CSV.'**
  String get groupStudentsEmpty;

  /// Botón y título para agregar un estudiante.
  ///
  /// In es, this message translates to:
  /// **'Agregar estudiante'**
  String get studentAdd;

  /// Acción y título para editar un estudiante.
  ///
  /// In es, this message translates to:
  /// **'Editar estudiante'**
  String get studentEdit;

  /// Campo del diálogo de estudiante.
  ///
  /// In es, this message translates to:
  /// **'Nombre del estudiante'**
  String get studentFieldName;

  /// Confirmación antes de eliminar un estudiante.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar a {name} de la lista?'**
  String studentDeleteConfirm(String name);

  /// Ayuda sobre la lista de estudiantes.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionado un estudiante y arrástralo para cambiar su número de lista.'**
  String get studentReorderHint;

  /// Acción para importar estudiantes.
  ///
  /// In es, this message translates to:
  /// **'Importar desde Excel o CSV'**
  String get studentsImport;

  /// Título de la pantalla de importación.
  ///
  /// In es, this message translates to:
  /// **'Importar estudiantes'**
  String get importTitle;

  /// Explicación al abrir la importación.
  ///
  /// In es, this message translates to:
  /// **'Elige un archivo .xlsx o .csv con la lista de tus estudiantes. Antes de guardar verás una vista previa.'**
  String get importIntro;

  /// Botón para elegir el archivo a importar.
  ///
  /// In es, this message translates to:
  /// **'Elegir archivo'**
  String get importPickFile;

  /// Botón para elegir otro archivo.
  ///
  /// In es, this message translates to:
  /// **'Cambiar archivo'**
  String get importChangeFile;

  /// Error al leer el archivo.
  ///
  /// In es, this message translates to:
  /// **'No pudimos leer el archivo. Revisa que sea un .xlsx o .csv válido.'**
  String get importReadError;

  /// El archivo está vacío.
  ///
  /// In es, this message translates to:
  /// **'El archivo no tiene filas con datos.'**
  String get importFileEmpty;

  /// Casilla para indicar si hay fila de encabezados.
  ///
  /// In es, this message translates to:
  /// **'La primera fila tiene los títulos de las columnas'**
  String get importHasHeader;

  /// Selector de la columna del nombre.
  ///
  /// In es, this message translates to:
  /// **'Columna del nombre'**
  String get importNameColumn;

  /// Selector de la columna de apellidos.
  ///
  /// In es, this message translates to:
  /// **'Columna de apellidos (opcional)'**
  String get importSurnameColumn;

  /// Selector de la columna del número de lista.
  ///
  /// In es, this message translates to:
  /// **'Columna del número de lista (opcional)'**
  String get importNumberColumn;

  /// Opción para no usar una columna.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get importNoColumn;

  /// Opción de columna con su letra y un ejemplo.
  ///
  /// In es, this message translates to:
  /// **'Columna {letter}: {sample}'**
  String importColumnLabel(String letter, String sample);

  /// Título de la vista previa.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se importará 1 estudiante} other{Se importarán {count} estudiantes}}'**
  String importPreviewTitle(int count);

  /// Título del reporte de filas descartadas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 fila descartada} other{{count} filas descartadas}}'**
  String importDiscardedTitle(int count);

  /// Motivo de descarte.
  ///
  /// In es, this message translates to:
  /// **'Fila vacía'**
  String get importDiscardEmpty;

  /// Motivo de descarte.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get importDiscardMissingName;

  /// Motivo de descarte.
  ///
  /// In es, this message translates to:
  /// **'Nombre repetido'**
  String get importDiscardDuplicate;

  /// Número de fila en el archivo.
  ///
  /// In es, this message translates to:
  /// **'Fila {row}'**
  String importRowLabel(int row);

  /// Botón para confirmar la importación.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Importar 1 estudiante} other{Importar {count} estudiantes}}'**
  String importConfirm(int count);

  /// Mensaje al terminar la importación.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se importó 1 estudiante.} other{Se importaron {count} estudiantes.}}'**
  String importDone(int count);

  /// Aviso cuando la vista previa queda vacía.
  ///
  /// In es, this message translates to:
  /// **'Con estas columnas no hay estudiantes para importar.'**
  String get importNothing;

  /// Botón del inicio para abrir el banco de preguntas.
  ///
  /// In es, this message translates to:
  /// **'Banco de preguntas'**
  String get homeOpenQuestionBank;

  /// Título de la lista de preguntas.
  ///
  /// In es, this message translates to:
  /// **'Banco de preguntas'**
  String get questionBankTitle;

  /// Estado vacío del banco.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes preguntas. Crea la primera y la podrás usar en todos tus exámenes.'**
  String get questionBankEmpty;

  /// Sin resultados con los filtros.
  ///
  /// In es, this message translates to:
  /// **'Ninguna pregunta coincide con los filtros.'**
  String get questionBankNoResults;

  /// Campo de búsqueda.
  ///
  /// In es, this message translates to:
  /// **'Buscar en las preguntas'**
  String get questionBankSearch;

  /// Filtro sin tipo.
  ///
  /// In es, this message translates to:
  /// **'Todos los tipos'**
  String get questionBankFilterAllTypes;

  /// Botón para filtrar por currículo.
  ///
  /// In es, this message translates to:
  /// **'Grado o área'**
  String get questionBankFilterCurriculum;

  /// Acción para quitar un filtro.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtro'**
  String get questionBankClearFilter;

  /// Botón y título para crear una pregunta.
  ///
  /// In es, this message translates to:
  /// **'Nueva pregunta'**
  String get questionNew;

  /// Título del editor al editar.
  ///
  /// In es, this message translates to:
  /// **'Editar pregunta'**
  String get questionEdit;

  /// Acción para duplicar una pregunta.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get questionDuplicate;

  /// Aviso tras duplicar.
  ///
  /// In es, this message translates to:
  /// **'Pregunta duplicada.'**
  String get questionDuplicated;

  /// Confirmación antes de eliminar una pregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta pregunta del banco?'**
  String get questionDeleteConfirm;

  /// Tipo de pregunta.
  ///
  /// In es, this message translates to:
  /// **'Selección múltiple'**
  String get questionTypeMultipleChoice;

  /// Tipo de pregunta.
  ///
  /// In es, this message translates to:
  /// **'Verdadero o falso'**
  String get questionTypeTrueFalse;

  /// Opción de verdadero o falso.
  ///
  /// In es, this message translates to:
  /// **'Verdadero'**
  String get questionTrue;

  /// Opción de verdadero o falso.
  ///
  /// In es, this message translates to:
  /// **'Falso'**
  String get questionFalse;

  /// Campo del enunciado.
  ///
  /// In es, this message translates to:
  /// **'Enunciado'**
  String get questionStem;

  /// Ayuda en el campo del enunciado.
  ///
  /// In es, this message translates to:
  /// **'Escribe la pregunta. Usa **negrita** o *cursiva* si lo necesitas.'**
  String get questionStemHint;

  /// Encabezado de la vista previa del texto.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get questionPreview;

  /// Botón de formato.
  ///
  /// In es, this message translates to:
  /// **'Negrita'**
  String get markupBold;

  /// Botón de formato.
  ///
  /// In es, this message translates to:
  /// **'Cursiva'**
  String get markupItalic;

  /// Botón para abrir la paleta de símbolos.
  ///
  /// In es, this message translates to:
  /// **'Símbolos'**
  String get markupSymbols;

  /// Encabezado de la sección de imagen.
  ///
  /// In es, this message translates to:
  /// **'Imagen (opcional)'**
  String get questionImage;

  /// Botón para elegir una imagen.
  ///
  /// In es, this message translates to:
  /// **'Desde la galería'**
  String get questionImageGallery;

  /// Botón para tomar una foto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get questionImageCamera;

  /// Botón para quitar la imagen.
  ///
  /// In es, this message translates to:
  /// **'Quitar imagen'**
  String get questionImageRemove;

  /// Error al leer la imagen.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar la imagen.'**
  String get questionImageError;

  /// Encabezado de las opciones.
  ///
  /// In es, this message translates to:
  /// **'Opciones'**
  String get questionOptions;

  /// Ayuda sobre las opciones.
  ///
  /// In es, this message translates to:
  /// **'Marca la casilla de la respuesta correcta.'**
  String get questionOptionsHint;

  /// Etiqueta de una opción.
  ///
  /// In es, this message translates to:
  /// **'Opción {letter}'**
  String questionOptionLabel(String letter);

  /// Botón para agregar una opción.
  ///
  /// In es, this message translates to:
  /// **'Agregar opción'**
  String get questionOptionAdd;

  /// Botón para quitar una opción.
  ///
  /// In es, this message translates to:
  /// **'Quitar opción'**
  String get questionOptionRemove;

  /// Encabezado o ayuda sobre la respuesta correcta.
  ///
  /// In es, this message translates to:
  /// **'Respuesta correcta'**
  String get questionCorrectAnswer;

  /// Campo de puntos.
  ///
  /// In es, this message translates to:
  /// **'Puntos por defecto'**
  String get questionPoints;

  /// Encabezado de las etiquetas del currículo.
  ///
  /// In es, this message translates to:
  /// **'Currículo'**
  String get questionTags;

  /// Botón para agregar una etiqueta.
  ///
  /// In es, this message translates to:
  /// **'Etiquetar con el currículo'**
  String get questionTagAdd;

  /// Acción para quitar una etiqueta.
  ///
  /// In es, this message translates to:
  /// **'Quitar etiqueta'**
  String get questionTagRemove;

  /// Título del selector de currículo.
  ///
  /// In es, this message translates to:
  /// **'Elige del currículo'**
  String get curriculumPickerTitle;

  /// Botón para elegir el nodo actual.
  ///
  /// In es, this message translates to:
  /// **'Elegir «{name}»'**
  String curriculumPickerSelect(String name);

  /// Nodo sin hijos.
  ///
  /// In es, this message translates to:
  /// **'No hay más niveles aquí.'**
  String get curriculumPickerEmpty;

  /// Error de validación.
  ///
  /// In es, this message translates to:
  /// **'Escribe el enunciado.'**
  String get questionErrorEmptyStem;

  /// Error de validación.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos 2 opciones.'**
  String get questionErrorTooFewOptions;

  /// Error de validación.
  ///
  /// In es, this message translates to:
  /// **'Máximo 6 opciones.'**
  String get questionErrorTooManyOptions;

  /// Error de validación.
  ///
  /// In es, this message translates to:
  /// **'Hay opciones vacías.'**
  String get questionErrorEmptyOption;

  /// Error de validación.
  ///
  /// In es, this message translates to:
  /// **'Hay opciones repetidas.'**
  String get questionErrorDuplicateOption;

  /// Error de validación.
  ///
  /// In es, this message translates to:
  /// **'Marca al menos una respuesta correcta.'**
  String get questionErrorNoCorrect;

  /// Error de validación.
  ///
  /// In es, this message translates to:
  /// **'Elige si la respuesta es verdadero o falso.'**
  String get questionErrorTrueFalse;

  /// Error de validación.
  ///
  /// In es, this message translates to:
  /// **'Los puntos deben ser un número mayor que 0.'**
  String get questionErrorPoints;

  /// Puntos abreviados en la lista.
  ///
  /// In es, this message translates to:
  /// **'{points} pts'**
  String questionPointsShort(String points);

  /// Botón del inicio para abrir los exámenes.
  ///
  /// In es, this message translates to:
  /// **'Mis exámenes'**
  String get homeOpenExams;

  /// Título de la lista de exámenes.
  ///
  /// In es, this message translates to:
  /// **'Mis exámenes'**
  String get examsTitle;

  /// Estado vacío de la lista de exámenes.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes exámenes. Crea uno, elige el grupo y agrega preguntas de tu banco.'**
  String get examsEmpty;

  /// Botón y título para crear un examen.
  ///
  /// In es, this message translates to:
  /// **'Nuevo examen'**
  String get examNew;

  /// Acción y título para editar título, grupo e instrucciones.
  ///
  /// In es, this message translates to:
  /// **'Editar datos del examen'**
  String get examEditInfo;

  /// Campo del examen.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get examFieldTitle;

  /// Ejemplo para el título.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Primer parcial de Matemática'**
  String get examFieldTitleHint;

  /// Campo del examen.
  ///
  /// In es, this message translates to:
  /// **'Grupo'**
  String get examFieldGroup;

  /// Campo del examen.
  ///
  /// In es, this message translates to:
  /// **'Instrucciones (opcional)'**
  String get examFieldInstructions;

  /// Aviso cuando no hay grupos para el examen.
  ///
  /// In es, this message translates to:
  /// **'Primero crea un grupo con tus estudiantes.'**
  String get examNoGroups;

  /// Botón para ir a crear un grupo.
  ///
  /// In es, this message translates to:
  /// **'Crear grupo'**
  String get examCreateGroup;

  /// Estado del examen.
  ///
  /// In es, this message translates to:
  /// **'Borrador'**
  String get examStatusDraft;

  /// Estado del examen.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get examStatusReady;

  /// Estado del examen.
  ///
  /// In es, this message translates to:
  /// **'Corregido'**
  String get examStatusGraded;

  /// Acción para pasar el examen a listo.
  ///
  /// In es, this message translates to:
  /// **'Marcar como listo'**
  String get examMarkReady;

  /// Acción para volver a borrador.
  ///
  /// In es, this message translates to:
  /// **'Volver a borrador'**
  String get examMarkDraft;

  /// Acción para eliminar un examen.
  ///
  /// In es, this message translates to:
  /// **'Eliminar examen'**
  String get examDelete;

  /// Confirmación antes de eliminar un examen.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar el examen «{title}»? Las preguntas seguirán en tu banco.'**
  String examDeleteConfirm(String title);

  /// Resumen de un examen en la lista.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin preguntas} =1{1 pregunta} other{{count} preguntas}} · {points} pts'**
  String examSummary(int count, String points);

  /// Puntaje total del examen.
  ///
  /// In es, this message translates to:
  /// **'Puntaje total: {points}'**
  String examTotalPoints(String points);

  /// Estado vacío del editor.
  ///
  /// In es, this message translates to:
  /// **'El examen no tiene preguntas. Agrégalas desde tu banco o crea una nueva.'**
  String get examQuestionsEmpty;

  /// Botón para agregar preguntas del banco.
  ///
  /// In es, this message translates to:
  /// **'Agregar del banco'**
  String get examAddFromBank;

  /// Botón para crear una pregunta nueva desde el examen.
  ///
  /// In es, this message translates to:
  /// **'Crear pregunta'**
  String get examCreateQuestion;

  /// Acción para ver el examen como lo verá el estudiante.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get examPreview;

  /// Campo de puntos de una pregunta del examen.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get examQuestionPoints;

  /// Acción para quitar una pregunta del examen.
  ///
  /// In es, this message translates to:
  /// **'Quitar del examen'**
  String get examRemoveQuestion;

  /// Ayuda sobre el orden de las preguntas.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionada una pregunta y arrástrala para cambiar el orden.'**
  String get examReorderHint;

  /// Título del selector de preguntas.
  ///
  /// In es, this message translates to:
  /// **'Elegir preguntas'**
  String get examPickerTitle;

  /// Botón para agregar las preguntas elegidas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Agregar 1 pregunta} other{Agregar {count} preguntas}}'**
  String examPickerAdd(int count);

  /// Indica que una pregunta ya está en el examen.
  ///
  /// In es, this message translates to:
  /// **'Ya está en el examen'**
  String get examPickerAlreadyAdded;

  /// Aviso tras agregar preguntas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Se agregó 1 pregunta.} other{Se agregaron {count} preguntas.}}'**
  String examQuestionsAdded(int count);

  /// Puntos de una pregunta en la vista previa.
  ///
  /// In es, this message translates to:
  /// **'({points} pts)'**
  String examPreviewPoints(String points);

  /// Línea para el nombre en la vista previa.
  ///
  /// In es, this message translates to:
  /// **'Nombre: ____________________________'**
  String get examPreviewNameLine;

  /// Título del aviso de límite.
  ///
  /// In es, this message translates to:
  /// **'Límite del plan gratis'**
  String get examLimitTitle;

  /// Texto del aviso de límite de exámenes.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{El plan gratis permite 1 examen activo.} other{El plan gratis permite {count} exámenes activos.}} Marca uno como corregido o elimínalo para crear otro.'**
  String examLimitBody(int count);

  /// Botón para cerrar un aviso.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get ok;

  /// Lectura de lector de pantalla de un paso del indicador de pasos.
  ///
  /// In es, this message translates to:
  /// **'Paso {number} de {total}: {label}, {state}'**
  String stepSemantics(int number, int total, String label, String state);

  /// Estado de un paso ya hecho.
  ///
  /// In es, this message translates to:
  /// **'completado'**
  String get stepStateDone;

  /// Estado del paso en el que está el usuario.
  ///
  /// In es, this message translates to:
  /// **'paso actual'**
  String get stepStateCurrent;

  /// Estado de un paso que falta.
  ///
  /// In es, this message translates to:
  /// **'pendiente'**
  String get stepStatePending;

  /// Semáforo del Modo Aula: el estudiante está en la app.
  ///
  /// In es, this message translates to:
  /// **'En la app'**
  String get presenceInApp;

  /// Semáforo del Modo Aula: el estudiante salió de la app poco tiempo.
  ///
  /// In es, this message translates to:
  /// **'Salió un momento'**
  String get presenceAway;

  /// Semáforo del Modo Aula: el estudiante está fuera de la app.
  ///
  /// In es, this message translates to:
  /// **'Fuera de la app'**
  String get presenceOut;

  /// Valor de una barra de progreso.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total}'**
  String progressOf(int done, int total);

  /// Destino de navegación: Inicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// Destino de navegación: Grupos.
  ///
  /// In es, this message translates to:
  /// **'Grupos'**
  String get navGroups;

  /// Destino de navegación: Exámenes.
  ///
  /// In es, this message translates to:
  /// **'Exámenes'**
  String get navExams;

  /// Destino de navegación: Banco de preguntas.
  ///
  /// In es, this message translates to:
  /// **'Banco'**
  String get navBank;

  /// Destino de navegación: Informes.
  ///
  /// In es, this message translates to:
  /// **'Informes'**
  String get navReports;

  /// Destino de navegación: Configuración.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get navSettings;

  /// Indicador de que los datos están guardados localmente.
  ///
  /// In es, this message translates to:
  /// **'Guardado en este dispositivo'**
  String get savedOnDevice;

  /// Botón solo de desarrollo para abrir el catálogo de componentes.
  ///
  /// In es, this message translates to:
  /// **'Catálogo de diseño (desarrollo)'**
  String get catalogOpen;

  /// Título de la pantalla de catálogo (solo desarrollo).
  ///
  /// In es, this message translates to:
  /// **'Catálogo de diseño'**
  String get catalogTitle;

  /// Opción de tema claro en el catálogo.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get catalogThemeLight;

  /// Opción de tema oscuro en el catálogo.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get catalogThemeDark;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Color'**
  String get catalogSectionColor;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Tipografía'**
  String get catalogSectionType;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Botones'**
  String get catalogSectionButtons;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Campos'**
  String get catalogSectionFields;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas'**
  String get catalogSectionCards;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Burbujas y chips'**
  String get catalogSectionBubbles;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Esquinas de escaneo'**
  String get catalogSectionCorners;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Encabezado azul'**
  String get catalogSectionHeader;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Navegación'**
  String get catalogSectionNav;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Pasos'**
  String get catalogSectionSteps;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Semáforo'**
  String get catalogSectionTraffic;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Opción de respuesta'**
  String get catalogSectionOption;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get catalogSectionBanners;

  /// Sección del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Progreso y revisión'**
  String get catalogSectionProgress;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Buenos días, Ana'**
  String get catalogSampleGreeting;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Exámenes recientes'**
  String get catalogSampleSection;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Escanea las hojas en cualquier orden; cada una se asigna sola.'**
  String get catalogSampleBody;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Ambas fuentes van empaquetadas en la app: nada se descarga.'**
  String get catalogSampleCaption;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'¿Qué fracción es equivalente a 6/8?'**
  String get catalogSampleQuestion;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Escanear hojas'**
  String get catalogSampleScan;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Ver notas'**
  String get catalogSampleSeeGrades;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get catalogSampleStart;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get catalogSampleSeeAll;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Eliminar examen'**
  String get catalogSampleDelete;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get catalogSampleDisabled;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Nombre del examen'**
  String get catalogSampleFieldLabel;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Fracciones'**
  String get catalogSampleFieldHint;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el examen.'**
  String get catalogSampleFieldError;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Buscar preguntas'**
  String get catalogSampleSearch;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Grupo'**
  String get catalogSampleSelectLabel;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Elige un grupo'**
  String get catalogSampleSelectHint;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Barajar las preguntas'**
  String get catalogSampleCheckbox;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Mostrar el puntaje al final'**
  String get catalogSampleSwitch;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Fracciones · 3.º B'**
  String get catalogSampleCardTitle;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'20 preguntas · versiones A y B'**
  String get catalogSampleCardBody;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Pásate a Premium'**
  String get catalogSampleBrandTitle;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'Exámenes sin límite y sin anuncios.'**
  String get catalogSampleBrandBody;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'14 hojas'**
  String get catalogSampleSheets;

  /// Texto de muestra del catálogo.
  ///
  /// In es, this message translates to:
  /// **'por escanear · 3.º B'**
  String get catalogSampleSheetsBody;

  /// Chip de estado de muestra.
  ///
  /// In es, this message translates to:
  /// **'Borrador'**
  String get catalogStatusDraft;

  /// Chip de estado de muestra.
  ///
  /// In es, this message translates to:
  /// **'Listo para imprimir'**
  String get catalogStatusReady;

  /// Chip de estado de muestra.
  ///
  /// In es, this message translates to:
  /// **'Escaneando'**
  String get catalogStatusScanning;

  /// Chip de estado de muestra.
  ///
  /// In es, this message translates to:
  /// **'Corregido'**
  String get catalogStatusGraded;

  /// Chip de estado de muestra.
  ///
  /// In es, this message translates to:
  /// **'Por revisar'**
  String get catalogStatusReview;

  /// Chip de estado de muestra.
  ///
  /// In es, this message translates to:
  /// **'Bajo 70'**
  String get catalogStatusLow;

  /// Chip de estado de muestra.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get catalogStatusNew;

  /// Filtro de muestra.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get catalogFilterAll;

  /// Filtro de muestra.
  ///
  /// In es, this message translates to:
  /// **'Borradores'**
  String get catalogFilterDrafts;

  /// Filtro de muestra.
  ///
  /// In es, this message translates to:
  /// **'Corregidos'**
  String get catalogFilterGraded;

  /// Etiqueta de cifra de muestra en el encabezado azul.
  ///
  /// In es, this message translates to:
  /// **'exámenes'**
  String get catalogStatExams;

  /// Etiqueta de cifra de muestra en el encabezado azul.
  ///
  /// In es, this message translates to:
  /// **'hojas por corregir'**
  String get catalogStatSheets;

  /// Etiqueta de cifra de muestra en el encabezado azul.
  ///
  /// In es, this message translates to:
  /// **'promedio'**
  String get catalogStatAverage;

  /// Paso de muestra.
  ///
  /// In es, this message translates to:
  /// **'Detalles'**
  String get catalogStepDetails;

  /// Paso de muestra.
  ///
  /// In es, this message translates to:
  /// **'Preguntas'**
  String get catalogStepQuestions;

  /// Paso de muestra.
  ///
  /// In es, this message translates to:
  /// **'Versiones'**
  String get catalogStepVersions;

  /// Paso de muestra.
  ///
  /// In es, this message translates to:
  /// **'Imprimir'**
  String get catalogStepPrint;

  /// Aviso de muestra.
  ///
  /// In es, this message translates to:
  /// **'Las etiquetas de competencia se activan cuando el currículo esté validado.'**
  String get catalogBannerInfo;

  /// Aviso de muestra.
  ///
  /// In es, this message translates to:
  /// **'Todo está guardado en este dispositivo.'**
  String get catalogBannerSuccess;

  /// Aviso de muestra.
  ///
  /// In es, this message translates to:
  /// **'3 hojas por revisar'**
  String get catalogBannerWarningTitle;

  /// Aviso de muestra.
  ///
  /// In es, this message translates to:
  /// **'Tienen marcas dudosas o dobles. Revísalas antes de cerrar.'**
  String get catalogBannerWarning;

  /// Aviso de muestra.
  ///
  /// In es, this message translates to:
  /// **'No pudimos leer la hoja. Acércate un poco y vuelve a intentarlo.'**
  String get catalogBannerDanger;

  /// Etiqueta de barra de progreso de muestra.
  ///
  /// In es, this message translates to:
  /// **'Progreso del examen'**
  String get catalogProgressLabel;

  /// Lectura de una fila de revisión de muestra.
  ///
  /// In es, this message translates to:
  /// **'Pregunta 3: marcó B y C. Marca dudosa.'**
  String get catalogReviewDoubt;

  /// Lectura de una fila de revisión de muestra.
  ///
  /// In es, this message translates to:
  /// **'Pregunta 4: marcó C, que es la respuesta correcta.'**
  String get catalogReviewOk;

  /// Selector de tamaño de texto en el catálogo.
  ///
  /// In es, this message translates to:
  /// **'Texto {percent} %'**
  String catalogTextScale(int percent);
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
