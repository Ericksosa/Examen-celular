import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../live_session/domain/live_crypto.dart';
import '../../live_session/domain/live_protocol.dart';
import 'student_platform.dart';

enum StudentPhase { connecting, join, waiting, reentry, exam, done, kicked }

/// The student's side of Modo Aula (docs/protocolo-modo-aula.md): connects
/// to the teacher, keeps every answer in local storage before sending it,
/// reconnects and resends after a network cut.
class StudentClient extends ChangeNotifier {
  StudentClient({
    required this.serverUri,
    required this.token,
    this.platform = 'web',
  });

  /// Reads the server address and token from the page URL
  /// (`http://<ip>:<port>/s#<token>`). The token goes after "#": browsers
  /// never send that part, so it does not travel on the network.
  ///
  /// The native app passes the scanned QR (or the typed address) as [page]
  /// and `platform: 'app'`.
  factory StudentClient.fromPage(Uri page, {String platform = 'web'}) {
    final segments = page.pathSegments;
    final i = segments.indexOf('s');
    final fromPath = i >= 0 && i + 1 < segments.length ? segments[i + 1] : '';
    return StudentClient(
      // No query or fragment: browsers reject a WebSocket URL with "#".
      serverUri: Uri(
        scheme: page.scheme == 'https' ? 'wss' : 'ws',
        host: page.host,
        port: page.hasPort ? page.port : null,
        path: '/ws',
      ),
      token: _rememberToken(
        page.fragment.isNotEmpty ? page.fragment : fromPath,
      ),
      platform: platform,
    );
  }

  /// What the student typed or scanned, as a page address: `192.168.1.20:8080`
  /// or the full `http://…/s#token`. Null when it is not an address.
  static Uri? parseAddress(String text) {
    var t = text.trim();
    if (t.isEmpty) return null;
    if (!t.contains('://')) t = 'http://$t';
    final uri = Uri.tryParse(t);
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }
    return uri;
  }

  /// Key of the last address used, to offer it again after a restart.
  static const String lastAddressKey = 'aula.lastAddress';

  /// Flutter web rewrites the address and drops "#token": keep it for a
  /// reload before the teacher approves.
  static String _rememberToken(String fromUrl) {
    if (fromUrl.isNotEmpty) {
      StudentPlatform.write('aula.token', fromUrl);
      return fromUrl;
    }
    return StudentPlatform.read('aula.token') ?? '';
  }

  final Uri serverUri;

  /// QR token, or the typed code once the student enters it.
  String token;

  /// No usable QR token (typed address, or it expired before connecting):
  /// the join screen asks for the code shown on the teacher's panel.
  bool needsCode = false;
  bool _usingCode = false;

  /// Session salt for the typed code (plaintext from the teacher).
  String? _salt;

  /// The teacher sent the salt: the code can be checked.
  bool get canUseCode => _salt != null;
  final String platform;

  StudentPhase phase = StudentPhase.connecting;
  bool connected = false;

  /// Last error code from the teacher (see [LiveError]).
  String? error;
  Map<String, Object?> info = const {};
  String name = '';
  int listNumber = 0;
  List<LiveQuestion> questions = const [];
  List<int?> answers = const [];
  int current = 0;
  bool allowBack = false;

  /// Native lock state ([LiveLock]); `none` in the browser.
  String lockState = LiveLock.none;

  /// Time limit per question, set by the teacher (null: total time only).
  int? secondsPerQuestion;
  DateTime? _questionEndsAt;

  /// The latest answer is in local storage.
  bool saved = false;
  DateTime? _endsAt;

  WebSocketChannel? _channel;
  StreamSubscription<Object?>? _sub;
  Timer? _heartbeat;
  Timer? _retry;
  Timer? _clock;
  bool _disposed = false;

  String get _store => 'aula.${serverUri.host}:${serverUri.port}';
  String? _read(String k) {
    final v = StudentPlatform.read('$_store.$k');
    return v == null || v.isEmpty ? null : v;
  }

  void _write(String k, String v) => StudentPlatform.write('$_store.$k', v);

  /// This student's id and key, after the teacher approved them.
  String? get _sid => _read('sid');
  LiveCipher? _own;
  LiveCipher? _tokenKey;

  /// Numbers of the messages: ours grow forever (the teacher drops repeats),
  /// the teacher's grow per connection.
  int get _seq => int.tryParse(_read('seq') ?? '') ?? 0;
  int _lastIn = 0;

  String _answersKey(String sid) => 'answers.$sid';

  Duration get remaining {
    final end = _endsAt;
    if (end == null) return Duration.zero;
    final d = end.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  /// Time left on the current question (null without a per-question limit).
  /// A reconnection restarts it; the teacher sees the reconnection.
  Duration? get questionRemaining {
    final end = _questionEndsAt;
    if (secondsPerQuestion == null || end == null) return null;
    final d = end.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  /// What the exam clock shows: the question's time when it is shorter.
  Duration get clockRemaining {
    final q = questionRemaining;
    final total = remaining;
    return q != null && q < total ? q : total;
  }

  void _startQuestionClock() {
    final s = secondsPerQuestion;
    _questionEndsAt = s == null
        ? null
        : DateTime.now().add(Duration(seconds: s));
  }

  /// The question's time ran out: next one, or hand in after the last.
  void _onQuestionTimeout() {
    if (phase != StudentPhase.exam || questionRemaining != Duration.zero) {
      return;
    }
    if (current < questions.length - 1) {
      next();
    } else {
      submit();
    }
  }

  int get answeredCount => answers.where((a) => a != null).length;

  void start() {
    StudentPlatform.listen(_onPageEvent);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (phase == StudentPhase.exam) {
        _onQuestionTimeout();
        notifyListeners();
      }
    });
    _connect();
  }

  void _connect() {
    if (_disposed) return;
    try {
      final ch = WebSocketChannel.connect(serverUri);
      _channel = ch;
      _lastIn = 0;
      final sid = _sid;
      final key = _read('key');
      if (sid != null && key != null) {
        _own = LiveCipher.fromBase64(key);
        ch.sink.add(LiveMsg.encode(LiveMsg.hello, {'sid': sid}));
      } else if (_usingCode && _tokenKey != null) {
        // Reconnected after typing the code.
        ch.sink.add(
          LiveMsg.encode(LiveMsg.hello, {'kid': _tokenKey!.keyIdOfKey}),
        );
      } else if (token.isNotEmpty && !needsCode) {
        _tokenKey = LiveCipher.fromToken(token);
        ch.sink.add(
          LiveMsg.encode(LiveMsg.hello, {'kid': LiveCipher.keyId(token)}),
        );
      } else {
        _askForCode(ch);
      }
      _sub = ch.stream.listen(
        _onMessage,
        onDone: _onClosed,
        onError: (_) => _onClosed(),
        cancelOnError: true,
      );
    } on Object {
      _onClosed();
    }
  }

  void _onClosed() {
    connected = false;
    _heartbeat?.cancel();
    _sub?.cancel();
    _channel = null;
    if (phase == StudentPhase.done || phase == StudentPhase.kicked) {
      notifyListeners();
      return;
    }
    _notify();
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 2), _connect);
  }

  void _send(String type, [Map<String, Object?> fields = const {}]) {
    final k = _own ?? _tokenKey;
    if (k == null) return;
    final n = _seq + 1;
    _write('seq', '$n');
    try {
      _channel?.sink.add(k.seal({'t': type, ...fields, 'n': n}));
    } on Object {
      // Closed: the reconnection resends everything.
    }
  }

  void _onMessage(Object? raw) {
    // Plaintext only for errors before the keys are agreed.
    final plain = LiveMsg.decode(raw);
    final m = plain != null
        ? (plain['t'] == LiveMsg.error || plain['t'] == LiveMsg.salt
              ? plain
              : null)
        : (_own?.open(raw) ?? _tokenKey?.open(raw));
    if (m == null) return;
    if (plain == null) {
      final n = m['n'];
      if (n is! int || n <= _lastIn) return; // Repeated or out of order.
      _lastIn = n;
    }
    switch (m['t']) {
      case LiveMsg.info:
        connected = true;
        info = m;
        if (_own != null) {
          // Reconnected: the teacher sends our state next.
        } else if (phase == StudentPhase.connecting) {
          phase = StudentPhase.join;
        } else if (phase == StudentPhase.waiting && listNumber > 0) {
          _sendJoin();
        }
      case LiveMsg.waiting:
        phase = m['reason'] == 'reentry'
            ? StudentPhase.reentry
            : StudentPhase.waiting;
        error = null;
      case LiveMsg.approved:
        _onApproved(m);
      case LiveMsg.time:
        _setClock(m);
      case LiveMsg.ended:
        phase = StudentPhase.done;
        _release();
      case LiveMsg.kicked:
        phase = StudentPhase.kicked;
        _release();
      case LiveMsg.salt:
        _salt = '${m['s']}';
        connected = true;
      case LiveMsg.error:
        error = '${m['code']}';
        if (error == LiveError.expiredToken &&
            phase != StudentPhase.exam &&
            !_usingCode) {
          // The QR token is too old: ask for the code instead of a dead end.
          StudentPlatform.write('aula.token', '');
          final ch = _channel;
          if (ch != null) _askForCode(ch);
          phase = StudentPhase.join;
        } else if (error == LiveError.expiredToken && _usingCode) {
          // Wrong or old code: type it again.
          _usingCode = false;
          _tokenKey = null;
          error = codeRejected;
          phase = StudentPhase.join;
        } else if (error == LiveError.badSecret) {
          _write('sid', '');
          _write('key', '');
          _own = null;
          phase = StudentPhase.join;
        } else if (phase != StudentPhase.exam) {
          phase = StudentPhase.join;
        }
    }
    _notify();
  }

  void _onApproved(Map<String, Object?> m) {
    final sid = '${m['sid']}';
    _write('sid', sid);
    _write('key', '${m['key']}');
    _own = LiveCipher.fromBase64('${m['key']}');
    final last = m['lastSeq'];
    if (last is int && last > _seq) _write('seq', '$last');
    name = '${m['name'] ?? name}';
    final n = m['listNumber'];
    if (n is int) listNumber = n;
    final exam = m['exam']! as Map<String, Object?>;
    questions = [
      for (final q in exam['questions']! as List)
        LiveQuestion.fromJson(q as Map<String, Object?>),
    ];
    allowBack = exam['allowBack'] == true;
    final spq = exam['secondsPerQuestion'];
    secondsPerQuestion = spq is int && spq > 0 ? spq : null;
    if (secondsPerQuestion != null) allowBack = false;
    _setClock(m);

    // Merge: what this phone kept wins over what the teacher has.
    final fromServer = [
      for (final a in (m['answers'] as List?) ?? const []) a is int ? a : null,
    ];
    final local = _loadLocal(sid);
    answers = [
      for (var i = 0; i < questions.length; i++)
        (i < local.length ? local[i] : null) ??
            (i < fromServer.length ? fromServer[i] : null),
    ];
    if (!listEquals(answers, fromServer)) {
      _send(LiveMsg.answers, {'a': answers});
    }
    final cur = m['current'];
    if (phase != StudentPhase.exam && cur is int) {
      current = cur.clamp(0, questions.isEmpty ? 0 : questions.length - 1);
    }
    if (phase != StudentPhase.exam || _questionEndsAt == null) {
      _startQuestionClock();
    }
    phase = StudentPhase.exam;
    error = null;
    StudentPlatform.lockExam().then((state) {
      lockState = state;
      _notify();
    });
    // Approved while still sharing the screen: lock again right away.
    StudentPlatform.isSplitScreen().then((split) {
      if (split) _onPageEvent(LiveEvent.splitScreen);
    });
    _heartbeat?.cancel();
    _heartbeat = Timer.periodic(const Duration(seconds: 3), (_) => _beat());
  }

  /// Heartbeat with the current question and the native lock state, so the
  /// panel shows "App sin bloqueo" when the student unpins the app.
  Future<void> _beat() async {
    if (platform == 'app') lockState = await StudentPlatform.lockState();
    if (phase != StudentPhase.exam) return;
    _send(LiveMsg.heartbeat, {'q': current, 'lock': lockState});
  }

  /// The exam is over for this student: give the device back.
  void _release() {
    _heartbeat?.cancel();
    StudentPlatform.unlockExam();
  }

  void _setClock(Map<String, Object?> m) {
    final end = m['endsAt'];
    final now = m['now'];
    if (end is int && now is int) {
      _endsAt = DateTime.now().add(Duration(milliseconds: end - now));
    }
  }

  List<int?> _loadLocal(String sid) {
    final raw = _read(_answersKey(sid));
    if (raw == null || raw.isEmpty) return const [];
    try {
      return [for (final a in jsonDecode(raw) as List) a is int ? a : null];
    } on Object {
      return const [];
    }
  }

  void _onPageEvent(String kind) {
    if (phase != StudentPhase.exam) return;
    _send(LiveMsg.event, {'kind': kind});
  }

  // ---- Actions ----

  /// Error code (local) for a typed code the teacher did not accept.
  static const String codeRejected = 'code_rejected';

  void _askForCode(WebSocketChannel ch) {
    needsCode = true;
    if (phase == StudentPhase.connecting) phase = StudentPhase.join;
    try {
      ch.sink.add(LiveMsg.encode(LiveMsg.hello, {'want': LiveMsg.salt}));
    } on Object {
      // Closed: the reconnection asks again.
    }
  }

  /// [code]: the one typed from the panel, when [needsCode].
  Future<void> join({
    required String name,
    required int listNumber,
    String? code,
  }) async {
    this.name = name.trim();
    this.listNumber = listNumber;
    error = null;
    phase = StudentPhase.waiting;
    _notify();
    final salt = _salt;
    if (needsCode && code != null && salt != null) {
      // Let the waiting screen paint: the derivation takes a moment.
      await Future<void>.delayed(const Duration(milliseconds: 30));
      final key = LiveCipher.fromCode(code, salt);
      token = LiveCipher.normalizeCode(code);
      _tokenKey = key;
      _usingCode = true;
      // The join goes out when the teacher answers with "info".
      try {
        _channel?.sink.add(
          LiveMsg.encode(LiveMsg.hello, {'kid': key.keyIdOfKey}),
        );
      } on Object {
        // Closed: the reconnection says hello with this code.
      }
      return;
    }
    _sendJoin();
  }

  void _sendJoin() => _send(LiveMsg.join, {
    'token': token,
    'name': name,
    'listNumber': listNumber,
    'platform': platform,
  });

  void choose(int option) {
    if (phase != StudentPhase.exam) return;
    answers = [...answers]..[current] = option;
    final sid = _sid;
    if (sid != null) _write(_answersKey(sid), jsonEncode(answers));
    saved = true;
    _send(LiveMsg.answer, {'q': current, 'o': option});
    _notify();
  }

  void next() {
    if (current < questions.length - 1) {
      current++;
      saved = false;
      _startQuestionClock();
      _send(LiveMsg.heartbeat, {'q': current});
      _notify();
    }
  }

  void previous() {
    if (allowBack && current > 0) {
      current--;
      saved = false;
      _notify();
    }
  }

  void submit() {
    _send(LiveMsg.submit);
    phase = StudentPhase.done;
    _release();
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (phase == StudentPhase.exam) StudentPlatform.unlockExam();
    _heartbeat?.cancel();
    _retry?.cancel();
    _clock?.cancel();
    _sub?.cancel();
    _channel?.sink.close();
    super.dispose();
  }
}
