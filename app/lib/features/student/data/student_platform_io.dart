import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

// Native student mode: a small JSON file in the app's private folder keeps
// the answers, the student's key and the message counter across restarts.
// Reads come from memory; every write is saved right away.

final Map<String, String> _memory = {};
File? _file;
Future<void> _pending = Future.value();

Future<void> init() async {
  if (_file != null) return;
  try {
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}aula_student.json');
    if (await file.exists()) {
      final data = jsonDecode(await file.readAsString());
      if (data is Map) {
        data.forEach((k, v) => _memory['$k'] = '$v');
      }
    }
    _file = file;
  } on Object {
    // No folder (tests) or a broken file: memory only; the teacher still
    // has every acknowledged answer.
  }
}

String? read(String key) => _memory[key];

void write(String key, String value) {
  _memory[key] = value;
  final file = _file;
  if (file == null) return;
  final snapshot = jsonEncode(_memory);
  // One write at a time, in order; write-then-rename so a crash never
  // leaves half a file.
  _pending = _pending.then((_) async {
    try {
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(snapshot, flush: true);
      await tmp.rename(file.path);
    } on Object {
      // Full disk: memory still has it for this run.
    }
  });
}

AppLifecycleListener? _lifecycle;

/// MainActivity.kt (Android): split screen, freeform window, PiP.
const MethodChannel _window = MethodChannel('examen/window');

Future<bool> isSplitScreen() async {
  if (!Platform.isAndroid) return false;
  try {
    return await _window.invokeMethod<bool>('isSplit') ?? false;
  } on Object {
    return false;
  }
}

void listen(void Function(String kind) onEvent) {
  if (Platform.isAndroid) {
    _window.setMethodCallHandler((call) async {
      if (call.method == 'splitChanged') {
        onEvent(call.arguments == true ? 'split_screen' : 'visible');
      }
    });
  }
  _lifecycle?.dispose();
  _lifecycle = AppLifecycleListener(
    // Notification shade, app switcher, split screen gesture.
    onInactive: () => onEvent('blur'),
    // Another app on top or home screen.
    onHide: () => onEvent('hidden'),
    onResume: () => onEvent('visible'),
  );
}

void requestFullscreen() {
  // Hides the system bars on Android and iOS; no effect on desktop.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky).ignore();
}

// ---- Native exam lock (PLAN 2.7) ----
//
// Android (MainActivity.kt): FLAG_SECURE (no screenshots, blank in recents)
// and screen pinning (startLockTask; the system asks the student to accept).
// Windows (flutter_window.cpp): borderless full screen on top, keys that
// switch apps blocked (Win, Alt+Tab, Alt+Esc, Ctrl+Esc, Alt+F4) and the
// window excluded from screen capture. Ctrl+Alt+Del cannot be blocked.
// Other platforms: none yet (iOS/macOS need Apple's AAC, see PLAN 2.7).

const MethodChannel _lock = MethodChannel('examen/lock');

bool get _lockSupported => Platform.isAndroid || Platform.isWindows;

Future<String> lockExam() async {
  requestFullscreen();
  if (!_lockSupported) return 'none';
  try {
    return await _lock.invokeMethod<String>('lock') ?? 'none';
  } on Object {
    return 'none';
  }
}

Future<String> lockState() async {
  if (!_lockSupported) return 'none';
  try {
    return await _lock.invokeMethod<String>('state') ?? 'none';
  } on Object {
    return 'none';
  }
}

Future<void> unlockExam() async {
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge).ignore();
  if (!_lockSupported) return;
  try {
    await _lock.invokeMethod<void>('unlock');
  } on Object {
    // Nothing locked.
  }
}
