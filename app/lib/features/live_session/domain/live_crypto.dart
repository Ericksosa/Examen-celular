import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/block/aes.dart';
import 'package:pointycastle/block/modes/gcm.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/hkdf.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';

/// Encryption of Modo Aula (docs/protocolo-modo-aula.md §6): AES-256-GCM.
/// Pure Dart (pointycastle), so it works in the browser over plain `http://`
/// on a local IP, where WebCrypto is not available.
///
/// Every frame is `{"e": base64(nonce ‖ ciphertext ‖ tag)}`. A wrong key or
/// a changed byte fails the tag check and the frame is dropped.
class LiveCipher {
  LiveCipher(this.key) : assert(key.length == 32);

  /// Key of the entry token: HKDF-SHA256(token).
  factory LiveCipher.fromToken(String token) =>
      LiveCipher(_hkdf(utf8.encode(token), 'token'));

  /// Key of the short code typed by hand (docs/protocolo-modo-aula.md §2):
  /// PBKDF2-HMAC-SHA256 with the session's [salt]. The code is short (about
  /// 30 bits), so the derivation is deliberately slow: guessing it from a
  /// captured frame costs hours on a laptop (tens of minutes on a strong
  /// GPU). Known limit, documented in the protocol §6.
  factory LiveCipher.fromCode(String code, String salt) {
    final kdf = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(
        Pbkdf2Parameters(
          Uint8List.fromList(utf8.encode('examen-aula-code|$salt')),
          codeIterations,
          32,
        ),
      );
    return LiveCipher(
      kdf.process(Uint8List.fromList(utf8.encode(normalizeCode(code)))),
    );
  }

  static const int codeIterations = 20000;

  /// Upper case, without spaces or dashes ("k7m q2x" -> "K7MQ2X").
  static String normalizeCode(String code) =>
      code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  /// Public id of this key (used for codes): derived from the key, so it
  /// says nothing about the code without the slow derivation.
  String get keyIdOfKey {
    final d = SHA256Digest().process(
      Uint8List.fromList([...utf8.encode('examen-aula-kid-key|'), ...key]),
    );
    return base64Url.encode(d.sublist(0, 12));
  }

  /// New random key for one student (sent inside the encrypted approval).
  factory LiveCipher.random([math.Random? random]) {
    final r = random ?? math.Random.secure();
    return LiveCipher(
      Uint8List.fromList([for (var i = 0; i < 32; i++) r.nextInt(256)]),
    );
  }

  factory LiveCipher.fromBase64(String key) => LiveCipher(base64Decode(key));

  final Uint8List key;

  String get base64Key => base64Encode(key);

  static final math.Random _nonces = math.Random.secure();

  /// Public id of a token: lets the server pick the right key without the
  /// token travelling on the network.
  static String keyId(String token) {
    final d = SHA256Digest().process(
      Uint8List.fromList(utf8.encode('examen-aula-kid|$token')),
    );
    return base64Url.encode(d.sublist(0, 12));
  }

  /// Encrypts [message] (a protocol message) into a frame.
  String seal(Map<String, Object?> message) {
    final nonce = Uint8List.fromList([
      for (var i = 0; i < 12; i++) _nonces.nextInt(256),
    ]);
    final gcm = GCMBlockCipher(AESEngine())
      ..init(true, AEADParameters(KeyParameter(key), 128, nonce, _aad));
    final out = gcm.process(
      Uint8List.fromList(utf8.encode(jsonEncode(message))),
    );
    return jsonEncode({
      'e': base64Encode([...nonce, ...out]),
    });
  }

  /// Decrypts a frame; null when it is not a frame or fails the check.
  Map<String, Object?>? open(Object? raw) {
    if (raw is! String || raw.length > 256 * 1024) return null;
    try {
      final frame = jsonDecode(raw);
      if (frame is! Map || frame['e'] is! String) return null;
      final bytes = base64Decode(frame['e'] as String);
      if (bytes.length < 12 + 16) return null;
      final gcm = GCMBlockCipher(AESEngine())
        ..init(
          false,
          AEADParameters(KeyParameter(key), 128, bytes.sublist(0, 12), _aad),
        );
      final plain = gcm.process(bytes.sublist(12));
      final v = jsonDecode(utf8.decode(plain));
      return v is Map<String, Object?> && v['t'] is String ? v : null;
    } on Object {
      return null;
    }
  }

  static final Uint8List _aad = Uint8List.fromList(
    utf8.encode('examen-aula-v1'),
  );

  static Uint8List _hkdf(List<int> secret, String info) {
    final h = HKDFKeyDerivator(SHA256Digest())
      ..init(
        HkdfParameters(
          Uint8List.fromList(secret),
          32,
          Uint8List.fromList(utf8.encode('examen-aula-v1')),
          Uint8List.fromList(utf8.encode(info)),
        ),
      );
    final out = Uint8List(32);
    h.deriveKey(null, 0, out, 0);
    return out;
  }
}
