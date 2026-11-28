import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/features/flat/data/flat_repository.dart';
import 'package:flatzhare/features/money/data/money_repository.dart';
import 'package:flatzhare/features/sync/application/sync_controller.dart';
import 'package:flatzhare/features/todos/data/todo_repository.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mocktail/mocktail.dart';

class MockFlatRepository extends Mock implements FlatRepository {}

class MockTodoRepository extends Mock implements TodoRepository {}

class MockMoneyRepository extends Mock implements MoneyRepository {}

class MockSyncController extends Mock implements SyncController {}

/// Overrides for pumping the whole app: [repo] for the flat, no network sync,
/// and an empty to-do list (or [todos]).
List<Override> appOverrides(
  FlatRepository repo, {
  List<Todo> todos = const [],
  MoneyOverview? money,
  MoneyRepository? moneyRepo,
}) {
  final sync = MockSyncController();
  when(sync.sync).thenAnswer((_) async {});
  when(sync.syncAll).thenAnswer((_) async {});
  return [
    flatRepositoryProvider.overrideWithValue(repo),
    syncControllerProvider.overrideWithValue(sync),
    todoListProvider.overrideWith(
      (ref) => Stream.value(TodoList(items: todos, doneRetentionDays: 7)),
    ),
    moneyOverviewProvider.overrideWith((ref) => Stream.value(money)),
    if (moneyRepo != null) moneyRepositoryProvider.overrideWithValue(moneyRepo),
  ];
}

final _t = DateTime.utc(2026, 11, 27);

Member member(String id, String name, {int version = 1}) => Member(
  id: id,
  name: name,
  status: MemberStatus.present,
  awayFrom: null,
  awayUntil: null,
  joinedAt: _t,
  updatedAt: _t,
  version: version,
);

FlatState flatState({
  String code = 'tulip-otter-maple-crane',
  String name = 'Sunny Side',
  int version = 1,
}) => FlatState(
  meId: 'me',
  flat: Flat(
    id: 'flat',
    name: name,
    code: code,
    joinUrl: 'https://flatzhare.test/join/$code',
    createdAt: _t,
    updatedAt: _t,
    version: version,
  ),
  members: [member('me', 'Anna'), member('jonas', 'Jonas')],
);

CodeReservation reservation(String code) =>
    CodeReservation(code: code, expiresAt: _t.add(const Duration(hours: 1)));

Todo todo(
  String id,
  String text, {
  bool priority = false,
  DateTime? createdAt,
  DateTime? doneAt,
  String? createdBy = 'me',
  String? doneBy,
  int version = 1,
}) => Todo(
  id: id,
  text: text,
  priority: priority,
  createdBy: createdBy,
  createdAt: createdAt ?? _t,
  updatedAt: createdAt ?? _t,
  doneAt: doneAt,
  doneBy: doneBy ?? (doneAt == null ? null : 'me'),
  version: version,
);

MoneyOverview moneyOverview({
  List<Balance> balances = const [],
  List<Transfer> transfers = const [],
  List<Expense> expenses = const [],
  List<Settlement> settlements = const [],
}) => MoneyOverview(
  people: const [
    Person(id: 'me', name: 'Anna', removed: false),
    Person(id: 'jonas', name: 'Jonas', removed: false),
  ],
  balances: balances,
  transfers: transfers,
  expenses: expenses,
  fixedCosts: const [],
  settlements: settlements,
  activity: const [],
);

Expense expense(
  String id,
  String title,
  int cents, {
  String paidBy = 'me',
  List<String> split = const ['me', 'jonas'],
  String spentOn = '2026-11-27',
  int version = 1,
}) {
  final shares = <ExpenseShare>[];
  final base = cents ~/ split.length;
  for (var i = 0; i < split.length; i++) {
    shares.add(
      ExpenseShare(
        memberId: split[i],
        shareCents: base + (i < cents - base * split.length ? 1 : 0),
      ),
    );
  }
  return Expense(
    id: id,
    title: title,
    amountCents: cents,
    paidBy: paidBy,
    shares: shares,
    spentOn: spentOn,
    fixedCostId: null,
    period: null,
    createdBy: 'me',
    createdAt: _t,
    updatedAt: _t,
    version: version,
  );
}

Settlement settlement(String id, String from, String to, int cents) =>
    Settlement(
      id: id,
      fromId: from,
      toId: to,
      amountCents: cents,
      createdBy: 'me',
      createdAt: _t,
      version: 1,
    );
