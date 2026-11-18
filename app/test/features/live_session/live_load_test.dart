import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:examen_app/features/live_session/domain/live_crypto.dart';
import 'package:examen_app/features/live_session/domain/live_protocol.dart';
import 'package:examen_app/features/live_session/domain/live_room.dart';
import 'package:examen_app/features/live_session/server/live_server.dart';
import 'package:flutter_test/flutter_test.dart';

/// PLAN 2.2: 40 students at once against the teacher's server, encrypted,
/// each answering 20 questions with heartbeats. Every answer must be acked
/// and stored, with no errors.
void main() {
  test('40 students, 20 questions each', () async {
    const students = 40;
    const questions = 20;
    final roster = [
      for (var i = 1; i <= students; i++)
        RosterStudent(id: 's$i', name: 'Estudiante $i', listNumber: i),
    ];
    final room = LiveRoom(
      roster: roster,
      versionCount: 4,
      questionCount: questions,
      duration: const Duration(minutes: 45),
      startedAt: DateTime.now(),
    );
    var saves = 0;
    late final LiveServer server;
    server = LiveServer(
      room: room,
      info: const {'title': 'Carga', 'questions': questions, 'minutes': 45},
      questionsFor: (v) => [
        for (var i = 0; i < questions; i++)
          LiveQuestion(stem: 'P$i', options: const ['A', 'B', 'C', 'D']),
      ],
      onAnswers: (_) => saves++,
      // The teacher approves everyone as they arrive.
      onChange: () {
        for (final s in room.pending) {
          if (s.status == LiveStatus.waiting) server.approve(s.roster.id);
        }
      },
    );
    await server.start(port: 0);
    addTearDown(server.stop);

    final sw = Stopwatch()..start();
    final acks = await Future.wait([
      for (var n = 1; n <= students; n++) _student(server, n, questions),
    ]);
    sw.stop();

    expect(acks, everyElement(questions));
    for (final r in roster) {
      expect(room.students[r.id]!.answered, questions);
    }
    expect(saves, students * questions);
    // ignore: avoid_print
    print('40 × 20 answers in ${sw.elapsedMilliseconds} ms');
    expect(sw.elapsed, lessThan(const Duration(seconds: 30)));
  }, timeout: const Timeout(Duration(minutes: 2)));
}

/// One simulated student; returns how many answers were acked.
Future<int> _student(LiveServer server, int n, int questions) async {
  final ws = await WebSocket.connect('ws://127.0.0.1:${server.port}/ws');
  final token = LiveCipher.fromToken(server.room.token);
  LiveCipher? own;
  var seq = 0;
  final approved = Completer<void>();
  var acks = 0;
  final allAcked = Completer<void>();
  void send(Map<String, Object?> m) =>
      ws.add((own ?? token).seal({...m, 'n': ++seq}));

  ws.listen((raw) {
    final m = own?.open(raw) ?? token.open(raw);
    if (m == null) return;
    switch (m['t']) {
      case LiveMsg.info:
        send({'t': LiveMsg.join, 'listNumber': n, 'platform': 'web'});
      case LiveMsg.approved:
        own = LiveCipher.fromBase64(m['key']! as String);
        if (!approved.isCompleted) approved.complete();
      case LiveMsg.ack:
        if (++acks == questions && !allAcked.isCompleted) allAcked.complete();
    }
  });
  ws.add(
    jsonEncode({
      't': LiveMsg.hello,
      'kid': LiveCipher.keyId(server.room.token),
    }),
  );
  await approved.future.timeout(const Duration(seconds: 20));
  for (var q = 0; q < questions; q++) {
    send({'t': LiveMsg.answer, 'q': q, 'o': (n + q) % 4});
    if (q % 5 == 0) send({'t': LiveMsg.heartbeat, 'q': q});
  }
  await allAcked.future.timeout(const Duration(seconds: 20));
  await ws.close();
  return acks;
}
