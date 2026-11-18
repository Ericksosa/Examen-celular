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
  String get scannerTitle => 'Escanear hojas';

  @override
  String get scannerHint => 'Pon la hoja dentro del marco';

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
  String get scanReviewTitle => 'Revisar hoja';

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

  @override
  String get homeOpenGroups => 'Mis grupos';

  @override
  String get groupsTitle => 'Grupos';

  @override
  String get groupsArchivedTitle => 'Grupos archivados';

  @override
  String get groupsEmpty =>
      'Todavía no tienes grupos. Crea uno para agregar a tus estudiantes.';

  @override
  String get groupsArchivedEmpty => 'No tienes grupos archivados.';

  @override
  String get groupsShowArchived => 'Ver archivados';

  @override
  String get groupNew => 'Nuevo grupo';

  @override
  String get groupEdit => 'Editar grupo';

  @override
  String get groupFieldName => 'Nombre del grupo';

  @override
  String get groupFieldNameHint => 'Ej.: 4to B';

  @override
  String get fieldRequired => 'Este campo es obligatorio.';

  @override
  String get groupFieldGrade => 'Grado';

  @override
  String get groupFieldSubjectArea => 'Área o asignatura';

  @override
  String get groupFieldSchoolYear => 'Año escolar';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get groupArchive => 'Archivar';

  @override
  String get groupUnarchive => 'Desarchivar';

  @override
  String get groupArchivedBanner => 'Este grupo está archivado.';

  @override
  String get groupDelete => 'Eliminar grupo';

  @override
  String groupDeleteConfirm(String name) {
    return '¿Eliminar el grupo «$name» y todos sus estudiantes?';
  }

  @override
  String groupStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estudiantes',
      one: '1 estudiante',
      zero: 'Sin estudiantes',
    );
    return '$_temp0';
  }

  @override
  String get groupStudentsEmpty =>
      'Este grupo no tiene estudiantes. Agrégalos uno a uno o impórtalos desde Excel o CSV.';

  @override
  String get studentAdd => 'Agregar estudiante';

  @override
  String get studentEdit => 'Editar estudiante';

  @override
  String get studentFieldName => 'Nombre del estudiante';

  @override
  String studentDeleteConfirm(String name) {
    return '¿Quitar a $name de la lista?';
  }

  @override
  String get studentReorderHint =>
      'Mantén presionado un estudiante y arrástralo para cambiar su número de lista.';

  @override
  String get studentsImport => 'Importar desde Excel o CSV';

  @override
  String get importTitle => 'Importar estudiantes';

  @override
  String get importIntro =>
      'Elige un archivo .xlsx o .csv con la lista de tus estudiantes. Antes de guardar verás una vista previa.';

  @override
  String get importPickFile => 'Elegir archivo';

  @override
  String get importChangeFile => 'Cambiar archivo';

  @override
  String get importReadError =>
      'No pudimos leer el archivo. Revisa que sea un .xlsx o .csv válido.';

  @override
  String get importFileEmpty => 'El archivo no tiene filas con datos.';

  @override
  String get importHasHeader =>
      'La primera fila tiene los títulos de las columnas';

  @override
  String get importNameColumn => 'Columna del nombre';

  @override
  String get importSurnameColumn => 'Columna de apellidos (opcional)';

  @override
  String get importNumberColumn => 'Columna del número de lista (opcional)';

  @override
  String get importNoColumn => 'Ninguna';

  @override
  String importColumnLabel(String letter, String sample) {
    return 'Columna $letter: $sample';
  }

  @override
  String importPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importarán $count estudiantes',
      one: 'Se importará 1 estudiante',
    );
    return '$_temp0';
  }

  @override
  String importDiscardedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filas descartadas',
      one: '1 fila descartada',
    );
    return '$_temp0';
  }

  @override
  String get importDiscardEmpty => 'Fila vacía';

  @override
  String get importDiscardMissingName => 'Sin nombre';

  @override
  String get importDiscardDuplicate => 'Nombre repetido';

  @override
  String importRowLabel(int row) {
    return 'Fila $row';
  }

  @override
  String importConfirm(int count) {
    return 'Importar $count';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count estudiantes.',
      one: 'Se importó 1 estudiante.',
    );
    return '$_temp0';
  }

  @override
  String get importNothing =>
      'Con estas columnas no hay estudiantes para importar.';

  @override
  String get homeOpenQuestionBank => 'Banco de preguntas';

  @override
  String get questionBankTitle => 'Banco de preguntas';

  @override
  String get questionBankEmpty =>
      'Todavía no tienes preguntas. Crea la primera y la podrás usar en todos tus exámenes.';

  @override
  String get questionBankNoResults =>
      'Ninguna pregunta coincide con los filtros.';

  @override
  String get questionBankSearch => 'Buscar pregunta';

  @override
  String get questionBankFilterAllTypes => 'Todos los tipos';

  @override
  String get questionBankFilterCurriculum => 'Grado o área';

  @override
  String get questionBankClearFilter => 'Quitar filtro';

  @override
  String get questionNew => 'Nueva pregunta';

  @override
  String get questionEdit => 'Editar pregunta';

  @override
  String get questionDuplicate => 'Duplicar';

  @override
  String get questionDuplicated => 'Pregunta duplicada.';

  @override
  String get questionDeleteConfirm => '¿Eliminar esta pregunta del banco?';

  @override
  String get questionTypeMultipleChoice => 'Selección múltiple';

  @override
  String get questionTypeTrueFalse => 'Verdadero / falso';

  @override
  String get questionTrue => 'Verdadero';

  @override
  String get questionFalse => 'Falso';

  @override
  String get questionStem => 'Enunciado';

  @override
  String get questionStemHint =>
      'Escribe la pregunta. Usa **negrita** o *cursiva* si lo necesitas.';

  @override
  String get questionPreview => 'Vista previa';

  @override
  String get markupBold => 'Negrita';

  @override
  String get markupItalic => 'Cursiva';

  @override
  String get markupSymbols => 'Símbolos';

  @override
  String get questionImage => 'Imagen (opcional)';

  @override
  String get questionImageGallery => 'Desde la galería';

  @override
  String get questionImageCamera => 'Tomar foto';

  @override
  String get questionImageRemove => 'Quitar imagen';

  @override
  String get questionImageError => 'No pudimos cargar la imagen.';

  @override
  String get questionOptions => 'Opciones';

  @override
  String get questionOptionsHint => 'Toca la letra de cada respuesta correcta.';

  @override
  String questionOptionLabel(String letter) {
    return 'Opción $letter';
  }

  @override
  String get questionOptionAdd => 'Agregar opción';

  @override
  String get questionOptionRemove => 'Quitar opción';

  @override
  String get questionCorrectAnswer => 'Respuesta correcta';

  @override
  String get questionPoints => 'Puntos por defecto';

  @override
  String get questionTags => 'Currículo';

  @override
  String get questionTagAdd => 'Etiquetar con el currículo';

  @override
  String get questionTagRemove => 'Quitar etiqueta';

  @override
  String get curriculumPickerTitle => 'Elige del currículo';

  @override
  String curriculumPickerSelect(String name) {
    return 'Elegir «$name»';
  }

  @override
  String get curriculumPickerEmpty => 'No hay más niveles aquí.';

  @override
  String get questionErrorEmptyStem => 'Escribe el enunciado.';

  @override
  String get questionErrorTooFewOptions => 'Agrega al menos 2 opciones.';

  @override
  String get questionErrorTooManyOptions => 'Máximo 6 opciones.';

  @override
  String get questionErrorEmptyOption => 'Hay opciones vacías.';

  @override
  String get questionErrorDuplicateOption => 'Hay opciones repetidas.';

  @override
  String get questionErrorNoCorrect => 'Marca al menos una respuesta correcta.';

  @override
  String get questionErrorTrueFalse =>
      'Elige si la respuesta es verdadero o falso.';

  @override
  String get questionErrorPoints =>
      'Los puntos deben ser un número mayor que 0.';

  @override
  String questionPointsShort(String points) {
    return '$points pts';
  }

  @override
  String get homeOpenExams => 'Mis exámenes';

  @override
  String get examsTitle => 'Exámenes';

  @override
  String get examsEmpty =>
      'Todavía no tienes exámenes. Crea uno, elige el grupo y agrega preguntas de tu banco.';

  @override
  String get examNew => 'Nuevo examen';

  @override
  String get examEditInfo => 'Editar datos del examen';

  @override
  String get examFieldTitle => 'Título';

  @override
  String get examFieldTitleHint => 'Ej.: Primer parcial de Matemática';

  @override
  String get examFieldGroup => 'Grupo';

  @override
  String get examFieldInstructions => 'Instrucciones';

  @override
  String get examNoGroups => 'Primero crea un grupo con tus estudiantes.';

  @override
  String get examCreateGroup => 'Crear grupo';

  @override
  String get examStatusDraft => 'Borrador';

  @override
  String get examStatusReady => 'Listo';

  @override
  String get examStatusGraded => 'Corregido';

  @override
  String get examMarkReady => 'Marcar como listo';

  @override
  String get examMarkDraft => 'Volver a borrador';

  @override
  String get examDelete => 'Eliminar examen';

  @override
  String examDeleteConfirm(String title) {
    return '¿Eliminar el examen «$title»? Las preguntas seguirán en tu banco.';
  }

  @override
  String examSummary(int count, String points) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas',
      one: '1 pregunta',
      zero: 'Sin preguntas',
    );
    return '$_temp0 · $points pts';
  }

  @override
  String examTotalPoints(String points) {
    return 'Puntaje total: $points';
  }

  @override
  String get examQuestionsEmpty =>
      'El examen no tiene preguntas. Agrégalas desde tu banco o crea una nueva.';

  @override
  String get examAddFromBank => 'Agregar del banco';

  @override
  String get examCreateQuestion => 'Crear pregunta';

  @override
  String get examPreview => 'Vista previa';

  @override
  String get examQuestionPoints => 'Puntos';

  @override
  String get examRemoveQuestion => 'Quitar del examen';

  @override
  String get examReorderHint =>
      'Mantén presionada una pregunta y arrástrala para cambiar el orden.';

  @override
  String get examPickerTitle => 'Elegir preguntas';

  @override
  String examPickerAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Agregar $count preguntas',
      one: 'Agregar 1 pregunta',
    );
    return '$_temp0';
  }

  @override
  String get examPickerAlreadyAdded => 'Ya está en el examen';

  @override
  String examQuestionsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se agregaron $count preguntas.',
      one: 'Se agregó 1 pregunta.',
    );
    return '$_temp0';
  }

  @override
  String examPreviewPoints(String points) {
    return '($points pts)';
  }

  @override
  String get examPreviewNameLine => 'Nombre: ____________________________';

  @override
  String get examLimitTitle => 'Límite del plan gratis';

  @override
  String examLimitBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El plan gratis permite $count exámenes activos.',
      one: 'El plan gratis permite 1 examen activo.',
    );
    return '$_temp0 Marca uno como corregido o elimínalo para crear otro.';
  }

  @override
  String get ok => 'Entendido';

  @override
  String stepSemantics(int number, int total, String label, String state) {
    return 'Paso $number de $total: $label, $state';
  }

  @override
  String get stepStateDone => 'completado';

  @override
  String get stepStateCurrent => 'paso actual';

  @override
  String get stepStatePending => 'pendiente';

  @override
  String get presenceInApp => 'En la app';

  @override
  String get presenceAway => 'Salió un momento';

  @override
  String get presenceOut => 'Fuera de la app';

  @override
  String progressOf(int done, int total) {
    return '$done de $total';
  }

  @override
  String get navHome => 'Inicio';

  @override
  String get navGroups => 'Grupos';

  @override
  String get navExams => 'Exámenes';

  @override
  String get navBank => 'Banco';

  @override
  String get navReports => 'Informes';

  @override
  String get navSettings => 'Configuración';

  @override
  String get savedOnDevice => 'Guardado en este dispositivo';

  @override
  String get catalogOpen => 'Catálogo de diseño (desarrollo)';

  @override
  String get catalogTitle => 'Catálogo de diseño';

  @override
  String get catalogThemeLight => 'Claro';

  @override
  String get catalogThemeDark => 'Oscuro';

  @override
  String get catalogSectionColor => 'Color';

  @override
  String get catalogSectionType => 'Tipografía';

  @override
  String get catalogSectionButtons => 'Botones';

  @override
  String get catalogSectionFields => 'Campos';

  @override
  String get catalogSectionCards => 'Tarjetas';

  @override
  String get catalogSectionBubbles => 'Burbujas y chips';

  @override
  String get catalogSectionCorners => 'Esquinas de escaneo';

  @override
  String get catalogSectionHeader => 'Encabezado azul';

  @override
  String get catalogSectionNav => 'Navegación';

  @override
  String get catalogSectionSteps => 'Pasos';

  @override
  String get catalogSectionTraffic => 'Semáforo';

  @override
  String get catalogSectionOption => 'Opción de respuesta';

  @override
  String get catalogSectionBanners => 'Avisos';

  @override
  String get catalogSectionProgress => 'Progreso y revisión';

  @override
  String get catalogSampleGreeting => 'Buenos días, Ana';

  @override
  String get catalogSampleSection => 'Exámenes recientes';

  @override
  String get catalogSampleBody =>
      'Escanea las hojas en cualquier orden; cada una se asigna sola.';

  @override
  String get catalogSampleCaption =>
      'Ambas fuentes van empaquetadas en la app: nada se descarga.';

  @override
  String get catalogSampleQuestion => '¿Qué fracción es equivalente a 6/8?';

  @override
  String get catalogSampleScan => 'Escanear hojas';

  @override
  String get catalogSampleSeeGrades => 'Ver notas';

  @override
  String get catalogSampleStart => 'Empezar';

  @override
  String get catalogSampleSeeAll => 'Ver todo';

  @override
  String get catalogSampleDelete => 'Eliminar examen';

  @override
  String get catalogSampleDisabled => 'No disponible';

  @override
  String get catalogSampleFieldLabel => 'Nombre del examen';

  @override
  String get catalogSampleFieldHint => 'Ej.: Fracciones';

  @override
  String get catalogSampleFieldError => 'Escribe un nombre para el examen.';

  @override
  String get catalogSampleSearch => 'Buscar preguntas';

  @override
  String get catalogSampleSelectLabel => 'Grupo';

  @override
  String get catalogSampleSelectHint => 'Elige un grupo';

  @override
  String get catalogSampleCheckbox => 'Barajar las preguntas';

  @override
  String get catalogSampleSwitch => 'Mostrar el puntaje al final';

  @override
  String get catalogSampleCardTitle => 'Fracciones · 3.º B';

  @override
  String get catalogSampleCardBody => '20 preguntas · versiones A y B';

  @override
  String get catalogSampleBrandTitle => 'Pásate a Premium';

  @override
  String get catalogSampleBrandBody => 'Exámenes sin límite y sin anuncios.';

  @override
  String get catalogSampleSheets => '14 hojas';

  @override
  String get catalogSampleSheetsBody => 'por escanear · 3.º B';

  @override
  String get catalogStatusDraft => 'Borrador';

  @override
  String get catalogStatusReady => 'Listo para imprimir';

  @override
  String get catalogStatusScanning => 'Escaneando';

  @override
  String get catalogStatusGraded => 'Corregido';

  @override
  String get catalogStatusReview => 'Por revisar';

  @override
  String get catalogStatusLow => 'Bajo 70';

  @override
  String get catalogStatusNew => 'Nuevo';

  @override
  String get catalogFilterAll => 'Todos';

  @override
  String get catalogFilterDrafts => 'Borradores';

  @override
  String get catalogFilterGraded => 'Corregidos';

  @override
  String get catalogStatExams => 'exámenes';

  @override
  String get catalogStatSheets => 'hojas por corregir';

  @override
  String get catalogStatAverage => 'promedio';

  @override
  String get catalogStepDetails => 'Detalles';

  @override
  String get catalogStepQuestions => 'Preguntas';

  @override
  String get catalogStepVersions => 'Versiones';

  @override
  String get catalogStepPrint => 'Imprimir';

  @override
  String get catalogBannerInfo =>
      'Las etiquetas de competencia se activan cuando el currículo esté validado.';

  @override
  String get catalogBannerSuccess => 'Todo está guardado en este dispositivo.';

  @override
  String get catalogBannerWarningTitle => '3 hojas por revisar';

  @override
  String get catalogBannerWarning =>
      'Tienen marcas dudosas o dobles. Revísalas antes de cerrar.';

  @override
  String get catalogBannerDanger =>
      'No pudimos leer la hoja. Acércate un poco y vuelve a intentarlo.';

  @override
  String get catalogProgressLabel => 'Progreso del examen';

  @override
  String get catalogReviewDoubt => 'Pregunta 3: marcó B y C. Marca dudosa.';

  @override
  String get catalogReviewOk =>
      'Pregunta 4: marcó C, que es la respuesta correcta.';

  @override
  String catalogTextScale(int percent) {
    return 'Texto $percent %';
  }

  @override
  String get homeGreetingMorning => 'Buenos días';

  @override
  String get homeGreetingAfternoon => 'Buenas tardes';

  @override
  String get homeGreetingEvening => 'Buenas noches';

  @override
  String homeStatExams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'exámenes',
      one: 'examen',
    );
    return '$_temp0';
  }

  @override
  String homeStatGroups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'grupos',
      one: 'grupo',
    );
    return '$_temp0';
  }

  @override
  String homeStatQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'preguntas en el banco',
      one: 'pregunta en el banco',
    );
    return '$_temp0';
  }

  @override
  String get homeQuickTitle => '¿Qué quieres hacer?';

  @override
  String get homeQuickBody =>
      'Escanea las hojas ya llenas o prepara un examen nuevo.';

  @override
  String get homeScan => 'Escanear hojas';

  @override
  String get homeRecent => 'Recientes';

  @override
  String get homeSeeAll => 'Ver todos';

  @override
  String get homeTools => 'Herramientas de prueba';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String get groupsSearch => 'Buscar grupo';

  @override
  String get groupsNoResults => 'Ningún grupo coincide con la búsqueda.';

  @override
  String get groupsArchivedLink => 'Archivados';

  @override
  String get groupTabStudents => 'Estudiantes';

  @override
  String get groupTabExams => 'Exámenes';

  @override
  String groupStatStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'estudiantes',
      one: 'estudiante',
    );
    return '$_temp0';
  }

  @override
  String groupStatExams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'exámenes',
      one: 'examen',
    );
    return '$_temp0';
  }

  @override
  String get studentsNoAccount => 'Los estudiantes no necesitan cuenta.';

  @override
  String get groupExamsEmpty => 'Este grupo todavía no tiene exámenes.';

  @override
  String get studentAddShort => 'Agregar';

  @override
  String get studentsImportShort => 'Importar lista';

  @override
  String studentOptions(String name) {
    return 'Opciones de $name';
  }

  @override
  String get importStepFile => 'Archivo';

  @override
  String get importStepReview => 'Revisar';

  @override
  String get importStepSave => 'Importar';

  @override
  String importSubtitle(String file, String group) {
    return '$file → $group';
  }

  @override
  String importReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listos',
      one: '1 listo',
    );
    return '$_temp0';
  }

  @override
  String get importColumnsTitle => 'Columnas';

  @override
  String get examsFilterAll => 'Todos';

  @override
  String get examsFilterDrafts => 'Borradores';

  @override
  String get examsFilterReady => 'Listos';

  @override
  String get examsFilterGraded => 'Corregidos';

  @override
  String get examsFilterEmpty => 'No hay exámenes con este filtro.';

  @override
  String examsPlanUsage(int used, int max) {
    return 'Plan gratis: $used de $max exámenes activos';
  }

  @override
  String get examStepDetails => 'Detalles';

  @override
  String get examStepQuestions => 'Preguntas';

  @override
  String get examTitleHelper => 'Aparece en la hoja de cada estudiante.';

  @override
  String get examGroupHint => 'Elige un grupo';

  @override
  String get next => 'Siguiente';

  @override
  String examQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count preguntas',
      one: '1 pregunta',
      zero: 'Sin preguntas',
    );
    return '$_temp0';
  }

  @override
  String get examAddNew => 'Nueva';

  @override
  String get examAddBank => 'Del banco';

  @override
  String examQuestionMeta(String type, String points) {
    return '$type · $points pts';
  }

  @override
  String bankCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'preguntas propias',
      one: 'pregunta propia',
    );
    return '$_temp0';
  }

  @override
  String get scannerClose => 'Cerrar escáner';

  @override
  String scannerMarkers(int count) {
    return '$count de 4 esquinas a la vista';
  }

  @override
  String get reportsTitle => 'Informes';

  @override
  String get reportsSubtitle => 'Calificaciones por grupo y período';

  @override
  String get reportsEmpty =>
      'Cuando corrijas tus primeros exámenes, aquí verás las notas de cada grupo y podrás exportarlas a Excel o PDF.';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionadas',
      one: '1 seleccionada',
    );
    return '$_temp0';
  }

  @override
  String groupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grupos',
      one: '1 grupo',
    );
    return '$_temp0';
  }

  @override
  String importDiscardedShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descartados',
      one: '1 descartado',
    );
    return '$_temp0';
  }

  @override
  String get pointsUnit => 'pts';

  @override
  String scanReviewBubble(int number, String letter) {
    return 'Pregunta $number, opción $letter';
  }

  @override
  String get brandWordmark => 'examen en celular';

  @override
  String get homeSavedStatus => 'Todo guardado en el teléfono';

  @override
  String homeStatSheetsToScan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hojas por escanear',
      one: 'hoja por escanear',
    );
    return '$_temp0';
  }

  @override
  String homeStatMarksToReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'marcas por revisar',
      one: 'marca por revisar',
    );
    return '$_temp0';
  }

  @override
  String get homeContinueScan => 'Seguir escaneando';

  @override
  String get homeNew => 'Nuevo';

  @override
  String homeSheetsProgress(String group, int done, int total) {
    return '$group · $done de $total hojas';
  }

  @override
  String get homeSheetsProgressLabel => 'Hojas escaneadas';

  @override
  String get adLabel => 'Anuncio';

  @override
  String get adPlaceholder => 'Banner · solo plan gratis';

  @override
  String get settingsNoAccountTitle => 'Sin cuenta';

  @override
  String get settingsNoAccountBody => 'Tus datos están solo en este teléfono';

  @override
  String get settingsBackup => 'Respaldar';

  @override
  String get settingsSectionPlan => 'Plan';

  @override
  String get settingsCurrentPlan => 'Plan actual';

  @override
  String get settingsPlanFree => 'Gratis';

  @override
  String get settingsPlanPremium => 'Premium';

  @override
  String get settingsSectionPreferences => 'Preferencias';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSpanish => 'Español';

  @override
  String get settingsCurriculum => 'Currículo';

  @override
  String get settingsGradeScale => 'Escala de notas';

  @override
  String settingsGradeScaleValue(String max, String pass) {
    return '0–$max · $pass';
  }

  @override
  String get settingsPaper => 'Papel';

  @override
  String get settingsPaperLetter => 'Carta';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsSectionData => 'Datos';

  @override
  String get settingsExportBackup => 'Exportar copia de seguridad';

  @override
  String get settingsImportBackup => 'Importar copia';

  @override
  String settingsFooter(String version) {
    return 'Privacidad y términos · versión $version · nombre provisional';
  }

  @override
  String get settingsComingSoonTitle => 'Muy pronto';

  @override
  String get settingsComingSoonBody =>
      'Esta opción llega en una próxima versión. Por ahora se usa el valor que ves.';

  @override
  String get plansTitle => 'Planes';

  @override
  String get plansSubtitle => 'Cancela cuando quieras desde la tienda.';

  @override
  String get plansMonthly => 'Mensual';

  @override
  String get plansYearly => 'Anual';

  @override
  String get plansPeriod => 'Período de pago';

  @override
  String get plansYourPlan => 'Tu plan';

  @override
  String plansFreeExams(int count) {
    return 'Hasta $count exámenes activos';
  }

  @override
  String plansFreeStudents(int count) {
    return 'Hasta $count estudiantes por examen';
  }

  @override
  String get plansFreeScanner => 'Escáner y reportes básicos';

  @override
  String get plansFreeAds => 'Con anuncios';

  @override
  String get plansPricePending => '[Precio por definir]';

  @override
  String get plansPremiumNoAds => 'Sin anuncios';

  @override
  String get plansPremiumUnlimited => 'Exámenes y estudiantes ilimitados';

  @override
  String get plansPremiumAnalysis => 'Análisis por pregunta y competencia';

  @override
  String get plansPremiumAi => 'IA para generar y corregir (pronto)';

  @override
  String get plansNote =>
      'Precios y límites pendientes de confirmar. Tus estudiantes nunca ven anuncios ni compras.';

  @override
  String get plansChoosePremium => 'Elegir Premium';

  @override
  String get plansRestore => 'Restaurar compras';

  @override
  String get plansComingSoon =>
      'Las compras llegan en una próxima versión. Por ahora todo funciona con el plan gratis.';

  @override
  String get accountTitle => 'Cuenta';

  @override
  String get accountHeadline => 'Respalda tus datos.\nSi quieres.';

  @override
  String get accountBenefitBackup =>
      'Copia de seguridad de grupos, exámenes y notas';

  @override
  String get accountBenefitDevices => 'Usa la app en el teléfono y en la PC';

  @override
  String get accountBenefitPremium => 'Necesaria solo para el plan premium';

  @override
  String get accountEmail => 'Correo electrónico';

  @override
  String get accountPassword => 'Contraseña';

  @override
  String get accountPasswordHelp => 'Mínimo 8 caracteres.';

  @override
  String get accountCreate => 'Crear cuenta';

  @override
  String get accountOr => 'o';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountApple => 'Apple';

  @override
  String get accountNotNow => 'Ahora no';

  @override
  String get accountWorksWithout => 'La app funciona igual sin cuenta.';

  @override
  String get accountComingSoon =>
      'Las cuentas llegan en una próxima versión. Mientras tanto, todo se guarda en este dispositivo.';

  @override
  String groupsSchoolYear(String year) {
    return 'Año escolar $year';
  }

  @override
  String get groupsImport => 'Importar';

  @override
  String get groupsImportPick => '¿A qué grupo importas la lista?';

  @override
  String groupsArchivedToggle(int count) {
    return 'Archivados · $count';
  }

  @override
  String groupExamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exámenes',
      one: '1 examen',
    );
    return '$_temp0';
  }

  @override
  String groupDraftCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count borradores',
      one: '1 borrador',
    );
    return '$_temp0';
  }

  @override
  String groupReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listos',
      one: '1 listo',
    );
    return '$_temp0';
  }

  @override
  String get groupStatAverage => 'promedio';

  @override
  String get groupNoAverage => '—';

  @override
  String studentsFooter(String count) {
    return '$count · los estudiantes no necesitan cuenta.';
  }

  @override
  String get examsFilterToGrade => 'Por corregir';

  @override
  String get examsFilterLabel => 'Filtrar exámenes';

  @override
  String get examsSearch => 'Buscar examen';

  @override
  String get examsNoResults => 'Ningún examen coincide con la búsqueda.';

  @override
  String get examsPlanPrefix => 'Plan gratis: ';

  @override
  String examsPlanCount(int used, int max) {
    return '$used de $max';
  }

  @override
  String get examsPlanSuffix => ' exámenes activos';

  @override
  String get examsSeePlans => 'Ver planes';

  @override
  String get examStatusReadyLong => 'Listo para imprimir';

  @override
  String get examStepVersions => 'Versiones';

  @override
  String get examFieldScale => 'Escala';

  @override
  String examScaleOption(int max, int pass) {
    return '0–$max · aprueba $pass';
  }

  @override
  String get examFieldPaper => 'Papel';

  @override
  String get examPaperA4 => 'A4';

  @override
  String get examPaperComingSoon =>
      'Por ahora las hojas se imprimen en tamaño carta. A4 llega en una próxima versión.';

  @override
  String get examDraftSaved => 'Borrador guardado';

  @override
  String get examStepsLabel => 'Pasos para crear el examen';

  @override
  String examPointsShort(String points) {
    return '$points pts';
  }

  @override
  String get examEditQuestion => 'Editar pregunta';

  @override
  String examQuestionOptionsTitle(int number) {
    return 'Pregunta $number';
  }

  @override
  String get examQuestionTapHint =>
      'Toca para cambiar el puntaje o quitarla; mantén presionada para moverla.';

  @override
  String get bankFilterGrade => 'Grado';

  @override
  String get bankFilterArea => 'Área';

  @override
  String get bankFilterType => 'Tipo';

  @override
  String get bankAllGrades => 'Todos los grados';

  @override
  String get bankAllAreas => 'Todas las áreas';

  @override
  String get bankCompetencyNotice =>
      'Las etiquetas de competencia se activarán cuando el currículo esté validado.';

  @override
  String bankUsage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exámenes',
      one: '1 examen',
      zero: 'Sin usar',
    );
    return '$_temp0';
  }

  @override
  String get bankQuestionHint =>
      'Toca para editar; mantén presionada para más opciones.';

  @override
  String importStepCaption(int step, int total, String text) {
    return 'Paso $step de $total · $text';
  }

  @override
  String get importStepFileDesc => 'elige el archivo';

  @override
  String get importStepReviewDesc => 'revisa antes de importar';

  @override
  String get importNumberColumnShort => 'Número de lista';

  @override
  String get importNameColumnShort => 'Nombre';

  @override
  String importColumnOnly(String letter) {
    return 'Columna $letter';
  }

  @override
  String get importColNumber => 'N.º';

  @override
  String get importColName => 'Nombre';

  @override
  String get importColStatus => 'Estado';

  @override
  String importRowEmpty(int row) {
    return 'Fila $row vacía';
  }

  @override
  String importRowNoName(int row) {
    return 'Fila $row sin nombre';
  }

  @override
  String importRowDuplicate(String name) {
    return '$name · duplicada';
  }

  @override
  String get importStatusOk => 'Se importará';

  @override
  String get importStatusDiscarded => 'Descartada';

  @override
  String get importMoreOptions => 'Más opciones de columnas';

  @override
  String homeStatSheetsGroup(String label, String group) {
    return '$label · $group';
  }

  @override
  String homeStatMarksWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'marcas esperan tu confirmación',
      one: 'marca espera tu confirmación',
    );
    return '$_temp0';
  }

  @override
  String homeStatStudents(int students, int groups) {
    String _temp0 = intl.Intl.pluralLogic(
      students,
      locale: localeName,
      other: 'estudiantes',
      one: 'estudiante',
    );
    String _temp1 = intl.Intl.pluralLogic(
      groups,
      locale: localeName,
      other: '$groups grupos',
      one: '1 grupo',
    );
    return '$_temp0 en $_temp1';
  }

  @override
  String get homeRecentExams => 'Exámenes recientes';

  @override
  String get homeColExam => 'Examen';

  @override
  String get homeColGroup => 'Grupo';

  @override
  String get homeColStatus => 'Estado';

  @override
  String get homeColDetail => 'Detalle';

  @override
  String get sideNavSaved => 'Todo guardado en este dispositivo';

  @override
  String get scannerSubtitle => 'Sin internet · se lee en el teléfono';

  @override
  String get scannerFlash => 'Linterna';

  @override
  String scanReviewPending(int current, int total) {
    return '$current de $total por revisar';
  }

  @override
  String get scanReviewNonePending => 'Nada por revisar';

  @override
  String get scanReviewDoubtful => 'Dudosa';

  @override
  String get scanReviewRead => 'Leída';

  @override
  String scanReviewDoubleMark(int number) {
    return 'La pregunta $number tiene dos marcas. Toca la que vale o déjala en blanco: nunca se cuenta sola.';
  }

  @override
  String scanReviewFaintMark(int number) {
    return 'La pregunta $number tiene una marca débil o borrada. Toca la que vale o déjala en blanco: nunca se cuenta sola.';
  }

  @override
  String get scanReviewAllClear =>
      'No quedan marcas dudosas. Revisa y confirma la hoja.';

  @override
  String scanReviewAnswered(int total) {
    return 'de $total · respondidas';
  }

  @override
  String get scanReviewLeaveBlank => 'Dejar en blanco';

  @override
  String get scanReviewConfirm => 'Confirmar';

  @override
  String scanReviewStudent(String studentId) {
    return 'Estudiante $studentId';
  }

  @override
  String scanReviewSheetMeta(String version, int ms) {
    return 'Versión $version · leída en $ms ms';
  }

  @override
  String get reportsGroup => 'Grupo';

  @override
  String get reportsPeriod => 'Período';

  @override
  String get reportsWholeYear => 'Todo el año';

  @override
  String get reportsAverage => 'promedio';

  @override
  String reportsBelow(int pass) {
    return 'bajo $pass';
  }

  @override
  String get reportsStudent => 'Estudiante';

  @override
  String get reportsNoGrade => '—';

  @override
  String get reportsNoGradesYet =>
      'Las notas aparecen aquí cuando escanees las hojas de cada examen.';

  @override
  String get reportsExportPdf => 'PDF';

  @override
  String get reportsExportExcel => 'Exportar Excel';

  @override
  String get reportsExportSoon =>
      'La exportación llega en una próxima versión, junto con las notas.';

  @override
  String get reportsNoGroups =>
      'Crea un grupo para ver sus calificaciones aquí.';

  @override
  String get printTitle => 'Imprimir';

  @override
  String printSubtitle(String exam, String group) {
    return '$exam · $group';
  }

  @override
  String printSheetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hojas para imprimir',
      one: 'hoja para imprimir',
    );
    return '$_temp0';
  }

  @override
  String get printSheetsBody => 'Cada una con nombre, versión y QR. Carta.';

  @override
  String get printExam => 'Examen';

  @override
  String printExamDetail(int versions, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      versions,
      locale: localeName,
      other: '$versions versiones',
      one: '1 versión',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages páginas',
      one: '1 página',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get printAnswerSheets => 'Hojas de respuestas';

  @override
  String printAnswerSheetsDetail(int count) {
    return '$count, una por estudiante';
  }

  @override
  String get printExtraSheets => 'Hojas extra en blanco';

  @override
  String get printExtraSheetsDetail => 'Se asignan al escanear';

  @override
  String get printKey => 'Clave del maestro';

  @override
  String get printKeyDetail => '1 página · no la entregues';

  @override
  String get printOfflineNote =>
      'Funciona sin internet. Si no hay impresora cerca, comparte el PDF.';

  @override
  String get printShare => 'Compartir PDF';

  @override
  String get printPrint => 'Imprimir';

  @override
  String get printLess => 'Una hoja extra menos';

  @override
  String get printMore => 'Una hoja extra más';

  @override
  String get printIncluded => 'Incluido';

  @override
  String get printExcluded => 'No incluido';

  @override
  String printTooManyQuestions(int max) {
    return 'La hoja de respuestas admite hasta $max preguntas con hasta 5 opciones (A–E). Divide el examen o quita opciones.';
  }

  @override
  String printPoints(String points) {
    return '($points pts)';
  }

  @override
  String get printKeyTitle => 'Clave de respuestas';

  @override
  String get printKeyWarning => 'no la entregues a los estudiantes';

  @override
  String printSheetStudent(String exam, String student) {
    return '$exam · $student';
  }

  @override
  String printExamSubtitle(String group, String points) {
    return '$group · $points pts';
  }

  @override
  String versionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versiones',
      one: '1 versión',
    );
    return '$_temp0';
  }

  @override
  String get versionsShuffleQuestions => 'Barajar preguntas';

  @override
  String get versionsShuffleOptions => 'Barajar opciones';

  @override
  String get versionsPinNone => 'Fijar preguntas';

  @override
  String versionsPinSome(String numbers) {
    return 'Fijar preguntas $numbers';
  }

  @override
  String versionsPinOne(String number) {
    return 'Fijar pregunta $number';
  }

  @override
  String get versionsPinDetail => 'Quedan en su lugar en todas las versiones';

  @override
  String listAnd(String first, String last) {
    return '$first y $last';
  }

  @override
  String versionsNote(String letter) {
    return 'Siempre salen iguales a partir de una semilla: la versión $letter es la misma en cualquier dispositivo. Se asignan alternadas por número de lista.';
  }

  @override
  String get versionsNoteSingle =>
      'Sin barajar, todos reciben el mismo examen.';

  @override
  String get versionsSeeKeys => 'Ver claves';

  @override
  String get versionsGoPrint => 'Ir a imprimir';

  @override
  String get versionsKeysTitle => 'Claves de respuestas';

  @override
  String get versionsKeysQuestion => 'Preg.';

  @override
  String versionTileSemantics(String letter, String key) {
    return 'Versión $letter. Clave: $key';
  }

  @override
  String get versionsPinPickerTitle => 'Preguntas fijas';

  @override
  String versionLetter(String letter) {
    return 'Versión $letter';
  }

  @override
  String onboardingStep(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Crea, imprime\ny corrige';

  @override
  String get onboardingWelcomeBody =>
      'Exámenes en papel que corriges con la cámara de tu celular, en segundos.';

  @override
  String get onboardingLanguage => 'Idioma';

  @override
  String get onboardingStart => 'Empezar';

  @override
  String get onboardingHowTitle => 'Así\nfunciona';

  @override
  String get onboardingHowBody => 'Tres pasos, sin internet y sin cuenta.';

  @override
  String get onboardingHowCreate => 'Crea el examen';

  @override
  String get onboardingHowCreateBody =>
      'Escribe tus preguntas o tómalas de tu banco. Salen 4 versiones.';

  @override
  String get onboardingHowPrint => 'Imprime';

  @override
  String get onboardingHowPrintBody =>
      'Cada estudiante recibe su hoja de respuestas con nombre y QR.';

  @override
  String get onboardingHowScan => 'Corrige con la cámara';

  @override
  String get onboardingHowScanBody =>
      'Pasa las hojas frente al celular y las notas salen solas.';

  @override
  String get onboardingWhereTitle => '¿Dónde\nenseñas?';

  @override
  String get onboardingWhereBody =>
      'Así organizamos tus grupos y preguntas. Lo puedes cambiar después.';

  @override
  String get onboardingName => 'Tu nombre';

  @override
  String get onboardingNameHelper => 'Aparece en los exámenes impresos.';

  @override
  String get onboardingCurriculum => 'Currículo';

  @override
  String get onboardingCurriculumCountryDetail =>
      'Niveles, grados y áreas · competencias por validar';

  @override
  String get onboardingCurriculumOther => 'Otro país';

  @override
  String get onboardingCurriculumOtherDetail =>
      'Banco genérico por materia y grado';

  @override
  String get onboardingOfflineNote =>
      'Funciona sin internet y no necesitas cuenta para empezar.';

  @override
  String get onboardingGradeTitle => '¿Cómo\ncalificas?';

  @override
  String get onboardingGradeBody =>
      'La usamos en los exámenes nuevos. Puedes cambiarla en cada examen.';

  @override
  String get onboardingGradeScale => 'Escala de notas';

  @override
  String gradeScaleOption(String max) {
    return 'De 0 a $max';
  }

  @override
  String gradeScalePassDetail(String pass) {
    return 'Aprueba con $pass';
  }

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsGradeScaleTitle => 'Escala de notas';

  @override
  String get settingsPaperA4Soon =>
      'Por ahora las hojas salen en tamaño Carta. El tamaño A4 llega pronto.';

  @override
  String get settingsLanguageSoon =>
      'Por ahora la app está en español. Inglés y portugués llegan pronto.';

  @override
  String get settingsBackupSoon =>
      'La copia de seguridad en archivo llega pronto. Mientras, tus datos se guardan en este dispositivo.';

  @override
  String scanSaved(String name, String grade, String scale) {
    return '$name: $grade de $scale';
  }

  @override
  String scanSavedExtra(String grade, String scale) {
    return 'Hoja extra guardada: $grade de $scale';
  }

  @override
  String scanReplaced(String message) {
    return 'Ya estaba corregida; se reemplazó. $message';
  }

  @override
  String get scanExamNotFound =>
      'Esta hoja es de un examen que no está en este teléfono.';

  @override
  String get scanVersionNotPrinted =>
      'Imprime el examen desde este teléfono antes de corregirlo.';

  @override
  String resultsCorrected(int done, int total) {
    return '$done de $total corregidos';
  }

  @override
  String get resultsAverage => 'promedio';

  @override
  String resultsPassed(int total) {
    return 'aprobaron de $total';
  }

  @override
  String get resultsHardest => 'la más difícil';

  @override
  String resultsQuestionShort(int number) {
    return 'P$number';
  }

  @override
  String get resultsTabSummary => 'Resumen';

  @override
  String get resultsTabStudents => 'Estudiantes';

  @override
  String get resultsTabQuestions => 'Preguntas';

  @override
  String resultsMajority(String from, String to) {
    return 'La mayoría sacó entre $from y $to';
  }

  @override
  String get resultsReinforce => 'Para reforzar';

  @override
  String resultsCommonWrong(String letter) {
    return 'Muchos eligieron $letter.';
  }

  @override
  String get resultsNothingToReinforce =>
      'Ninguna pregunta quedó por debajo de 70 % de aciertos.';

  @override
  String get resultsExportPdf => 'PDF';

  @override
  String get resultsExportExcel => 'Exportar Excel';

  @override
  String get resultsEmpty =>
      'Todavía no hay hojas corregidas. Escanéalas y aquí verás las notas.';

  @override
  String get resultsScan => 'Escanear hojas';

  @override
  String get resultsExtraSheet => 'Hoja extra';

  @override
  String resultsCorrectShare(int pct) {
    return '$pct % acertó';
  }

  @override
  String resultsPoints(String score, String max, String version) {
    return '$score de $max pts · versión $version';
  }

  @override
  String resultsBarSemantics(int count, String from, String to) {
    return '$count estudiantes entre $from y $to';
  }

  @override
  String get examSeeResults => 'Ver resultados';

  @override
  String get liveTakeLive => 'Tomar en Modo Aula';

  @override
  String get liveSetupTitle => 'Modo Aula';

  @override
  String get liveSetupBody =>
      'Tus estudiantes entran desde su celular, sin internet: solo tienen que estar en la misma red Wi-Fi que este dispositivo.';

  @override
  String get liveDuration => 'Tiempo';

  @override
  String liveMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get liveAllowBack => 'Permitir volver atrás';

  @override
  String get liveAllowBackDetail =>
      'Si está apagado, una pregunta a la vez, sin volver atrás';

  @override
  String get liveOpen => 'Abrir el aula';

  @override
  String get liveStarting => 'Abriendo el aula…';

  @override
  String liveStartError(String error) {
    return 'No se pudo abrir el aula en este dispositivo: $error';
  }

  @override
  String get liveNoNetwork =>
      'No estás conectado a una red Wi-Fi. Conéctate al Wi-Fi del aula, a un router o activa tu hotspot.';

  @override
  String get liveBadge => 'Modo Aula en vivo';

  @override
  String get liveRules => 'una pregunta a la vez, sin volver atrás';

  @override
  String get liveRulesBack => 'se puede volver atrás';

  @override
  String get liveRemaining => 'restantes';

  @override
  String get liveAddTime => '+5 min';

  @override
  String get liveEnd => 'Terminar examen';

  @override
  String get liveEndConfirm =>
      'Se termina el examen para todos y se guardan las respuestas.';

  @override
  String get liveScanToJoin => 'Escanea para entrar';

  @override
  String get liveQrNote => 'Con la app o con el navegador. Cambia cada 10 s.';

  @override
  String get liveCountGreen => 'en la app';

  @override
  String get liveCountYellow => 'salieron un momento';

  @override
  String get liveCountRed => 'fuera de la app';

  @override
  String get livePlatformApp => 'App';

  @override
  String get livePlatformWeb => 'Navegador';

  @override
  String liveProgress(String platform, int done, int total) {
    return '$platform · $done/$total';
  }

  @override
  String liveSubmitted(String platform) {
    return '$platform · entregó';
  }

  @override
  String liveLeftAgo(String time) {
    return 'Salió hace $time';
  }

  @override
  String liveNoSignal(String time) {
    return 'Sin señal $time';
  }

  @override
  String liveChangedApp(String time) {
    return 'Cambió de app · $time';
  }

  @override
  String liveSeconds(int n) {
    return '$n s';
  }

  @override
  String liveMinutesShort(int n) {
    return '$n min';
  }

  @override
  String liveGridNote(int shown, int total) {
    return '$shown de $total · por número de lista. Quien necesita atención se marca con borde grueso, icono y texto.';
  }

  @override
  String livePendingTitle(int count) {
    return 'Esperando tu aprobación · $count';
  }

  @override
  String livePendingJoin(int n, String platform) {
    return 'N.º $n · $platform';
  }

  @override
  String livePendingReentry(int n, String time) {
    return 'N.º $n · salió $time · pide volver';
  }

  @override
  String get liveApprove => 'Aprobar';

  @override
  String get liveAllow => 'Permitir';

  @override
  String get liveReject => 'Rechazar';

  @override
  String get liveNobodyYet =>
      'Todavía no entra nadie. Pide a tus estudiantes que escaneen el código.';

  @override
  String get liveNetworkNote =>
      'Red local · sin internet · todo se guarda en este dispositivo';

  @override
  String get liveKeepOpen =>
      'Deja esta pantalla abierta mientras dure el examen.';

  @override
  String get studentLiveBadge => 'Examen en vivo';

  @override
  String get studentClassNetwork => 'Red del aula';

  @override
  String get studentQuestionsCount => 'preguntas';

  @override
  String get studentMinutes => 'min';

  @override
  String get studentName => 'Tu nombre';

  @override
  String get studentListNumber => 'Número de lista';

  @override
  String get studentListNumberHelper =>
      'Pregúntale a tu maestra si no lo sabes.';

  @override
  String get studentRuleApproval => 'Tu maestra aprobará tu entrada.';

  @override
  String get studentRuleLeave =>
      'Si sales de esta pantalla, ella lo verá y tendrá que dejarte volver.';

  @override
  String get studentRuleNoAds =>
      'Sin anuncios. No usamos tu cámara ni tu micrófono.';

  @override
  String get studentJoin => 'Unirme al examen';

  @override
  String get studentConnecting => 'Conectando con tu maestra…';

  @override
  String get studentDisconnected =>
      'Se perdió la conexión. Tus respuestas están guardadas; reintentando…';

  @override
  String get studentWaitingJoin =>
      'Listo. Espera a que tu maestra apruebe tu entrada.';

  @override
  String get studentWaitingReentry =>
      'Saliste del examen. Pídele a tu maestra que te deje volver.';

  @override
  String get studentErrorExpired =>
      'Este código ya cambió. Escanea otra vez el código de la pantalla.';

  @override
  String get studentErrorUnknown =>
      'Ese número de lista no está en el grupo. Revísalo con tu maestra.';

  @override
  String get studentErrorClosed => 'Este examen ya no recibe estudiantes.';

  @override
  String get studentNeedListNumber => 'Escribe tu número de lista.';

  @override
  String get studentSaved => 'Respuesta guardada en tu teléfono';

  @override
  String get studentNext => 'Siguiente pregunta';

  @override
  String get studentPrevious => 'Anterior';

  @override
  String get studentSubmit => 'Entregar';

  @override
  String studentSubmitConfirm(int done, int total) {
    return 'Respondiste $done de $total. Después de entregar no puedes cambiar nada.';
  }

  @override
  String get studentDone => '¡Listo! Entregaste tu examen.';

  @override
  String get studentDoneBody => 'Ya puedes cerrar esta página.';

  @override
  String get studentKicked => 'Tu maestra te sacó del examen.';

  @override
  String studentWho(String name, int n) {
    return '$name · N.º $n';
  }

  @override
  String get studentTimeUp => 'Se acabó el tiempo.';

  @override
  String get liveOtherAddress =>
      'Toca para ver otra dirección de este dispositivo (si los estudiantes no pueden entrar)';

  @override
  String liveWasAway(String time) {
    return 'La app estuvo en segundo plano $time';
  }

  @override
  String get liveWasAwayBody =>
      'Mientras no está en pantalla, el teléfono puede cortar la conexión con los estudiantes. Déjala abierta hasta terminar el examen; quienes perdieron la señal se reconectan solos.';

  @override
  String get exportSheetGrades => 'Notas';

  @override
  String get exportSheetQuestions => 'Preguntas';

  @override
  String get exportSheetTags => 'Competencias';

  @override
  String get exportColNumber => 'N.º';

  @override
  String get exportColStudent => 'Estudiante';

  @override
  String get exportColVersion => 'Versión';

  @override
  String get exportColScore => 'Puntos';

  @override
  String get exportColMax => 'De';

  @override
  String get exportColGrade => 'Nota';

  @override
  String get exportColPassed => 'Aprobó';

  @override
  String get exportYes => 'Sí';

  @override
  String get exportNo => 'No';

  @override
  String get exportColQuestion => 'Pregunta';

  @override
  String get exportColText => 'Enunciado';

  @override
  String get exportColKey => 'Clave';

  @override
  String get exportColCorrect => '% aciertos';

  @override
  String get exportColCommonWrong => 'Más elegida al fallar';

  @override
  String get exportColQuestions => 'Preguntas';

  @override
  String get exportVoided => 'Anulada';

  @override
  String exportSummary(
    String average,
    String highest,
    String lowest,
    int passed,
    int total,
  ) {
    return 'Promedio $average · máxima $highest · mínima $lowest · aprobaron $passed de $total';
  }

  @override
  String get exportSaved => 'Archivo guardado.';

  @override
  String exportFailed(String error) {
    return 'No se pudo guardar el archivo: $error';
  }

  @override
  String resultsHighLow(String highest, String lowest) {
    return 'Máxima $highest · mínima $lowest';
  }

  @override
  String get resultsByTag => 'Por competencia';

  @override
  String get resultsVoid => 'Anular esta pregunta';

  @override
  String get resultsRestore => 'Volver a contar esta pregunta';

  @override
  String get resultsVoidConfirm =>
      'Nadie gana ni pierde puntos por esta pregunta y las notas se recalculan. Puedes deshacerlo después.';

  @override
  String get resultsVoided => 'Anulada · no cuenta';

  @override
  String resultsStudentTitle(String name, String grade) {
    return '$name · $grade';
  }

  @override
  String resultsChose(String chosen, String key) {
    return 'Marcó $chosen · clave $key';
  }

  @override
  String get resultsBlank => 'sin marcar';

  @override
  String scanAlreadyScanned(String name, String grade) {
    return 'Esta hoja ya estaba corregida ($name: $grade). ¿Reemplazarla con esta lectura?';
  }

  @override
  String get scanReplace => 'Reemplazar';

  @override
  String get scanWhoseSheet => '¿De quién es esta hoja?';

  @override
  String get resultsScanImage => 'Foto de la hoja escaneada';

  @override
  String get resultsDeleteImage => 'Borrar la foto';

  @override
  String get resultsDeleteImageConfirm =>
      'Se borra la foto de esta hoja. La nota y las respuestas se quedan.';

  @override
  String get printDateLabel => 'Fecha:';

  @override
  String get settingsBackupSaved =>
      'Copia de seguridad guardada. Guárdala fuera del teléfono (correo, nube o computadora).';

  @override
  String get settingsBackupInvalid =>
      'Ese archivo no es una copia de seguridad de esta app (o es de una versión más nueva).';

  @override
  String settingsBackupRestoreConfirm(
    int groups,
    int students,
    int exams,
    int questions,
  ) {
    return 'La copia tiene $groups grupos, $students estudiantes, $exams exámenes y $questions preguntas. Reemplaza todo lo que hay ahora en este teléfono; no se puede deshacer.';
  }

  @override
  String get settingsBackupRestore => 'Reemplazar mis datos';

  @override
  String get settingsBackupRestored => 'Listo: tus datos se restauraron.';

  @override
  String get settingsPaperA4 => 'A4';

  @override
  String plansPriceMonthly(String price) {
    return '$price al mes';
  }

  @override
  String plansPriceYearly(String price) {
    return '$price al año';
  }

  @override
  String get plansUnavailable =>
      'Premium se compra desde la app en Android o iPhone.';

  @override
  String get plansNotLoaded =>
      'No pudimos cargar los precios. Revisa tu conexión a internet.';

  @override
  String get plansPending =>
      'Compra pendiente: Premium se activa cuando la tienda la confirme.';

  @override
  String get plansSuccess => '¡Listo! Ya tienes Premium.';

  @override
  String plansError(String error) {
    return 'No se pudo completar la compra: $error';
  }

  @override
  String get plansRestoreNone =>
      'No encontramos una suscripción activa en tu cuenta de la tienda.';

  @override
  String get plansActive =>
      'Tienes Premium. Puedes cancelarlo cuando quieras desde la tienda.';

  @override
  String plansReasonExams(int max) {
    return 'El plan gratis permite $max exámenes activos a la vez. Con Premium no hay límite.';
  }

  @override
  String plansReasonStudents(int max) {
    return 'El plan gratis imprime y corrige hasta $max estudiantes por examen. Este grupo tiene más.';
  }

  @override
  String printStudentLimit(int max) {
    return 'El plan gratis imprime hojas con nombre para $max estudiantes por examen.';
  }

  @override
  String get printSeePlans => 'Ver planes';

  @override
  String get signalsTitle => 'Señales para revisar';

  @override
  String get signalsDisclaimer =>
      'Son pistas para mirar con calma, no una prueba de copia: dos estudiantes pueden equivocarse igual o terminar rápido por saberse el tema.';

  @override
  String signalsSameWrong(int count, String other) {
    return '$count respuestas incorrectas iguales a las de $other';
  }

  @override
  String signalsLeftApp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      one: '1 vez',
    );
    return 'En el Modo Aula cambió de app o de pestaña $_temp0';
  }

  @override
  String signalsLeftMoment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      one: '1 vez',
    );
    return 'Salió un momento de la pantalla $_temp0';
  }

  @override
  String signalsTooFast(int minutes) {
    return 'Entregó en $minutes min, mucho menos que la mayoría';
  }

  @override
  String get signalsNone => 'Sin señales.';

  @override
  String get exportSheetSignals => 'Señales';

  @override
  String get exportColSignal => 'Señal';

  @override
  String get exportColDetail => 'Detalle';

  @override
  String get onboardingImStudent => 'Soy estudiante';

  @override
  String get studentJoinTitle => 'Unirme a un examen';

  @override
  String get studentJoinSubtitle =>
      'Escanea el QR de la pantalla de tu maestra.';

  @override
  String get studentScanQrHint =>
      'Apunta la cámara al QR de la pantalla de tu maestra.';

  @override
  String get studentTypeAddress => 'O escribe la dirección';

  @override
  String get studentAddressLabel => 'Dirección';

  @override
  String get studentAddressHint => '192.168.1.20:8080';

  @override
  String get studentConnect => 'Conectar';

  @override
  String get studentImTeacher => 'Soy maestro';

  @override
  String get studentBadAddress =>
      'Esa dirección no es válida. Escríbela tal como aparece en la pantalla de tu maestra.';

  @override
  String get studentNotSessionQr =>
      'Ese QR no es de un examen en vivo. Escanea el de la pantalla de tu maestra.';

  @override
  String get liveIsolationTitle => 'Nadie ha podido entrar todavía';

  @override
  String get liveIsolationBody =>
      'Si los estudiantes ya escanearon el QR, esta red no permite el Modo Aula: bloquea la conexión entre dispositivos. Usa el hotspot de tu teléfono o un router portátil, y conecta a todos a esa red.';

  @override
  String get studentErrorOtherNetwork =>
      'Tu dispositivo no está en la red del aula. Conéctate al mismo Wi-Fi que tu maestra y escanea el código otra vez.';

  @override
  String get liveAppOnly => 'Solo con la app';

  @override
  String get liveAppOnlyDetail =>
      'Nadie podrá entrar desde el navegador. Úsalo si todos tienen la app instalada';

  @override
  String get livePerQuestion => 'Tiempo por pregunta';

  @override
  String get livePerQuestionNone => 'Sin límite';

  @override
  String get livePerQuestionNoBack =>
      'Con tiempo por pregunta no se puede volver atrás';

  @override
  String get studentErrorAppOnly =>
      'Este examen solo se puede tomar con la app Examen en Celular. Pídele ayuda a tu maestra.';

  @override
  String get livePlatformAppNoLock => 'App sin bloqueo';

  @override
  String get stateErrorTitle => 'Algo salió mal';

  @override
  String get stateErrorBody =>
      'No pudimos cargar esto. Tus datos siguen guardados en este dispositivo. Intenta otra vez; si sigue pasando, cierra y abre la app.';

  @override
  String get stateRetry => 'Intentar otra vez';

  @override
  String get stateGoneTitle => 'Esto ya no existe';

  @override
  String get stateGoneBody =>
      'Quizás se eliminó en este dispositivo o en otro.';

  @override
  String get stateBack => 'Volver';

  @override
  String get studentCodeLabel => 'Código del examen';

  @override
  String get studentCodeHelper =>
      'Está debajo del QR, en la pantalla de tu maestra.';

  @override
  String get studentNeedCode => 'Escribe el código de 6 letras y números.';

  @override
  String get studentEnterCode =>
      'Escribe el código que se ve en la pantalla de tu maestra.';

  @override
  String get studentErrorCode =>
      'Ese código no es correcto o ya cambió. Escribe el que se ve ahora en la pantalla de tu maestra.';

  @override
  String get liveTypeCode => 'O entra a esta dirección y escribe el código:';

  @override
  String get liveCodeNote => 'El código cambia cada minuto.';

  @override
  String get versionsDone => 'Todo listo';

  @override
  String get versionsDoneMessage =>
      'Examen listo. Puedes imprimirlo o darlo en vivo cuando quieras.';

  @override
  String get examRestart => 'Empezar de nuevo';

  @override
  String examRestartConfirm(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'las $count hojas corregidas y sus notas',
      one: 'la hoja corregida y su nota',
    );
    return '¿Empezar de nuevo «$title»? Se borran $_temp0. Las preguntas y las versiones se quedan. No se puede deshacer.';
  }

  @override
  String get examRestarted => 'Listo: puedes dar el examen de nuevo.';

  @override
  String get examEditQuestions => 'Editar preguntas';
}
