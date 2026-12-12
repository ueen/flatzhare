import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/cached_value.dart';

/// To-dos: the API is the source of truth. The list lives in memory, and Drift
/// keeps a copy for a fast start and offline reading (see [CachedValue]).
/// Edits are shown at once (optimistic) and rolled back if the server says no.
/// Every error comes out as an [ApiException].
class TodoRepository {
  TodoRepository(this._api, this._db);

  final FlatzhareApi _api;
  final AppDatabase _db;

  static const _retentionKey = 'todos.done_retention_days';

  /// Local changes on their way to the server, and a counter that moves on
  /// every start and end of one. A background refresh that overlaps a change
  /// fetched a list from before it, so it must not overwrite the cache.
  int _pending = 0;
  int _writes = 0;
  Completer<void>? _idle;

  Future<T> _write<T>(Future<T> Function() change) async {
    _pending++;
    _writes++;
    try {
      return await change();
    } finally {
      _pending--;
      _writes++;
      if (_pending == 0) {
        _idle?.complete();
        _idle = null;
      }
    }
  }

  late final _list = CachedValue<TodoList>(
    read: _load,
    write: _save,
    cleared: _db.cleared,
  );

  /// The list, updated on every change. `null` until the local cache or the
  /// API answered.
  Stream<TodoList?> watch() => _list.watch();

  /// Whether nothing is shown yet, so a sync fetches it even if unchanged.
  bool get isEmpty => _list.value == null;

  @visibleForTesting
  Future<void> flush() => _list.flush();

  Future<void> dispose() => _list.dispose();

  /// Replaces the cache with the server's list. Waits for local changes in
  /// flight, and fetches again if one started meanwhile, so a toggle or a new
  /// to-do never flips back to an older copy.
  Future<void> refresh() async {
    for (var tries = 0; tries < 3; tries++) {
      if (_pending > 0) await (_idle ??= Completer<void>()).future;
      final seen = _writes;
      final list = await guardApi(() => _api.todos.listTodos());
      if (_pending == 0 && seen == _writes) return _list.set(list);
    }
    // Busy the whole time: the local copy stands, the next sync tries again.
  }

  Future<void> _save(TodoList list) async {
    await _db.transaction(() async {
      await _db.delete(_db.cachedTodos).go();
      await _db.batch(
        (b) => b.insertAll(_db.cachedTodos, list.items.map(_toRow)),
      );
      await _db.setMeta(_retentionKey, '${list.doneRetentionDays}');
    });
  }

  Future<Todo> add({required String text, bool priority = false}) =>
      _write(() async {
        final todo = await guardApi(
          () => _api.todos.createTodo(
            body: CreateTodoRequest(text: text, priority: priority),
          ),
        );
        _upsert(todo);
        return todo;
      });

  /// Saves [after] (a `copyWith` of [before]). Shown at once; on any error the
  /// old row comes back and the cache is refreshed if possible.
  Future<void> update(Todo before, Todo after) => _write(() async {
    _upsert(after);
    try {
      final saved = await guardApi(
        () => _api.todos.updateTodo(
          todoId: before.id,
          ifMatch: '${before.version}',
          body: UpdateTodoRequest(
            text: after.text,
            priority: after.priority,
            done: after.doneAt != null,
          ),
        ),
      );
      _upsert(saved);
    } on ApiException {
      _upsert(before);
      await _tryRefresh();
      rethrow;
    }
  });

  /// Moves [todo] by hand to [sortAt] (see `TodoSections.sortAtForMove`);
  /// from then on it no longer bumps up every week.
  Future<void> move(Todo todo, DateTime sortAt) => _write(() async {
    _upsert(todo.copyWith(sortAt: sortAt.toUtc()));
    try {
      final saved = await guardApi(
        () => _api.todos.moveTodo(
          todoId: todo.id,
          ifMatch: '${todo.version}',
          body: MoveTodoRequest(sortAt: sortAt.toUtc()),
        ),
      );
      _upsert(saved);
    } on ApiException {
      _upsert(todo);
      await _tryRefresh();
      rethrow;
    }
  });

  /// Deletes at once; if the server refuses, the to-do comes back.
  Future<void> delete(Todo todo) => _write(() async {
    _remove(todo.id);
    try {
      await guardApi(
        () =>
            _api.todos.deleteTodo(todoId: todo.id, ifMatch: '${todo.version}'),
      );
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.notFound) return; // Someone else was faster.
      _upsert(todo);
      await _tryRefresh();
      rethrow;
    }
  });

  /// Undo for [delete]: adds the to-do again (with a new id), ticked off if it was.
  Future<void> restore(Todo todo) async {
    final again = await add(text: todo.text, priority: todo.priority);
    if (todo.doneAt != null) {
      await update(again, again.copyWith(doneAt: DateTime.now().toUtc()));
    }
  }

  Future<TodoList?> _load() async {
    final days = await _db.readMeta(_retentionKey);
    if (days == null) return null;
    final rows = await _db.select(_db.cachedTodos).get();
    return TodoList(
      items: [for (final r in rows) _fromRow(r)],
      doneRetentionDays: int.tryParse(days) ?? 7,
    );
  }

  /// Inside a change that the server refused: its list is the truth.
  Future<void> _tryRefresh() async {
    try {
      _list.set(await guardApi(() => _api.todos.listTodos()));
    } on ApiException {
      // Offline: the rolled-back cache is the best we have.
    }
  }

  void _upsert(Todo todo) => _list.update(
    (list) => list.copyWith(
      items: [
        for (final t in list.items)
          if (t.id != todo.id) t,
        todo,
      ],
    ),
  );

  void _remove(String id) => _list.update(
    (list) => list.copyWith(
      items: [
        for (final t in list.items)
          if (t.id != id) t,
      ],
    ),
  );

  static CachedTodosCompanion _toRow(Todo t) => CachedTodosCompanion.insert(
    id: t.id,
    body: t.text,
    priority: t.priority,
    createdBy: Value(t.createdBy),
    createdAt: t.createdAt,
    updatedAt: t.updatedAt,
    doneAt: Value(t.doneAt),
    doneBy: Value(t.doneBy),
    sortAt: Value(t.sortAt),
    version: t.version,
  );

  static Todo _fromRow(CachedTodo r) => Todo(
    id: r.id,
    text: r.body,
    priority: r.priority,
    createdBy: r.createdBy,
    createdAt: r.createdAt.toUtc(),
    updatedAt: r.updatedAt.toUtc(),
    doneAt: r.doneAt?.toUtc(),
    doneBy: r.doneBy,
    sortAt: r.sortAt?.toUtc(),
    version: r.version,
  );
}

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  final repo = TodoRepository(
    ref.watch(apiProvider),
    ref.watch(appDatabaseProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// The to-do list for the tab.
final todoListProvider = StreamProvider<TodoList?>(
  (ref) => ref.watch(todoRepositoryProvider).watch(),
);
