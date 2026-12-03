import 'package:flatzhare/features/todos/domain/todo_order.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  final t0 = DateTime.utc(2026, 11, 1);
  DateTime day(int n) => t0.add(Duration(days: n));

  test('priority first, then newest first; done apart, latest done first', () {
    final sections = TodoSections.of([
      todo('a', 'old', createdAt: day(1)),
      todo('b', 'new', createdAt: day(3)),
      todo('c', 'old priority', priority: true, createdAt: day(0)),
      todo('d', 'new priority', priority: true, createdAt: day(2)),
      todo('e', 'done early', createdAt: day(5), doneAt: day(6)),
      todo('f', 'done late', priority: true, createdAt: day(0), doneAt: day(7)),
    ], now: day(6));

    expect(sections.open.map((t) => t.id), ['d', 'c', 'b', 'a']);
    expect(sections.done.map((t) => t.id), ['f', 'e']);
    expect(sections.isEmpty, isFalse);
  });

  test('same creation time falls back to the id, like the API', () {
    final sections = TodoSections.of([
      todo('01A', 'x', createdAt: t0),
      todo('01B', 'y', createdAt: t0),
    ], now: t0);
    expect(sections.open.map((t) => t.id), ['01B', '01A']);
  });

  test('empty', () => expect(TodoSections.of(const []).isEmpty, isTrue));

  group('weekly bump', () {
    test('an item comes back to the top on each full week since added', () {
      final now = day(15);
      final old = todo('old', 'x', createdAt: day(1)); // 14 days → like day 15
      final mid = todo('mid', 'y', createdAt: day(12)); // 3 days
      expect(TodoSections.sortTime(old, now), day(15));
      expect(TodoSections.sortTime(mid, now), day(12));
      expect(TodoSections.of([mid, old], now: now).open.map((t) => t.id), [
        'old',
        'mid',
      ]);
      // A day before the anniversary it is still below.
      expect(TodoSections.of([mid, old], now: day(14)).open.map((t) => t.id), [
        'mid',
        'old',
      ]);
    });

    test('a pinned item keeps its place and does not bump', () {
      final now = day(15);
      final pinned = todo('p', 'x', createdAt: day(1), sortAt: day(10));
      final mid = todo('mid', 'y', createdAt: day(12));
      expect(TodoSections.sortTime(pinned, now), day(10));
      expect(TodoSections.of([pinned, mid], now: now).open.map((t) => t.id), [
        'mid',
        'p',
      ]);
    });

    test('priority still wins over the bump', () {
      final sections = TodoSections.of([
        todo('n', 'x', createdAt: day(7)),
        todo('p', 'y', priority: true, createdAt: day(1)),
      ], now: day(8));
      expect(sections.open.map((t) => t.id), ['p', 'n']);
    });
  });

  group('sortAtForMove', () {
    final now = day(20);
    final list = [
      todo('a', 'a', createdAt: day(19)),
      todo('b', 'b', createdAt: day(17)),
      todo('c', 'c', createdAt: day(15)),
    ];

    test('between two neighbours: the midpoint', () {
      expect(TodoSections.sortAtForMove(list, 0, 1, now), day(16));
      expect(TodoSections.sortAtForMove(list, 2, 1, now), day(18));
    });

    test('to the top: now, or just above a top in the future', () {
      expect(TodoSections.sortAtForMove(list, 2, 0, now), now);
      final future = [
        todo('f', 'f', createdAt: day(19), sortAt: day(25)),
        ...list,
      ];
      expect(
        TodoSections.sortAtForMove(future, 3, 0, now),
        day(25).add(const Duration(seconds: 1)),
      );
    });

    test('to the bottom: an hour below the last', () {
      expect(
        TodoSections.sortAtForMove(list, 0, 2, now),
        day(15).subtract(const Duration(hours: 1)),
      );
    });

    test('the result really lands there', () {
      for (var from = 0; from < list.length; from++) {
        for (var to = 0; to < list.length; to++) {
          final at = TodoSections.sortAtForMove(list, from, to, now);
          if (at == null) continue;
          final moved = [...list];
          moved[from] = moved[from].copyWith(sortAt: at);
          final order = TodoSections.of(moved, now: now).open;
          expect(order.indexWhere((t) => t.id == list[from].id), to);
        }
      }
    });

    test('no move, no change', () {
      expect(TodoSections.sortAtForMove(list, 1, 1, now), isNull);
    });
  });

  test('days since added counts calendar days', () {
    final added = DateTime(2026, 11, 3, 23, 30);
    final t = todo('a', 'x', createdAt: added.toUtc());
    expect(TodoSections.daysSinceAdded(t, DateTime(2026, 11, 3, 23, 50)), 0);
    expect(TodoSections.daysSinceAdded(t, DateTime(2026, 11, 4, 0, 10)), 1);
    expect(TodoSections.daysSinceAdded(t, DateTime(2026, 11, 10, 8)), 7);
  });
}
