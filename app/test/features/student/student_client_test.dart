import 'package:examen_app/features/student/data/student_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('server address and token come from the page URL', () {
    final c = StudentClient.fromPage(
      Uri.parse('http://192.168.0.10:8080/s/AB12CD'),
    );
    expect(c.serverUri.toString(), 'ws://192.168.0.10:8080/ws');
    expect(c.token, 'AB12CD');
    expect(c.platform, 'web');
  });

  test('the native app joins with the scanned QR as platform "app"', () {
    final c = StudentClient.fromPage(
      Uri.parse('http://10.0.0.5:8081/s#TOKEN123'),
      platform: 'app',
    );
    expect(c.serverUri.toString(), 'ws://10.0.0.5:8081/ws');
    expect(c.token, 'TOKEN123');
    expect(c.platform, 'app');
  });

  group('parseAddress', () {
    test('accepts a typed host and port', () {
      final uri = StudentClient.parseAddress(' 192.168.1.20:8080 ')!;
      expect(uri.host, '192.168.1.20');
      expect(uri.port, 8080);
      expect(uri.fragment, isEmpty);
    });

    test('accepts the full QR address with its token', () {
      final uri = StudentClient.parseAddress('http://192.168.1.20:8080/s#XYZ')!;
      expect(uri.fragment, 'XYZ');
    });

    test('rejects empty text and other schemes', () {
      expect(StudentClient.parseAddress(''), isNull);
      expect(StudentClient.parseAddress('   '), isNull);
      expect(StudentClient.parseAddress('mailto:ana@example.com'), isNull);
      expect(StudentClient.parseAddress('ftp://192.168.1.20'), isNull);
    });
  });
}
