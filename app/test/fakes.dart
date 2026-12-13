import 'package:flatzhare/core/api/generated/export.dart';
import 'package:flatzhare/core/notifications/local_notifications.dart';
import 'package:flatzhare/core/settings/device_prefs.dart';
import 'package:flatzhare/core/storage/session_storage.dart';
import 'package:flatzhare/features/cleaning/application/fair_guesses.dart';
import 'package:flatzhare/features/cleaning/data/cleaning_repository.dart';
import 'package:flatzhare/features/cleaning/domain/fair_guess.dart';
import 'package:flatzhare/features/flat/application/session_controller.dart';
import 'package:flatzhare/features/flat/data/flat_repository.dart';
import 'package:flatzhare/features/flat/data/invite_key_deriver.dart';
import 'package:flatzhare/features/flat/domain/invite_keys.dart';
import 'package:flatzhare/features/info/application/vault_controller.dart';
import 'package:flatzhare/features/info/application/vault_sync.dart';
import 'package:flatzhare/features/money/data/money_repository.dart';
import 'package:flatzhare/features/money/domain/cost_split.dart';
import 'package:flatzhare/features/notifications/application/background_check.dart';
import 'package:flatzhare/features/sync/application/sync_controller.dart';
import 'package:flatzhare/features/todos/data/todo_repository.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mocktail/mocktail.dart';

class MockFlatRepository extends Mock implements FlatRepository {}

class MockTodoRepository extends Mock implements TodoRepository {}

class MockMoneyRepository extends Mock implements MoneyRepository {}

class MockCleaningRepository extends Mock implements CleaningRepository {}

class MockSyncController extends Mock implements SyncController {}

/// Fair-share guesses kept in memory; [saved] is what was stored last.
class MemoryFairGuessStore implements FairGuessStore {
  MemoryFairGuessStore([List<FairGuess>? guesses])
    : saved = guesses ?? [recentSkip()];

  List<FairGuess> saved;

  /// A question skipped yesterday: the history doesn't ask again.
  static FairGuess recentSkip() => FairGuess(
    at: DateTime.now().subtract(const Duration(days: 1)),
    guess: null,
    days: 28,
  );

  @override
  Future<List<FairGuess>> read() async => saved;

  @override
  Future<void> save(List<FairGuess> guesses) async => saved = guesses;
}

/// Device preferences kept in memory; [saved] is what was stored last.
class MemoryDevicePrefsStore implements DevicePrefsStore {
  DevicePrefs? saved;

  @override
  Future<void> save(DevicePrefs prefs) async => saved = prefs;
}

/// Overrides for pumping the whole app: [repo] for the flat, no network sync,
/// and an empty to-do list (or [todos]). New invitation codes come from
/// [codes] in order; this device knows [inviteCode] (null: it doesn't).
List<Override> appOverrides(
  FlatRepository repo, {
  List<String> codes = const ['tulip-otter-mango-crane'],
  String? inviteCode = 'tulip-otter-mango-crane',
  List<Todo> todos = const [],
  TodoRepository? todoRepo,
  MoneyOverview? money,
  MoneyRepository? moneyRepo,
  CleaningOverview? cleaning,
  CleaningRepository? cleaningRepo,
  FakeVaultController Function()? vault,
  FairGuessStore? fairGuesses,
  DevicePrefs prefs = const DevicePrefs(
    language: 'en',
    notificationsAsked: true,
  ),
  DevicePrefsStore? prefsStore,
  LocalNotifications? notifications,
  MockSyncController? syncController,
}) {
  final sync = syncController ?? MockSyncController();
  when(sync.sync).thenAnswer((_) async {});
  when(sync.syncAll).thenAnswer((_) async {});
  final queue = [...codes];
  return [
    flatRepositoryProvider.overrideWithValue(repo),
    inviteKeyDeriverProvider.overrideWithValue(fastDeriver()),
    newInviteCodeProvider.overrideWithValue(
      () => queue.length > 1 ? queue.removeAt(0) : queue.single,
    ),
    currentInviteProvider.overrideWith(
      (ref) async => inviteCode == null
          ? null
          : StoredInvite(code: inviteCode, codeRev: 1, flatKey: const [1]),
    ),
    syncControllerProvider.overrideWithValue(sync),
    localNotificationsProvider.overrideWithValue(
      notifications ?? FakeNotifications(),
    ),
    backgroundCheckProvider.overrideWithValue(const NoBackground()),
    todoListProvider.overrideWith(
      (ref) => Stream.value(TodoList(items: todos, doneRetentionDays: 7)),
    ),
    if (todoRepo != null) todoRepositoryProvider.overrideWithValue(todoRepo),
    moneyOverviewProvider.overrideWith((ref) => Stream.value(money)),
    if (moneyRepo != null) moneyRepositoryProvider.overrideWithValue(moneyRepo),
    cleaningOverviewProvider.overrideWith(
      (ref) => Stream.value(cleaning ?? cleaningOverview()),
    ),
    if (cleaningRepo != null)
      cleaningRepositoryProvider.overrideWithValue(cleaningRepo),
    vaultControllerProvider.overrideWith(vault ?? FakeVaultController.new),
    fairGuessStoreProvider.overrideWithValue(
      fairGuesses ?? MemoryFairGuessStore(),
    ),
    initialDevicePrefsProvider.overrideWithValue(prefs),
    devicePrefsStoreProvider.overrideWithValue(
      prefsStore ?? MemoryDevicePrefsStore(),
    ),
  ];
}

/// The flat info transfer without a server: shows [initial] and records
/// what was asked.
class FakeVaultController extends VaultController {
  FakeVaultController([
    this.initial = const VaultView(),
    this.askedDevices = 1,
  ]);

  final VaultView initial;

  /// What [request] answers: how many devices were asked.
  final int askedDevices;
  final calls = <String>[];

  @override
  VaultView build() => initial;

  @override
  Future<void> refresh() async => calls.add('refresh');

  @override
  Future<int> request(String address) async {
    calls.add('request $address');
    return askedDevices;
  }

  @override
  Future<void> getLatest() async => calls.add('getLatest');

  @override
  Future<void> approve(VaultAsk ask) async {
    calls.add('approve ${ask.request.id}');
    state = state.copyWith(asks: const []);
  }

  @override
  Future<void> decline(VaultAsk ask) async {
    calls.add('decline ${ask.request.id}');
    state = state.copyWith(asks: const []);
  }

  @override
  Future<void> takeOffer(VaultOffer offer) async {
    calls.add('take ${offer.id}');
    state = state.copyWith(offers: const []);
  }

  @override
  Future<void> refuseOffer(VaultOffer offer) async {
    calls.add('refuse ${offer.id}');
    state = state.copyWith(offers: const []);
  }

  @override
  Future<void> cancelMine() async {
    calls.add('cancel');
    state = state.copyWith(mine: () => null);
  }

  @override
  Future<void> changed() async => calls.add('changed');

  @override
  Future<StoredInvite?> currentInvite() async => null;

  @override
  Future<void> afterRotation(StoredInvite? old) async =>
      calls.add('afterRotation');

  @override
  Future<void> memberRemoved(String memberId) async =>
      calls.add('memberRemoved $memberId');
}

final _t = DateTime.utc(2026, 11, 27);

Member member(
  String id,
  String name, {
  int version = 1,
  bool joined = true,
  int? logins,
}) => Member(
  id: id,
  name: name,
  status: MemberStatus.present,
  awayFrom: null,
  awayUntil: null,
  joined: joined,
  logins: logins ?? (joined ? 1 : 0),
  joinedAt: _t,
  updatedAt: _t,
  version: version,
);

/// Skips Argon2id: `join` is just `join:<code>`.
InviteKeyDeriver fastDeriver() => InviteKeyDeriver(
  (code) async => InviteKeys(join: 'join:$code', flatKey: const [1, 2, 3]),
);

FlatState flatState({
  int codeRev = 1,
  String name = 'Sunny Side',
  int version = 1,
  FlatDeletion? deletion,
  List<Member>? members,
}) => FlatState(
  meId: 'me',
  flat: Flat(
    id: 'flat',
    name: name,
    codeRev: codeRev,
    deletion: deletion,
    createdAt: _t,
    updatedAt: _t,
    version: version,
  ),
  members: members ?? [member('me', 'Anna'), member('jonas', 'Jonas')],
);

JoinPreview joinPreview(
  String flatName, [
  List<JoinMember> members = const [],
]) => JoinPreview(flatName: flatName, members: members);

Todo todo(
  String id,
  String text, {
  bool priority = false,
  DateTime? createdAt,
  DateTime? doneAt,
  String? createdBy = 'me',
  String? doneBy,
  DateTime? sortAt,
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
  sortAt: sortAt,
  version: version,
);

MoneyOverview moneyOverview({
  List<Balance> balances = const [],
  List<Transfer> transfers = const [],
  List<Expense> expenses = const [],
  List<Settlement> settlements = const [],
  List<FixedCost> fixedCosts = const [],
  FixedSplit fixedSplit = const FixedSplit(
    split: CostSplit(
      mode: CostSplitMode.equal,
      totalAreaM2: null,
      equalSharePct: 50,
      members: [],
    ),
    bufferCents: 0,
    updatedAt: null,
    version: 0,
  ),
  List<FixedTotal> fixedTotals = const [],
}) => MoneyOverview(
  people: const [
    Person(id: 'me', name: 'Anna', removed: false),
    Person(id: 'jonas', name: 'Jonas', removed: false),
  ],
  balances: balances,
  transfers: transfers,
  expenses: expenses,
  fixedCosts: fixedCosts,
  fixedSplit: fixedSplit,
  fixedTotals: fixedTotals,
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

FixedCost fixedCost(
  String id,
  String title,
  int cents, {
  String paidBy = 'me',
  bool splitEqually = false,
  FixedCostInterval interval = FixedCostInterval.monthly,
  bool active = true,
  List<ExpenseShare> shares = const [],
}) => FixedCost(
  id: id,
  title: title,
  amountCents: cents,
  interval: interval,
  monthlyCents: monthlyCents(cents, interval),
  paidBy: paidBy,
  splitEqually: splitEqually,
  active: active,
  shares: shares,
  createdAt: _t,
  updatedAt: _t,
  version: 1,
);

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

const people = [
  Person(id: 'me', name: 'Anna', removed: false),
  Person(id: 'jonas', name: 'Jonas', removed: false),
];

CleaningOverview cleaningOverview({
  String today = '2026-11-27',
  List<CleaningPlan> plans = const [],
  List<Tally> tallies = const [],
}) => CleaningOverview(
  today: today,
  plans: plans,
  tallies: tallies,
  people: people,
);

CleaningTask cleaningTask(
  String id,
  String name, {
  bool small = false,
  int? weekday,
  int? intervalDays = 7,
  String dueOn = '2026-11-27',
  TaskState state = TaskState.due,
  String? assigneeId = 'me',
  String? lastDoneOn,
  String? lastDoneBy,
  String? lastCompletionId,
  int version = 1,
}) => CleaningTask(
  id: id,
  name: name,
  small: small,
  weekday: weekday,
  intervalDays: intervalDays,
  dueOn: dueOn,
  state: state,
  assigneeId: assigneeId,
  lastDoneOn: lastDoneOn,
  lastDoneBy: lastDoneBy,
  lastCompletionId: lastCompletionId,
  version: version,
);

CleaningPlan cleaningPlan(
  String id,
  String name,
  List<CleaningTask> tasks, {
  CleaningMode mode = CleaningMode.rotation,
  int version = 1,
}) => CleaningPlan(
  id: id,
  name: name,
  mode: mode,
  tasks: tasks,
  createdAt: _t,
  updatedAt: _t,
  version: version,
);

Tally tally(
  String id,
  String name, {
  Map<String, int> counts = const {'me': 0, 'jonas': 0},
  Map<String, int> previous = const {},
  TallyPeriod period = TallyPeriod.week,
  bool rolling = false,
  String periodStart = '2026-11-23',
  String? resetOn,
  int version = 1,
}) => Tally(
  id: id,
  name: name,
  period: period,
  rolling: rolling,
  resetOn: resetOn,
  periodStart: periodStart,
  periodEnd: '2026-11-29',
  counts: [
    for (final e in counts.entries) TallyCount(memberId: e.key, count: e.value),
  ],
  previousCounts: [
    for (final e in previous.entries)
      TallyCount(memberId: e.key, count: e.value),
  ],
  createdAt: _t,
  updatedAt: _t,
  version: version,
);

/// Records what the app would show or schedule.
/// The background check isn't there in tests.
class NoBackground implements BackgroundCheck {
  const NoBackground();

  @override
  Future<void> register() async {}

  @override
  Future<void> cancel() async {}
}

class FakeNotifications implements LocalNotifications {
  FakeNotifications({this.allowed = true, this.canSchedule = true});

  bool allowed;
  @override
  final bool canSchedule;
  final shown = <({int id, String title, String body})>[];
  final scheduled = <({int id, DateTime at, String title, String body})>[];
  final cancelled = <int>[];
  int cancelledAll = 0;

  @override
  Future<bool> requestPermission() async => allowed;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<void> show(
    int id, {
    required String title,
    required String body,
    required String channel,
  }) async {
    // Like the tray: a newer one with the same id replaces it.
    shown
      ..removeWhere((n) => n.id == id)
      ..add((id: id, title: title, body: body));
  }

  @override
  Future<void> schedule(
    int id,
    DateTime at, {
    required String title,
    required String body,
    required String channel,
  }) async {
    scheduled
      ..removeWhere((n) => n.id == id)
      ..add((id: id, at: at, title: title, body: body));
  }

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    shown.removeWhere((n) => n.id == id);
    scheduled.removeWhere((n) => n.id == id);
  }

  @override
  Future<void> cancelAll() async {
    cancelledAll++;
    shown.clear();
    scheduled.clear();
  }
}
