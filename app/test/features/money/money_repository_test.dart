import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flatzhare/core/api/api_exception.dart';
import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/core/db/app_database.dart';
import 'package:flatzhare/features/money/data/money_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../fakes.dart';

class _MockApi extends Mock implements FlatzhareApi {}

class _MockMoney extends Mock implements MoneyClient {}

DioException _status(int code) => DioException(
  requestOptions: RequestOptions(),
  response: Response(requestOptions: RequestOptions(), statusCode: code),
);

void main() {
  late AppDatabase db;
  late _MockMoney money;
  late MoneyRepository repo;

  setUpAll(() {
    registerFallbackValue(
      const CreateExpenseRequest(
        title: '',
        amountCents: 1,
        paidBy: '',
        splitBetween: [],
        spentOn: '',
      ),
    );
    registerFallbackValue(
      const SettlementRequest(fromId: '', toId: '', amountCents: 1),
    );
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    money = _MockMoney();
    final api = _MockApi();
    when(() => api.money).thenReturn(money);
    repo = MoneyRepository(api, db);
  });

  tearDown(() => db.close());

  void serverHas(MoneyOverview o) =>
      when(money.getMoney).thenAnswer((_) async => o);

  test(
    'nothing cached until the first fetch, then the whole overview',
    () async {
      expect(await repo.watch().first, isNull);
      final o = moneyOverview(
        balances: const [
          Balance(memberId: 'me', balanceCents: 500),
          Balance(memberId: 'jonas', balanceCents: -500),
        ],
        transfers: const [
          Transfer(fromId: 'jonas', toId: 'me', amountCents: 500),
        ],
        expenses: [expense('e', 'Groceries', 1000)],
      );
      serverHas(o);
      await repo.refresh();
      expect(await repo.watch().first, o);
    },
  );

  test('a change refetches the overview', () async {
    serverHas(moneyOverview());
    await repo.refresh();
    final e = expense('e', 'Groceries', 1000);
    when(
      () => money.createExpense(body: any(named: 'body')),
    ).thenAnswer((_) async => e);
    serverHas(moneyOverview(expenses: [e]));

    await repo.addExpense(
      title: 'Groceries',
      amountCents: 1000,
      paidBy: 'me',
      splitBetween: const ['jonas', 'me'],
      spentOn: '2026-11-27',
    );
    expect((await repo.watch().first)!.expenses, [e]);
  });

  test('settle posts the transfer; undo deletes it with If-Match', () async {
    serverHas(moneyOverview());
    await repo.refresh();
    const t = Transfer(fromId: 'jonas', toId: 'me', amountCents: 500);
    final s = settlement('s', 'jonas', 'me', 500);
    when(
      () => money.createSettlement(body: any(named: 'body')),
    ).thenAnswer((_) async => s);
    when(
      () => money.deleteSettlement(
        settlementId: any(named: 'settlementId'),
        ifMatch: any(named: 'ifMatch'),
      ),
    ).thenAnswer((_) async {});

    expect(await repo.settle(t), s);
    verify(
      () => money.createSettlement(
        body: const SettlementRequest(
          fromId: 'jonas',
          toId: 'me',
          amountCents: 500,
        ),
      ),
    ).called(1);
    await repo.deleteSettlement(s);
    verify(
      () => money.deleteSettlement(settlementId: 's', ifMatch: '1'),
    ).called(1);
  });

  test('restore books the same expense again, with its shares', () async {
    serverHas(moneyOverview());
    final e = expense('e', 'Pizza', 2400, paidBy: 'jonas');
    when(
      () => money.createExpense(body: any(named: 'body')),
    ).thenAnswer((_) async => e.copyWith(id: 'n'));

    await repo.restoreExpense(e);
    verify(
      () => money.createExpense(
        body: CreateExpenseRequest(
          title: 'Pizza',
          amountCents: 2400,
          paidBy: 'jonas',
          splitBetween: const ['me', 'jonas'],
          shares: e.shares,
          spentOn: '2026-11-27',
        ),
      ),
    ).called(1);
  });

  test('a conflict still refetches, so the screen shows the truth', () async {
    serverHas(moneyOverview());
    await repo.refresh();
    final e = expense('e', 'Groceries', 1000, version: 3);
    when(
      () => money.deleteExpense(
        expenseId: any(named: 'expenseId'),
        ifMatch: any(named: 'ifMatch'),
      ),
    ).thenThrow(_status(409));
    final theirs = e.copyWith(title: 'Food', version: 4);
    serverHas(moneyOverview(expenses: [theirs]));

    await expectLater(
      repo.deleteExpense(e),
      throwsA(
        isA<ApiException>().having(
          (x) => x.kind,
          'kind',
          ApiErrorKind.conflict,
        ),
      ),
    );
    verify(() => money.deleteExpense(expenseId: 'e', ifMatch: '3')).called(1);
    expect((await repo.watch().first)!.expenses, [theirs]);
  });

  test(
    'offline after a change keeps the old cache and still succeeds',
    () async {
      final before = moneyOverview();
      serverHas(before);
      await repo.refresh();
      when(
        () => money.createSettlement(body: any(named: 'body')),
      ).thenAnswer((_) async => settlement('s', 'jonas', 'me', 5));
      when(
        money.getMoney,
      ).thenThrow(DioException(requestOptions: RequestOptions()));

      await repo.settle(
        const Transfer(fromId: 'jonas', toId: 'me', amountCents: 5),
      );
      expect(await repo.watch().first, before);
    },
  );
}
