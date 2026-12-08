import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

// Plain Dart (no Flutter): the web build compiles this into a Web Worker too
// (web_worker/derive_worker.dart).

/// What the invitation code turns into (docs/PROTOCOL-vault.md).
class InviteKeys {
  const InviteKeys({required this.join, required this.flatKey});

  /// Sent to the server to create, find or rotate the flat: base64url, no padding.
  final String join;

  /// K: stays on the device, seals the flat info.
  final List<int> flatKey;

  /// One line for passing between isolates and workers: `join flatKey`.
  String encode() => '$join ${base64Url.encode(flatKey)}';

  static InviteKeys decode(String line) {
    final [join, key] = line.split(' ');
    return InviteKeys(join: join, flatKey: base64Url.decode(key));
  }
}

/// The Argon2id settings for the invitation code (docs/PROTOCOL-vault.md).
/// The web worker passes the same ones to its WebAssembly Argon2id.
abstract final class InviteArgon2 {
  static const salt = 'flatzhare/v1/invite';
  static const memoryKiB = 65536;
  static const iterations = 3;
  static const parallelism = 1;
  static const length = 32;
}

/// `seed = Argon2id(code)`, then `join` and K from HKDF-SHA256. Slow on
/// purpose (64 MiB, about half a second on a phone), so callers run it off
/// the UI thread. [code] must already be normalised.
Future<InviteKeys> deriveInviteKeys(String code) async {
  const argon = DartArgon2id(
    parallelism: InviteArgon2.parallelism,
    memory: InviteArgon2.memoryKiB,
    iterations: InviteArgon2.iterations,
    hashLength: InviteArgon2.length,
  );
  final seed = await argon.deriveKey(
    secretKey: SecretKeyData(utf8.encode(code)),
    nonce: utf8.encode(InviteArgon2.salt),
  );
  return inviteKeysFromSeed(await seed.extractBytes());
}

/// `join` and K from the Argon2id [seed] (HKDF-SHA256).
Future<InviteKeys> inviteKeysFromSeed(List<int> seed) async {
  const hkdf = DartHkdf(hmac: DartHmac(DartSha256()), outputLength: 32);
  Future<List<int>> expand(String info) async {
    final key = await hkdf.deriveKey(
      secretKey: SecretKeyData(seed),
      info: utf8.encode(info),
    );
    return key.bytes;
  }

  final join = await expand('flatzhare/v1/join');
  return InviteKeys(
    join: base64Url.encode(join).replaceAll('=', ''),
    flatKey: await expand('flatzhare/v1/flat-key'),
  );
}
