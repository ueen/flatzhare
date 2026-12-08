import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Sealing for the flat info transfer (docs/PROTOCOL-vault.md, "Sealing").
///
/// Every message between devices is sealed to the recipient's X25519 key
/// *and* the flat key K, so the server (which never has K) can neither read
/// nor forge one.

/// A device key `(d, D)`: X25519, raw 32-byte halves.
class DeviceKey {
  const DeviceKey({required this.privateKey, required this.publicKey});

  factory DeviceKey.fromJson(Map<String, Object?> json) => DeviceKey(
    privateKey: b64uDecode(json['d']! as String),
    publicKey: b64uDecode(json['D']! as String),
  );

  final List<int> privateKey;
  final List<int> publicKey;

  /// D as the API and the flat info spell it.
  String get pubkey => b64u(publicKey);

  Map<String, Object?> toJson() => {
    'd': b64u(privateKey),
    'D': b64u(publicKey),
  };

  static Future<DeviceKey> generate() async {
    final pair = await X25519().newKeyPair();
    return _from(pair);
  }

  /// For test vectors: [privateKey] as given.
  static Future<DeviceKey> fromPrivate(List<int> privateKey) async =>
      _from(await X25519().newKeyPairFromSeed(privateKey));

  static Future<DeviceKey> _from(SimpleKeyPair pair) async => DeviceKey(
    privateKey: await pair.extractPrivateKeyBytes(),
    publicKey: (await pair.extractPublicKey()).bytes,
  );
}

/// What a sealed message carries: the sender key E and `nonce ‖ ciphertext ‖ tag`.
class Sealed {
  const Sealed({required this.ephemeral, required this.box});

  final List<int> ephemeral;
  final List<int> box;
}

/// The `purpose ‖ ids` part of the HKDF info.
abstract final class SealFor {
  /// A requester's typed address, sealed to a flatmate's device.
  static List<int> address({
    required String flatId,
    required String requesterId,
    required String holderDeviceId,
  }) => utf8.encode('flatzhare/v1/address$flatId$requesterId$holderDeviceId');

  /// The flat info, sealed to [deviceId].
  static List<int> info({required String flatId, required String deviceId}) =>
      utf8.encode('flatzhare/v1/info$flatId$deviceId');
}

final _aes = AesGcm.with256bits();
final _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

/// `seal(P, purpose, ids, plaintext)`. [sender] and [nonce] are only given
/// by test vectors; normally both are fresh and random.
Future<Sealed> seal({
  required List<int> flatKey,
  required List<int> to,
  required List<int> info,
  required List<int> plaintext,
  DeviceKey? sender,
  List<int>? nonce,
}) async {
  final e = sender ?? await DeviceKey.generate();
  final key = await _key(flatKey, e.privateKey, to, info);
  final box = await _aes.encrypt(
    plaintext,
    secretKey: key,
    nonce: nonce ?? _aes.newNonce(),
    aad: [...e.publicKey, ...to],
  );
  return Sealed(
    ephemeral: e.publicKey,
    box: [...box.nonce, ...box.cipherText, ...box.mac.bytes],
  );
}

/// Opens a box sealed to [me]. Null if it doesn't open: wrong K, wrong
/// recipient or purpose, or tampered with.
Future<List<int>?> open({
  required List<int> flatKey,
  required DeviceKey me,
  required List<int> ephemeral,
  required List<int> box,
  required List<int> info,
}) async {
  if (ephemeral.length != 32 || box.length < 12 + 16 + 1) return null;
  try {
    final key = await _key(flatKey, me.privateKey, ephemeral, info);
    return await _aes.decrypt(
      SecretBox(
        box.sublist(12, box.length - 16),
        nonce: box.sublist(0, 12),
        mac: Mac(box.sublist(box.length - 16)),
      ),
      secretKey: key,
      aad: [...ephemeral, ...me.publicKey],
    );
  } on Object {
    return null;
  }
}

/// `HKDF(ikm = X25519(mine, theirs), salt = K, info)`.
Future<SecretKey> _key(
  List<int> flatKey,
  List<int> mine,
  List<int> theirs,
  List<int> info,
) async {
  final x = X25519();
  final shared = await x.sharedSecretKey(
    keyPair: await x.newKeyPairFromSeed(mine),
    remotePublicKey: SimplePublicKey(theirs, type: KeyPairType.x25519),
  );
  return _hkdf.deriveKey(secretKey: shared, nonce: flatKey, info: info);
}

/// The first 4 bytes of SHA-256(D), as `AAA8 FFF7`: shown on approval cards
/// so a flatmate can compare it with the requester's screen.
Future<String> fingerprint(List<int> publicKey) async {
  final hash = await Sha256().hash(publicKey);
  final hex = [
    for (final b in hash.bytes.take(4)) b.toRadixString(16).padLeft(2, '0'),
  ].join().toUpperCase();
  return '${hex.substring(0, 4)} ${hex.substring(4)}';
}

/// base64url without padding, as the API uses it.
String b64u(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

List<int> b64uDecode(String text) =>
    base64Url.decode(text.padRight((text.length + 3) ~/ 4 * 4, '='));
