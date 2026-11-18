import 'dart:io';
import 'dart:math' as math;

import 'package:examen_app/features/live_session/domain/live_protocol.dart';
import 'package:examen_app/features/live_session/domain/live_room.dart';
import 'package:examen_app/features/live_session/server/live_server.dart';
import 'package:examen_app/features/student/data/student_client.dart';
import 'package:flutter_test/flutter_test.dart';

/// The real student client against the real teacher server (no mocks).
void main() {
  // The client listens to the app lifecycle; the test binding would also
  // fake every HTTP connection, so real sockets are allowed again.
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;
  late LiveServer server;

  setUp(() async {
    server = LiveServer(
      room: LiveRoom(
        roster: const [
          RosterStudent(id: 's1', name: 'Ana', listNumber: 1),
          RosterStudent(id: 's2', name: 'Beto', listNumber: 2),
        ],
        versionCount: 1,
        questionCount: 2,
        duration: const Duration(minutes: 30),
        startedAt: DateTime.now(),
        random: math.Random(3),
      ),
      info: const {'title': 'Fracciones', 'questions': 2, 'minutes': 30},
      questionsFor: (_) => const [
        LiveQuestion(stem: 'a', options: ['1', '2']),
        LiveQuestion(stem: 'b', options: ['1', '2']),
      ],
    );
    await server.start(port: 0);
  });
  tearDown(() => server.stop());

  Future<void> until(bool Function() ok) async {
    for (var i = 0; i < 200 && !ok(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(ok(), isTrue);
  }

  Uri ws() => Uri.parse('ws://127.0.0.1:${server.port}/ws');

  test('typed address: asks for the code, then joins with it', () async {
    final client = StudentClient(serverUri: ws(), token: '')..start();
    addTearDown(client.dispose);
    await until(() => client.needsCode && client.canUseCode);
    expect(client.phase, StudentPhase.join);

    await client.join(name: 'Beto', listNumber: 2, code: server.room.code);
    await until(() => server.room.pending.isNotEmpty);
    expect(server.room.pending.single.roster.name, 'Beto');
    expect(client.phase, StudentPhase.waiting);
  });

  test('a wrong code says so and lets the student try again', () async {
    final client = StudentClient(serverUri: ws(), token: '')..start();
    addTearDown(client.dispose);
    await until(() => client.canUseCode);
    await client.join(name: 'Ana', listNumber: 1, code: 'ZZZZZZ');
    await until(() => client.error == StudentClient.codeRejected);
    expect(client.phase, StudentPhase.join);

    await client.join(name: 'Ana', listNumber: 1, code: server.room.code);
    await until(() => server.room.pending.isNotEmpty);
  });

  test(
    'an old QR token falls back to the code instead of a dead end',
    () async {
      final old = server.room.token;
      for (var i = 0; i < LiveRoom.recentTokens; i++) {
        server.room.rotateToken();
      }
      final client = StudentClient(serverUri: ws(), token: old)..start();
      addTearDown(client.dispose);
      await until(() => client.needsCode && client.canUseCode);
      expect(client.error, LiveError.expiredToken);
      expect(client.phase, StudentPhase.join);
    },
  );
}
