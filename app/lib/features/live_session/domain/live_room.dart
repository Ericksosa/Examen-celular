import 'dart:math' as math;

import '../../exams/domain/version_shuffler.dart';
import '../../print/domain/sheet_qr_payload.dart' show ExamVersion;
import 'live_crypto.dart';
import 'live_protocol.dart';

/// A student of the exam's group.
class RosterStudent {
  const RosterStudent({
    required this.id,
    required this.name,
    required this.listNumber,
  });

  final String id;
  final String name;
  final int listNumber;
}

enum LiveStatus { waiting, active, locked, done, kicked }

enum LiveLight { green, yellow, red }

/// Why a student is not green.
enum LiveIssue { none, leftMoment, noSignal, changedApp }

/// A student in the room.
class LiveStudent {
  LiveStudent({
    required this.roster,
    required this.version,
    required this.platform,
    required this.questionCount,
    required DateTime now,
  }) : answers = List<int?>.filled(questionCount, null),
       lastSeen = now,
       since = now;

  final RosterStudent roster;
  final ExamVersion version;
  final int questionCount;

  /// `web` or `app`.
  String platform;

  /// Native lock state from the last heartbeat ([LiveLock]); null until the
  /// first one (and always for older clients).
  String? lock;
  LiveStatus status = LiveStatus.waiting;

  /// Public id given on approval: names the student when reconnecting.
  String? sid;

  /// Student key given (encrypted) on approval; every later message uses
  /// it, so only this student can reconnect as themselves.
  LiveCipher? cipher;

  /// Highest message number received from the student (replay check).
  int lastSeq = 0;
  final List<int?> answers;
  int current = 0;
  DateTime lastSeen;

  /// Last integrity problem and when it happened (null = none).
  String? issueKind;
  DateTime? issueAt;

  /// When the current status started.
  DateTime since;

  /// Locked students asking to come back.
  bool get wantsReentry => status == LiveStatus.locked;

  int get answered => answers.where((a) => a != null).length;
}

/// State of a live exam, without network or database: the server feeds it
/// messages and the panel reads it. Rules in docs/protocolo-modo-aula.md.
class LiveRoom {
  LiveRoom({
    required List<RosterStudent> roster,
    required this.versionCount,
    required this.questionCount,
    required this.duration,
    required this.startedAt,
    this.allowBack = false,
    this.appOnly = false,
    this.secondsPerQuestion,
    math.Random? random,
  }) : _random = random ?? math.Random.secure(),
       roster = [...roster]
         ..sort((a, b) => a.listNumber.compareTo(b.listNumber)) {
    _token = _newToken();
    _previousToken = _token;
    _recent.add(_token);
    codeSalt = _newCode(16);
    _previousCode = _newCode(codeLength);
    _setCode(_previousCode);
  }

  /// Characters of the typed code (no 0/O, 1/I to avoid confusion).
  static const String _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const int codeLength = LiveCode.length;

  /// How many past QR tokens still open a connection (10 s each: about two
  /// minutes), so a reload or a slow scan does not say "código vencido".
  static const int recentTokens = 12;

  /// Heartbeat older than this turns yellow; [redAfter] turns red.
  static const Duration yellowAfter = Duration(seconds: 8);
  static const Duration redAfter = Duration(seconds: 60);

  final List<RosterStudent> roster;
  final int versionCount;
  final int questionCount;
  final bool allowBack;

  /// "Solo app": browsers cannot join. The platform is what the client says
  /// (docs/protocolo-modo-aula.md §7): it keeps honest browsers out; the
  /// real lock is the native one (PLAN 2.7).
  final bool appOnly;

  /// Time limit per question (null: only the total time). Implies no going
  /// back: the student's app moves on when it runs out.
  final int? secondsPerQuestion;
  final DateTime startedAt;
  Duration duration;
  final math.Random _random;

  bool ended = false;
  final Map<String, LiveStudent> students = {};

  late String _token;
  late String _previousToken;

  String get token => _token;
  DateTime get endsAt => startedAt.add(duration);

  /// New entry token; the previous one keeps working until the next turn.
  void rotateToken() {
    _previousToken = _token;
    _token = _newToken();
    _recent.add(_token);
    if (_recent.length > recentTokens) _recent.removeAt(0);
  }

  bool tokenValid(String t) => t == _token || t == _previousToken;

  /// QR tokens that still open a connection (newest last).
  final List<String> _recent = [];

  /// Short code shown on the panel to type by hand (rotates every minute;
  /// the previous one keeps working until the next turn).
  String get code => _code;
  late String _code;
  late String _previousCode;

  /// Random per session, sent in plaintext: makes the slow code derivation
  /// useless to precompute.
  late final String codeSalt;
  final Map<String, LiveCipher> _codeKeys = {};

  void rotateCode() {
    _previousCode = _code;
    _setCode(_newCode(codeLength));
  }

  void _setCode(String c) {
    _code = c;
    _codeKeys.removeWhere((k, _) => k != _previousCode && k != c);
    _codeKeys[c] = LiveCipher.fromCode(c, codeSalt);
  }

  bool codeValid(String c) {
    final n = LiveCipher.normalizeCode(c);
    return n == _code || n == _previousCode;
  }

  /// The code (current or previous) whose key id is [kid], with its key.
  (String, LiveCipher)? codeForKeyId(String kid) {
    for (final MapEntry(key: c, value: k) in _codeKeys.entries) {
      if ((c == _code || c == _previousCode) && k.keyIdOfKey == kid) {
        return (c, k);
      }
    }
    return null;
  }

  String _newCode(int length) => String.fromCharCodes([
    for (var i = 0; i < length; i++)
      _codeChars.codeUnitAt(_random.nextInt(_codeChars.length)),
  ]);

  /// Version of a student: alternated by position in the list, as on paper.
  ExamVersion versionOf(RosterStudent s) =>
      VersionShuffler.versionFor(roster.indexOf(s), versionCount);

  /// Join request. Returns the student (waiting, or as they were if they
  /// had joined before) or an error code from [LiveError].
  (LiveStudent?, String?) join({
    required String token,
    required int listNumber,
    required String platform,
    required DateTime now,
    bool tokenChecked = false,
  }) {
    if (ended) return (null, LiveError.sessionClosed);
    // The server checks the token or code when the connection opens
    // ([tokenChecked]): taking time to type the name never expires it.
    if (!tokenChecked && !tokenValid(token) && !codeValid(token)) {
      return (null, LiveError.expiredToken);
    }
    final r = roster.where((s) => s.listNumber == listNumber).firstOrNull;
    if (r == null) return (null, LiveError.unknownStudent);
    if (appOnly && platform != 'app') return (null, LiveError.appOnly);
    final existing = students[r.id];
    if (existing != null) {
      if (existing.status == LiveStatus.kicked) {
        return (null, LiveError.sessionClosed);
      }
      // Joining again from scratch counts as coming back: needs permission.
      if (existing.status == LiveStatus.active) {
        _lock(existing, LiveEvent.hidden, now);
      }
      existing.platform = platform;
      return (existing, null);
    }
    final s = LiveStudent(
      roster: r,
      version: versionOf(r),
      platform: platform,
      questionCount: questionCount,
      now: now,
    );
    students[r.id] = s;
    return (s, null);
  }

  /// Teacher approves an entry or a re-entry.
  LiveStudent? approve(String studentId, DateTime now) {
    final s = students[studentId];
    if (s == null ||
        (s.status != LiveStatus.waiting && s.status != LiveStatus.locked)) {
      return null;
    }
    s.sid ??= _newSecret();
    s.cipher ??= LiveCipher.random(_random);
    s.status = LiveStatus.active;
    s.issueKind = null;
    s.issueAt = null;
    s.lastSeen = now;
    s.since = now;
    return s;
  }

  /// Teacher rejects an entry (it can be asked again) or expels.
  void reject(String studentId, {bool kick = false}) {
    final s = students[studentId];
    if (s == null) return;
    if (kick) {
      s.status = LiveStatus.kicked;
    } else if (s.status == LiveStatus.waiting) {
      students.remove(studentId);
    }
  }

  LiveStudent? bySid(String sid) {
    for (final s in students.values) {
      if (s.sid != null && s.sid == sid) return s;
    }
    return null;
  }

  /// A recent QR token (about two minutes) whose [LiveCipher.keyId] is
  /// [kid].
  String? tokenForKeyId(String kid) {
    for (final t in _recent.reversed) {
      if (LiveCipher.keyId(t) == kid) return t;
    }
    return null;
  }

  /// Saves an answer; false if the student cannot answer now.
  bool answer(String studentId, int q, int? option) {
    final s = students[studentId];
    if (s == null || s.status != LiveStatus.active || ended) return false;
    if (q < 0 || q >= questionCount) return false;
    if (option != null && (option < 0 || option > 9)) return false;
    s.answers[q] = option;
    return true;
  }

  /// Replaces all answers (after a reconnection).
  bool answerAll(String studentId, List<int?> all) {
    final s = students[studentId];
    if (s == null || s.status != LiveStatus.active || ended) return false;
    for (var q = 0; q < questionCount && q < all.length; q++) {
      final o = all[q];
      if (o == null || (o >= 0 && o <= 9)) s.answers[q] = o;
    }
    return true;
  }

  void heartbeat(String studentId, int current, DateTime now) {
    final s = students[studentId];
    if (s == null) return;
    s.lastSeen = now;
    if (current >= 0 && current < questionCount) s.current = current;
    if (s.status == LiveStatus.active && s.issueKind == 'no_signal') {
      s.issueKind = null;
      s.issueAt = null;
    }
  }

  /// Integrity event; returns true when it locked the student.
  bool event(String studentId, String kind, DateTime now) {
    final s = students[studentId];
    if (s == null || s.status != LiveStatus.active) return false;
    s.lastSeen = now;
    switch (kind) {
      case LiveEvent.hidden || LiveEvent.splitScreen:
        _lock(s, kind, now);
        return true;
      case LiveEvent.blur || LiveEvent.fullscreenExit:
        s.issueKind = kind;
        s.issueAt = now;
      case LiveEvent.visible:
        s.issueKind = null;
        s.issueAt = null;
    }
    return false;
  }

  void _lock(LiveStudent s, String kind, DateTime now) {
    s.status = LiveStatus.locked;
    s.issueKind = kind;
    s.issueAt = now;
    s.since = now;
  }

  void submit(String studentId, DateTime now) {
    final s = students[studentId];
    if (s == null || s.status != LiveStatus.active) return;
    s.status = LiveStatus.done;
    s.since = now;
  }

  void extend(Duration d) => duration += d;

  /// Semaphore of a student now, with the reason and since when.
  (LiveLight, LiveIssue, Duration) light(LiveStudent s, DateTime now) {
    if (s.status == LiveStatus.done) {
      return (LiveLight.green, LiveIssue.none, Duration.zero);
    }
    if (s.status == LiveStatus.locked) {
      return (
        LiveLight.red,
        LiveIssue.changedApp,
        now.difference(s.issueAt ?? s.since),
      );
    }
    final silent = now.difference(s.lastSeen);
    if (silent >= redAfter) {
      return (LiveLight.red, LiveIssue.noSignal, silent);
    }
    if (s.issueKind == LiveEvent.blur ||
        s.issueKind == LiveEvent.fullscreenExit) {
      return (
        LiveLight.yellow,
        LiveIssue.leftMoment,
        now.difference(s.issueAt!),
      );
    }
    if (silent >= yellowAfter) {
      return (LiveLight.yellow, LiveIssue.noSignal, silent);
    }
    return (LiveLight.green, LiveIssue.none, Duration.zero);
  }

  /// Students in the grid (approved at some point), by list number.
  List<LiveStudent> get inRoom => [
    for (final r in roster)
      if (students[r.id] case final s?)
        if (s.status != LiveStatus.waiting && s.status != LiveStatus.kicked) s,
  ];

  /// Waiting for approval: new entries and locked students.
  List<LiveStudent> get pending => [
    for (final s in students.values)
      if (s.status == LiveStatus.waiting || s.status == LiveStatus.locked) s,
  ];

  String _newToken() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return String.fromCharCodes([
      // 20 characters ≈ 100 bits: the session key comes from it.
      for (var i = 0; i < 20; i++)
        chars.codeUnitAt(_random.nextInt(chars.length)),
    ]);
  }

  String _newSecret() => [
    for (var i = 0; i < 16; i++)
      _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
