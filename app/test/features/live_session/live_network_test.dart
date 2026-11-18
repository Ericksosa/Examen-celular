import 'package:examen_app/features/live_session/domain/live_network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sameNetwork', () {
    const teacher = ['192.168.1.20'];

    test('accepts a device on the same router', () {
      expect(LiveNetwork.sameNetwork('192.168.1.57', teacher), isTrue);
    });

    test('accepts a school network wider than /24', () {
      expect(LiveNetwork.sameNetwork('10.4.9.3', ['10.4.2.200']), isTrue);
    });

    test('accepts the iPhone hotspot range and IPv4-mapped addresses', () {
      expect(LiveNetwork.sameNetwork('172.20.10.3', ['172.20.10.1']), isTrue);
      expect(LiveNetwork.sameNetwork('::ffff:192.168.1.9', teacher), isTrue);
    });

    test('accepts the teacher device itself (loopback)', () {
      expect(LiveNetwork.sameNetwork('127.0.0.1', teacher), isTrue);
    });

    test('rejects public addresses and other private networks', () {
      expect(LiveNetwork.sameNetwork('8.8.8.8', teacher), isFalse);
      expect(LiveNetwork.sameNetwork('10.0.0.5', teacher), isFalse);
      expect(LiveNetwork.sameNetwork('172.16.0.5', ['172.17.0.1']), isFalse);
    });

    test('rejects garbage', () {
      expect(LiveNetwork.sameNetwork('', teacher), isFalse);
      expect(LiveNetwork.sameNetwork('fe80::1', teacher), isFalse);
      expect(LiveNetwork.sameNetwork('192.168.1', teacher), isFalse);
      expect(LiveNetwork.sameNetwork('192.168.1.300', teacher), isFalse);
    });
  });

  group('maybeIsolated', () {
    test('only after the grace period, with an address and no visitors', () {
      const grace = LiveNetwork.isolationGrace;
      expect(
        LiveNetwork.maybeIsolated(open: grace, hasAddress: true, visitors: 0),
        isTrue,
      );
      expect(
        LiveNetwork.maybeIsolated(
          open: grace - const Duration(seconds: 1),
          hasAddress: true,
          visitors: 0,
        ),
        isFalse,
      );
      expect(
        LiveNetwork.maybeIsolated(open: grace, hasAddress: true, visitors: 1),
        isFalse,
      );
      expect(
        LiveNetwork.maybeIsolated(open: grace, hasAddress: false, visitors: 0),
        isFalse,
      );
    });
  });
}
