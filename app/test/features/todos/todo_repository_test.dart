import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/core/db/app_database.dart';
import 'package:flatzhare/features/todos/data/todo_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

class _MockApi extends Mock implements FlatzhareApi {}

class _MockTodos extends Mock implements TodosClient {}

DioException _status(int code) => DioException(
  requestOptions: RequestOptions(),
  response: Response(requestOptions: RequestOptions(), statusCode: code),
);

void main() {
  late AppDatabase db;
  late _MockTodos todos;
  late TodoRepository repo;

  setUpAll(() {
    registerFallbackValue(const CreateTodoRequest(text: ''));
    registerFallbackValue(
      const UpdateTodoRequest(text: '', priority: false, done: false),
    );
    registerFallbackValue(MoveTodoRequest(sortAt: DateTime.utc(2026)));
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    todos = _MockTodos();
    final api = _MockApi();
    when(() => api.todos).thenReturn(todos);
    repo = TodoRepository(api, db);
  });

  tearDown(() => db.close());

  Future<List<String>> cachedIds() async =>
      [for (final t in (await repo.watch().first)!.items) t.id]..sort();

  void serverHas(List<Todo> items, {int days = 7}) => when(
    todos.listTodos,
  ).thenAnswer((_) async => TodoList(items: items, doneRetentionDays: days));

  test('nothing cached until the first fetch', () async {
    expect(await repo.watch().first, isNull);
  });

  test('refresh replaces the cache and keeps the retention days', () async {
    serverHas([todo('a', 'Milk'), todo('b', 'Bin')], days: 3);
    await repo.refresh();
    expect(await cachedIds(), ['a', 'b']);
    expect((await repo.watch().first)!.doneRetentionDays, 3);

    serverHas([todo('b', 'Bin')]);
    await repo.refresh();
    expect(await cachedIds(), ['b']);
  });

  test('watch emits again after a change', () async {
    serverHas([]);
    await repo.refresh();
    final next = repo.watch().skip(1).first;
    when(
      () => todos.createTodo(body: any(named: 'body')),
    ).thenAnswer((_) async => todo('n', 'New'));
    await repo.add(text: 'New');
    expect((await next)!.items.map((t) => t.text), ['New']);
  });

  test('watch shows a priority toggle before the server answers', () async {
    serverHas([todo('a', 'Milk')]);
    await repo.refresh();
    final seen = <bool>[];
    final sub = repo.watch().listen((l) => seen.add(l!.items.single.priority));
    await pumpEventQueue();
    final answer = Completer<Todo>();
    when(
      () => todos.updateTodo(
        todoId: any(named: 'todoId'),
        ifMatch: any(named: 'ifMatch'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) => answer.future);
    final a = todo('a', 'Milk');
    final saving = repo.update(a, a.copyWith(priority: true));
    await pumpEventQueue();
    expect(seen, [false, true]);
    answer.complete(todo('a', 'Milk', priority: true, version: 2));
    await saving;
    await sub.cancel();
  });

  test(
    'update sends the full body with If-Match and caches the result',
    () async {
      final before = todo('a', 'Milk', version: 4);
      serverHas([before]);
      await repo.refresh();
      final saved = before.copyWith(
        text: 'Oat milk',
        priority: true,
        version: 5,
      );
      when(
        () => todos.updateTodo(
          todoId: 'a',
          body: any(named: 'body'),
          ifMatch: any(named: 'ifMatch'),
        ),
      ).thenAnswer((_) async => saved);

      await repo.update(
        before,
        before.copyWith(text: 'Oat milk', priority: true),
      );

      final call = verify(
        () => todos.updateTodo(
          todoId: 'a',
          body: captureAny(named: 'body'),
          ifMatch: '4',
        ),
      )..called(1);
      expect(
        call.captured.single,
        const UpdateTodoRequest(text: 'Oat milk', priority: true, done: false),
      );
      expect((await repo.watch().first)!.items.single, saved);
    },
  );

  test('a background refresh during a toggle does not flip it back', () async {
    final before = todo('a', 'Milk', version: 4);
    serverHas([before]);
    await repo.refresh();

    // The server answers the list from before the toggle, and the toggle
    // itself only later.
    final saved = before.copyWith(priority: true, version: 5);
    final answer = Completer<Todo>();
    when(
      () => todos.updateTodo(
        todoId: 'a',
        body: any(named: 'body'),
        ifMatch: any(named: 'ifMatch'),
      ),
    ).thenAnswer((_) => answer.future);
    final toggling = repo.update(before, before.copyWith(priority: true));
    final refreshing = repo.refresh();
    await pumpEventQueue();
    expect((await repo.watch().first)!.items.single.priority, isTrue);

    serverHas([saved]);
    answer.complete(saved);
    await Future.wait([toggling, refreshing]);
    expect((await repo.watch().first)!.items.single, saved);
  });

  test('a new to-do is not dropped by a list fetched before it', () async {
    serverHas([]);
    await repo.refresh();
    final created = Completer<Todo>();
    when(
      () => todos.createTodo(body: any(named: 'body')),
    ).thenAnswer((_) => created.future);
    final adding = repo.add(text: 'New');
    final refreshing = repo.refresh();
    await pumpEventQueue();
    serverHas([todo('n', 'New')]);
    created.complete(todo('n', 'New'));
    await Future.wait([adding, refreshing]);
    expect(await cachedIds(), ['n']);
  });

  test('a rejected update rolls back and refetches', () async {
    final before = todo('a', 'Milk');
    serverHas([before]);
    await repo.refresh();
    when(
      () => todos.updateTodo(
        todoId: any(named: 'todoId'),
        body: any(named: 'body'),
        ifMatch: any(named: 'ifMatch'),
      ),
    ).thenThrow(_status(409));
    final theirs = before.copyWith(text: 'Soy milk', version: 2);
    serverHas([theirs]);

    await expectLater(
      repo.update(before, before.copyWith(doneAt: DateTime.utc(2026))),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.conflict,
        ),
      ),
    );
    expect((await repo.watch().first)!.items.single, theirs);
  });

  test('an update offline rolls back to the old row', () async {
    final before = todo('a', 'Milk');
    serverHas([before]);
    await repo.refresh();
    final offline = DioException(requestOptions: RequestOptions());
    when(
      () => todos.updateTodo(
        todoId: any(named: 'todoId'),
        body: any(named: 'body'),
        ifMatch: any(named: 'ifMatch'),
      ),
    ).thenThrow(offline);
    when(todos.listTodos).thenThrow(offline);

    await expectLater(
      repo.update(before, before.copyWith(priority: true)),
      throwsA(isA<ApiException>()),
    );
    expect((await repo.watch().first)!.items.single, before);
  });

  test('move pins the sort time and saves the server copy', () async {
    final before = todo('a', 'Milk');
    serverHas([before]);
    await repo.refresh();
    final at = DateTime.utc(2026, 11, 20, 12, 0, 0, 250);
    final saved = before.copyWith(sortAt: at, version: 2);
    when(
      () => todos.moveTodo(
        todoId: any(named: 'todoId'),
        body: any(named: 'body'),
        ifMatch: any(named: 'ifMatch'),
      ),
    ).thenAnswer((_) async => saved);

    await repo.move(before, at);

    final body =
        verify(
              () => todos.moveTodo(
                todoId: 'a',
                body: captureAny(named: 'body'),
                ifMatch: '1',
              ),
            ).captured.single
            as MoveTodoRequest;
    expect(body.sortAt, at);
    expect((await repo.watch().first)!.items.single, saved);
  });

  test('a refused move puts the to-do back', () async {
    final before = todo('a', 'Milk');
    serverHas([before]);
    await repo.refresh();
    when(
      () => todos.moveTodo(
        todoId: any(named: 'todoId'),
        body: any(named: 'body'),
        ifMatch: any(named: 'ifMatch'),
      ),
    ).thenThrow(_status(409));

    await expectLater(
      repo.move(before, DateTime.utc(2026, 11, 20)),
      throwsA(isA<ApiException>()),
    );
    expect((await repo.watch().first)!.items.single.sortAt, isNull);
  });

  test('delete removes at once; 404 counts as gone', () async {
    serverHas([todo('a', 'Milk'), todo('b', 'Bin')]);
    await repo.refresh();
    when(
      () => todos.deleteTodo(todoId: 'a', ifMatch: '1'),
    ).thenAnswer((_) async {});
    when(
      () => todos.deleteTodo(todoId: 'b', ifMatch: '1'),
    ).thenThrow(_status(404));

    await repo.delete(todo('a', 'Milk'));
    await repo.delete(todo('b', 'Bin'));
    expect(await cachedIds(), isEmpty);
  });

  test('a refused delete puts the to-do back', () async {
    final milk = todo('a', 'Milk');
    serverHas([milk]);
    await repo.refresh();
    when(
      () => todos.deleteTodo(
        todoId: any(named: 'todoId'),
        ifMatch: any(named: 'ifMatch'),
      ),
    ).thenThrow(_status(409));

    await expectLater(repo.delete(milk), throwsA(isA<ApiException>()));
    expect(await cachedIds(), ['a']);
  });

  test('restore adds a done to-do again and ticks it off', () async {
    serverHas([]);
    await repo.refresh();
    final again = todo('n', 'Milk');
    when(
      () => todos.createTodo(body: any(named: 'body')),
    ).thenAnswer((_) async => again);
    when(
      () => todos.updateTodo(
        todoId: 'n',
        body: any(named: 'body'),
        ifMatch: '1',
      ),
    ).thenAnswer(
      (_) async => again.copyWith(doneAt: DateTime.utc(2026), version: 2),
    );

    await repo.restore(todo('a', 'Milk', doneAt: DateTime.utc(2025)));

    verify(
      () => todos.createTodo(body: const CreateTodoRequest(text: 'Milk')),
    ).called(1);
    final cached = (await repo.watch().first)!.items.single;
    expect(cached.id, 'n');
    expect(cached.doneAt, isNotNull);
  });

  test('clearAll empties the cache', () async {
    serverHas([todo('a', 'Milk')]);
    await repo.refresh();
    await db.clearAll();
    expect(await repo.watch().first, isNull);
  });

  test('the next start shows the copy from the local cache', () async {
    serverHas([todo('a', 'Milk'), todo('b', 'Bin')], days: 3);
    await repo.refresh();
    await repo.flush();

    final api = _MockApi();
    when(() => api.todos).thenReturn(_MockTodos());
    final again = TodoRepository(api, db);
    final list = (await again.watch().first)!;
    expect([for (final t in list.items) t.id]..sort(), ['a', 'b']);
    expect(list.doneRetentionDays, 3);
    expect(again.isEmpty, isFalse);
  });

  test('a local cache that never answers still shows the API list', () async {
    final stuck = AppDatabase(
      DatabaseConnection.delayed(Completer<DatabaseConnection>().future),
    );
    final api = _MockApi();
    when(() => api.todos).thenReturn(todos);
    final repo = TodoRepository(api, stuck);
    expect(repo.isEmpty, isTrue);
    final shown = repo.watch().firstWhere((l) => l != null);
    serverHas([todo('a', 'Milk')]);
    await repo.refresh();
    expect((await shown)!.items.single.id, 'a');
    expect(repo.isEmpty, isFalse);
  });
}
