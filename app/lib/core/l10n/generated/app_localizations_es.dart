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

  @override
  String get homeOpenGroups => 'Mis grupos';

  @override
  String get groupsTitle => 'Mis grupos';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count estudiantes',
      one: 'Importar 1 estudiante',
    );
    return '$_temp0';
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
  String get questionBankSearch => 'Buscar en las preguntas';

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
  String get questionTypeTrueFalse => 'Verdadero o falso';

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
  String get questionOptionsHint =>
      'Marca la casilla de la respuesta correcta.';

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
  String get examsTitle => 'Mis exámenes';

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
  String get examFieldInstructions => 'Instrucciones (opcional)';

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
}
