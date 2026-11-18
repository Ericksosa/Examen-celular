// Development only: serves the student web build (build/student_web) with a
// fake room, to try Modo Aula in a browser without the teacher app.
//   bash tool/build_student_web.sh && dart run tool/dev_live_server.dart
// Joins are approved after 1 s. The token does not rotate.
import 'dart:async';
import 'dart:io';

import 'package:examen_app/features/live_session/domain/live_protocol.dart';
import 'package:examen_app/features/live_session/domain/live_room.dart';
import 'package:examen_app/features/live_session/server/live_server.dart';

Future<void> main() async {
  final room = LiveRoom(
    roster: const [
      RosterStudent(id: 's1', name: 'Ana Pérez', listNumber: 1),
      RosterStudent(id: 's6', name: 'Carla Martínez', listNumber: 6),
    ],
    versionCount: 4,
    questionCount: 3,
    duration: const Duration(minutes: 45),
    startedAt: DateTime.now(),
  );
  late final LiveServer server;
  server = LiveServer(
    room: room,
    info: const {
      'title': 'Fracciones — unidad 3',
      'group': '3.º B',
      'questions': 3,
      'minutes': 45,
    },
    questionsFor: (v) => [
      const LiveQuestion(
        stem: '¿Cuánto es 1/4 + 2/4?',
        options: ['3/8', '3/4', '2/8', '1/2'],
      ),
      const LiveQuestion(
        stem: '3/5 es mayor que 1/2.',
        options: ['Verdadero', 'Falso'],
      ),
      LiveQuestion(
        stem: 'Versión ${v.name.toUpperCase()}: ¿2/3 de 9?',
        options: const ['3', '6', '9'],
      ),
    ],
    asset: (path) async {
      final f = File('build/student_web/$path');
      return f.existsSync() ? f.readAsBytesSync() : null;
    },
    onChange: () {
      for (final s in room.pending) {
        Timer(const Duration(seconds: 1), () => server.approve(s.roster.id));
      }
    },
    onAnswers: (s) => stdout.writeln('answers ${s.roster.name}: ${s.answers}'),
    onEvent: (s, k) => stdout.writeln('event ${s.roster.name}: $k'),
  );
  await server.start(port: 8090, rotateEvery: const Duration(hours: 1));
  stdout.writeln('http://127.0.0.1:${server.port}/s#${room.token}');
}
