import 'student_platform_stub.dart'
    if (dart.library.js_interop) 'student_platform_web.dart'
    if (dart.library.io) 'student_platform_io.dart'
    as impl;

/// What the student client needs from the platform: local storage that
/// survives a reload (or an app restart), and the events of the semaphore.
abstract final class StudentPlatform {
  /// Loads the saved storage (native app). Call once before [read].
  static Future<void> init() => impl.init();

  static String? read(String key) => impl.read(key);
  static void write(String key, String value) => impl.write(key, value);

  /// Calls [onEvent] with `blur`, `hidden`, `visible`, `fullscreen_exit` or
  /// `split_screen` (native Android).
  static void listen(void Function(String kind) onEvent) =>
      impl.listen(onEvent);

  /// The app shares the screen with another one right now (Android).
  static Future<bool> isSplitScreen() => impl.isSplitScreen();

  static void requestFullscreen() => impl.requestFullscreen();

  /// Native exam lock (PLAN 2.7): returns a LiveLock value
  /// (`on`, `partial`, `none`). The browser only goes full screen.
  static Future<String> lockExam() => impl.lockExam();

  /// Current lock state (the student may have unpinned the app).
  static Future<String> lockState() => impl.lockState();

  static Future<void> unlockExam() => impl.unlockExam();

  /// Address of the page (web) to reach the teacher's server.
  static Uri get pageUri => Uri.base;
}
