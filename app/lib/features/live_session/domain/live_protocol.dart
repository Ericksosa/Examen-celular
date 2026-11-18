import 'dart:convert';

/// Messages of Modo Aula (docs/protocolo-modo-aula.md). Pure Dart: shared by
/// the teacher's server and the student web build.
abstract final class LiveMsg {
  // Student -> teacher.
  static const String hello = 'hello';
  static const String join = 'join';
  static const String answer = 'answer';
  static const String answers = 'answers';
  static const String heartbeat = 'hb';
  static const String event = 'event';
  static const String submit = 'submit';

  // Teacher -> student.
  static const String info = 'info';
  static const String waiting = 'waiting';
  static const String approved = 'approved';
  static const String ack = 'ack';
  static const String time = 'time';
  static const String ended = 'ended';
  static const String kicked = 'kicked';
  static const String error = 'error';

  /// Plaintext reply to `hello {want: salt}`: the session salt the typed
  /// code needs (LiveCipher.fromCode).
  static const String salt = 'salt';

  static String encode(String type, [Map<String, Object?> fields = const {}]) =>
      jsonEncode({'t': type, ...fields});

  /// Null when [raw] is not a JSON object with a string `t`.
  static Map<String, Object?>? decode(Object? raw) {
    if (raw is! String || raw.length > 64 * 1024) return null;
    try {
      final v = jsonDecode(raw);
      if (v is Map<String, Object?> && v['t'] is String) return v;
    } on FormatException {
      return null;
    }
    return null;
  }
}

abstract final class LiveError {
  static const String expiredToken = 'expired_token';
  static const String unknownStudent = 'unknown_student';
  static const String badSecret = 'bad_secret';
  static const String sessionClosed = 'session_closed';
  static const String badMessage = 'bad_message';

  /// The device is not on the classroom network (LiveNetwork.sameNetwork).
  static const String otherNetwork = 'other_network';

  /// The exam is "Solo app" and the student came from the browser.
  static const String appOnly = 'app_only';
}

/// Short code shown on the panel to type by hand with the address.
abstract final class LiveCode {
  static const int length = 6;
}

/// Native exam lock reported in each heartbeat (`lock` field), PLAN 2.7.
abstract final class LiveLock {
  /// Pinned / full screen with keys blocked, and no screenshots.
  static const String on = 'on';

  /// Only part of it (Android: no screenshots, but the app is not pinned).
  static const String partial = 'partial';

  /// No lock (browser, or the device refused).
  static const String none = 'none';

  static const Set<String> all = {on, partial, none};
}

/// Integrity events sent by the student.
abstract final class LiveEvent {
  static const String blur = 'blur';
  static const String hidden = 'hidden';
  static const String fullscreenExit = 'fullscreen_exit';
  static const String visible = 'visible';

  /// Native app sharing the screen with another app (Android split
  /// screen, freeform window, picture-in-picture). Locks like [hidden].
  static const String splitScreen = 'split_screen';

  static const Set<String> all = {
    blur,
    hidden,
    fullscreenExit,
    visible,
    splitScreen,
  };
}

/// One question as the student sees it: text and options in the order of
/// their version. No answer key.
class LiveQuestion {
  const LiveQuestion({required this.stem, required this.options});

  final String stem;
  final List<String> options;

  Map<String, Object?> toJson() => {'stem': stem, 'options': options};

  static LiveQuestion fromJson(Map<String, Object?> j) => LiveQuestion(
    stem: j['stem']! as String,
    options: (j['options']! as List).cast<String>(),
  );
}
