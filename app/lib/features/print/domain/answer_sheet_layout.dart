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

/// Layout of answer sheet version [layoutId].
class AnswerSheetLayout {
  AnswerSheetLayout._({
    required this.layoutId,
    required this.questionCount,
    required this.optionCount,
    required this.markers,
    required this.qrRect,
    required this.titleRect,
    required this.nameRect,
    required this.instructionsRect,
    required this.bubbles,
    required this.questionLabelCenters,
  });

  /// Layout 1: US Letter, 20 questions, options A–D, two columns of ten.
  factory AnswerSheetLayout.standard() {
    const questionCount = 20;
    const optionCount = 4;
    const rowsPerColumn = 10;

    const markerSize = 14.0;
    const markerInset = 12.0;
    final markers = [
      for (final corner in SheetCorner.values)
        MarkerSpec(
          corner: corner,
          rect: MmRect(
            corner == SheetCorner.topLeft || corner == SheetCorner.bottomLeft
                ? markerInset
                : pageWidth - markerInset - markerSize,
            corner == SheetCorner.topLeft || corner == SheetCorner.topRight
                ? markerInset
                : pageHeight - markerInset - markerSize,
            markerSize,
            markerSize,
          ),
        ),
    ];

    const qrSize = 32.0;
    const qrRect = MmRect(
      pageWidth - markerInset - markerSize - 6 - qrSize,
      markerInset,
      qrSize,
      qrSize,
    );

    const contentLeft = markerInset + markerSize + 6;
    const titleRect = MmRect(contentLeft, markerInset, 112, 13);
    const nameRect = MmRect(contentLeft, 28, 112, 12);
    const instructionsRect = MmRect(contentLeft, 48, 160, 8);

    const bubbleRadius = 2.75;
    const firstRowY = 66.0;
    const rowPitch = 17.0;
    const optionPitch = 12.0;
    const columnOrigins = [44.0, 136.0]; // centre of option A per column
    const labelOffset = 13.0; // question number sits left of option A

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
      layoutId: 1,
      questionCount: questionCount,
      optionCount: optionCount,
      markers: markers,
      qrRect: qrRect,
      titleRect: titleRect,
      nameRect: nameRect,
      instructionsRect: instructionsRect,
      bubbles: List.unmodifiable(bubbles),
      questionLabelCenters: List.unmodifiable(labels),
    );
  }

  /// US Letter.
  static const double pageWidth = 215.9;
  static const double pageHeight = 279.4;

  /// Smallest margin home printers reliably print.
  static const double printableMargin = 10;

  /// Letters printed inside the bubbles (option labels, not UI text).
  static const List<String> optionLabels = ['A', 'B', 'C', 'D'];

  final int layoutId;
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

  MmRect get page => const MmRect(0, 0, pageWidth, pageHeight);

  MmRect get printableArea => page.inflate(-printableMargin);

  MarkerSpec marker(SheetCorner corner) =>
      markers.firstWhere((m) => m.corner == corner);

  BubbleSpec bubble(int question, int option) =>
      bubbles[question * optionCount + option];
}
