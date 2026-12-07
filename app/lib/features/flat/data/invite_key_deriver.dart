import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/flat_code.dart';
import '../domain/invite_keys.dart';
import 'invite_key_runner_io.dart'
    if (dart.library.js_interop) 'invite_key_runner_web.dart'
    as runner;

/// Turns invitation codes into [InviteKeys] off the UI thread (an isolate on
/// phones, a Web Worker in the browser), so a progress indicator keeps moving.
///
/// Remembers the last few codes: the join screen derives while the user picks
/// their name, and joining then reuses the result.
class InviteKeyDeriver {
  InviteKeyDeriver([Future<InviteKeys> Function(String code)? run])
    : _run = run ?? runner.deriveOffThread;

  final Future<InviteKeys> Function(String code) _run;
  final _cache = <String, Future<InviteKeys>>{};
  final _done = <String>{};

  static const _keep = 4;

  /// [code] must be normalised (FlatCodeFormat.tryNormalize).
  Future<InviteKeys> derive(String code) {
    final future = _cache.remove(code) ?? _start(code);
    _cache[code] = future; // now the most recent
    while (_cache.length > _keep) {
      final oldest = _cache.keys.first;
      _cache.remove(oldest);
      _done.remove(oldest);
    }
    return future;
  }

  /// Whether [derive] would answer at once (to skip the "securing" text).
  bool isReady(String code) => _done.contains(code);

  Future<InviteKeys> _start(String code) async {
    try {
      final keys = await _run(code);
      _done.add(code);
      return keys;
    } on Object {
      unawaited(_cache.remove(code)); // try again next time
      rethrow;
    }
  }
}

final inviteKeyDeriverProvider = Provider<InviteKeyDeriver>(
  (ref) => InviteKeyDeriver(),
);

/// Makes new invitation codes (tests make predictable ones).
final newInviteCodeProvider = Provider<String Function()>(
  (ref) => FlatCodeFormat.generate,
);
