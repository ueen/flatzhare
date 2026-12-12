import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/cached_value.dart';

/// Money: the server owns the numbers (shares, balances, the settle-up
/// suggestion, what everyone pays for fixed costs), so the app keeps the whole overview it
/// returns as one cached JSON blob and refetches it after every change.
/// Every error comes out as an [ApiException].
class MoneyRepository {
  MoneyRepository(this._api, this._db);

  final FlatzhareApi _api;
  final AppDatabase _db;

  static const _key = 'money.overview';

  /// The overview in memory, from the local cache at start and from the API
  /// after that. `null` until one of them answered.
  late final _overview = CachedValue<MoneyOverview>(
    read: _load,
    write: (o) => _db.setMeta(_key, jsonEncode(o.toJson())),
    cleared: _db.cleared,
  );

  /// The overview, updated on every change.
  Stream<MoneyOverview?> watch() => _overview.watch();

  /// Whether nothing is shown yet, so a sync fetches it even if unchanged.
  bool get isEmpty => _overview.value == null;

  @visibleForTesting
  Future<void> flush() => _overview.flush();

  Future<void> dispose() => _overview.dispose();

  /// Changes running, and a counter that moves on every start and end of
  /// one. A background fetch that overlaps a change may be older than the
  /// change's own refetch, so it is dropped.
  int _pending = 0;
  int _changes = 0;

  Future<void> refresh() async {
    final seen = _changes;
    final overview = await guardApi(() => _api.money.getMoney());
    if (_pending > 0 || seen != _changes) return;
    _overview.set(overview);
  }

  Future<Expense> addExpense({
    required String title,
    required int amountCents,
    required String paidBy,
    required List<String> splitBetween,
    List<ExpenseShare>? shares,
    required Date spentOn,
  }) => _change(
    () => _api.money.createExpense(
      body: CreateExpenseRequest(
        title: title,
        amountCents: amountCents,
        paidBy: paidBy,
        splitBetween: splitBetween,
        shares: shares,
        spentOn: spentOn,
      ),
    ),
  );

  /// [shares], when given, are set by hand (an unequal split) and win over
  /// [splitBetween].
  Future<Expense> updateExpense(
    Expense before, {
    required String title,
    required int amountCents,
    required String paidBy,
    required List<String> splitBetween,
    List<ExpenseShare>? shares,
    required Date spentOn,
  }) => _change(
    () => _api.money.updateExpense(
      expenseId: before.id,
      ifMatch: '${before.version}',
      body: UpdateExpenseRequest(
        title: title,
        amountCents: amountCents,
        paidBy: paidBy,
        splitBetween: splitBetween,
        shares: shares,
        spentOn: spentOn,
      ),
    ),
  );

  Future<void> deleteExpense(Expense expense) => _change(
    () => _api.money.deleteExpense(
      expenseId: expense.id,
      ifMatch: '${expense.version}',
    ),
  );

  /// Undo for [deleteExpense]: books the same expense again (with a new id).
  Future<Expense> restoreExpense(Expense e) => addExpense(
    title: e.title,
    amountCents: e.amountCents,
    paidBy: e.paidBy,
    splitBetween: [for (final s in e.shares) s.memberId],
    shares: e.shares,
    spentOn: e.spentOn,
  );

  /// Adds a fixed cost, or saves [before] with the fields of [request].
  Future<FixedCost> saveFixedCost(
    FixedCost? before,
    FixedCostRequest request,
  ) => _change(
    () => before == null
        ? _api.money.createFixedCost(body: request)
        : _api.money.updateFixedCost(
            fixedCostId: before.id,
            ifMatch: '${before.version}',
            body: request,
          ),
  );

  Future<void> deleteFixedCost(FixedCost cost) => _change(
    () => _api.money.deleteFixedCost(
      fixedCostId: cost.id,
      ifMatch: '${cost.version}',
    ),
  );

  /// Sets how the flat splits its fixed costs. [before] is the current split
  /// (version 0 when the flat never set one).
  Future<FixedSplit> saveFixedSplit(
    FixedSplit before,
    CostSplit split,
    int bufferCents,
  ) => _change(
    () => _api.money.putFixedSplit(
      ifMatch: '${before.version}',
      body: FixedSplitRequest(split: split, bufferCents: bufferCents),
    ),
  );

  /// Records that [transfer] was paid ("Mark as paid").
  Future<Settlement> settle(Transfer transfer) => _change(
    () => _api.money.createSettlement(
      body: SettlementRequest(
        fromId: transfer.fromId,
        toId: transfer.toId,
        amountCents: transfer.amountCents,
      ),
    ),
  );

  Future<void> deleteSettlement(Settlement settlement) => _change(
    () => _api.money.deleteSettlement(
      settlementId: settlement.id,
      ifMatch: '${settlement.version}',
    ),
  );

  /// Runs a change, then refetches the overview: any change moves balances.
  /// A conflict or a "gone" still refetches, so the screen shows the truth.
  Future<T> _change<T>(Future<T> Function() call) async {
    _pending++;
    _changes++;
    try {
      final result = await guardApi(call);
      await _tryRefresh();
      return result;
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.conflict || e.kind == ApiErrorKind.notFound) {
        await _tryRefresh();
      }
      rethrow;
    } finally {
      _pending--;
      _changes++;
    }
  }

  /// The change's own refetch: newer than any fetch that overlapped it.
  Future<void> _tryRefresh() async {
    try {
      _overview.set(await guardApi(() => _api.money.getMoney()));
    } on ApiException {
      // Offline: the next sync catches up.
    }
  }

  Future<MoneyOverview?> _load() async {
    final json = await _db.readMeta(_key);
    if (json == null) return null;
    try {
      return MoneyOverview.fromJson(jsonDecode(json) as Map<String, Object?>);
    } on Object {
      return null; // An older app version's cache: wait for the next fetch.
    }
  }
}

final moneyRepositoryProvider = Provider<MoneyRepository>((ref) {
  final repo = MoneyRepository(
    ref.watch(apiProvider),
    ref.watch(appDatabaseProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// The money overview for the tab.
final moneyOverviewProvider = StreamProvider<MoneyOverview?>(
  (ref) => ref.watch(moneyRepositoryProvider).watch(),
);
