import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/db/app_database.dart';

/// To-dos: the API is the source of truth, Drift keeps a copy for a fast start
/// and offline reading. Edits are shown at once (optimistic) and rolled back if
/// the server says no. Every error comes out as an [ApiException].
class TodoRepository {
  TodoRepository(this._api, this._db);

  final FlatzhareApi _api;
  final AppDatabase _db;

  static const _retentionKey = 'todos.done_retention_days';

  /// The cached list, updated on every change. `null` until the first fetch.
  /// Drift's query stream listens before its first read, so no write is missed.
  Stream<TodoList?> watch() => _db
      .customSelect('SELECT 1', readsFrom: {_db.cachedTodos, _db.cacheMeta})
      .watch()
      .asyncMap((_) => _load());

  /// Replaces the cache with the server's list.
  Future<void> refresh() async {
    final list = await guardApi(() => _api.todos.listTodos());
    await _db.transaction(() async {
      await _db.delete(_db.cachedTodos).go();
      await _db.batch(
        (b) => b.insertAll(_db.cachedTodos, list.items.map(_toRow)),
      );
      await _db.setMeta(_retentionKey, '${list.doneRetentionDays}');
    });
  }

  Future<Todo> add({required String text, bool priority = false}) async {
    final todo = await guardApi(
      () => _api.todos.createTodo(
        body: CreateTodoRequest(text: text, priority: priority),
      ),
    );
    await _upsert(todo);
    return todo;
  }

  /// Saves [after] (a `copyWith` of [before]). Shown at once; on any error the
  /// old row comes back and the cache is refreshed if possible.
  Future<void> update(Todo before, Todo after) async {
    await _upsert(after);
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
      await _upsert(saved);
    } on ApiException {
      await _upsert(before);
      await _tryRefresh();
      rethrow;
    }
  }

  /// Moves [todo] by hand to [sortAt] (see `TodoSections.sortAtForMove`);
  /// from then on it no longer bumps up every week.
  Future<void> move(Todo todo, DateTime sortAt) async {
    await _upsert(todo.copyWith(sortAt: sortAt.toUtc()));
    try {
      final saved = await guardApi(
        () => _api.todos.moveTodo(
          todoId: todo.id,
          ifMatch: '${todo.version}',
          body: MoveTodoRequest(sortAt: sortAt.toUtc()),
        ),
      );
      await _upsert(saved);
    } on ApiException {
      await _upsert(todo);
      await _tryRefresh();
      rethrow;
    }
  }

  /// Deletes at once; if the server refuses, the to-do comes back.
  Future<void> delete(Todo todo) async {
    await _remove(todo.id);
    try {
      await guardApi(
        () =>
            _api.todos.deleteTodo(todoId: todo.id, ifMatch: '${todo.version}'),
      );
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.notFound) return; // Someone else was faster.
      await _upsert(todo);
      await _tryRefresh();
      rethrow;
    }
  }

  /// Undo for [delete]: adds the to-do again (with a new id), ticked off if it was.
  Future<void> restore(Todo todo) async {
    final again = await add(text: todo.text, priority: todo.priority);
    if (todo.doneAt != null) {
      await update(again, again.copyWith(doneAt: DateTime.now().toUtc()));
    }
  }

  Future<TodoList?> _load() async {
    final days = await (_db.select(
      _db.cacheMeta,
    )..where((m) => m.key.equals(_retentionKey))).getSingleOrNull();
    if (days == null) return null;
    final rows = await _db.select(_db.cachedTodos).get();
    return TodoList(
      items: [for (final r in rows) _fromRow(r)],
      doneRetentionDays: int.tryParse(days.value) ?? 7,
    );
  }

  Future<void> _tryRefresh() async {
    try {
      await refresh();
    } on ApiException {
      // Offline: the rolled-back cache is the best we have.
    }
  }

  Future<void> _upsert(Todo todo) =>
      _db.into(_db.cachedTodos).insertOnConflictUpdate(_toRow(todo));

  Future<void> _remove(String id) =>
      (_db.delete(_db.cachedTodos)..where((t) => t.id.equals(id))).go();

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

final todoRepositoryProvider = Provider<TodoRepository>(
  (ref) =>
      TodoRepository(ref.watch(apiProvider), ref.watch(appDatabaseProvider)),
);

/// The to-do list for the tab, from the local cache.
final todoListProvider = StreamProvider<TodoList?>(
  (ref) => ref.watch(todoRepositoryProvider).watch(),
);
