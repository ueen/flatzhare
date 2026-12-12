import 'dart:async';

import 'package:flatzhare/core/db/cached_value.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const quick = Duration(milliseconds: 50);

  CachedValue<String> value({
    Future<String?> Function()? read,
    Future<void> Function(String)? write,
    Stream<void>? cleared,
  }) => CachedValue<String>(
    read: read ?? () async => null,
    write: write ?? (_) async {},
    cleared: cleared,
    seedTimeout: quick,
    writeTimeout: quick,
  );

  test('starts from the cache', () async {
    final v = value(read: () async => 'cached');
    expect(await v.watch().first, 'cached');
  });

  test('a cache that never answers: empty, then what the API sent', () async {
    final v = value(read: () => Completer<String?>().future);
    final seen = <String?>[];
    final sub = v.watch().listen(seen.add);
    await Future<void>.delayed(quick * 2);
    expect(seen, [null]);
    v.set('from api');
    await Future<void>.delayed(Duration.zero);
    expect(seen, [null, 'from api']);
    await sub.cancel();
  });

  test('a broken cache: the API value shows at once', () async {
    final v = value(
      read: () => Completer<String?>().future,
      write: (_) async => throw StateError('worker gone'),
    );
    final seen = <String?>[];
    final sub = v.watch().listen(seen.add);
    v.set('from api');
    await Future<void>.delayed(Duration.zero);
    expect(seen.first, 'from api');
    expect(v.value, 'from api');
    await v.flush(); // The failed write is dropped, nothing is thrown.
    await sub.cancel();
  });

  test('a slow cache does not overwrite a newer API value', () async {
    final cache = Completer<String?>();
    final v = value(read: () => cache.future);
    final first = v.watch().first;
    v.set('from api');
    cache.complete('old');
    expect(await first, 'from api');
    expect(await v.watch().first, 'from api');
  });

  test('writes the newest value, skipping the ones in between', () async {
    final written = <String>[];
    final gate = Completer<void>();
    final v = value(
      write: (s) async {
        if (written.isEmpty) await gate.future;
        written.add(s);
      },
    );
    v
      ..set('a')
      ..set('b')
      ..set('c');
    gate.complete();
    await v.flush();
    expect(written, ['a', 'c']);
  });

  test('a write that hangs does not block the next ones', () async {
    final written = <String>[];
    final v = value(
      write: (s) async {
        if (s == 'a') return Completer<void>().future;
        written.add(s);
      },
    );
    v
      ..set('a')
      ..set('b');
    await v.flush();
    expect(written, ['b']);
  });

  test('clearing the cache forgets the value', () async {
    final cleared = StreamController<void>.broadcast(sync: true);
    final v = value(read: () async => 'cached', cleared: cleared.stream);
    expect(await v.watch().first, 'cached');
    cleared.add(null);
    expect(v.value, isNull);
    expect(await v.watch().first, isNull);
    await cleared.close();
  });

  test('update changes the current value, and nothing before one', () async {
    final v = value()..update((s) => '$s!');
    expect(v.value, isNull);
    v
      ..set('hi')
      ..update((s) => '$s!');
    expect(v.value, 'hi!');
  });
}
