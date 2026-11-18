/// Geometry of the printed answer sheet, in millimetres from the top-left
/// corner of the page.
///
/// This is the single source of truth shared by the PDF builder and the sheet
/// reader: both derive every position from here, so the printed sheet and the
/// scanner can never drift apart. Pure Dart (no Flutter), so it can be used in
/// isolates and in plain unit tests.
library;

/// A point in millimetres.
class MmPoint {
  const MmPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  String toString() => 'MmPoint($x, $y)';
}

/// An axis-aligned rectangle in millimetres.
class MmRect {
  const MmRect(this.left, this.top, this.width, this.height);

  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;
  double get bottom => top + height;
  MmPoint get center => MmPoint(left + width / 2, top + height / 2);

  bool overlaps(MmRect other) =>
      left < other.right &&
      other.left < right &&
      top < other.bottom &&
      other.top < bottom;

  bool containsRect(MmRect other) =>
      other.left >= left &&
      other.right <= right &&
      other.top >= top &&
      other.bottom <= bottom;

  MmRect inflate(double delta) =>
      MmRect(left - delta, top - delta, width + 2 * delta, height + 2 * delta);

  @override
  String toString() => 'MmRect($left, $top, $width x $height)';
}

/// Which page corner a fiducial marker sits in. The enum index is the ArUco
/// marker id printed in that corner (clockwise from the top-left), so a
/// detected id tells the reader which corner it is looking at, even when the
/// sheet is rotated or upside down.
enum SheetCorner { topLeft, topRight, bottomRight, bottomLeft }

/// One ArUco fiducial marker.
class MarkerSpec {
  const MarkerSpec({required this.corner, required this.rect});

  final SheetCorner corner;
  final MmRect rect;

  /// ArUco id (dictionary 4x4_50) printed for this corner.
  int get arucoId => corner.index;

  /// Black cells of the 4x4 data area, row by row (`'1'` = black). The full
  /// marker is 6x6 cells: this data area surrounded by a one-cell black
  /// border. Copied from OpenCV's DICT_4X4_50 so the PDF needs no OpenCV
  /// (which is unavailable on web); a test checks them against OpenCV.
  List<String> get dataCells => arucoDataCells[arucoId];

  static const List<List<String>> arucoDataCells = [
    ['0100', '1010', '1100', '1101'],
    ['1111', '0000', '0110', '0101'],
    ['1100', '1100', '1101', '0010'],
    ['0110', '0110', '1011', '1001'],
  ];
}

/// One answer bubble.
class BubbleSpec {
  const BubbleSpec({
    required this.question,
    required this.option,
    required this.center,
    required this.radius,
  });

  /// Zero-based question index.
  final int question;

  /// Zero-based option index (0 = A).
  final int option;
  final MmPoint center;
  final double radius;

  MmRect get bounds =>
      MmRect(center.x - radius, center.y - radius, 2 * radius, 2 * radius);
}

/// Paper of a sheet layout.
enum SheetPaper {
  letter(215.9, 279.4),
  a4(210, 297);

  const SheetPaper(this.width, this.height);

  /// Millimetres.
  final double width;
  final double height;
}

/// Layout of answer sheet version [layoutId]. Every layout keeps the same
/// corner markers (12 mm from the edges) and QR position (top right), so the
/// reader can find the QR before it knows the layout.
class AnswerSheetLayout {
  AnswerSheetLayout._({
    required this.layoutId,
    required this.paper,
    required this.questionCount,
    required this.optionCount,
    required this.markers,
    required this.qrRect,
    required this.titleRect,
    required this.nameRect,
    required this.instructionsRect,
    required this.bubbles,
    required this.questionLabelCenters,
    this.firstQuestion = 0,
  });

  /// Layout 1: US Letter, 20 questions, options A–D, two columns of ten.
  /// (Printed sheets already exist: never change its geometry.)
  factory AnswerSheetLayout.standard() => byId(1)!;

  static final List<AnswerSheetLayout> all = [
    _build(
      id: 1,
      paper: SheetPaper.letter,
      questionCount: 20,
      optionCount: 4,
      rowsPerColumn: 10,
      columnOrigins: const [44, 136],
      firstRowY: 66,
      rowPitch: 17,
      optionPitch: 12,
      bubbleRadius: 2.75,
      labelOffset: 13,
    ),
    // Letter, 50 questions A–E: three columns of 17.
    _build(
      id: 2,
      paper: SheetPaper.letter,
      questionCount: 50,
      optionCount: 5,
      rowsPerColumn: 17,
      columnOrigins: const [38, 94, 150],
      firstRowY: 64,
      rowPitch: 10.5,
      optionPitch: 8.5,
      bubbleRadius: 2.6,
      labelOffset: 9.5,
    ),
    // A4 versions of the two above.
    _build(
      id: 3,
      paper: SheetPaper.a4,
      questionCount: 20,
      optionCount: 4,
      rowsPerColumn: 10,
      columnOrigins: const [42, 132],
      firstRowY: 66,
      rowPitch: 18,
      optionPitch: 12,
      bubbleRadius: 2.75,
      labelOffset: 13,
    ),
    _build(
      id: 4,
      paper: SheetPaper.a4,
      questionCount: 50,
      optionCount: 5,
      rowsPerColumn: 17,
      columnOrigins: const [37, 92, 147],
      firstRowY: 64,
      rowPitch: 11,
      optionPitch: 8.5,
      bubbleRadius: 2.6,
      labelOffset: 9.5,
    ),
    // Second sheet of 51–100 question exams (same geometry as 2 and 4).
    _build(
      id: 5,
      paper: SheetPaper.letter,
      questionCount: 50,
      optionCount: 5,
      rowsPerColumn: 17,
      columnOrigins: const [38, 94, 150],
      firstRowY: 64,
      rowPitch: 10.5,
      optionPitch: 8.5,
      bubbleRadius: 2.6,
      labelOffset: 9.5,
      firstQuestion: 50,
    ),
    _build(
      id: 6,
      paper: SheetPaper.a4,
      questionCount: 50,
      optionCount: 5,
      rowsPerColumn: 17,
      columnOrigins: const [37, 92, 147],
      firstRowY: 64,
      rowPitch: 11,
      optionPitch: 8.5,
      bubbleRadius: 2.6,
      labelOffset: 9.5,
      firstQuestion: 50,
    ),
  ];

  static AnswerSheetLayout? byId(int id) =>
      all.where((l) => l.layoutId == id).firstOrNull;

  /// Smallest single-sheet layout on [paper] that fits the exam; null when
  /// none does (more than 50 questions or 5 options).
  static AnswerSheetLayout? forExam({
    required int questions,
    required int maxOptions,
    SheetPaper paper = SheetPaper.letter,
  }) {
    for (final l in all) {
      if (l.paper == paper &&
          l.firstQuestion == 0 &&
          l.questionCount >= questions &&
          l.optionCount >= maxOptions) {
        return l;
      }
    }
    return null;
  }

  /// The sheets each student gets: one, or two for 51–100 questions.
  /// Null when the exam does not fit (more than 100 or more than 5 options).
  static List<AnswerSheetLayout>? sheetsForExam({
    required int questions,
    required int maxOptions,
    SheetPaper paper = SheetPaper.letter,
  }) {
    final one = forExam(
      questions: questions,
      maxOptions: maxOptions,
      paper: paper,
    );
    if (one != null) return [one];
    if (questions > maxQuestions || maxOptions > 5) return null;
    return [
      for (final l in all)
        if (l.paper == paper && l.optionCount == 5) l,
    ];
  }

  /// Most questions an exam can have (two sheets of 50).
  static const int maxQuestions = 100;

  static AnswerSheetLayout _build({
    required int id,
    required SheetPaper paper,
    required int questionCount,
    required int optionCount,
    required int rowsPerColumn,
    required List<double> columnOrigins,
    required double firstRowY,
    required double rowPitch,
    required double optionPitch,
    required double bubbleRadius,
    required double labelOffset,
    int firstQuestion = 0,
  }) {
    final w = paper.width;
    final h = paper.height;
    const markerSize = 14.0;
    const markerInset = 12.0;
    final markers = [
      for (final corner in SheetCorner.values)
        MarkerSpec(
          corner: corner,
          rect: MmRect(
            corner == SheetCorner.topLeft || corner == SheetCorner.bottomLeft
                ? markerInset
                : w - markerInset - markerSize,
            corner == SheetCorner.topLeft || corner == SheetCorner.topRight
                ? markerInset
                : h - markerInset - markerSize,
            markerSize,
            markerSize,
          ),
        ),
    ];

    const qrSize = 32.0;
    final qrRect = MmRect(
      w - markerInset - markerSize - 6 - qrSize,
      markerInset,
      qrSize,
      qrSize,
    );

    const contentLeft = markerInset + markerSize + 6;
    const titleRect = MmRect(contentLeft, markerInset, 112, 13);
    const nameRect = MmRect(contentLeft, 28, 112, 12);
    const instructionsRect = MmRect(contentLeft, 48, 160, 8);

    final bubbles = <BubbleSpec>[];
    final labels = <MmPoint>[];
    for (var q = 0; q < questionCount; q++) {
      final column = q ~/ rowsPerColumn;
      final row = q % rowsPerColumn;
      final y = firstRowY + row * rowPitch;
      final x0 = columnOrigins[column];
      labels.add(MmPoint(x0 - labelOffset, y));
      for (var o = 0; o < optionCount; o++) {
        bubbles.add(
          BubbleSpec(
            question: q,
            option: o,
            center: MmPoint(x0 + o * optionPitch, y),
            radius: bubbleRadius,
          ),
        );
      }
    }

    return AnswerSheetLayout._(
      layoutId: id,
      paper: paper,
      questionCount: questionCount,
      optionCount: optionCount,
      markers: markers,
      qrRect: qrRect,
      titleRect: titleRect,
      nameRect: nameRect,
      instructionsRect: instructionsRect,
      bubbles: List.unmodifiable(bubbles),
      questionLabelCenters: List.unmodifiable(labels),
      firstQuestion: firstQuestion,
    );
  }

  /// US Letter (layout 1; kept for older callers).
  static const double pageWidth = 215.9;
  static const double pageHeight = 279.4;

  /// Smallest margin home printers reliably print.
  static const double printableMargin = 10;

  /// Letters printed inside the bubbles (option labels, not UI text).
  static const List<String> optionLabels = ['A', 'B', 'C', 'D', 'E'];

  final int layoutId;
  final SheetPaper paper;

  /// Exam position of this sheet's first question (50 on a second sheet).
  final int firstQuestion;
  final int questionCount;
  final int optionCount;
  final List<MarkerSpec> markers;
  final MmRect qrRect;
  final MmRect titleRect;
  final MmRect nameRect;
  final MmRect instructionsRect;
  final List<BubbleSpec> bubbles;

  /// Where each question number is printed (centre of the label).
  final List<MmPoint> questionLabelCenters;

  double get widthMm => paper.width;
  double get heightMm => paper.height;

  MmRect get page => MmRect(0, 0, widthMm, heightMm);

  MmRect get printableArea => page.inflate(-printableMargin);

  MarkerSpec marker(SheetCorner corner) =>
      markers.firstWhere((m) => m.corner == corner);

  BubbleSpec bubble(int question, int option) =>
      bubbles[question * optionCount + option];
}
