import 'dart:math' as math;

import '../../../core/api/generated/export.dart';

/// The to-do list as the tab shows it.
class TodoSections {
  const TodoSections({required this.open, required this.done});

  /// Priority first, then by [sortTime], latest first.
  final List<Todo> open;

  /// Most recently ticked off first.
  final List<Todo> done;

  bool get isEmpty => open.isEmpty && done.isEmpty;

  static const week = Duration(days: 7);

  /// Same order as the API (`GET /v1/todos`), so optimistic local edits land
  /// where the next refresh would put them.
  factory TodoSections.of(Iterable<Todo> todos, {DateTime? now}) {
    final at = (now ?? DateTime.now()).toUtc();
    final open = [
      for (final t in todos)
        if (t.doneAt == null) t,
    ]..sort((a, b) => compareOpen(a, b, at));
    final done = [
      for (final t in todos)
        if (t.doneAt != null) t,
    ]..sort(compareDone);
    return TodoSections(open: open, done: done);
  }

  /// When a to-do counts as "new" for sorting. Moved by hand: the pinned
  /// [Todo.sortAt]. Otherwise it is bumped back to the top every full week
  /// since it was added, so old items don't sink out of sight.
  static DateTime sortTime(Todo todo, DateTime now) {
    final pinned = todo.sortAt;
    if (pinned != null) return pinned.toUtc();
    final created = todo.createdAt.toUtc();
    final age = now.difference(created);
    final weeks = age.isNegative
        ? 0
        : age.inMilliseconds ~/ week.inMilliseconds;
    return created.add(week * weeks);
  }

  static int compareOpen(Todo a, Todo b, DateTime now) {
    if (a.priority != b.priority) return a.priority ? -1 : 1;
    final byTime = sortTime(
      b,
      now,
    ).millisecondsSinceEpoch.compareTo(sortTime(a, now).millisecondsSinceEpoch);
    return byTime != 0 ? byTime : b.id.compareTo(a.id);
  }

  static int compareDone(Todo a, Todo b) {
    final byDone = b.doneAt!.compareTo(a.doneAt!);
    return byDone != 0 ? byDone : b.id.compareTo(a.id);
  }

  /// The pinned sort time for moving `open[from]` so it ends up at index [to]
  /// (after removal, like [List.insert]). Returns `null` when nothing moves.
  /// The new key sits between the neighbours' sort times, so the item stays
  /// put until someone moves it again.
  static DateTime? sortAtForMove(
    List<Todo> open,
    int from,
    int to,
    DateTime now,
  ) {
    if (from == to) return null;
    final rest = [...open]..removeAt(from);
    final above = to > 0 ? sortTime(rest[to - 1], now) : null;
    final below = to < rest.length ? sortTime(rest[to], now) : null;
    if (above == null && below == null) return null;
    if (above == null) {
      // New top: now, or just above the current top if that is in the future.
      final over = below!.add(const Duration(seconds: 1));
      return over.isAfter(now) ? over : now;
    }
    if (below == null) return above.subtract(const Duration(hours: 1));
    final a = above.millisecondsSinceEpoch;
    final b = below.millisecondsSinceEpoch;
    return DateTime.fromMillisecondsSinceEpoch(
      b + math.max(0, a - b) ~/ 2,
      isUtc: true,
    );
  }

  /// Whole days since [todo] was added, in local calendar days.
  static int daysSinceAdded(Todo todo, DateTime now) {
    DateTime day(DateTime d) {
      final l = d.toLocal();
      return DateTime.utc(l.year, l.month, l.day);
    }

    return math.max(0, day(now).difference(day(todo.createdAt)).inDays);
  }
}
