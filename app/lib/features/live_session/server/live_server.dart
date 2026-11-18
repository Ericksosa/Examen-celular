import 'dart:async';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../print/domain/sheet_qr_payload.dart'
    show ExamVersion, ExamVersionCode;
import '../domain/live_crypto.dart';
import '../domain/live_network.dart';
import '../domain/live_protocol.dart';
import '../domain/live_room.dart';

/// Reads a file of the student web build: bytes, or null when missing.
typedef StudentAsset = Future<List<int>?> Function(String path);

/// Teacher's local server for Modo Aula: serves the student web build and
/// speaks the WebSocket protocol of docs/protocolo-modo-aula.md. All the
/// rules live in [LiveRoom]; this class only moves messages.
class LiveServer {
  LiveServer({
    required this.room,
    required this.info,
    required this.questionsFor,
    this.asset,
    this.onAnswers,
    this.onEvent,
    this.onChange,
    this.classroomAddresses = const [],
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final LiveRoom room;

  /// Sent on connect: title, group, questions, minutes.
  final Map<String, Object?> info;

  /// Questions of a version, in that version's order, without the key.
  final List<LiveQuestion> Function(ExamVersion) questionsFor;
  final StudentAsset? asset;

  /// A student's answers changed (save them).
  final void Function(LiveStudent)? onAnswers;

  /// An integrity event happened (log it).
  final void Function(LiveStudent, String kind)? onEvent;

  /// Anything the panel shows changed.
  final void Function()? onChange;

  /// This device's classroom addresses. Students from another network are
  /// turned away ([LiveNetwork.sameNetwork]); empty skips the check.
  final List<String> classroomAddresses;
  final DateTime Function() _clock;

  /// Other devices that reached this server (any request).
  final Set<String> _visitors = {};
  int get visitors => _visitors.length;

  HttpServer? _http;
  Timer? _rotation;
  Timer? _codeRotation;
  final Map<String, _Conn> _byStudent = {};
  final Set<_Conn> _all = {};

  int get port => _http?.port ?? 0;

  /// Binds on all IPv4 interfaces, from [port] up to [port] + 20.
  Future<void> start({
    int port = 8080,
    Duration rotateEvery = const Duration(seconds: 10),
    Duration codeEvery = const Duration(minutes: 1),
  }) async {
    final handler = const Pipeline().addHandler(_handle);
    Object? lastError;
    for (var p = port; p <= port + 20; p++) {
      try {
        _http = await shelf_io.serve(handler, InternetAddress.anyIPv4, p);
        break;
      } on SocketException catch (e) {
        lastError = e;
        if (port == 0) rethrow;
      }
    }
    if (_http == null) throw lastError ?? StateError('no port');
    _codeRotation = Timer.periodic(codeEvery, (_) {
      room.rotateCode();
      onChange?.call();
    });
    _rotation = Timer.periodic(rotateEvery, (_) {
      room.rotateToken();
      onChange?.call();
    });
  }

  Future<void> stop() async {
    _rotation?.cancel();
    _codeRotation?.cancel();
    for (final c in [..._all]) {
      await c.channel.sink.close();
    }
    _all.clear();
    _byStudent.clear();
    await _http?.close(force: true);
    _http = null;
  }

  // ---- Teacher actions ----

  void approve(String studentId) {
    final s = room.approve(studentId, _clock());
    if (s == null) return;
    final c = _byStudent[studentId];
    if (c != null) {
      c.send(_approved(s));
      // From now on the student uses their own key.
      c.studentKey = true;
    }
    onEvent?.call(s, 'approved');
    onChange?.call();
  }

  void reject(String studentId, {bool kick = false}) {
    final s = room.students[studentId];
    room.reject(studentId, kick: kick);
    if (kick && s != null) {
      _byStudent[studentId]?.send({'t': LiveMsg.kicked});
      onEvent?.call(s, 'kicked');
    } else {
      _byStudent[studentId]?.send({
        't': LiveMsg.error,
        'code': LiveError.sessionClosed,
      });
      _byStudent.remove(studentId);
    }
    onChange?.call();
  }

  void extend(Duration d) {
    room.extend(d);
    _broadcast(_timeMsg());
    onChange?.call();
  }

  void end() {
    room.ended = true;
    for (final s in room.students.values) {
      if (s.status == LiveStatus.active) s.status = LiveStatus.done;
    }
    _broadcast({'t': LiveMsg.ended});
    onChange?.call();
  }

  // ---- HTTP ----

  FutureOr<Response> _handle(Request request) {
    final path = request.url.path;
    final info = request.context['shelf.io.connection_info'];
    final remote = info is HttpConnectionInfo
        ? info.remoteAddress.address
        : null;
    if (remote != null &&
        !remote.startsWith('127.') &&
        remote != '::1' &&
        !classroomAddresses.contains(remote) &&
        _visitors.add(remote)) {
      onChange?.call();
    }
    if (path == 'ws') {
      if (remote != null &&
          classroomAddresses.isNotEmpty &&
          !LiveNetwork.sameNetwork(remote, classroomAddresses)) {
        // Plaintext error, as before the keys are agreed, then close.
        return webSocketHandler((WebSocketChannel c, String? _) {
          c.sink.add(
            LiveMsg.encode(LiveMsg.error, {'code': LiveError.otherNetwork}),
          );
          c.sink.close();
        })(request);
      }
      return webSocketHandler((WebSocketChannel c, String? _) => _connect(c))(
        request,
      );
    }
    return _static(path);
  }

  Future<Response> _static(String path) async {
    final load = asset;
    if (load == null) return Response.notFound('');
    final file = path.isEmpty || path == 's' || path.startsWith('s/')
        ? 'index.html'
        : path;
    if (file.contains('..')) return Response.forbidden('');
    final bytes = await load(file);
    if (bytes == null) return Response.notFound('');
    return Response.ok(
      bytes,
      headers: {
        'content-type': _type(file),
        // Revalidate always: a new app version must not run old code.
        'cache-control': 'no-cache',
      },
    );
  }

  static String _type(String f) {
    final ext = f.contains('.') ? f.substring(f.lastIndexOf('.') + 1) : '';
    return switch (ext) {
      'html' => 'text/html; charset=utf-8',
      'js' || 'mjs' => 'text/javascript',
      'json' => 'application/json',
      'wasm' => 'application/wasm',
      'css' => 'text/css',
      'png' => 'image/png',
      'svg' => 'image/svg+xml',
      'ttf' => 'font/ttf',
      'otf' => 'font/otf',
      'ico' => 'image/x-icon',
      _ => 'application/octet-stream',
    };
  }

  // ---- WebSocket ----
  //
  // 1. The client says hello in plaintext: {t: hello, kid} (new, kid =
  //    LiveCipher.keyId(token)) or {t: hello, sid} (reconnecting).
  // 2. Everything after that is encrypted: with the token key until the
  //    approval, then with the student's own key. Student messages carry a
  //    growing number `n`; old numbers are dropped (replays).

  void _connect(WebSocketChannel ch) {
    final c = _Conn(ch);
    _all.add(c);
    ch.stream.listen(
      (raw) => _onFrame(c, raw),
      onDone: () {
        _all.remove(c);
        final id = c.student?.roster.id;
        if (id != null && identical(_byStudent[id], c)) _byStudent.remove(id);
        onChange?.call();
      },
      onError: (_) {},
      cancelOnError: true,
    );
  }

  void _onFrame(_Conn c, Object? raw) {
    if (!c.ready) {
      _onHello(c, LiveMsg.decode(raw));
      return;
    }
    final s = c.student;
    final own = s?.cipher;
    Map<String, Object?>? m;
    if (own != null) {
      m = own.open(raw);
      if (m != null) {
        final n = m['n'];
        if (n is! int || n <= s!.lastSeq) return; // Replayed or reordered.
        s.lastSeq = n;
      }
    }
    if (m == null && c.token != null) {
      m = c.token!.open(raw);
      // The token key is only for asking to join.
      if (m != null && m['t'] != LiveMsg.join) m = null;
    }
    if (m == null) {
      c.plain({'t': LiveMsg.error, 'code': LiveError.badMessage});
      return;
    }
    _onMessage(c, m);
  }

  void _onHello(_Conn c, Map<String, Object?>? m) {
    if (m == null || m['t'] != LiveMsg.hello) {
      c.plain({'t': LiveMsg.error, 'code': LiveError.badMessage});
      return;
    }
    final sid = m['sid'];
    if (sid is String) {
      final s = room.bySid(sid);
      if (s == null) {
        c.plain({'t': LiveMsg.error, 'code': LiveError.badSecret});
        return;
      }
      c
        ..student = s
        ..studentKey = true
        ..ready = true;
      _bind(c, s);
      s.lastSeen = _clock();
      c
        ..send(_infoMsg())
        ..send(_stateMsg(s));
      onChange?.call();
      return;
    }
    // Typing the code: first the salt (plaintext, not secret), then a new
    // hello with the code's key id.
    if (m['want'] == LiveMsg.salt) {
      c.plain({'t': LiveMsg.salt, 's': room.codeSalt});
      return;
    }
    final kid = '${m['kid']}';
    final token = room.tokenForKeyId(kid);
    final code = token == null ? room.codeForKeyId(kid) : null;
    if ((token == null && code == null) || room.ended) {
      c.plain({
        't': LiveMsg.error,
        'code': room.ended ? LiveError.sessionClosed : LiveError.expiredToken,
      });
      return;
    }
    c
      ..token = code?.$2 ?? LiveCipher.fromToken(token!)
      ..tokenText = code?.$1 ?? token
      ..ready = true;
    c.send(_infoMsg());
  }

  void _onMessage(_Conn c, Map<String, Object?> m) {
    final now = _clock();
    void err(String code) => c.send({'t': LiveMsg.error, 'code': code});

    if (m['t'] == LiveMsg.join) {
      final n = m['listNumber'];
      final (s, e) = room.join(
        token: c.tokenText ?? '',
        // Checked when this connection said hello.
        tokenChecked: true,
        listNumber: n is int ? n : int.tryParse('$n') ?? -1,
        platform: m['platform'] == 'app' ? 'app' : 'web',
        now: now,
      );
      if (s == null) {
        err(e!);
        return;
      }
      c.student = s;
      _bind(c, s);
      c.send(_stateMsg(s));
      if (s.status == LiveStatus.active) c.studentKey = true;
      if (s.status == LiveStatus.locked) onEvent?.call(s, LiveEvent.hidden);
      onChange?.call();
      return;
    }

    final s = c.student;
    if (s == null || !c.studentKey) {
      err(LiveError.badMessage);
      return;
    }
    final id = s.roster.id;
    switch (m['t']) {
      case LiveMsg.answer:
        final q = m['q'];
        final o = m['o'];
        if (q is int &&
            (o == null || o is int) &&
            room.answer(id, q, o as int?)) {
          c.send({'t': LiveMsg.ack, 'q': q});
          onAnswers?.call(s);
          onChange?.call();
        }
      case LiveMsg.answers:
        final a = m['a'];
        if (a is List &&
            room.answerAll(id, [for (final x in a) x is int ? x : null])) {
          c.send({'t': LiveMsg.ack, 'q': -1});
          onAnswers?.call(s);
          onChange?.call();
        }
      case LiveMsg.heartbeat:
        final lock = m['lock'];
        if (lock is String && LiveLock.all.contains(lock) && s.lock != lock) {
          s.lock = lock;
          onChange?.call();
        }
        final q = m['q'];
        room.heartbeat(id, q is int ? q : s.current, now);
      case LiveMsg.event:
        final kind = '${m['kind']}';
        if (!LiveEvent.all.contains(kind)) return;
        final locked = room.event(id, kind, now);
        onEvent?.call(s, kind);
        if (locked) c.send(_stateMsg(s));
        onChange?.call();
      case LiveMsg.submit:
        room.submit(id, now);
        c.send({'t': LiveMsg.ended});
        onAnswers?.call(s);
        onEvent?.call(s, 'submitted');
        onChange?.call();
      default:
        err(LiveError.badMessage);
    }
  }

  void _bind(_Conn c, LiveStudent s) {
    final old = _byStudent[s.roster.id];
    if (old != null && !identical(old, c)) old.channel.sink.close();
    _byStudent[s.roster.id] = c;
  }

  Map<String, Object?> _infoMsg() => {'t': LiveMsg.info, ...info};

  Map<String, Object?> _stateMsg(LiveStudent s) => switch (s.status) {
    LiveStatus.waiting => {'t': LiveMsg.waiting, 'reason': 'join'},
    LiveStatus.locked => {'t': LiveMsg.waiting, 'reason': 'reentry'},
    LiveStatus.active => _approved(s),
    LiveStatus.done => {'t': LiveMsg.ended},
    LiveStatus.kicked => {'t': LiveMsg.kicked},
  };

  Map<String, Object?> _approved(LiveStudent s) => {
    't': LiveMsg.approved,
    'sid': s.sid,
    'key': s.cipher!.base64Key,
    'version': s.version.code,
    'name': s.roster.name,
    'listNumber': s.roster.listNumber,
    'exam': {
      'questions': [for (final q in questionsFor(s.version)) q.toJson()],
      'allowBack': room.allowBack && room.secondsPerQuestion == null,
      'secondsPerQuestion': room.secondsPerQuestion,
    },
    'endsAt': room.endsAt.millisecondsSinceEpoch,
    'now': _clock().millisecondsSinceEpoch,
    'answers': s.answers,
    'current': s.current,
    'lastSeq': s.lastSeq,
  };

  Map<String, Object?> _timeMsg() => {
    't': LiveMsg.time,
    'endsAt': room.endsAt.millisecondsSinceEpoch,
    'now': _clock().millisecondsSinceEpoch,
  };

  void _broadcast(Map<String, Object?> msg) {
    for (final c in _all) {
      if (c.ready) c.send(msg);
    }
  }

  /// Private IPv4 addresses of this device (for the QR), best first:
  /// Wi-Fi / Ethernet before virtual adapters (WSL, Hyper-V, VirtualBox,
  /// Docker…), and 192.168.x before 10.x before 172.16–31.x.
  static Future<List<String>> localAddresses() async {
    final found = <(int, String)>[];
    for (final i in await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    )) {
      final virtual = RegExp(
        r'vethernet|wsl|hyper-v|virtualbox|vmware|vbox|docker|loopback|'
        r'bluetooth|tailscale|zerotier|vpn|tun|tap',
        caseSensitive: false,
      ).hasMatch(i.name);
      for (final a in i.addresses) {
        final ip = a.address;
        final int rank;
        if (ip.startsWith('192.168.')) {
          rank = 0;
        } else if (ip.startsWith('10.')) {
          rank = 1;
        } else if (RegExp(r'^172\.(1[6-9]|2\d|3[01])\.').hasMatch(ip)) {
          rank = 2;
        } else {
          continue;
        }
        // 192.168.56.x is VirtualBox's default host-only network.
        final likelyVirtual = virtual || ip.startsWith('192.168.56.');
        found.add(((likelyVirtual ? 10 : 0) + rank, ip));
      }
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final f in found) f.$2];
  }
}

/// One WebSocket connection and the keys it uses.
class _Conn {
  _Conn(this.channel);

  final WebSocketChannel channel;

  /// Hello received.
  bool ready = false;
  LiveCipher? token;
  String? tokenText;
  LiveStudent? student;

  /// The client already has the student key (reconnected, or approved).
  bool studentKey = false;
  int _seq = 0;

  LiveCipher? get _cipher =>
      studentKey && student?.cipher != null ? student!.cipher : token;

  /// Sends [msg] encrypted with the key the client has.
  void send(Map<String, Object?> msg) {
    final k = _cipher;
    if (k == null) {
      plain(msg);
      return;
    }
    try {
      channel.sink.add(k.seal({...msg, 'n': ++_seq}));
    } on Object {
      // Closed.
    }
  }

  /// Only for errors before the keys are known.
  void plain(Map<String, Object?> msg) {
    try {
      channel.sink.add(LiveMsg.encode('${msg['t']}', {...msg}..remove('t')));
    } on Object {
      // Closed.
    }
  }
}
