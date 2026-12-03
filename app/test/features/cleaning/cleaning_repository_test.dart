import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/core/db/app_database.dart';
import 'package:flatzhare/features/cleaning/data/cleaning_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

class _MockApi extends Mock implements FlatzhareApi {}

class _MockCleaning extends Mock implements CleaningClient {}

DioException _status(int code) => DioException(
  requestOptions: RequestOptions(),
  response: Response(requestOptions: RequestOptions(), statusCode: code),
);

void main() {
  late AppDatabase db;
  late _MockCleaning cleaning;
  late CleaningRepository repo;

  setUpAll(() {
    registerFallbackValue(
      const CleaningPlanRequest(
        name: '',
        mode: CleaningMode.rotation,
        tasks: [],
      ),
    );
    registerFallbackValue(const CompleteTaskRequest(memberId: ''));
    registerFallbackValue(const TallyMarkRequest(memberId: ''));
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cleaning = _MockCleaning();
    final api = _MockApi();
    when(() => api.cleaning).thenReturn(cleaning);
    repo = CleaningRepository(api, db);
  });

  tearDown(() => db.close());

  void serverHas(CleaningOverview o) =>
      when(cleaning.getCleaning).thenAnswer((_) async => o);

  test('nothing cached until the first fetch, then the overview', () async {
    expect(await repo.watch().first, isNull);
    final o = cleaningOverview(
      plans: [
        cleaningPlan('p', 'Weekly', [cleaningTask('t', 'Clean the bathroom')]),
      ],
      tallies: [
        tally('d', 'Dishes', counts: const {'me': 2}),
      ],
    );
    serverHas(o);
    await repo.refresh();
    expect(await repo.watch().first, o);
  });

  test('done sends If-Match and only names someone else', () async {
    serverHas(cleaningOverview());
    final task = cleaningTask('t', 'Clean the bathroom', version: 4);
    final plan = cleaningPlan('p', 'Weekly', [task]);
    when(
      () => cleaning.completeCleaningTask(
        taskId: any(named: 'taskId'),
        ifMatch: any(named: 'ifMatch'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => plan);

    await repo.complete(task);
    verify(
      () => cleaning.completeCleaningTask(taskId: 't', ifMatch: '4'),
    ).called(1);
    await repo.complete(task, memberId: 'jonas');
    verify(
      () => cleaning.completeCleaningTask(
        taskId: 't',
        ifMatch: '4',
        body: const CompleteTaskRequest(memberId: 'jonas'),
      ),
    ).called(1);
    verify(cleaning.getCleaning).called(2);
  });

  test('a +1 returns the mark id for undo', () async {
    serverHas(cleaningOverview());
    final dishes = tally('d', 'Dishes');
    when(
      () => cleaning.addTallyMark(
        tallyId: any(named: 'tallyId'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((_) async => TallyMarkResult(markId: 'm1', tally: dishes));
    when(
      () => cleaning.undoTallyMark(markId: any(named: 'markId')),
    ).thenAnswer((_) async => dishes);

    expect(await repo.addMark(dishes, memberId: 'jonas'), 'm1');
    await repo.undoMark('m1');
    verify(() => cleaning.undoTallyMark(markId: 'm1')).called(1);
  });

  test('a conflict refetches, then reports it', () async {
    final fresh = cleaningOverview(
      plans: [cleaningPlan('p', 'Weekly', const [], version: 2)],
    );
    serverHas(fresh);
    when(
      () => cleaning.updateCleaningPlan(
        planId: any(named: 'planId'),
        ifMatch: any(named: 'ifMatch'),
        body: any(named: 'body'),
      ),
    ).thenThrow(_status(409));

    await expectLater(
      repo.savePlan(
        cleaningPlan('p', 'Weekly', const []),
        const CleaningPlanRequest(
          name: 'Weekly',
          mode: CleaningMode.pool,
          tasks: [],
        ),
      ),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.conflict,
        ),
      ),
    );
    expect(await repo.watch().first, fresh);
  });
}
