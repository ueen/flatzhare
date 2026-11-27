import '../../../core/api/generated/export.dart';

/// The to-do list as the tab shows it.
class TodoSections {
  const TodoSections({required this.open, required this.done});

  /// Priority first, then newest first.
  final List<Todo> open;

  /// Most recently ticked off first.
  final List<Todo> done;

  bool get isEmpty => open.isEmpty && done.isEmpty;

  /// Same order as the API (`GET /v1/todos`), so optimistic local edits land
  /// where the next refresh would put them.
  factory TodoSections.of(Iterable<Todo> todos) {
    final open = [
      for (final t in todos)
        if (t.doneAt == null) t,
    ]..sort(compareOpen);
    final done = [
      for (final t in todos)
        if (t.doneAt != null) t,
    ]..sort(compareDone);
    return TodoSections(open: open, done: done);
  }

  static int compareOpen(Todo a, Todo b) {
    if (a.priority != b.priority) return a.priority ? -1 : 1;
    final byCreated = b.createdAt.compareTo(a.createdAt);
    return byCreated != 0 ? byCreated : b.id.compareTo(a.id);
  }

  static int compareDone(Todo a, Todo b) {
    final byDone = b.doneAt!.compareTo(a.doneAt!);
    return byDone != 0 ? byDone : b.id.compareTo(a.id);
  }
}
