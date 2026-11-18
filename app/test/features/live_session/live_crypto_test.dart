import 'dart:convert';

import 'package:examen_app/features/live_session/domain/live_crypto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the same token gives the same key; another token does not', () {
    final a = LiveCipher.fromToken('ABCDEFGHJKLMNPQRSTUV');
    final b = LiveCipher.fromToken('ABCDEFGHJKLMNPQRSTUV');
    final c = LiveCipher.fromToken('ABCDEFGHJKLMNPQRSTUW');
    expect(a.base64Key, b.base64Key);
    expect(a.base64Key, isNot(c.base64Key));
    expect(LiveCipher.keyId('X'), LiveCipher.keyId('X'));
    expect(LiveCipher.keyId('X'), isNot(contains('X')));
  });

  test('seal and open; the frame does not show the content', () {
    final k = LiveCipher.random();
    final frame = k.seal({'t': 'answer', 'q': 3, 'o': 1});
    expect(frame, isNot(contains('answer')));
    expect(k.open(frame), {'t': 'answer', 'q': 3, 'o': 1});
    // Random nonce: the same message never looks the same twice.
    expect(k.seal({'t': 'x'}), isNot(k.seal({'t': 'x'})));
  });

  test('wrong key, changed byte or plaintext are rejected', () {
    final k = LiveCipher.random();
    final frame = k.seal({'t': 'answer', 'q': 0, 'o': 2});
    expect(LiveCipher.random().open(frame), isNull);

    final bytes = base64Decode(
      (jsonDecode(frame) as Map<String, Object?>)['e']! as String,
    );
    bytes[20] ^= 1;
    expect(k.open(jsonEncode({'e': base64Encode(bytes)})), isNull);
    expect(k.open('{"t":"answer"}'), isNull);
    expect(k.open('not json'), isNull);
  });
}
