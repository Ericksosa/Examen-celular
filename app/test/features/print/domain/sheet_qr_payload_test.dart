import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final payload = SheetQrPayload(
    layoutId: 1,
    examId: 'ex-42',
    version: ExamVersion.c,
    studentId: '17',
  );

  test('round-trips through encode/decode', () {
    final text = payload.encode();
    expect(text, startsWith('EC1|1|ex-42|C|17|'));
    expect(SheetQrPayload.tryDecode(text), payload);
  });

  test('CRC matches the CRC-16/CCITT-FALSE check value', () {
    expect(crc16Ccitt('123456789'.codeUnits), 0x29B1);
  });

  test('rejects a corrupted payload', () {
    final text = payload.encode();
    final tampered = text.replaceFirst('|C|', '|D|');
    expect(SheetQrPayload.tryDecode(tampered), isNull);
    expect(SheetQrPayload.tryDecode('hello'), isNull);
    expect(SheetQrPayload.tryDecode(''), isNull);
    expect(SheetQrPayload.tryDecode('XX1|1|a|A|b|0000'), isNull);
  });

  test('rejects ids that would break the format', () {
    expect(
      () => SheetQrPayload(
        layoutId: 1,
        examId: 'a|b',
        version: ExamVersion.a,
        studentId: '1',
      ),
      throwsArgumentError,
    );
    expect(
      () => SheetQrPayload(
        layoutId: 1,
        examId: 'a',
        version: ExamVersion.a,
        studentId: '',
      ),
      throwsArgumentError,
    );
  });
}
