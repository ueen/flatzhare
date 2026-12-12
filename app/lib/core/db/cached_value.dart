import 'dart:async';

import 'package:flutter/foundation.dart';

/// A value the screens read from memory, with the local cache as a backup copy.
///
/// It is filled once from the cache, if the cache answers within [seedTimeout],
/// and replaced by every fetch or local change. Each new value is written back
/// to the cache in the background. A slow or broken cache (on the web, a stale
/// database worker from before a deploy) never holds up the screens: they show
/// what the API sent, and only the fast start from the cache is lost.
class CachedValue<T extends Object> {
  CachedValue({
    required Future<T?> Function() read,
    required Future<void> Function(T value) write,
    Stream<void>? cleared,
    this.seedTimeout = const Duration(seconds: 3),
    this.writeTimeout = const Duration(seconds: 10),
  }) : _read = read,
       _write = write {
    _clearedSub = cleared?.listen((_) => clear());
  }

  final Future<T?> Function() _read;
  final Future<void> Function(T value) _write;
  final Duration seedTimeout;
  final Duration writeTimeout;

  final _changes = StreamController<T?>.broadcast(sync: true);
  StreamSubscription<void>? _clearedSub;
  T? _value;

  /// Set once a fetch or a change came in: the cache's older copy is ignored.
  bool _fresh = false;
  Future<void>? _seeding;

  /// The newest value not written to the cache yet, and the write running.
  T? _unsaved;
  Future<void>? _saving;

  /// What the screens show; `null` until the cache or the API filled it.
  T? get value => _value;

  /// The value now, then every change.
  Stream<T?> watch() {
    StreamSubscription<T?>? changes;
    late final StreamController<T?> out;
    out = StreamController<T?>(
      onListen: () {
        // Listen first, so a change during the seed is not missed.
        changes = _changes.stream.listen(out.add);
        unawaited(
          _seed().then((_) {
            if (!out.isClosed) out.add(_value);
          }),
        );
      },
      onCancel: () => changes?.cancel(),
    );
    return out.stream;
  }

  /// Resolves once the cache answered (or was given up on).
  Future<void> _seed() => _seeding ??= () async {
    try {
      final cached = await _read().timeout(seedTimeout);
      if (!_fresh && cached != null) {
        _value = cached;
        _changes.add(cached);
      }
    } on Object catch (e) {
      debugPrint('Local cache not readable, starting from the API: $e');
    }
  }();

  /// Shows [value] at once and saves it in the background.
  void set(T value) {
    _fresh = true;
    _value = value;
    _changes.add(value);
    _unsaved = value;
    _saving ??= _save().whenComplete(() => _saving = null);
  }

  /// [set] with a value made from the current one; nothing if there is none.
  void update(T Function(T current) change) {
    final current = _value;
    if (current != null) set(change(current));
  }

  /// Forgets the value (after leaving the flat or before joining one).
  void clear() {
    _fresh = true;
    _unsaved = null;
    _value = null;
    _changes.add(null);
  }

  /// Writes the newest value; values that came in meanwhile are skipped.
  Future<void> _save() async {
    while (_unsaved != null) {
      final value = _unsaved!;
      _unsaved = null;
      try {
        await _write(value).timeout(writeTimeout);
      } on Object catch (e) {
        debugPrint('Local cache not writable: $e');
      }
    }
  }

  /// Waits for the background writes (tests; a clean shutdown).
  Future<void> flush() async {
    while (_saving != null) {
      await _saving;
    }
  }

  Future<void> dispose() async {
    await _clearedSub?.cancel();
    await _changes.close();
  }
}
