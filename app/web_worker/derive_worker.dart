// The Web Worker that derives the invitation keys in the browser. Build it
// with tool/build_web_worker.sh (it writes web/derive_worker.js, which is not
// checked in). Message in: the normalised code. Message out:
// InviteKeys.encode(), or "!error".
//
// Argon2id runs in WebAssembly (hash-wasm, vendored in web/vendor/hash-wasm,
// MIT), several times faster than the pure-Dart version compiled to
// JavaScript. If it doesn't load, the worker falls back to the Dart one: same
// result, just slower. HKDF stays in Dart either way.
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flatzhare/features/flat/domain/invite_keys.dart';
import 'package:web/web.dart' as web;

@JS('self')
external web.DedicatedWorkerGlobalScope get _self;

/// Resolved against this worker's URL, so it works under a subpath too.
const _hashWasmUrl = 'vendor/hash-wasm/argon2.umd.min.js';

@JS('hashwasm')
external _HashWasm? get _hashWasm;

extension type _HashWasm._(JSObject _) implements JSObject {
  external JSPromise<JSUint8Array> argon2id(_Argon2Options options);
}

extension type _Argon2Options._(JSObject _) implements JSObject {
  external factory _Argon2Options({
    JSUint8Array password,
    JSUint8Array salt,
    int parallelism,
    int iterations,
    int memorySize,
    int hashLength,
    String outputType,
  });
}

/// hash-wasm, or null when it can't be loaded.
_HashWasm? _loadHashWasm() {
  try {
    _self.importScripts(_hashWasmUrl.toJS);
    return _hashWasm;
  } on Object {
    return null;
  }
}

final _wasm = _loadHashWasm();

Future<InviteKeys> _derive(String code) async {
  final wasm = _wasm;
  if (wasm == null) return deriveInviteKeys(code);
  try {
    final seed = await wasm
        .argon2id(
          _Argon2Options(
            password: utf8.encode(code).toJS,
            salt: utf8.encode(InviteArgon2.salt).toJS,
            parallelism: InviteArgon2.parallelism,
            iterations: InviteArgon2.iterations,
            memorySize: InviteArgon2.memoryKiB,
            hashLength: InviteArgon2.length,
            outputType: 'binary',
          ),
        )
        .toDart;
    return inviteKeysFromSeed(Uint8List.fromList(seed.toDart));
  } on Object {
    return deriveInviteKeys(code);
  }
}

void main() {
  _self.onmessage = (web.MessageEvent e) {
    final code = e.data.dartify();
    if (code is! String) {
      _self.postMessage('!expected a code'.toJS);
      return;
    }
    _derive(code).then(
      (keys) => _self.postMessage(keys.encode().toJS),
      onError: (Object error) => _self.postMessage('!$error'.toJS),
    );
  }.toJS;
}
