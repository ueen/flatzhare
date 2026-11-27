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
    ]);

    expect(sections.open.map((t) => t.id), ['d', 'c', 'b', 'a']);
    expect(sections.done.map((t) => t.id), ['f', 'e']);
    expect(sections.isEmpty, isFalse);
  });

  test('same creation time falls back to the id, like the API', () {
    final sections = TodoSections.of([
      todo('01A', 'x', createdAt: t0),
      todo('01B', 'y', createdAt: t0),
    ]);
    expect(sections.open.map((t) => t.id), ['01B', '01A']);
  });

  test('empty', () => expect(TodoSections.of(const []).isEmpty, isTrue));
}
