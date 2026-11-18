import 'dart:js_interop';

@JS('localStorage.getItem')
external JSString? _getItem(JSString key);

@JS('localStorage.setItem')
external void _setItem(JSString key, JSString value);

@JS('document.addEventListener')
external void _onDocument(JSString type, JSFunction listener);

@JS('window.addEventListener')
external void _onWindow(JSString type, JSFunction listener);

@JS('document.visibilityState')
external JSString get _visibility;

@JS('document.fullscreenElement')
external JSAny? get _fullscreenElement;

@JS('document.documentElement')
external _Element get _root;

extension type _Element(JSObject _) implements JSObject {
  external JSPromise<JSAny?>? requestFullscreen();
}

// localStorage is ready right away.
Future<void> init() async {}

String? read(String key) {
  try {
    return _getItem(key.toJS)?.toDart;
  } on Object {
    return null;
  }
}

void write(String key, String value) {
  try {
    _setItem(key.toJS, value.toJS);
  } on Object {
    // Private mode or full storage: the server still has the answers.
  }
}

void listen(void Function(String kind) onEvent) {
  _onDocument(
    'visibilitychange'.toJS,
    ((JSAny? _) {
      onEvent(_visibility.toDart == 'hidden' ? 'hidden' : 'visible');
    }).toJS,
  );
  _onWindow('blur'.toJS, ((JSAny? _) => onEvent('blur')).toJS);
  _onWindow('focus'.toJS, ((JSAny? _) => onEvent('visible')).toJS);
  _onDocument(
    'fullscreenchange'.toJS,
    ((JSAny? _) {
      if (_fullscreenElement == null) onEvent('fullscreen_exit');
    }).toJS,
  );
}

// The browser cannot tell; blur covers a second window.
Future<bool> isSplitScreen() async => false;

// A browser cannot be locked: full screen only (its exit is an event).
Future<String> lockExam() async {
  requestFullscreen();
  return 'none';
}

Future<String> lockState() async => 'none';
Future<void> unlockExam() async {}

void requestFullscreen() {
  try {
    _root.requestFullscreen();
  } on Object {
    // Not allowed (iOS Safari): the other events still work.
  }
}
