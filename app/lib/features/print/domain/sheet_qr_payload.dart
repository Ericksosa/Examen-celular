import 'dart:convert';

/// Exam version printed on the sheet.
enum ExamVersion { a, b, c, d }

extension ExamVersionCode on ExamVersion {
  /// Single-letter code used in the QR payload and shown to the teacher.
  String get code => const ['A', 'B', 'C', 'D'][index];

  static ExamVersion? fromCode(String code) {
    final i = const ['A', 'B', 'C', 'D'].indexOf(code);
    return i < 0 ? null : ExamVersion.values[i];
  }
}

/// Data encoded in the answer sheet QR.
///
/// Wire format: `EC1|<layoutId>|<examId>|<version>|<studentId>|<crc>` where
/// `crc` is CRC-16/CCITT-FALSE of everything before the last `|`, as four
/// upper-case hex digits. The CRC rejects partially misread codes that the QR
/// error correction still let through.
class SheetQrPayload {
  SheetQrPayload({
    required this.layoutId,
    required this.examId,
    required this.version,
    required this.studentId,
  }) {
    if (layoutId < 1) {
      throw ArgumentError.value(layoutId, 'layoutId', 'must be >= 1');
    }
    if (!_idPattern.hasMatch(examId)) {
      throw ArgumentError.value(examId, 'examId', 'invalid id');
    }
    if (!_idPattern.hasMatch(studentId)) {
      throw ArgumentError.value(studentId, 'studentId', 'invalid id');
    }
  }

  static const String _prefix = 'EC1';
  static final RegExp _idPattern = RegExp(r'^[A-Za-z0-9_-]{1,36}$');

  final int layoutId;
  final String examId;
  final ExamVersion version;
  final String studentId;

  String encode() {
    final body = [
      _prefix,
      '$layoutId',
      examId,
      version.code,
      studentId,
    ].join('|');
    return '$body|${_crcHex(body)}';
  }

  /// Parses [text]; returns null if it is not a valid sheet QR.
  static SheetQrPayload? tryDecode(String text) {
    final cut = text.lastIndexOf('|');
    if (cut < 0) return null;
    final body = text.substring(0, cut);
    if (text.substring(cut + 1) != _crcHex(body)) return null;

    final parts = body.split('|');
    if (parts.length != 5 || parts[0] != _prefix) return null;
    final layoutId = int.tryParse(parts[1]);
    final version = ExamVersionCode.fromCode(parts[3]);
    if (layoutId == null || layoutId < 1 || version == null) return null;
    if (!_idPattern.hasMatch(parts[2]) || !_idPattern.hasMatch(parts[4])) {
      return null;
    }
    return SheetQrPayload(
      layoutId: layoutId,
      examId: parts[2],
      version: version,
      studentId: parts[4],
    );
  }

  static String _crcHex(String data) => crc16Ccitt(
    utf8.encode(data),
  ).toRadixString(16).toUpperCase().padLeft(4, '0');

  @override
  bool operator ==(Object other) =>
      other is SheetQrPayload &&
      other.layoutId == layoutId &&
      other.examId == examId &&
      other.version == version &&
      other.studentId == studentId;

  @override
  int get hashCode => Object.hash(layoutId, examId, version, studentId);

  @override
  String toString() => 'SheetQrPayload(${encode()})';
}

/// CRC-16/CCITT-FALSE (poly 0x1021, init 0xFFFF).
int crc16Ccitt(List<int> bytes) {
  var crc = 0xFFFF;
  for (final b in bytes) {
    crc ^= b << 8;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 0x8000) != 0 ? ((crc << 1) ^ 0x1021) : (crc << 1);
      crc &= 0xFFFF;
    }
  }
  return crc;
}
