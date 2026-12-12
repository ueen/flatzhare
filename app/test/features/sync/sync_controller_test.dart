import 'package:dio/dio.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/api_providers.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/cleaning/data/cleaning_repository.dart';
import 'package:flatzhare/features/flat/application/session_controller.dart';
import 'package:flatzhare/features/flat/data/flat_repository.dart';
import 'package:flatzhare/features/money/data/money_repository.dart';
import 'package:flatzhare/features/sync/application/sync_controller.dart';
import 'package:flatzhare/features/todos/data/todo_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

class _MockApi extends Mock implements FlatzhareApi {}

class _MockSync extends Mock implements SyncClient {}

void main() {
  late MockFlatRepository flat;
  late MockTodoRepository todos;
  late MockMoneyRepository money;
  late MockCleaningRepository cleaning;
  late _MockSync syncApi;
  late ProviderContainer container;

  setUpAll(() => registerFallbackValue(flatState()));

  setUp(() async {
    flat = MockFlatRepository();
    todos = MockTodoRepository();
    money = MockMoneyRepository();
    cleaning = MockCleaningRepository();
    syncApi = _MockSync();
    final api = _MockApi();
    when(() => api.sync).thenReturn(syncApi);
    when(() => flat.hasSession()).thenAnswer((_) async => true);
    when(() => flat.cachedState()).thenAnswer((_) async => flatState());
    when(() => flat.fetch()).thenAnswer((_) async => flatState());
    when(() => flat.forget()).thenAnswer((_) async {});
    when(() => flat.saveState(any())).thenAnswer((_) async {});
    when(() => todos.refresh()).thenAnswer((_) async {});
    when(() => money.refresh()).thenAnswer((_) async {});
    when(() => cleaning.refresh()).thenAnswer((_) async {});
    when(() => todos.isEmpty).thenReturn(false);
    when(() => money.isEmpty).thenReturn(false);
    when(() => cleaning.isEmpty).thenReturn(false);
    container = ProviderContainer(
      overrides: [
        apiProvider.overrideWithValue(api),
        flatRepositoryProvider.overrideWithValue(flat),
        todoRepositoryProvider.overrideWithValue(todos),
        moneyRepositoryProvider.overrideWithValue(money),
        cleaningRepositoryProvider.overrideWithValue(cleaning),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    await container.read(sessionControllerProvider.future);
    clearInteractions(flat);
  });

  void changes(int? since, int cursor, List<ChangeScope> changed) => when(
    () => syncApi.getChanges(since: since),
  ).thenAnswer((_) async => Changes(cursor: cursor, changed: changed));

  SyncController sync() => container.read(syncControllerProvider);

  test('refetches only what changed and moves the cursor on', () async {
    changes(null, 5, [ChangeScope.flat, ChangeScope.todos]);
    await sync().sync();
    verify(() => flat.fetch()).called(1);
    verify(() => todos.refresh()).called(1);

    changes(5, 6, [ChangeScope.todos]);
    await sync().sync();
    verifyNever(() => flat.fetch());
    verify(() => todos.refresh()).called(1);

    changes(6, 6, []);
    await sync().sync();
    verifyNever(() => todos.refresh());
  });

  test('a failed part does not hold back the others and is retried', () async {
    changes(null, 5, [ChangeScope.todos, ChangeScope.money]);
    when(() => todos.refresh()).thenThrow(Exception('offline'));
    await expectLater(sync().sync(), throwsA(anything));
    verify(() => money.refresh()).called(1);

    // The server says nothing changed since 5, but the to-dos never came in.
    when(() => todos.refresh()).thenAnswer((_) async {});
    changes(5, 5, []);
    await sync().sync();
    verify(() => todos.refresh()).called(2);
    verifyNever(() => money.refresh());

    // In now: not fetched again.
    await sync().sync();
    verifyNever(() => todos.refresh());
  });

  test('a tab that shows nothing is fetched even if unchanged', () async {
    changes(null, 5, []);
    when(() => cleaning.isEmpty).thenReturn(true);
    await sync().sync();
    verify(() => cleaning.refresh()).called(1);
    verifyNever(() => money.refresh());
    verifyNever(() => todos.refresh());
  });

  test('a token revoked while fetching a part ends the session', () async {
    changes(null, 5, [ChangeScope.todos, ChangeScope.money]);
    when(() => money.refresh()).thenThrow(Exception('offline'));
    when(() => todos.refresh()).thenAnswer(
      (_) async => throw const ApiException(ApiErrorKind.unauthorized),
    );
    await expectLater(sync().sync(), throwsA(anything));
    verify(() => flat.forget()).called(1);
  });

  test('syncAll starts over from no cursor', () async {
    changes(null, 5, [ChangeScope.todos]);
    await sync().sync();
    await sync().syncAll();
    verify(() => syncApi.getChanges(since: null)).called(2);
  });

  test('concurrent syncs share one request', () async {
    changes(null, 5, []);
    await Future.wait([sync().sync(), sync().sync()]);
    verify(() => syncApi.getChanges(since: null)).called(1);
  });

  test('a revoked token ends the session', () async {
    when(() => syncApi.getChanges(since: null)).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        response: Response(requestOptions: RequestOptions(), statusCode: 401),
      ),
    );
    await expectLater(sync().sync(), throwsA(anything));
    verify(() => flat.forget()).called(1);
    expect(container.read(sessionControllerProvider).value, isNull);
  });
}
