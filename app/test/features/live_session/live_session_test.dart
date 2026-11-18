import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:examen_app/features/live_session/domain/live_crypto.dart';
import 'package:examen_app/features/live_session/domain/live_protocol.dart';
import 'package:examen_app/features/live_session/domain/live_room.dart';
import 'package:examen_app/features/live_session/server/live_server.dart';
import 'package:examen_app/features/print/domain/sheet_qr_payload.dart';
import 'package:flutter_test/flutter_test.dart';

const _roster = [
  RosterStudent(id: 's1', name: 'Ana', listNumber: 1),
  RosterStudent(id: 's2', name: 'Beto', listNumber: 2),
  RosterStudent(id: 's3', name: 'Carla', listNumber: 3),
];

LiveRoom _room(DateTime t0) => LiveRoom(
  roster: _roster,
  versionCount: 4,
  questionCount: 3,
  duration: const Duration(minutes: 45),
  startedAt: t0,
  random: math.Random(1),
);

void main() {
  final t0 = DateTime(2026, 11, 17, 9);

  group('LiveRoom', () {
    test('join needs a valid token and a list number of the group', () {
      final room = _room(t0);
      expect(
        room.join(token: 'XXXXXX', listNumber: 1, platform: 'web', now: t0).$2,
        LiveError.expiredToken,
      );
      expect(
        room
            .join(token: room.token, listNumber: 9, platform: 'web', now: t0)
            .$2,
        LiveError.unknownStudent,
      );
      final (s, e) = room.join(
        token: room.token,
        listNumber: 2,
        platform: 'web',
        now: t0,
      );
      expect(e, isNull);
      expect(s!.status, LiveStatus.waiting);
      expect(s.version, ExamVersion.b);
      expect(room.pending, [s]);
    });

    test('"Solo app" turns browsers away and lets the app in', () {
      final room = LiveRoom(
        roster: _roster,
        versionCount: 4,
        questionCount: 3,
        duration: const Duration(minutes: 45),
        startedAt: t0,
        appOnly: true,
        random: math.Random(1),
      );
      expect(
        room
            .join(token: room.token, listNumber: 1, platform: 'web', now: t0)
            .$2,
        LiveError.appOnly,
      );
      final (s, e) = room.join(
        token: room.token,
        listNumber: 1,
        platform: 'app',
        now: t0,
      );
      expect(e, isNull);
      expect(s!.platform, 'app');
    });

    test('split screen locks like leaving the app', () {
      final room = _room(t0);
      room.join(token: room.token, listNumber: 1, platform: 'app', now: t0);
      final s = room.approve('s1', t0)!;
      expect(room.event('s1', LiveEvent.splitScreen, t0), isTrue);
      expect(s.status, LiveStatus.locked);
      expect(room.light(s, t0).$2, LiveIssue.changedApp);
      // Leaving split screen does not unlock: the teacher decides.
      room.event('s1', LiveEvent.visible, t0);
      expect(s.status, LiveStatus.locked);
    });

    test('a typed code works for its minute and the next; key ids match', () {
      final room = _room(t0);
      final code = room.code;
      expect(code, hasLength(LiveCode.length));
      final key = LiveCipher.fromCode(code.toLowerCase(), room.codeSalt);
      expect(room.codeForKeyId(key.keyIdOfKey)?.$1, code);
      room.rotateCode();
      expect(room.codeValid(code), isTrue);
      expect(room.codeForKeyId(key.keyIdOfKey)?.$1, code);
      room.rotateCode();
      expect(room.codeValid(code), isFalse);
      expect(room.codeForKeyId(key.keyIdOfKey), isNull);
    });

    test('QR tokens open a connection for about two minutes', () {
      final room = _room(t0);
      final first = room.token;
      for (var i = 0; i < LiveRoom.recentTokens - 1; i++) {
        room.rotateToken();
      }
      expect(room.tokenForKeyId(LiveCipher.keyId(first)), first);
      room.rotateToken();
      expect(room.tokenForKeyId(LiveCipher.keyId(first)), isNull);
    });

    test('previous token still works after one rotation, not after two', () {
      final room = _room(t0);
      final first = room.token;
      room.rotateToken();
      expect(room.tokenValid(first), isTrue);
      room.rotateToken();
      expect(room.tokenValid(first), isFalse);
    });

    test('approve, answer, semaphore and re-entry with permission', () {
      final room = _room(t0);
      room.join(token: room.token, listNumber: 1, platform: 'web', now: t0);
      expect(room.answer('s1', 0, 1), isFalse, reason: 'not approved yet');
      final s = room.approve('s1', t0)!;
      expect(s.sid, hasLength(32));
      expect(s.cipher, isNotNull);
      expect(room.answer('s1', 0, 1), isTrue);
      expect(room.answer('s1', 7, 1), isFalse);
      expect(s.answered, 1);

      expect(room.light(s, t0).$1, LiveLight.green);
      room.event('s1', LiveEvent.blur, t0);
      expect(
        room.light(s, t0.add(const Duration(seconds: 8))).$2,
        LiveIssue.leftMoment,
      );
      room.event('s1', LiveEvent.visible, t0);
      expect(room.light(s, t0).$1, LiveLight.green);

      expect(room.light(s, t0.add(const Duration(seconds: 12))), (
        LiveLight.yellow,
        LiveIssue.noSignal,
        const Duration(seconds: 12),
      ));
      room.heartbeat('s1', 1, t0.add(const Duration(seconds: 12)));

      final t1 = t0.add(const Duration(seconds: 20));
      expect(room.event('s1', LiveEvent.hidden, t1), isTrue);
      expect(s.status, LiveStatus.locked);
      expect(room.light(s, t1).$1, LiveLight.red);
      expect(room.answer('s1', 1, 2), isFalse, reason: 'locked');
      expect(room.pending, [s]);
      room.approve('s1', t1);
      expect(s.status, LiveStatus.active);
      expect(s.answers[0], 1, reason: 'answers kept');
    });

    test('joining again while active asks for permission', () {
      final room = _room(t0);
      room.join(token: room.token, listNumber: 3, platform: 'web', now: t0);
      room.approve('s3', t0);
      final (s, _) = room.join(
        token: room.token,
        listNumber: 3,
        platform: 'web',
        now: t0,
      );
      expect(s!.status, LiveStatus.locked);
    });

    test('kicked cannot come back; ended rejects', () {
      final room = _room(t0);
      room.join(token: room.token, listNumber: 1, platform: 'web', now: t0);
      room.reject('s1', kick: true);
      expect(
        room
            .join(token: room.token, listNumber: 1, platform: 'web', now: t0)
            .$2,
        LiveError.sessionClosed,
      );
      room.ended = true;
      expect(
        room
            .join(token: room.token, listNumber: 2, platform: 'web', now: t0)
            .$2,
        LiveError.sessionClosed,
      );
    });
  });

  group('LiveServer over a real socket (encrypted)', () {
    late LiveServer server;
    final saved = <String, List<int?>>{};
    final events = <String>[];

    setUp(() async {
      saved.clear();
      events.clear();
      server = LiveServer(
        room: _room(DateTime.now()),
        info: const {'title': 'Fracciones', 'questions': 3, 'minutes': 45},
        questionsFor: (v) => [
          for (var i = 0; i < 3; i++)
            LiveQuestion(stem: '${v.code}$i', options: const ['1', '2']),
        ],
        asset: (path) async =>
            path == 'index.html' ? utf8.encode('<html>ok</html>') : null,
        onAnswers: (s) => saved[s.roster.id] = [...s.answers],
        onEvent: (s, k) => events.add('${s.roster.id}:$k'),
      );
      await server.start(port: 0);
    });
    tearDown(() => server.stop());

    Future<_Client> connect() async =>
        _Client(await WebSocket.connect('ws://127.0.0.1:${server.port}/ws'));

    /// Joins as list number [n] and gets approved.
    Future<(_Client, Map<String, Object?>)> joinApproved(int n) async {
      final c = await connect();
      c.hello(token: server.room.token);
      expect((await c.next())['t'], LiveMsg.info);
      c.send({'t': LiveMsg.join, 'listNumber': n, 'platform': 'web'});
      expect((await c.next())['t'], LiveMsg.waiting);
      server.approve(server.room.roster[n - 1].id);
      final ok = await c.next();
      expect(ok['t'], LiveMsg.approved);
      c.own = LiveCipher.fromBase64(ok['key']! as String);
      return (c, ok);
    }

    test(
      'time per question goes to the student and disables going back',
      () async {
        await server.stop();
        server = LiveServer(
          room: LiveRoom(
            roster: _roster,
            versionCount: 4,
            questionCount: 3,
            duration: const Duration(minutes: 45),
            startedAt: DateTime.now(),
            allowBack: true,
            secondsPerQuestion: 30,
            random: math.Random(1),
          ),
          info: const {'title': 'Fracciones', 'questions': 3, 'minutes': 45},
          questionsFor: (v) => [
            for (var i = 0; i < 3; i++)
              LiveQuestion(stem: '${v.code}$i', options: const ['1', '2']),
          ],
        );
        await server.start(port: 0);
        final (c, ok) = await joinApproved(1);
        final exam = ok['exam']! as Map;
        expect(exam['secondsPerQuestion'], 30);
        expect(exam['allowBack'], isFalse);
        await c.close();
      },
    );

    test('the heartbeat reports the native lock to the panel', () async {
      final (c, _) = await joinApproved(1);
      final s = server.room.students['s1']!;
      expect(s.lock, isNull);

      Future<void> until(bool Function() ok) async {
        for (var i = 0; i < 100 && !ok(); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      }

      c.send({'t': LiveMsg.heartbeat, 'q': 0, 'lock': LiveLock.partial});
      await until(() => s.lock == LiveLock.partial);
      expect(s.lock, LiveLock.partial);

      c.send({'t': LiveMsg.heartbeat, 'q': 0, 'lock': 'hacked'});
      c.send({'t': LiveMsg.heartbeat, 'q': 0, 'lock': LiveLock.on});
      await until(() => s.lock == LiveLock.on);
      expect(s.lock, LiveLock.on);
      await c.close();
    });

    test('typing the code: salt, hello with its key id, join', () async {
      final c = await connect();
      c.ws.add(jsonEncode({'t': LiveMsg.hello, 'want': LiveMsg.salt}));
      final salt = await c.nextPlain();
      expect(salt['t'], LiveMsg.salt);
      final key = LiveCipher.fromCode(server.room.code, salt['s']! as String);
      c.token = key;
      c.ws.add(jsonEncode({'t': LiveMsg.hello, 'kid': key.keyIdOfKey}));
      expect((await c.next())['t'], LiveMsg.info);
      c.send({'t': LiveMsg.join, 'listNumber': 1, 'platform': 'web'});
      expect((await c.next())['t'], LiveMsg.waiting);
      await c.close();
    });

    test('a wrong code is rejected', () async {
      final c = await connect();
      c.ws.add(jsonEncode({'t': LiveMsg.hello, 'want': LiveMsg.salt}));
      final salt = (await c.nextPlain())['s']! as String;
      final wrong = LiveCipher.fromCode('ZZZZZZ', salt);
      c.ws.add(jsonEncode({'t': LiveMsg.hello, 'kid': wrong.keyIdOfKey}));
      expect((await c.nextPlain())['code'], LiveError.expiredToken);
      await c.close();
    });

    test(
      'joining late on an open connection is not "código vencido"',
      () async {
        final c = await connect();
        c.hello(token: server.room.token);
        expect((await c.next())['t'], LiveMsg.info);
        // The student takes a while typing their name: the QR rotates.
        for (var i = 0; i < 5; i++) {
          server.room.rotateToken();
        }
        c.send({'t': LiveMsg.join, 'listNumber': 3, 'platform': 'web'});
        expect((await c.next())['t'], LiveMsg.waiting);
        await c.close();
      },
    );

    test('serves the student page for /s', () async {
      final client = HttpClient();
      addTearDown(client.close);
      final res = await (await client.get(
        '127.0.0.1',
        server.port,
        '/s',
      )).close();
      expect(res.statusCode, 200);
      expect(await utf8.decodeStream(res), '<html>ok</html>');
    });

    test('nothing readable travels after the hello', () async {
      final c = await connect();
      c.hello(token: server.room.token);
      await c.next();
      expect(c.rawFrames.single, isNot(contains('Fracciones')));
      expect(c.rawFrames.single, contains('"e"'));
      await c.close();
    });

    test('join, approve, answer, ack; reconnect keeps answers', () async {
      final (c, ok) = await joinApproved(2);
      expect(ok['version'], 'B');
      final questions = (ok['exam']! as Map)['questions'] as List;
      expect((questions.first as Map)['stem'], 'B0');
      expect(jsonEncode(ok), isNot(contains('correct')));

      c.send({'t': LiveMsg.answer, 'q': 1, 'o': 0});
      expect(await c.next(), containsPair('q', 1));
      expect(saved['s2'], [null, 0, null]);
      await c.close();

      // Reconnect with the student's id and key; numbering continues.
      final again = await connect()
        ..own = c.own
        ..seq = c.seq;
      again.hello(sid: ok['sid']! as String);
      expect((await again.next())['t'], LiveMsg.info);
      final back = await again.next();
      expect(back['t'], LiveMsg.approved);
      expect(back['answers'], [null, 0, null]);
      await again.close();
    });

    test('expired token and unknown student id are rejected', () async {
      final c = await connect();
      c.hello(token: 'ZZZZZZZZZZZZZZZZZZZZ');
      expect(await c.nextPlain(), {
        't': LiveMsg.error,
        'code': LiveError.expiredToken,
      });
      final d = await connect();
      d.hello(sid: 'nope');
      expect(await d.nextPlain(), {
        't': LiveMsg.error,
        'code': LiveError.badSecret,
      });
      await c.close();
      await d.close();
    });

    test('altered, plaintext and repeated messages are dropped', () async {
      final (c, _) = await joinApproved(1);

      // Plaintext is rejected.
      c.ws.add(jsonEncode({'t': LiveMsg.answer, 'q': 0, 'o': 1}));
      expect(await c.nextPlain(), containsPair('code', LiveError.badMessage));

      // A changed byte fails the check.
      final frame = c.own!.seal({'t': LiveMsg.answer, 'q': 0, 'o': 1, 'n': 50});
      final bytes = base64Decode(
        (jsonDecode(frame) as Map<String, Object?>)['e']! as String,
      );
      bytes[bytes.length - 1] ^= 1;
      c.ws.add(jsonEncode({'e': base64Encode(bytes)}));
      expect(await c.nextPlain(), containsPair('code', LiveError.badMessage));

      // A valid message, then the same bytes again (replay): one ack only.
      final good = c.own!.seal({'t': LiveMsg.answer, 'q': 2, 'o': 1, 'n': 60});
      c.ws
        ..add(good)
        ..add(good);
      expect(await c.next(), containsPair('q', 2));
      await expectLater(c.next(), throwsA(isA<TimeoutException>()));
      expect(saved['s1'], [null, null, 1]);
      await c.close();
    });

    test('someone with only the token cannot answer for a student', () async {
      final (c, _) = await joinApproved(3);
      final intruder = await connect();
      intruder.hello(token: server.room.token);
      await intruder.next();
      intruder.send({'t': LiveMsg.answer, 'q': 0, 'o': 1});
      expect((await intruder.next())['code'], LiveError.badMessage);
      expect(server.room.students['s3']!.answers, [null, null, null]);
      await c.close();
      await intruder.close();
    });

    test('changing app locks until the teacher allows it', () async {
      final (c, _) = await joinApproved(1);
      c.send({'t': LiveMsg.event, 'kind': LiveEvent.hidden});
      expect(await c.next(), containsPair('reason', 'reentry'));
      expect(events, contains('s1:hidden'));
      server.approve('s1');
      expect((await c.next())['t'], LiveMsg.approved);
      await c.close();
    });

    test('ending the exam tells everyone', () async {
      final (c, _) = await joinApproved(2);
      server.end();
      expect((await c.next())['t'], LiveMsg.ended);
      await c.close();
    });
  });
}

class _Client {
  _Client(this.ws) {
    ws.listen((m) {
      rawFrames.add(m as String);
      _queue.add(m);
    });
  }

  final WebSocket ws;
  final List<String> rawFrames = [];
  final StreamController<String> _queue = StreamController();
  late final StreamIterator<String> _it = StreamIterator(_queue.stream);
  LiveCipher? token;
  LiveCipher? own;
  int seq = 0;

  void hello({String? token, String? sid}) {
    if (token != null) this.token = LiveCipher.fromToken(token);
    ws.add(
      jsonEncode({
        't': LiveMsg.hello,
        if (token != null) 'kid': LiveCipher.keyId(token),
        'sid': ?sid,
      }),
    );
  }

  void send(Map<String, Object?> m) =>
      ws.add((own ?? token)!.seal({...m, 'n': ++seq}));

  Future<String> _raw() async {
    final ok = await _it.moveNext().timeout(const Duration(seconds: 2));
    if (!ok) throw StateError('closed');
    return _it.current;
  }

  /// Next encrypted message, opened with our keys.
  Future<Map<String, Object?>> next() async {
    final raw = await _raw();
    final m = own?.open(raw) ?? token?.open(raw);
    if (m != null) return m..remove('n');
    return jsonDecode(raw) as Map<String, Object?>;
  }

  /// Next plaintext message (errors before the keys).
  Future<Map<String, Object?>> nextPlain() async =>
      jsonDecode(await _raw()) as Map<String, Object?>;

  Future<void> close() => ws.close();
}
