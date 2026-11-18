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

  /// Título del escáner.
  ///
  /// In es, this message translates to:
  /// **'Escanear hojas'**
  String get scannerTitle;

  /// Indicación dentro del visor del escáner.
  ///
  /// In es, this message translates to:
  /// **'Pon la hoja dentro del marco'**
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

  /// Título de la revisión de una hoja escaneada.
  ///
  /// In es, this message translates to:
  /// **'Revisar hoja'**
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
  /// **'Grupos'**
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

  /// Botón para importar los estudiantes.
  ///
  /// In es, this message translates to:
  /// **'Importar {count}'**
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

  /// Campo de búsqueda del banco de preguntas.
  ///
  /// In es, this message translates to:
  /// **'Buscar pregunta'**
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
  /// **'Verdadero / falso'**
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
  /// **'Toca la letra de cada respuesta correcta.'**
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
  /// **'Exámenes'**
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

  /// Etiqueta del campo de instrucciones del examen.
  ///
  /// In es, this message translates to:
  /// **'Instrucciones'**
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

  /// Saludo de Inicio por la mañana.
  ///
  /// In es, this message translates to:
  /// **'Buenos días'**
  String get homeGreetingMorning;

  /// Saludo de Inicio por la tarde.
  ///
  /// In es, this message translates to:
  /// **'Buenas tardes'**
  String get homeGreetingAfternoon;

  /// Saludo de Inicio por la noche.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches'**
  String get homeGreetingEvening;

  /// Etiqueta bajo la cifra de exámenes en Inicio.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{examen} other{exámenes}}'**
  String homeStatExams(int count);

  /// Etiqueta bajo la cifra de grupos en Inicio.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{grupo} other{grupos}}'**
  String homeStatGroups(int count);

  /// Etiqueta bajo la cifra de preguntas en Inicio.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{pregunta en el banco} other{preguntas en el banco}}'**
  String homeStatQuestions(int count);

  /// Título de la tarjeta de acciones rápidas en Inicio.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres hacer?'**
  String get homeQuickTitle;

  /// Texto de la tarjeta de acciones rápidas en Inicio.
  ///
  /// In es, this message translates to:
  /// **'Escanea las hojas ya llenas o prepara un examen nuevo.'**
  String get homeQuickBody;

  /// Botón principal de Inicio para abrir el escáner.
  ///
  /// In es, this message translates to:
  /// **'Escanear hojas'**
  String get homeScan;

  /// Título de la sección de exámenes recientes en Inicio.
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get homeRecent;

  /// Enlace para ver la lista completa.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get homeSeeAll;

  /// Sección de Inicio con accesos provisionales.
  ///
  /// In es, this message translates to:
  /// **'Herramientas de prueba'**
  String get homeTools;

  /// Botón de menú con más acciones.
  ///
  /// In es, this message translates to:
  /// **'Más opciones'**
  String get moreOptions;

  /// Campo de búsqueda en la lista de grupos.
  ///
  /// In es, this message translates to:
  /// **'Buscar grupo'**
  String get groupsSearch;

  /// Lista de grupos filtrada sin resultados.
  ///
  /// In es, this message translates to:
  /// **'Ningún grupo coincide con la búsqueda.'**
  String get groupsNoResults;

  /// Enlace a los grupos archivados.
  ///
  /// In es, this message translates to:
  /// **'Archivados'**
  String get groupsArchivedLink;

  /// Pestaña del detalle de grupo.
  ///
  /// In es, this message translates to:
  /// **'Estudiantes'**
  String get groupTabStudents;

  /// Pestaña del detalle de grupo.
  ///
  /// In es, this message translates to:
  /// **'Exámenes'**
  String get groupTabExams;

  /// Etiqueta bajo la cifra de estudiantes del grupo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{estudiante} other{estudiantes}}'**
  String groupStatStudents(int count);

  /// Etiqueta bajo la cifra de exámenes del grupo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{examen} other{exámenes}}'**
  String groupStatExams(int count);

  /// Nota bajo la lista de estudiantes.
  ///
  /// In es, this message translates to:
  /// **'Los estudiantes no necesitan cuenta.'**
  String get studentsNoAccount;

  /// Pestaña de exámenes vacía en el detalle de grupo.
  ///
  /// In es, this message translates to:
  /// **'Este grupo todavía no tiene exámenes.'**
  String get groupExamsEmpty;

  /// Botón corto para agregar un estudiante.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get studentAddShort;

  /// Botón corto para importar estudiantes.
  ///
  /// In es, this message translates to:
  /// **'Importar lista'**
  String get studentsImportShort;

  /// Etiqueta del menú de un estudiante.
  ///
  /// In es, this message translates to:
  /// **'Opciones de {name}'**
  String studentOptions(String name);

  /// Paso de la importación.
  ///
  /// In es, this message translates to:
  /// **'Archivo'**
  String get importStepFile;

  /// Paso de la importación.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get importStepReview;

  /// Paso de la importación.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get importStepSave;

  /// Subtítulo de la importación: archivo y grupo de destino.
  ///
  /// In es, this message translates to:
  /// **'{file} → {group}'**
  String importSubtitle(String file, String group);

  /// Cantidad de estudiantes listos para importar.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 listo} other{{count} listos}}'**
  String importReady(int count);

  /// Sección de la importación para elegir columnas.
  ///
  /// In es, this message translates to:
  /// **'Columnas'**
  String get importColumnsTitle;

  /// Filtro de la lista de exámenes.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get examsFilterAll;

  /// Filtro de la lista de exámenes.
  ///
  /// In es, this message translates to:
  /// **'Borradores'**
  String get examsFilterDrafts;

  /// Filtro de la lista de exámenes.
  ///
  /// In es, this message translates to:
  /// **'Listos'**
  String get examsFilterReady;

  /// Filtro de la lista de exámenes.
  ///
  /// In es, this message translates to:
  /// **'Corregidos'**
  String get examsFilterGraded;

  /// Lista de exámenes filtrada sin resultados.
  ///
  /// In es, this message translates to:
  /// **'No hay exámenes con este filtro.'**
  String get examsFilterEmpty;

  /// Uso del límite del plan gratis.
  ///
  /// In es, this message translates to:
  /// **'Plan gratis: {used} de {max} exámenes activos'**
  String examsPlanUsage(int used, int max);

  /// Paso de la creación del examen.
  ///
  /// In es, this message translates to:
  /// **'Detalles'**
  String get examStepDetails;

  /// Paso de la creación del examen.
  ///
  /// In es, this message translates to:
  /// **'Preguntas'**
  String get examStepQuestions;

  /// Ayuda bajo el título del examen.
  ///
  /// In es, this message translates to:
  /// **'Aparece en la hoja de cada estudiante.'**
  String get examTitleHelper;

  /// Texto del selector de grupo vacío.
  ///
  /// In es, this message translates to:
  /// **'Elige un grupo'**
  String get examGroupHint;

  /// Botón para ir al siguiente paso.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// Cantidad de preguntas del examen.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin preguntas} =1{1 pregunta} other{{count} preguntas}}'**
  String examQuestionCount(int count);

  /// Botón para crear una pregunta nueva en el examen.
  ///
  /// In es, this message translates to:
  /// **'Nueva'**
  String get examAddNew;

  /// Botón para agregar preguntas del banco al examen.
  ///
  /// In es, this message translates to:
  /// **'Del banco'**
  String get examAddBank;

  /// Tipo y puntaje de una pregunta del examen.
  ///
  /// In es, this message translates to:
  /// **'{type} · {points} pts'**
  String examQuestionMeta(String type, String points);

  /// Etiqueta junto al total de preguntas del banco.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{pregunta propia} other{preguntas propias}}'**
  String bankCount(int count);

  /// Botón para salir del escáner.
  ///
  /// In es, this message translates to:
  /// **'Cerrar escáner'**
  String get scannerClose;

  /// Lectura de cuántas esquinas ve el escáner.
  ///
  /// In es, this message translates to:
  /// **'{count} de 4 esquinas a la vista'**
  String scannerMarkers(int count);

  /// Título de la sección de informes.
  ///
  /// In es, this message translates to:
  /// **'Informes'**
  String get reportsTitle;

  /// Subtítulo de la sección de informes.
  ///
  /// In es, this message translates to:
  /// **'Calificaciones por grupo y período'**
  String get reportsSubtitle;

  /// Informes sin datos todavía.
  ///
  /// In es, this message translates to:
  /// **'Cuando corrijas tus primeros exámenes, aquí verás las notas de cada grupo y podrás exportarlas a Excel o PDF.'**
  String get reportsEmpty;

  /// Cantidad de preguntas elegidas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 seleccionada} other{{count} seleccionadas}}'**
  String selectedCount(int count);

  /// Cantidad de grupos.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 grupo} other{{count} grupos}}'**
  String groupsCount(int count);

  /// Chip con las filas descartadas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 descartado} other{{count} descartados}}'**
  String importDiscardedShort(int count);

  /// Abreviatura de puntos junto a un campo.
  ///
  /// In es, this message translates to:
  /// **'pts'**
  String get pointsUnit;

  /// Lectura de una burbuja en la revisión de la hoja.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {number}, opción {letter}'**
  String scanReviewBubble(int number, String letter);

  /// Nombre de la app en minúsculas junto a la marca (las cuatro burbujas).
  ///
  /// In es, this message translates to:
  /// **'examen en celular'**
  String get brandWordmark;

  /// Estado de guardado bajo el saludo de Inicio (todo se guarda en el dispositivo).
  ///
  /// In es, this message translates to:
  /// **'Todo guardado en el teléfono'**
  String get homeSavedStatus;

  /// Etiqueta bajo la cifra de hojas pendientes de escanear en Inicio.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{hoja por escanear} other{hojas por escanear}}'**
  String homeStatSheetsToScan(int count);

  /// Etiqueta bajo la cifra de marcas dudosas por revisar en Inicio.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{marca por revisar} other{marcas por revisar}}'**
  String homeStatMarksToReview(int count);

  /// Botón principal de la tarjeta del examen en curso en Inicio.
  ///
  /// In es, this message translates to:
  /// **'Seguir escaneando'**
  String get homeContinueScan;

  /// Botón para crear un examen nuevo en la tarjeta de Inicio.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get homeNew;

  /// Grupo y avance de escaneo del examen en curso.
  ///
  /// In es, this message translates to:
  /// **'{group} · {done} de {total} hojas'**
  String homeSheetsProgress(String group, int done, int total);

  /// Nombre accesible de la barra de avance de escaneo.
  ///
  /// In es, this message translates to:
  /// **'Hojas escaneadas'**
  String get homeSheetsProgressLabel;

  /// Etiqueta visible del espacio de anuncio (solo maestro, plan gratis).
  ///
  /// In es, this message translates to:
  /// **'Anuncio'**
  String get adLabel;

  /// Texto del espacio reservado para el anuncio mientras no hay anuncios reales.
  ///
  /// In es, this message translates to:
  /// **'Banner · solo plan gratis'**
  String get adPlaceholder;

  /// Título de la tarjeta azul de Configuración cuando no hay cuenta.
  ///
  /// In es, this message translates to:
  /// **'Sin cuenta'**
  String get settingsNoAccountTitle;

  /// Texto de la tarjeta azul de Configuración cuando no hay cuenta.
  ///
  /// In es, this message translates to:
  /// **'Tus datos están solo en este teléfono'**
  String get settingsNoAccountBody;

  /// Botón de la tarjeta azul de Configuración: abre la cuenta opcional para respaldar.
  ///
  /// In es, this message translates to:
  /// **'Respaldar'**
  String get settingsBackup;

  /// Encabezado de la sección del plan en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Plan'**
  String get settingsSectionPlan;

  /// Fila del plan actual en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Plan actual'**
  String get settingsCurrentPlan;

  /// Nombre del plan gratuito.
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get settingsPlanFree;

  /// Nombre del plan de pago.
  ///
  /// In es, this message translates to:
  /// **'Premium'**
  String get settingsPlanPremium;

  /// Encabezado de la sección de preferencias en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get settingsSectionPreferences;

  /// Fila del idioma en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// Nombre del idioma español.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get settingsLanguageSpanish;

  /// Fila del módulo de currículo en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Currículo'**
  String get settingsCurriculum;

  /// Fila de la escala de notas en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Escala de notas'**
  String get settingsGradeScale;

  /// Escala de notas: nota máxima y nota mínima para aprobar.
  ///
  /// In es, this message translates to:
  /// **'0–{max} · {pass}'**
  String settingsGradeScaleValue(String max, String pass);

  /// Fila del tamaño de papel en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Papel'**
  String get settingsPaper;

  /// Tamaño de papel carta.
  ///
  /// In es, this message translates to:
  /// **'Carta'**
  String get settingsPaperLetter;

  /// Fila del tema (claro/oscuro) en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// Tema que sigue al sistema.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get settingsThemeSystem;

  /// Encabezado de la sección de datos en Configuración.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get settingsSectionData;

  /// Fila para exportar una copia de los datos.
  ///
  /// In es, this message translates to:
  /// **'Exportar copia de seguridad'**
  String get settingsExportBackup;

  /// Fila para importar una copia de los datos.
  ///
  /// In es, this message translates to:
  /// **'Importar copia'**
  String get settingsImportBackup;

  /// Pie de Configuración.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y términos · versión {version} · nombre provisional'**
  String settingsFooter(String version);

  /// Título del aviso de una opción que todavía no está disponible.
  ///
  /// In es, this message translates to:
  /// **'Muy pronto'**
  String get settingsComingSoonTitle;

  /// Texto del aviso de una opción de Configuración que todavía no se puede cambiar.
  ///
  /// In es, this message translates to:
  /// **'Esta opción llega en una próxima versión. Por ahora se usa el valor que ves.'**
  String get settingsComingSoonBody;

  /// Título de la pantalla de planes.
  ///
  /// In es, this message translates to:
  /// **'Planes'**
  String get plansTitle;

  /// Subtítulo de la pantalla de planes.
  ///
  /// In es, this message translates to:
  /// **'Cancela cuando quieras desde la tienda.'**
  String get plansSubtitle;

  /// Opción de pago mensual.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get plansMonthly;

  /// Opción de pago anual.
  ///
  /// In es, this message translates to:
  /// **'Anual'**
  String get plansYearly;

  /// Nombre accesible del selector mensual/anual.
  ///
  /// In es, this message translates to:
  /// **'Período de pago'**
  String get plansPeriod;

  /// Chip que marca el plan actual.
  ///
  /// In es, this message translates to:
  /// **'Tu plan'**
  String get plansYourPlan;

  /// Límite de exámenes del plan gratis.
  ///
  /// In es, this message translates to:
  /// **'Hasta {count} exámenes activos'**
  String plansFreeExams(int count);

  /// Límite de estudiantes del plan gratis.
  ///
  /// In es, this message translates to:
  /// **'Hasta {count} estudiantes por examen'**
  String plansFreeStudents(int count);

  /// Ventaja del plan gratis.
  ///
  /// In es, this message translates to:
  /// **'Escáner y reportes básicos'**
  String get plansFreeScanner;

  /// Limitación del plan gratis.
  ///
  /// In es, this message translates to:
  /// **'Con anuncios'**
  String get plansFreeAds;

  /// Marcador del precio de premium hasta que se decida.
  ///
  /// In es, this message translates to:
  /// **'[Precio por definir]'**
  String get plansPricePending;

  /// Ventaja de premium.
  ///
  /// In es, this message translates to:
  /// **'Sin anuncios'**
  String get plansPremiumNoAds;

  /// Ventaja de premium.
  ///
  /// In es, this message translates to:
  /// **'Exámenes y estudiantes ilimitados'**
  String get plansPremiumUnlimited;

  /// Ventaja de premium.
  ///
  /// In es, this message translates to:
  /// **'Análisis por pregunta y competencia'**
  String get plansPremiumAnalysis;

  /// Ventaja futura de premium.
  ///
  /// In es, this message translates to:
  /// **'IA para generar y corregir (pronto)'**
  String get plansPremiumAi;

  /// Nota al pie de los planes.
  ///
  /// In es, this message translates to:
  /// **'Precios y límites pendientes de confirmar. Tus estudiantes nunca ven anuncios ni compras.'**
  String get plansNote;

  /// Botón para suscribirse a premium.
  ///
  /// In es, this message translates to:
  /// **'Elegir Premium'**
  String get plansChoosePremium;

  /// Botón para restaurar compras de la tienda.
  ///
  /// In es, this message translates to:
  /// **'Restaurar compras'**
  String get plansRestore;

  /// Aviso al tocar comprar o restaurar antes de que existan las compras.
  ///
  /// In es, this message translates to:
  /// **'Las compras llegan en una próxima versión. Por ahora todo funciona con el plan gratis.'**
  String get plansComingSoon;

  /// Título de la pantalla de cuenta opcional.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get accountTitle;

  /// Titular de la pantalla de cuenta opcional (dos líneas).
  ///
  /// In es, this message translates to:
  /// **'Respalda tus datos.\nSi quieres.'**
  String get accountHeadline;

  /// Ventaja de crear cuenta.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad de grupos, exámenes y notas'**
  String get accountBenefitBackup;

  /// Ventaja de crear cuenta.
  ///
  /// In es, this message translates to:
  /// **'Usa la app en el teléfono y en la PC'**
  String get accountBenefitDevices;

  /// Aclaración sobre la cuenta.
  ///
  /// In es, this message translates to:
  /// **'Necesaria solo para el plan premium'**
  String get accountBenefitPremium;

  /// Etiqueta del campo de correo.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get accountEmail;

  /// Etiqueta del campo de contraseña.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get accountPassword;

  /// Ayuda bajo el campo de contraseña.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres.'**
  String get accountPasswordHelp;

  /// Botón para crear la cuenta.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get accountCreate;

  /// Separador entre crear cuenta con correo y con Google/Apple.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get accountOr;

  /// Botón para entrar con Google.
  ///
  /// In es, this message translates to:
  /// **'Google'**
  String get accountGoogle;

  /// Botón para entrar con Apple.
  ///
  /// In es, this message translates to:
  /// **'Apple'**
  String get accountApple;

  /// Botón para salir sin crear cuenta.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get accountNotNow;

  /// Nota al pie de la pantalla de cuenta.
  ///
  /// In es, this message translates to:
  /// **'La app funciona igual sin cuenta.'**
  String get accountWorksWithout;

  /// Aviso al intentar crear cuenta antes de que exista el servidor.
  ///
  /// In es, this message translates to:
  /// **'Las cuentas llegan en una próxima versión. Mientras tanto, todo se guarda en este dispositivo.'**
  String get accountComingSoon;

  /// Subtítulo de Grupos con el año escolar.
  ///
  /// In es, this message translates to:
  /// **'Año escolar {year}'**
  String groupsSchoolYear(String year);

  /// Botón de Grupos para importar una lista de estudiantes.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get groupsImport;

  /// Título de la hoja para elegir el grupo antes de importar.
  ///
  /// In es, this message translates to:
  /// **'¿A qué grupo importas la lista?'**
  String get groupsImportPick;

  /// Fila plegable de los grupos archivados.
  ///
  /// In es, this message translates to:
  /// **'Archivados · {count}'**
  String groupsArchivedToggle(int count);

  /// Número de exámenes de un grupo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 examen} other{{count} exámenes}}'**
  String groupExamCount(int count);

  /// Número de exámenes en borrador de un grupo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 borrador} other{{count} borradores}}'**
  String groupDraftCount(int count);

  /// Número de exámenes listos de un grupo.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 listo} other{{count} listos}}'**
  String groupReadyCount(int count);

  /// Etiqueta bajo la nota promedio del grupo.
  ///
  /// In es, this message translates to:
  /// **'promedio'**
  String get groupStatAverage;

  /// Promedio cuando todavía no hay notas.
  ///
  /// In es, this message translates to:
  /// **'—'**
  String get groupNoAverage;

  /// Nota bajo la lista de estudiantes.
  ///
  /// In es, this message translates to:
  /// **'{count} · los estudiantes no necesitan cuenta.'**
  String studentsFooter(String count);

  /// Filtro de exámenes impresos que esperan ser escaneados.
  ///
  /// In es, this message translates to:
  /// **'Por corregir'**
  String get examsFilterToGrade;

  /// Nombre accesible del grupo de filtros de exámenes.
  ///
  /// In es, this message translates to:
  /// **'Filtrar exámenes'**
  String get examsFilterLabel;

  /// Botón y campo para buscar exámenes.
  ///
  /// In es, this message translates to:
  /// **'Buscar examen'**
  String get examsSearch;

  /// Lista vacía al buscar exámenes.
  ///
  /// In es, this message translates to:
  /// **'Ningún examen coincide con la búsqueda.'**
  String get examsNoResults;

  /// Inicio del aviso del límite del plan gratis (termina en espacio).
  ///
  /// In es, this message translates to:
  /// **'Plan gratis: '**
  String get examsPlanPrefix;

  /// Exámenes activos usados de los permitidos, en negrita.
  ///
  /// In es, this message translates to:
  /// **'{used} de {max}'**
  String examsPlanCount(int used, int max);

  /// Final del aviso del límite del plan gratis (empieza con espacio).
  ///
  /// In es, this message translates to:
  /// **' exámenes activos'**
  String get examsPlanSuffix;

  /// Enlace a la pantalla de planes.
  ///
  /// In es, this message translates to:
  /// **'Ver planes'**
  String get examsSeePlans;

  /// Estado de un examen listo, en la lista de exámenes.
  ///
  /// In es, this message translates to:
  /// **'Listo para imprimir'**
  String get examStatusReadyLong;

  /// Paso 3 de crear un examen: versiones A/B/C/D.
  ///
  /// In es, this message translates to:
  /// **'Versiones'**
  String get examStepVersions;

  /// Etiqueta del selector de escala de notas del examen.
  ///
  /// In es, this message translates to:
  /// **'Escala'**
  String get examFieldScale;

  /// Opción de escala: nota máxima y nota para aprobar.
  ///
  /// In es, this message translates to:
  /// **'0–{max} · aprueba {pass}'**
  String examScaleOption(int max, int pass);

  /// Etiqueta del tamaño de papel del examen.
  ///
  /// In es, this message translates to:
  /// **'Papel'**
  String get examFieldPaper;

  /// Tamaño de papel A4.
  ///
  /// In es, this message translates to:
  /// **'A4'**
  String get examPaperA4;

  /// Aviso al elegir A4 antes de que exista.
  ///
  /// In es, this message translates to:
  /// **'Por ahora las hojas se imprimen en tamaño carta. A4 llega en una próxima versión.'**
  String get examPaperComingSoon;

  /// Indicador en la barra del examen: los cambios ya están guardados.
  ///
  /// In es, this message translates to:
  /// **'Borrador guardado'**
  String get examDraftSaved;

  /// Nombre accesible del indicador de pasos.
  ///
  /// In es, this message translates to:
  /// **'Pasos para crear el examen'**
  String get examStepsLabel;

  /// Puntaje total del examen junto al número de preguntas.
  ///
  /// In es, this message translates to:
  /// **'{points} pts'**
  String examPointsShort(String points);

  /// Acción para abrir la pregunta en el banco.
  ///
  /// In es, this message translates to:
  /// **'Editar pregunta'**
  String get examEditQuestion;

  /// Título de la hoja de opciones de una pregunta del examen.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {number}'**
  String examQuestionOptionsTitle(int number);

  /// Pista accesible de cada pregunta del editor.
  ///
  /// In es, this message translates to:
  /// **'Toca para cambiar el puntaje o quitarla; mantén presionada para moverla.'**
  String get examQuestionTapHint;

  /// Filtro por grado del banco.
  ///
  /// In es, this message translates to:
  /// **'Grado'**
  String get bankFilterGrade;

  /// Filtro por área del banco.
  ///
  /// In es, this message translates to:
  /// **'Área'**
  String get bankFilterArea;

  /// Filtro por tipo de pregunta del banco.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get bankFilterType;

  /// Opción para quitar el filtro de grado.
  ///
  /// In es, this message translates to:
  /// **'Todos los grados'**
  String get bankAllGrades;

  /// Opción para quitar el filtro de área.
  ///
  /// In es, this message translates to:
  /// **'Todas las áreas'**
  String get bankAllAreas;

  /// Aviso del banco: las competencias están deshabilitadas hasta validar el currículo.
  ///
  /// In es, this message translates to:
  /// **'Las etiquetas de competencia se activarán cuando el currículo esté validado.'**
  String get bankCompetencyNotice;

  /// En cuántos exámenes se usa una pregunta.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin usar} =1{1 examen} other{{count} exámenes}}'**
  String bankUsage(int count);

  /// Pista accesible de cada pregunta del banco.
  ///
  /// In es, this message translates to:
  /// **'Toca para editar; mantén presionada para más opciones.'**
  String get bankQuestionHint;

  /// Indicador de paso del importador.
  ///
  /// In es, this message translates to:
  /// **'Paso {step} de {total} · {text}'**
  String importStepCaption(int step, int total, String text);

  /// Descripción del paso 1 del importador.
  ///
  /// In es, this message translates to:
  /// **'elige el archivo'**
  String get importStepFileDesc;

  /// Descripción del paso 2 del importador.
  ///
  /// In es, this message translates to:
  /// **'revisa antes de importar'**
  String get importStepReviewDesc;

  /// Selector de la columna del número de lista.
  ///
  /// In es, this message translates to:
  /// **'Número de lista'**
  String get importNumberColumnShort;

  /// Selector de la columna del nombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get importNameColumnShort;

  /// Opción de columna en los selectores del importador.
  ///
  /// In es, this message translates to:
  /// **'Columna {letter}'**
  String importColumnOnly(String letter);

  /// Encabezado de la columna del número en la vista previa.
  ///
  /// In es, this message translates to:
  /// **'N.º'**
  String get importColNumber;

  /// Encabezado de la columna del nombre en la vista previa.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get importColName;

  /// Encabezado de la columna del estado en la vista previa.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get importColStatus;

  /// Fila descartada por estar vacía.
  ///
  /// In es, this message translates to:
  /// **'Fila {row} vacía'**
  String importRowEmpty(int row);

  /// Fila descartada por no tener nombre.
  ///
  /// In es, this message translates to:
  /// **'Fila {row} sin nombre'**
  String importRowNoName(int row);

  /// Fila descartada por repetir un nombre.
  ///
  /// In es, this message translates to:
  /// **'{name} · duplicada'**
  String importRowDuplicate(String name);

  /// Estado accesible de una fila que se importará.
  ///
  /// In es, this message translates to:
  /// **'Se importará'**
  String get importStatusOk;

  /// Estado accesible de una fila descartada.
  ///
  /// In es, this message translates to:
  /// **'Descartada'**
  String get importStatusDiscarded;

  /// Botón que muestra los ajustes avanzados de columnas.
  ///
  /// In es, this message translates to:
  /// **'Más opciones de columnas'**
  String get importMoreOptions;

  /// Etiqueta de hojas por escanear con el grupo, en Inicio de PC.
  ///
  /// In es, this message translates to:
  /// **'{label} · {group}'**
  String homeStatSheetsGroup(String label, String group);

  /// Etiqueta de marcas dudosas en Inicio de PC.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{marca espera tu confirmación} other{marcas esperan tu confirmación}}'**
  String homeStatMarksWaiting(int count);

  /// Etiqueta del total de estudiantes en Inicio de PC.
  ///
  /// In es, this message translates to:
  /// **'{students, plural, =1{estudiante} other{estudiantes}} en {groups, plural, =1{1 grupo} other{{groups} grupos}}'**
  String homeStatStudents(int students, int groups);

  /// Título de la tabla de exámenes en Inicio de PC.
  ///
  /// In es, this message translates to:
  /// **'Exámenes recientes'**
  String get homeRecentExams;

  /// Encabezado de columna.
  ///
  /// In es, this message translates to:
  /// **'Examen'**
  String get homeColExam;

  /// Encabezado de columna.
  ///
  /// In es, this message translates to:
  /// **'Grupo'**
  String get homeColGroup;

  /// Encabezado de columna.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get homeColStatus;

  /// Encabezado de columna.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get homeColDetail;

  /// Estado de guardado al pie de la navegación lateral.
  ///
  /// In es, this message translates to:
  /// **'Todo guardado en este dispositivo'**
  String get sideNavSaved;

  /// Subtítulo del escáner: la lectura ocurre en el dispositivo.
  ///
  /// In es, this message translates to:
  /// **'Sin internet · se lee en el teléfono'**
  String get scannerSubtitle;

  /// Botón para encender o apagar la linterna.
  ///
  /// In es, this message translates to:
  /// **'Linterna'**
  String get scannerFlash;

  /// Subtítulo: pregunta dudosa actual y total.
  ///
  /// In es, this message translates to:
  /// **'{current} de {total} por revisar'**
  String scanReviewPending(int current, int total);

  /// Subtítulo cuando no quedan marcas dudosas.
  ///
  /// In es, this message translates to:
  /// **'Nada por revisar'**
  String get scanReviewNonePending;

  /// Estado de una pregunta con marca dudosa.
  ///
  /// In es, this message translates to:
  /// **'Dudosa'**
  String get scanReviewDoubtful;

  /// Estado de una pregunta leída sin dudas.
  ///
  /// In es, this message translates to:
  /// **'Leída'**
  String get scanReviewRead;

  /// Aviso de marca doble.
  ///
  /// In es, this message translates to:
  /// **'La pregunta {number} tiene dos marcas. Toca la que vale o déjala en blanco: nunca se cuenta sola.'**
  String scanReviewDoubleMark(int number);

  /// Aviso de marca débil.
  ///
  /// In es, this message translates to:
  /// **'La pregunta {number} tiene una marca débil o borrada. Toca la que vale o déjala en blanco: nunca se cuenta sola.'**
  String scanReviewFaintMark(int number);

  /// Aviso cuando ya no hay dudas.
  ///
  /// In es, this message translates to:
  /// **'No quedan marcas dudosas. Revisa y confirma la hoja.'**
  String get scanReviewAllClear;

  /// Etiqueta bajo el número de preguntas respondidas.
  ///
  /// In es, this message translates to:
  /// **'de {total} · respondidas'**
  String scanReviewAnswered(int total);

  /// Botón: la pregunta dudosa queda sin respuesta.
  ///
  /// In es, this message translates to:
  /// **'Dejar en blanco'**
  String get scanReviewLeaveBlank;

  /// Botón: acepta la respuesta elegida.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get scanReviewConfirm;

  /// Quién llenó la hoja (según el QR) en la revisión.
  ///
  /// In es, this message translates to:
  /// **'Estudiante {studentId}'**
  String scanReviewStudent(String studentId);

  /// Versión de la hoja y tiempo de lectura.
  ///
  /// In es, this message translates to:
  /// **'Versión {version} · leída en {ms} ms'**
  String scanReviewSheetMeta(String version, int ms);

  /// Selector del grupo en Informes.
  ///
  /// In es, this message translates to:
  /// **'Grupo'**
  String get reportsGroup;

  /// Selector del período en Informes.
  ///
  /// In es, this message translates to:
  /// **'Período'**
  String get reportsPeriod;

  /// Período: todo el año escolar.
  ///
  /// In es, this message translates to:
  /// **'Todo el año'**
  String get reportsWholeYear;

  /// Etiqueta bajo el promedio del grupo.
  ///
  /// In es, this message translates to:
  /// **'promedio'**
  String get reportsAverage;

  /// Etiqueta bajo el número de estudiantes con nota menor que la de aprobar.
  ///
  /// In es, this message translates to:
  /// **'bajo {pass}'**
  String reportsBelow(int pass);

  /// Encabezado de la columna de estudiantes.
  ///
  /// In es, this message translates to:
  /// **'Estudiante'**
  String get reportsStudent;

  /// Celda sin nota todavía.
  ///
  /// In es, this message translates to:
  /// **'—'**
  String get reportsNoGrade;

  /// Nota bajo la tabla mientras no hay notas.
  ///
  /// In es, this message translates to:
  /// **'Las notas aparecen aquí cuando escanees las hojas de cada examen.'**
  String get reportsNoGradesYet;

  /// Botón para exportar las notas en PDF.
  ///
  /// In es, this message translates to:
  /// **'PDF'**
  String get reportsExportPdf;

  /// Botón para exportar las notas a Excel.
  ///
  /// In es, this message translates to:
  /// **'Exportar Excel'**
  String get reportsExportExcel;

  /// Aviso al tocar exportar antes de que exista.
  ///
  /// In es, this message translates to:
  /// **'La exportación llega en una próxima versión, junto con las notas.'**
  String get reportsExportSoon;

  /// Informes sin grupos.
  ///
  /// In es, this message translates to:
  /// **'Crea un grupo para ver sus calificaciones aquí.'**
  String get reportsNoGroups;

  /// Título de la pantalla de impresión.
  ///
  /// In es, this message translates to:
  /// **'Imprimir'**
  String get printTitle;

  /// Examen y grupo bajo el título de Imprimir.
  ///
  /// In es, this message translates to:
  /// **'{exam} · {group}'**
  String printSubtitle(String exam, String group);

  /// Etiqueta bajo el número de hojas.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{hoja para imprimir} other{hojas para imprimir}}'**
  String printSheetsCount(int count);

  /// Detalle de las hojas de respuestas.
  ///
  /// In es, this message translates to:
  /// **'Cada una con nombre, versión y QR. Carta.'**
  String get printSheetsBody;

  /// Elemento de impresión: el examen.
  ///
  /// In es, this message translates to:
  /// **'Examen'**
  String get printExam;

  /// Versiones y páginas del examen.
  ///
  /// In es, this message translates to:
  /// **'{versions, plural, =1{1 versión} other{{versions} versiones}} · {pages, plural, =1{1 página} other{{pages} páginas}}'**
  String printExamDetail(int versions, int pages);

  /// Elemento de impresión: hojas de respuestas.
  ///
  /// In es, this message translates to:
  /// **'Hojas de respuestas'**
  String get printAnswerSheets;

  /// Detalle de las hojas de respuestas.
  ///
  /// In es, this message translates to:
  /// **'{count}, una por estudiante'**
  String printAnswerSheetsDetail(int count);

  /// Elemento de impresión: hojas sin nombre.
  ///
  /// In es, this message translates to:
  /// **'Hojas extra en blanco'**
  String get printExtraSheets;

  /// Detalle de las hojas extra.
  ///
  /// In es, this message translates to:
  /// **'Se asignan al escanear'**
  String get printExtraSheetsDetail;

  /// Elemento de impresión: la clave de respuestas.
  ///
  /// In es, this message translates to:
  /// **'Clave del maestro'**
  String get printKey;

  /// Detalle de la clave.
  ///
  /// In es, this message translates to:
  /// **'1 página · no la entregues'**
  String get printKeyDetail;

  /// Aviso en la pantalla de impresión.
  ///
  /// In es, this message translates to:
  /// **'Funciona sin internet. Si no hay impresora cerca, comparte el PDF.'**
  String get printOfflineNote;

  /// Botón para compartir el PDF.
  ///
  /// In es, this message translates to:
  /// **'Compartir PDF'**
  String get printShare;

  /// Botón para imprimir.
  ///
  /// In es, this message translates to:
  /// **'Imprimir'**
  String get printPrint;

  /// Botón para quitar una hoja extra.
  ///
  /// In es, this message translates to:
  /// **'Una hoja extra menos'**
  String get printLess;

  /// Botón para agregar una hoja extra.
  ///
  /// In es, this message translates to:
  /// **'Una hoja extra más'**
  String get printMore;

  /// Estado accesible de un elemento que se imprime.
  ///
  /// In es, this message translates to:
  /// **'Incluido'**
  String get printIncluded;

  /// Estado accesible de un elemento que no se imprime.
  ///
  /// In es, this message translates to:
  /// **'No incluido'**
  String get printExcluded;

  /// Aviso cuando el examen no cabe en la hoja.
  ///
  /// In es, this message translates to:
  /// **'La hoja de respuestas admite hasta {max} preguntas con hasta 5 opciones (A–E). Divide el examen o quita opciones.'**
  String printTooManyQuestions(int max);

  /// Puntaje junto a cada pregunta impresa.
  ///
  /// In es, this message translates to:
  /// **'({points} pts)'**
  String printPoints(String points);

  /// Título de la página de la clave.
  ///
  /// In es, this message translates to:
  /// **'Clave de respuestas'**
  String get printKeyTitle;

  /// Aviso en la página de la clave.
  ///
  /// In es, this message translates to:
  /// **'no la entregues a los estudiantes'**
  String get printKeyWarning;

  /// Línea impresa en cada hoja de respuestas.
  ///
  /// In es, this message translates to:
  /// **'{exam} · {student}'**
  String printSheetStudent(String exam, String student);

  /// Grupo y puntaje en el examen impreso.
  ///
  /// In es, this message translates to:
  /// **'{group} · {points} pts'**
  String printExamSubtitle(String group, String points);

  /// Título de la sección de versiones.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 versión} other{{count} versiones}}'**
  String versionsCount(int count);

  /// Interruptor: cambiar el orden de las preguntas en cada versión.
  ///
  /// In es, this message translates to:
  /// **'Barajar preguntas'**
  String get versionsShuffleQuestions;

  /// Interruptor: cambiar el orden de las opciones en cada versión.
  ///
  /// In es, this message translates to:
  /// **'Barajar opciones'**
  String get versionsShuffleOptions;

  /// Interruptor para dejar preguntas en su lugar, sin preguntas elegidas.
  ///
  /// In es, this message translates to:
  /// **'Fijar preguntas'**
  String get versionsPinNone;

  /// Interruptor con las preguntas fijas, p. ej. «1 y 2».
  ///
  /// In es, this message translates to:
  /// **'Fijar preguntas {numbers}'**
  String versionsPinSome(String numbers);

  /// Interruptor con una sola pregunta fija.
  ///
  /// In es, this message translates to:
  /// **'Fijar pregunta {number}'**
  String versionsPinOne(String number);

  /// Detalle del interruptor de preguntas fijas.
  ///
  /// In es, this message translates to:
  /// **'Quedan en su lugar en todas las versiones'**
  String get versionsPinDetail;

  /// Une el final de una lista: «1, 2 y 3».
  ///
  /// In es, this message translates to:
  /// **'{first} y {last}'**
  String listAnd(String first, String last);

  /// Nota bajo las opciones de versiones.
  ///
  /// In es, this message translates to:
  /// **'Siempre salen iguales a partir de una semilla: la versión {letter} es la misma en cualquier dispositivo. Se asignan alternadas por número de lista.'**
  String versionsNote(String letter);

  /// Nota cuando no se baraja nada (una sola versión).
  ///
  /// In es, this message translates to:
  /// **'Sin barajar, todos reciben el mismo examen.'**
  String get versionsNoteSingle;

  /// Botón para ver las claves de cada versión.
  ///
  /// In es, this message translates to:
  /// **'Ver claves'**
  String get versionsSeeKeys;

  /// Botón para ir a la impresión.
  ///
  /// In es, this message translates to:
  /// **'Ir a imprimir'**
  String get versionsGoPrint;

  /// Título de la hoja con las claves por versión.
  ///
  /// In es, this message translates to:
  /// **'Claves de respuestas'**
  String get versionsKeysTitle;

  /// Encabezado de la columna de número de pregunta en las claves.
  ///
  /// In es, this message translates to:
  /// **'Preg.'**
  String get versionsKeysQuestion;

  /// Lectura accesible de una versión.
  ///
  /// In es, this message translates to:
  /// **'Versión {letter}. Clave: {key}'**
  String versionTileSemantics(String letter, String key);

  /// Título de la hoja para elegir preguntas fijas.
  ///
  /// In es, this message translates to:
  /// **'Preguntas fijas'**
  String get versionsPinPickerTitle;

  /// Nombre de una versión del examen.
  ///
  /// In es, this message translates to:
  /// **'Versión {letter}'**
  String versionLetter(String letter);

  /// Paso actual del onboarding.
  ///
  /// In es, this message translates to:
  /// **'Paso {step} de {total}'**
  String onboardingStep(int step, int total);

  /// Título de la bienvenida.
  ///
  /// In es, this message translates to:
  /// **'Crea, imprime\ny corrige'**
  String get onboardingWelcomeTitle;

  /// Texto de la bienvenida.
  ///
  /// In es, this message translates to:
  /// **'Exámenes en papel que corriges con la cámara de tu celular, en segundos.'**
  String get onboardingWelcomeBody;

  /// Etiqueta del idioma en la bienvenida.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get onboardingLanguage;

  /// Botón para empezar el onboarding o la app.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get onboardingStart;

  /// Título del paso que explica la app.
  ///
  /// In es, this message translates to:
  /// **'Así\nfunciona'**
  String get onboardingHowTitle;

  /// Texto del paso que explica la app.
  ///
  /// In es, this message translates to:
  /// **'Tres pasos, sin internet y sin cuenta.'**
  String get onboardingHowBody;

  /// Paso 1 de la explicación.
  ///
  /// In es, this message translates to:
  /// **'Crea el examen'**
  String get onboardingHowCreate;

  /// Detalle del paso 1 de la explicación.
  ///
  /// In es, this message translates to:
  /// **'Escribe tus preguntas o tómalas de tu banco. Salen 4 versiones.'**
  String get onboardingHowCreateBody;

  /// Paso 2 de la explicación.
  ///
  /// In es, this message translates to:
  /// **'Imprime'**
  String get onboardingHowPrint;

  /// Detalle del paso 2 de la explicación.
  ///
  /// In es, this message translates to:
  /// **'Cada estudiante recibe su hoja de respuestas con nombre y QR.'**
  String get onboardingHowPrintBody;

  /// Paso 3 de la explicación.
  ///
  /// In es, this message translates to:
  /// **'Corrige con la cámara'**
  String get onboardingHowScan;

  /// Detalle del paso 3 de la explicación.
  ///
  /// In es, this message translates to:
  /// **'Pasa las hojas frente al celular y las notas salen solas.'**
  String get onboardingHowScanBody;

  /// Título del paso de nombre y currículo.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde\nenseñas?'**
  String get onboardingWhereTitle;

  /// Texto del paso de nombre y currículo.
  ///
  /// In es, this message translates to:
  /// **'Así organizamos tus grupos y preguntas. Lo puedes cambiar después.'**
  String get onboardingWhereBody;

  /// Etiqueta del nombre del maestro.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get onboardingName;

  /// Ayuda bajo el nombre del maestro.
  ///
  /// In es, this message translates to:
  /// **'Aparece en los exámenes impresos.'**
  String get onboardingNameHelper;

  /// Etiqueta de la elección de currículo.
  ///
  /// In es, this message translates to:
  /// **'Currículo'**
  String get onboardingCurriculum;

  /// Detalle de un currículo de país.
  ///
  /// In es, this message translates to:
  /// **'Niveles, grados y áreas · competencias por validar'**
  String get onboardingCurriculumCountryDetail;

  /// Opción de currículo genérico.
  ///
  /// In es, this message translates to:
  /// **'Otro país'**
  String get onboardingCurriculumOther;

  /// Detalle del currículo genérico.
  ///
  /// In es, this message translates to:
  /// **'Banco genérico por materia y grado'**
  String get onboardingCurriculumOtherDetail;

  /// Aviso en el onboarding.
  ///
  /// In es, this message translates to:
  /// **'Funciona sin internet y no necesitas cuenta para empezar.'**
  String get onboardingOfflineNote;

  /// Título del paso de la escala de notas.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo\ncalificas?'**
  String get onboardingGradeTitle;

  /// Texto del paso de la escala de notas.
  ///
  /// In es, this message translates to:
  /// **'La usamos en los exámenes nuevos. Puedes cambiarla en cada examen.'**
  String get onboardingGradeBody;

  /// Etiqueta de la elección de escala.
  ///
  /// In es, this message translates to:
  /// **'Escala de notas'**
  String get onboardingGradeScale;

  /// Opción de escala de notas.
  ///
  /// In es, this message translates to:
  /// **'De 0 a {max}'**
  String gradeScaleOption(String max);

  /// Detalle de una escala: nota mínima.
  ///
  /// In es, this message translates to:
  /// **'Aprueba con {pass}'**
  String gradeScalePassDetail(String pass);

  /// Botón para volver al paso anterior.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get onboardingBack;

  /// Botón para pasar al siguiente paso.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get onboardingContinue;

  /// Tema claro.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get settingsThemeLight;

  /// Tema oscuro.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get settingsThemeDark;

  /// Título de la hoja para elegir la escala.
  ///
  /// In es, this message translates to:
  /// **'Escala de notas'**
  String get settingsGradeScaleTitle;

  /// Aviso al tocar Papel.
  ///
  /// In es, this message translates to:
  /// **'Por ahora las hojas salen en tamaño Carta. El tamaño A4 llega pronto.'**
  String get settingsPaperA4Soon;

  /// Aviso al tocar Idioma.
  ///
  /// In es, this message translates to:
  /// **'Por ahora la app está en español. Inglés y portugués llegan pronto.'**
  String get settingsLanguageSoon;

  /// Aviso al tocar exportar o importar copia.
  ///
  /// In es, this message translates to:
  /// **'La copia de seguridad en archivo llega pronto. Mientras, tus datos se guardan en este dispositivo.'**
  String get settingsBackupSoon;

  /// Aviso al guardar una hoja corregida.
  ///
  /// In es, this message translates to:
  /// **'{name}: {grade} de {scale}'**
  String scanSaved(String name, String grade, String scale);

  /// Aviso al guardar una hoja sin estudiante.
  ///
  /// In es, this message translates to:
  /// **'Hoja extra guardada: {grade} de {scale}'**
  String scanSavedExtra(String grade, String scale);

  /// Aviso cuando se vuelve a escanear la misma hoja.
  ///
  /// In es, this message translates to:
  /// **'Ya estaba corregida; se reemplazó. {message}'**
  String scanReplaced(String message);

  /// Error: el QR es de otro examen.
  ///
  /// In es, this message translates to:
  /// **'Esta hoja es de un examen que no está en este teléfono.'**
  String get scanExamNotFound;

  /// Error: la versión de la hoja no está guardada.
  ///
  /// In es, this message translates to:
  /// **'Imprime el examen desde este teléfono antes de corregirlo.'**
  String get scanVersionNotPrinted;

  /// Hojas corregidas en el encabezado de Resultados.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} corregidos'**
  String resultsCorrected(int done, int total);

  /// Etiqueta del promedio.
  ///
  /// In es, this message translates to:
  /// **'promedio'**
  String get resultsAverage;

  /// Etiqueta de aprobados.
  ///
  /// In es, this message translates to:
  /// **'aprobaron de {total}'**
  String resultsPassed(int total);

  /// Etiqueta de la pregunta más difícil.
  ///
  /// In es, this message translates to:
  /// **'la más difícil'**
  String get resultsHardest;

  /// Número corto de pregunta.
  ///
  /// In es, this message translates to:
  /// **'P{number}'**
  String resultsQuestionShort(int number);

  /// Pestaña de Resultados.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get resultsTabSummary;

  /// Pestaña de Resultados.
  ///
  /// In es, this message translates to:
  /// **'Estudiantes'**
  String get resultsTabStudents;

  /// Pestaña de Resultados.
  ///
  /// In es, this message translates to:
  /// **'Preguntas'**
  String get resultsTabQuestions;

  /// Título del histograma.
  ///
  /// In es, this message translates to:
  /// **'La mayoría sacó entre {from} y {to}'**
  String resultsMajority(String from, String to);

  /// Sección de preguntas con pocos aciertos.
  ///
  /// In es, this message translates to:
  /// **'Para reforzar'**
  String get resultsReinforce;

  /// Opción incorrecta más elegida.
  ///
  /// In es, this message translates to:
  /// **'Muchos eligieron {letter}.'**
  String resultsCommonWrong(String letter);

  /// Cuando no hay preguntas para reforzar.
  ///
  /// In es, this message translates to:
  /// **'Ninguna pregunta quedó por debajo de 70 % de aciertos.'**
  String get resultsNothingToReinforce;

  /// Botón para exportar a PDF.
  ///
  /// In es, this message translates to:
  /// **'PDF'**
  String get resultsExportPdf;

  /// Botón para exportar a Excel.
  ///
  /// In es, this message translates to:
  /// **'Exportar Excel'**
  String get resultsExportExcel;

  /// Resultados sin hojas.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay hojas corregidas. Escanéalas y aquí verás las notas.'**
  String get resultsEmpty;

  /// Botón para ir al escáner.
  ///
  /// In es, this message translates to:
  /// **'Escanear hojas'**
  String get resultsScan;

  /// Hoja sin estudiante asignado.
  ///
  /// In es, this message translates to:
  /// **'Hoja extra'**
  String get resultsExtraSheet;

  /// Porcentaje de aciertos de una pregunta.
  ///
  /// In es, this message translates to:
  /// **'{pct} % acertó'**
  String resultsCorrectShare(int pct);

  /// Detalle de un estudiante.
  ///
  /// In es, this message translates to:
  /// **'{score} de {max} pts · versión {version}'**
  String resultsPoints(String score, String max, String version);

  /// Lectura accesible de una barra.
  ///
  /// In es, this message translates to:
  /// **'{count} estudiantes entre {from} y {to}'**
  String resultsBarSemantics(int count, String from, String to);

  /// Opción del menú del examen.
  ///
  /// In es, this message translates to:
  /// **'Ver resultados'**
  String get examSeeResults;

  /// Opción del menú del examen para tomarlo en vivo.
  ///
  /// In es, this message translates to:
  /// **'Tomar en Modo Aula'**
  String get liveTakeLive;

  /// Título de la preparación del examen en vivo.
  ///
  /// In es, this message translates to:
  /// **'Modo Aula'**
  String get liveSetupTitle;

  /// Explicación antes de abrir el aula.
  ///
  /// In es, this message translates to:
  /// **'Tus estudiantes entran desde su celular, sin internet: solo tienen que estar en la misma red Wi-Fi que este dispositivo.'**
  String get liveSetupBody;

  /// Etiqueta del tiempo del examen.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get liveDuration;

  /// Duración en minutos.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String liveMinutes(int minutes);

  /// Interruptor: los estudiantes pueden volver a preguntas anteriores.
  ///
  /// In es, this message translates to:
  /// **'Permitir volver atrás'**
  String get liveAllowBack;

  /// Detalle del interruptor de volver atrás.
  ///
  /// In es, this message translates to:
  /// **'Si está apagado, una pregunta a la vez, sin volver atrás'**
  String get liveAllowBackDetail;

  /// Botón para iniciar el examen en vivo.
  ///
  /// In es, this message translates to:
  /// **'Abrir el aula'**
  String get liveOpen;

  /// Mientras arranca el servidor.
  ///
  /// In es, this message translates to:
  /// **'Abriendo el aula…'**
  String get liveStarting;

  /// Error al iniciar el servidor.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el aula en este dispositivo: {error}'**
  String liveStartError(String error);

  /// Aviso sin red local.
  ///
  /// In es, this message translates to:
  /// **'No estás conectado a una red Wi-Fi. Conéctate al Wi-Fi del aula, a un router o activa tu hotspot.'**
  String get liveNoNetwork;

  /// Etiqueta en el encabezado del panel.
  ///
  /// In es, this message translates to:
  /// **'Modo Aula en vivo'**
  String get liveBadge;

  /// Reglas del examen en el panel.
  ///
  /// In es, this message translates to:
  /// **'una pregunta a la vez, sin volver atrás'**
  String get liveRules;

  /// Reglas del examen cuando se puede volver.
  ///
  /// In es, this message translates to:
  /// **'se puede volver atrás'**
  String get liveRulesBack;

  /// Debajo del reloj.
  ///
  /// In es, this message translates to:
  /// **'restantes'**
  String get liveRemaining;

  /// Botón para dar 5 minutos más.
  ///
  /// In es, this message translates to:
  /// **'+5 min'**
  String get liveAddTime;

  /// Botón para terminar el examen en vivo.
  ///
  /// In es, this message translates to:
  /// **'Terminar examen'**
  String get liveEnd;

  /// Confirmación de terminar.
  ///
  /// In es, this message translates to:
  /// **'Se termina el examen para todos y se guardan las respuestas.'**
  String get liveEndConfirm;

  /// Título del QR.
  ///
  /// In es, this message translates to:
  /// **'Escanea para entrar'**
  String get liveScanToJoin;

  /// Nota bajo la dirección.
  ///
  /// In es, this message translates to:
  /// **'Con la app o con el navegador. Cambia cada 10 s.'**
  String get liveQrNote;

  /// Contador de estudiantes en verde.
  ///
  /// In es, this message translates to:
  /// **'en la app'**
  String get liveCountGreen;

  /// Contador de estudiantes en amarillo.
  ///
  /// In es, this message translates to:
  /// **'salieron un momento'**
  String get liveCountYellow;

  /// Contador de estudiantes en rojo.
  ///
  /// In es, this message translates to:
  /// **'fuera de la app'**
  String get liveCountRed;

  /// Estudiante usando la app.
  ///
  /// In es, this message translates to:
  /// **'App'**
  String get livePlatformApp;

  /// Estudiante usando el navegador.
  ///
  /// In es, this message translates to:
  /// **'Navegador'**
  String get livePlatformWeb;

  /// Detalle de un estudiante.
  ///
  /// In es, this message translates to:
  /// **'{platform} · {done}/{total}'**
  String liveProgress(String platform, int done, int total);

  /// Estudiante que entregó.
  ///
  /// In es, this message translates to:
  /// **'{platform} · entregó'**
  String liveSubmitted(String platform);

  /// Estudiante que salió un momento.
  ///
  /// In es, this message translates to:
  /// **'Salió hace {time}'**
  String liveLeftAgo(String time);

  /// Estudiante sin heartbeat.
  ///
  /// In es, this message translates to:
  /// **'Sin señal {time}'**
  String liveNoSignal(String time);

  /// Estudiante bloqueado.
  ///
  /// In es, this message translates to:
  /// **'Cambió de app · {time}'**
  String liveChangedApp(String time);

  /// Segundos.
  ///
  /// In es, this message translates to:
  /// **'{n} s'**
  String liveSeconds(int n);

  /// Minutos.
  ///
  /// In es, this message translates to:
  /// **'{n} min'**
  String liveMinutesShort(int n);

  /// Nota bajo la cuadrícula.
  ///
  /// In es, this message translates to:
  /// **'{shown} de {total} · por número de lista. Quien necesita atención se marca con borde grueso, icono y texto.'**
  String liveGridNote(int shown, int total);

  /// Título de la lista de espera.
  ///
  /// In es, this message translates to:
  /// **'Esperando tu aprobación · {count}'**
  String livePendingTitle(int count);

  /// Detalle de quien pide entrar.
  ///
  /// In es, this message translates to:
  /// **'N.º {n} · {platform}'**
  String livePendingJoin(int n, String platform);

  /// Detalle de quien pide volver.
  ///
  /// In es, this message translates to:
  /// **'N.º {n} · salió {time} · pide volver'**
  String livePendingReentry(int n, String time);

  /// Aprobar una entrada.
  ///
  /// In es, this message translates to:
  /// **'Aprobar'**
  String get liveApprove;

  /// Permitir un reingreso.
  ///
  /// In es, this message translates to:
  /// **'Permitir'**
  String get liveAllow;

  /// Rechazar una entrada (lectura accesible).
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get liveReject;

  /// Cuadrícula vacía.
  ///
  /// In es, this message translates to:
  /// **'Todavía no entra nadie. Pide a tus estudiantes que escaneen el código.'**
  String get liveNobodyYet;

  /// Nota de red en el panel.
  ///
  /// In es, this message translates to:
  /// **'Red local · sin internet · todo se guarda en este dispositivo'**
  String get liveNetworkNote;

  /// Aviso para no cerrar el panel.
  ///
  /// In es, this message translates to:
  /// **'Deja esta pantalla abierta mientras dure el examen.'**
  String get liveKeepOpen;

  /// Etiqueta en la pantalla de unirse.
  ///
  /// In es, this message translates to:
  /// **'Examen en vivo'**
  String get studentLiveBadge;

  /// Indicador de conexión.
  ///
  /// In es, this message translates to:
  /// **'Red del aula'**
  String get studentClassNetwork;

  /// Después del número de preguntas.
  ///
  /// In es, this message translates to:
  /// **'preguntas'**
  String get studentQuestionsCount;

  /// Después de los minutos.
  ///
  /// In es, this message translates to:
  /// **'min'**
  String get studentMinutes;

  /// Campo de nombre.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get studentName;

  /// Campo de número de lista.
  ///
  /// In es, this message translates to:
  /// **'Número de lista'**
  String get studentListNumber;

  /// Ayuda del número de lista.
  ///
  /// In es, this message translates to:
  /// **'Pregúntale a tu maestra si no lo sabes.'**
  String get studentListNumberHelper;

  /// Regla 1.
  ///
  /// In es, this message translates to:
  /// **'Tu maestra aprobará tu entrada.'**
  String get studentRuleApproval;

  /// Regla 2.
  ///
  /// In es, this message translates to:
  /// **'Si sales de esta pantalla, ella lo verá y tendrá que dejarte volver.'**
  String get studentRuleLeave;

  /// Regla 3.
  ///
  /// In es, this message translates to:
  /// **'Sin anuncios. No usamos tu cámara ni tu micrófono.'**
  String get studentRuleNoAds;

  /// Botón para unirse.
  ///
  /// In es, this message translates to:
  /// **'Unirme al examen'**
  String get studentJoin;

  /// Mientras conecta.
  ///
  /// In es, this message translates to:
  /// **'Conectando con tu maestra…'**
  String get studentConnecting;

  /// Sin conexión.
  ///
  /// In es, this message translates to:
  /// **'Se perdió la conexión. Tus respuestas están guardadas; reintentando…'**
  String get studentDisconnected;

  /// Esperando aprobación.
  ///
  /// In es, this message translates to:
  /// **'Listo. Espera a que tu maestra apruebe tu entrada.'**
  String get studentWaitingJoin;

  /// Bloqueado.
  ///
  /// In es, this message translates to:
  /// **'Saliste del examen. Pídele a tu maestra que te deje volver.'**
  String get studentWaitingReentry;

  /// Token vencido.
  ///
  /// In es, this message translates to:
  /// **'Este código ya cambió. Escanea otra vez el código de la pantalla.'**
  String get studentErrorExpired;

  /// Número desconocido.
  ///
  /// In es, this message translates to:
  /// **'Ese número de lista no está en el grupo. Revísalo con tu maestra.'**
  String get studentErrorUnknown;

  /// Sesión cerrada.
  ///
  /// In es, this message translates to:
  /// **'Este examen ya no recibe estudiantes.'**
  String get studentErrorClosed;

  /// Validación.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu número de lista.'**
  String get studentNeedListNumber;

  /// Confirmación al elegir una opción.
  ///
  /// In es, this message translates to:
  /// **'Respuesta guardada en tu teléfono'**
  String get studentSaved;

  /// Botón siguiente.
  ///
  /// In es, this message translates to:
  /// **'Siguiente pregunta'**
  String get studentNext;

  /// Botón anterior.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get studentPrevious;

  /// Botón para entregar.
  ///
  /// In es, this message translates to:
  /// **'Entregar'**
  String get studentSubmit;

  /// Confirmación de entrega.
  ///
  /// In es, this message translates to:
  /// **'Respondiste {done} de {total}. Después de entregar no puedes cambiar nada.'**
  String studentSubmitConfirm(int done, int total);

  /// Pantalla final.
  ///
  /// In es, this message translates to:
  /// **'¡Listo! Entregaste tu examen.'**
  String get studentDone;

  /// Pantalla final, detalle.
  ///
  /// In es, this message translates to:
  /// **'Ya puedes cerrar esta página.'**
  String get studentDoneBody;

  /// Expulsado.
  ///
  /// In es, this message translates to:
  /// **'Tu maestra te sacó del examen.'**
  String get studentKicked;

  /// Nombre corto y número arriba.
  ///
  /// In es, this message translates to:
  /// **'{name} · N.º {n}'**
  String studentWho(String name, int n);

  /// Tiempo terminado.
  ///
  /// In es, this message translates to:
  /// **'Se acabó el tiempo.'**
  String get studentTimeUp;

  /// Ayuda sobre la dirección del aula.
  ///
  /// In es, this message translates to:
  /// **'Toca para ver otra dirección de este dispositivo (si los estudiantes no pueden entrar)'**
  String get liveOtherAddress;

  /// Título del aviso cuando el panel del aula salió de pantalla.
  ///
  /// In es, this message translates to:
  /// **'La app estuvo en segundo plano {time}'**
  String liveWasAway(String time);

  /// Explicación del aviso de segundo plano.
  ///
  /// In es, this message translates to:
  /// **'Mientras no está en pantalla, el teléfono puede cortar la conexión con los estudiantes. Déjala abierta hasta terminar el examen; quienes perdieron la señal se reconectan solos.'**
  String get liveWasAwayBody;

  /// Hoja de Excel con las notas.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get exportSheetGrades;

  /// Hoja de Excel con el análisis por pregunta.
  ///
  /// In es, this message translates to:
  /// **'Preguntas'**
  String get exportSheetQuestions;

  /// Hoja de Excel con el análisis por competencia.
  ///
  /// In es, this message translates to:
  /// **'Competencias'**
  String get exportSheetTags;

  /// Columna: número de lista.
  ///
  /// In es, this message translates to:
  /// **'N.º'**
  String get exportColNumber;

  /// Columna: estudiante.
  ///
  /// In es, this message translates to:
  /// **'Estudiante'**
  String get exportColStudent;

  /// Columna: versión.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get exportColVersion;

  /// Columna: puntos.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get exportColScore;

  /// Columna: puntos posibles.
  ///
  /// In es, this message translates to:
  /// **'De'**
  String get exportColMax;

  /// Columna: nota.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get exportColGrade;

  /// Columna: aprobó.
  ///
  /// In es, this message translates to:
  /// **'Aprobó'**
  String get exportColPassed;

  /// Sí.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get exportYes;

  /// No.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get exportNo;

  /// Columna: pregunta.
  ///
  /// In es, this message translates to:
  /// **'Pregunta'**
  String get exportColQuestion;

  /// Columna: enunciado.
  ///
  /// In es, this message translates to:
  /// **'Enunciado'**
  String get exportColText;

  /// Columna: respuesta correcta.
  ///
  /// In es, this message translates to:
  /// **'Clave'**
  String get exportColKey;

  /// Columna: porcentaje de aciertos.
  ///
  /// In es, this message translates to:
  /// **'% aciertos'**
  String get exportColCorrect;

  /// Columna: opción incorrecta más elegida.
  ///
  /// In es, this message translates to:
  /// **'Más elegida al fallar'**
  String get exportColCommonWrong;

  /// Columna: cantidad de preguntas.
  ///
  /// In es, this message translates to:
  /// **'Preguntas'**
  String get exportColQuestions;

  /// Pregunta anulada.
  ///
  /// In es, this message translates to:
  /// **'Anulada'**
  String get exportVoided;

  /// Resumen en el PDF.
  ///
  /// In es, this message translates to:
  /// **'Promedio {average} · máxima {highest} · mínima {lowest} · aprobaron {passed} de {total}'**
  String exportSummary(
    String average,
    String highest,
    String lowest,
    int passed,
    int total,
  );

  /// Aviso al guardar un archivo.
  ///
  /// In es, this message translates to:
  /// **'Archivo guardado.'**
  String get exportSaved;

  /// Error al guardar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el archivo: {error}'**
  String exportFailed(String error);

  /// Línea con nota máxima y mínima.
  ///
  /// In es, this message translates to:
  /// **'Máxima {highest} · mínima {lowest}'**
  String resultsHighLow(String highest, String lowest);

  /// Sección de análisis por competencia.
  ///
  /// In es, this message translates to:
  /// **'Por competencia'**
  String get resultsByTag;

  /// Acción para anular una pregunta.
  ///
  /// In es, this message translates to:
  /// **'Anular esta pregunta'**
  String get resultsVoid;

  /// Acción para quitar la anulación.
  ///
  /// In es, this message translates to:
  /// **'Volver a contar esta pregunta'**
  String get resultsRestore;

  /// Confirmación de anular.
  ///
  /// In es, this message translates to:
  /// **'Nadie gana ni pierde puntos por esta pregunta y las notas se recalculan. Puedes deshacerlo después.'**
  String get resultsVoidConfirm;

  /// Detalle de una pregunta anulada.
  ///
  /// In es, this message translates to:
  /// **'Anulada · no cuenta'**
  String get resultsVoided;

  /// Título del detalle de un estudiante.
  ///
  /// In es, this message translates to:
  /// **'{name} · {grade}'**
  String resultsStudentTitle(String name, String grade);

  /// Respuesta de un estudiante frente a la clave.
  ///
  /// In es, this message translates to:
  /// **'Marcó {chosen} · clave {key}'**
  String resultsChose(String chosen, String key);

  /// Pregunta sin respuesta.
  ///
  /// In es, this message translates to:
  /// **'sin marcar'**
  String get resultsBlank;

  /// Confirmación al escanear de nuevo una hoja.
  ///
  /// In es, this message translates to:
  /// **'Esta hoja ya estaba corregida ({name}: {grade}). ¿Reemplazarla con esta lectura?'**
  String scanAlreadyScanned(String name, String grade);

  /// Botón para reemplazar una hoja ya corregida.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar'**
  String get scanReplace;

  /// Título para asignar una hoja extra a un estudiante.
  ///
  /// In es, this message translates to:
  /// **'¿De quién es esta hoja?'**
  String get scanWhoseSheet;

  /// Lectura accesible de la foto de la hoja.
  ///
  /// In es, this message translates to:
  /// **'Foto de la hoja escaneada'**
  String get resultsScanImage;

  /// Botón para borrar la foto de la hoja.
  ///
  /// In es, this message translates to:
  /// **'Borrar la foto'**
  String get resultsDeleteImage;

  /// Confirmación para borrar la foto.
  ///
  /// In es, this message translates to:
  /// **'Se borra la foto de esta hoja. La nota y las respuestas se quedan.'**
  String get resultsDeleteImageConfirm;

  /// Etiqueta de la fecha en el examen impreso.
  ///
  /// In es, this message translates to:
  /// **'Fecha:'**
  String get printDateLabel;

  /// Aviso al exportar la copia.
  ///
  /// In es, this message translates to:
  /// **'Copia de seguridad guardada. Guárdala fuera del teléfono (correo, nube o computadora).'**
  String get settingsBackupSaved;

  /// Archivo inválido al importar.
  ///
  /// In es, this message translates to:
  /// **'Ese archivo no es una copia de seguridad de esta app (o es de una versión más nueva).'**
  String get settingsBackupInvalid;

  /// Confirmación al importar.
  ///
  /// In es, this message translates to:
  /// **'La copia tiene {groups} grupos, {students} estudiantes, {exams} exámenes y {questions} preguntas. Reemplaza todo lo que hay ahora en este teléfono; no se puede deshacer.'**
  String settingsBackupRestoreConfirm(
    int groups,
    int students,
    int exams,
    int questions,
  );

  /// Botón para restaurar la copia.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar mis datos'**
  String get settingsBackupRestore;

  /// Aviso al terminar de importar.
  ///
  /// In es, this message translates to:
  /// **'Listo: tus datos se restauraron.'**
  String get settingsBackupRestored;

  /// Papel A4.
  ///
  /// In es, this message translates to:
  /// **'A4'**
  String get settingsPaperA4;

  /// Precio mensual (lo da la tienda).
  ///
  /// In es, this message translates to:
  /// **'{price} al mes'**
  String plansPriceMonthly(String price);

  /// Precio anual (lo da la tienda).
  ///
  /// In es, this message translates to:
  /// **'{price} al año'**
  String plansPriceYearly(String price);

  /// Aviso cuando no hay tienda (PC o web).
  ///
  /// In es, this message translates to:
  /// **'Premium se compra desde la app en Android o iPhone.'**
  String get plansUnavailable;

  /// Aviso cuando la tienda no devuelve productos.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar los precios. Revisa tu conexión a internet.'**
  String get plansNotLoaded;

  /// Compra pendiente.
  ///
  /// In es, this message translates to:
  /// **'Compra pendiente: Premium se activa cuando la tienda la confirme.'**
  String get plansPending;

  /// Compra completada.
  ///
  /// In es, this message translates to:
  /// **'¡Listo! Ya tienes Premium.'**
  String get plansSuccess;

  /// Error de compra.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la compra: {error}'**
  String plansError(String error);

  /// Restaurar sin resultados.
  ///
  /// In es, this message translates to:
  /// **'No encontramos una suscripción activa en tu cuenta de la tienda.'**
  String get plansRestoreNone;

  /// Aviso cuando ya es Premium.
  ///
  /// In es, this message translates to:
  /// **'Tienes Premium. Puedes cancelarlo cuando quieras desde la tienda.'**
  String get plansActive;

  /// Motivo del paywall: límite de exámenes.
  ///
  /// In es, this message translates to:
  /// **'El plan gratis permite {max} exámenes activos a la vez. Con Premium no hay límite.'**
  String plansReasonExams(int max);

  /// Motivo del paywall: límite de estudiantes.
  ///
  /// In es, this message translates to:
  /// **'El plan gratis imprime y corrige hasta {max} estudiantes por examen. Este grupo tiene más.'**
  String plansReasonStudents(int max);

  /// Aviso en Imprimir cuando el grupo supera el límite.
  ///
  /// In es, this message translates to:
  /// **'El plan gratis imprime hojas con nombre para {max} estudiantes por examen.'**
  String printStudentLimit(int max);

  /// Botón para ir a Planes.
  ///
  /// In es, this message translates to:
  /// **'Ver planes'**
  String get printSeePlans;

  /// Título de las señales de integridad.
  ///
  /// In es, this message translates to:
  /// **'Señales para revisar'**
  String get signalsTitle;

  /// Aviso que acompaña las señales.
  ///
  /// In es, this message translates to:
  /// **'Son pistas para mirar con calma, no una prueba de copia: dos estudiantes pueden equivocarse igual o terminar rápido por saberse el tema.'**
  String get signalsDisclaimer;

  /// Señal: respuestas incorrectas idénticas.
  ///
  /// In es, this message translates to:
  /// **'{count} respuestas incorrectas iguales a las de {other}'**
  String signalsSameWrong(int count, String other);

  /// Señal: salidas de la app.
  ///
  /// In es, this message translates to:
  /// **'En el Modo Aula cambió de app o de pestaña {count, plural, =1{1 vez} other{{count} veces}}'**
  String signalsLeftApp(int count);

  /// Señal: salidas breves.
  ///
  /// In es, this message translates to:
  /// **'Salió un momento de la pantalla {count, plural, =1{1 vez} other{{count} veces}}'**
  String signalsLeftMoment(int count);

  /// Señal: tiempo anómalo.
  ///
  /// In es, this message translates to:
  /// **'Entregó en {minutes} min, mucho menos que la mayoría'**
  String signalsTooFast(int minutes);

  /// Cuando no hay señales.
  ///
  /// In es, this message translates to:
  /// **'Sin señales.'**
  String get signalsNone;

  /// Hoja de Excel con las señales.
  ///
  /// In es, this message translates to:
  /// **'Señales'**
  String get exportSheetSignals;

  /// Columna: tipo de señal.
  ///
  /// In es, this message translates to:
  /// **'Señal'**
  String get exportColSignal;

  /// Columna: detalle.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get exportColDetail;

  /// Bienvenida: botón para entrar al modo estudiante (Modo Aula).
  ///
  /// In es, this message translates to:
  /// **'Soy estudiante'**
  String get onboardingImStudent;

  /// Modo estudiante en la app: título de la pantalla para conectarse.
  ///
  /// In es, this message translates to:
  /// **'Unirme a un examen'**
  String get studentJoinTitle;

  /// Modo estudiante en la app: subtítulo.
  ///
  /// In es, this message translates to:
  /// **'Escanea el QR de la pantalla de tu maestra.'**
  String get studentJoinSubtitle;

  /// Etiqueta de accesibilidad de la vista de cámara.
  ///
  /// In es, this message translates to:
  /// **'Apunta la cámara al QR de la pantalla de tu maestra.'**
  String get studentScanQrHint;

  /// Separador entre la cámara y el campo de dirección.
  ///
  /// In es, this message translates to:
  /// **'O escribe la dirección'**
  String get studentTypeAddress;

  /// Campo: dirección del examen en vivo.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get studentAddressLabel;

  /// Ejemplo de dirección local.
  ///
  /// In es, this message translates to:
  /// **'192.168.1.20:8080'**
  String get studentAddressHint;

  /// Botón: conectarse con la dirección escrita.
  ///
  /// In es, this message translates to:
  /// **'Conectar'**
  String get studentConnect;

  /// Botón: volver a la bienvenida del maestro.
  ///
  /// In es, this message translates to:
  /// **'Soy maestro'**
  String get studentImTeacher;

  /// Error: la dirección escrita no es válida.
  ///
  /// In es, this message translates to:
  /// **'Esa dirección no es válida. Escríbela tal como aparece en la pantalla de tu maestra.'**
  String get studentBadAddress;

  /// Error: el QR leído no es de una sesión del Modo Aula.
  ///
  /// In es, this message translates to:
  /// **'Ese QR no es de un examen en vivo. Escanea el de la pantalla de tu maestra.'**
  String get studentNotSessionQr;

  /// Panel en vivo: título del aviso de posible aislamiento de clientes.
  ///
  /// In es, this message translates to:
  /// **'Nadie ha podido entrar todavía'**
  String get liveIsolationTitle;

  /// Panel en vivo: cuerpo del aviso de aislamiento de clientes.
  ///
  /// In es, this message translates to:
  /// **'Si los estudiantes ya escanearon el QR, esta red no permite el Modo Aula: bloquea la conexión entre dispositivos. Usa el hotspot de tu teléfono o un router portátil, y conecta a todos a esa red.'**
  String get liveIsolationBody;

  /// Estudiante: error cuando se conecta desde otra red.
  ///
  /// In es, this message translates to:
  /// **'Tu dispositivo no está en la red del aula. Conéctate al mismo Wi-Fi que tu maestra y escanea el código otra vez.'**
  String get studentErrorOtherNetwork;

  /// Configuración del examen en vivo: interruptor "Solo app".
  ///
  /// In es, this message translates to:
  /// **'Solo con la app'**
  String get liveAppOnly;

  /// Detalle del interruptor "Solo app".
  ///
  /// In es, this message translates to:
  /// **'Nadie podrá entrar desde el navegador. Úsalo si todos tienen la app instalada'**
  String get liveAppOnlyDetail;

  /// Configuración del examen en vivo: etiqueta del tiempo por pregunta.
  ///
  /// In es, this message translates to:
  /// **'Tiempo por pregunta'**
  String get livePerQuestion;

  /// Opción: sin tiempo por pregunta.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get livePerQuestionNone;

  /// Detalle del interruptor de volver atrás cuando hay tiempo por pregunta.
  ///
  /// In es, this message translates to:
  /// **'Con tiempo por pregunta no se puede volver atrás'**
  String get livePerQuestionNoBack;

  /// Estudiante en el navegador: el examen es solo para la app.
  ///
  /// In es, this message translates to:
  /// **'Este examen solo se puede tomar con la app Examen en Celular. Pídele ayuda a tu maestra.'**
  String get studentErrorAppOnly;

  /// Tarjeta del panel: el estudiante usa la app pero el bloqueo nativo no está activo.
  ///
  /// In es, this message translates to:
  /// **'App sin bloqueo'**
  String get livePlatformAppNoLock;

  /// Estado de error al cargar datos: título.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal'**
  String get stateErrorTitle;

  /// Estado de error al cargar datos: qué pasó y qué hacer.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar esto. Tus datos siguen guardados en este dispositivo. Intenta otra vez; si sigue pasando, cierra y abre la app.'**
  String get stateErrorBody;

  /// Botón para reintentar una carga.
  ///
  /// In es, this message translates to:
  /// **'Intentar otra vez'**
  String get stateRetry;

  /// El registro que se quería abrir fue eliminado.
  ///
  /// In es, this message translates to:
  /// **'Esto ya no existe'**
  String get stateGoneTitle;

  /// Detalle del estado 'ya no existe'.
  ///
  /// In es, this message translates to:
  /// **'Quizás se eliminó en este dispositivo o en otro.'**
  String get stateGoneBody;

  /// Botón para volver a la pantalla anterior.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get stateBack;

  /// Campo: código corto que se ve en la pantalla del maestro.
  ///
  /// In es, this message translates to:
  /// **'Código del examen'**
  String get studentCodeLabel;

  /// Ayuda del campo de código.
  ///
  /// In es, this message translates to:
  /// **'Está debajo del QR, en la pantalla de tu maestra.'**
  String get studentCodeHelper;

  /// Validación del código.
  ///
  /// In es, this message translates to:
  /// **'Escribe el código de 6 letras y números.'**
  String get studentNeedCode;

  /// Aviso cuando no hay QR válido y hace falta el código.
  ///
  /// In es, this message translates to:
  /// **'Escribe el código que se ve en la pantalla de tu maestra.'**
  String get studentEnterCode;

  /// Error: el maestro no aceptó el código escrito.
  ///
  /// In es, this message translates to:
  /// **'Ese código no es correcto o ya cambió. Escribe el que se ve ahora en la pantalla de tu maestra.'**
  String get studentErrorCode;

  /// Panel: texto antes del código para escribir a mano.
  ///
  /// In es, this message translates to:
  /// **'O entra a esta dirección y escribe el código:'**
  String get liveTypeCode;

  /// Panel: nota bajo el código.
  ///
  /// In es, this message translates to:
  /// **'El código cambia cada minuto.'**
  String get liveCodeNote;

  /// Versiones: terminar el examen sin imprimir ahora.
  ///
  /// In es, this message translates to:
  /// **'Todo listo'**
  String get versionsDone;

  /// Mensaje al terminar el examen sin imprimir.
  ///
  /// In es, this message translates to:
  /// **'Examen listo. Puedes imprimirlo o darlo en vivo cuando quieras.'**
  String get versionsDoneMessage;

  /// Acción: dar el examen otra vez desde cero.
  ///
  /// In es, this message translates to:
  /// **'Empezar de nuevo'**
  String get examRestart;

  /// Confirmación de empezar de nuevo un examen.
  ///
  /// In es, this message translates to:
  /// **'¿Empezar de nuevo «{title}»? Se borran {count, plural, =1{la hoja corregida y su nota} other{las {count} hojas corregidas y sus notas}}. Las preguntas y las versiones se quedan. No se puede deshacer.'**
  String examRestartConfirm(String title, int count);

  /// Mensaje después de empezar de nuevo.
  ///
  /// In es, this message translates to:
  /// **'Listo: puedes dar el examen de nuevo.'**
  String get examRestarted;

  /// Resultados: abrir el editor de preguntas del examen.
  ///
  /// In es, this message translates to:
  /// **'Editar preguntas'**
  String get examEditQuestions;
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
