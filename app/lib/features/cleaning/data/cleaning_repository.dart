import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/cached_value.dart';

/// Putzplan and Strichliste. The server owns the rules (due dates, rotation,
/// rounds, tally periods), so the app caches the whole overview as one JSON
/// blob and refetches it after every change. Errors come out as [ApiException].
class CleaningRepository {
  CleaningRepository(this._api, this._db);

  final FlatzhareApi _api;
  final AppDatabase _db;

  static const _key = 'cleaning.overview';

  /// The overview in memory, from the local cache at start and from the API
  /// after that. `null` until one of them answered.
  late final _overview = CachedValue<CleaningOverview>(
    read: _load,
    write: (o) => _db.setMeta(_key, jsonEncode(o.toJson())),
    cleared: _db.cleared,
  );

  /// The overview, updated on every change.
  Stream<CleaningOverview?> watch() => _overview.watch();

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
    final overview = await guardApi(() => _api.cleaning.getCleaning());
    if (_pending > 0 || seen != _changes) return;
    _overview.set(overview);
  }

  /// Adds a plan, or saves [before] with the fields of [request].
  Future<CleaningPlan> savePlan(
    CleaningPlan? before,
    CleaningPlanRequest request,
  ) => _change(
    () => before == null
        ? _api.cleaning.createCleaningPlan(body: request)
        : _api.cleaning.updateCleaningPlan(
            planId: before.id,
            ifMatch: '${before.version}',
            body: request,
          ),
  );

  Future<void> deletePlan(CleaningPlan plan) => _change(
    () => _api.cleaning.deleteCleaningPlan(
      planId: plan.id,
      ifMatch: '${plan.version}',
    ),
  );

  /// Marks [task] done by [memberId] (me when null). Returns the new plan; the
  /// task's `lastCompletionId` is what [undo] takes.
  Future<CleaningPlan> complete(CleaningTask task, {String? memberId}) =>
      _change(
        () => _api.cleaning.completeCleaningTask(
          taskId: task.id,
          ifMatch: '${task.version}',
          body: memberId == null
              ? null
              : CompleteTaskRequest(memberId: memberId),
        ),
      );

  /// Rotation only: [memberId] does it (take over / hand over).
  Future<CleaningPlan> undo(String completionId) => _change(
    () => _api.cleaning.undoCleaningCompletion(completionId: completionId),
  );

  /// Who did what in the last [days] days, with each member's fair share.
  /// Not cached: it is only shown on its own screen.
  Future<CleaningHistory> history(int days) =>
      guardApi(() => _api.cleaning.getCleaningHistory(days: days));

  /// Adds a tally list, or saves [before].
  Future<Tally> saveTally(Tally? before, TallyRequest request) => _change(
    () => before == null
        ? _api.cleaning.createTally(body: request)
        : _api.cleaning.updateTally(
            tallyId: before.id,
            ifMatch: '${before.version}',
            body: request,
          ),
  );

  Future<void> deleteTally(Tally tally) => _change(
    () => _api.cleaning.deleteTally(
      tallyId: tally.id,
      ifMatch: '${tally.version}',
    ),
  );

  /// Starts everyone's count again at zero; earlier strokes stop counting.
  Future<void> resetTally(Tally tally) => _change(
    () => _api.cleaning.resetTally(
      tallyId: tally.id,
      ifMatch: '${tally.version}',
    ),
  );

  /// Adds a stroke for [memberId] (me when null).
  Future<void> addMark(Tally tally, {String? memberId}) => _change(
    () => _api.cleaning.addTallyMark(
      tallyId: tally.id,
      body: memberId == null ? null : TallyMarkRequest(memberId: memberId),
    ),
  );

  /// Takes back the latest stroke of [memberId] (me when null) that counts.
  Future<void> removeMark(Tally tally, {String? memberId}) => _change(
    () => _api.cleaning.removeTallyMark(
      tallyId: tally.id,
      body: memberId == null ? null : TallyMarkRequest(memberId: memberId),
    ),
  );

  /// Runs a change, then refetches the overview (a "done" can move other
  /// tasks to other people). A conflict or a "gone" still refetches.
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
      _overview.set(await guardApi(() => _api.cleaning.getCleaning()));
    } on ApiException {
      // Offline: the next sync catches up.
    }
  }

  Future<CleaningOverview?> _load() async {
    final json = await _db.readMeta(_key);
    if (json == null) return null;
    try {
      return CleaningOverview.fromJson(
        jsonDecode(json) as Map<String, Object?>,
      );
    } on Object {
      return null; // An older app version's cache: wait for the next fetch.
    }
  }
}

final cleaningRepositoryProvider = Provider<CleaningRepository>((ref) {
  final repo = CleaningRepository(
    ref.watch(apiProvider),
    ref.watch(appDatabaseProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// The Putzplan overview for the tab.
final cleaningOverviewProvider = StreamProvider<CleaningOverview?>(
  (ref) => ref.watch(cleaningRepositoryProvider).watch(),
);

/// The Putzplan history for the last N days (28, 91 or 365).
final cleaningHistoryProvider = FutureProvider.autoDispose
    .family<CleaningHistory, int>(
      (ref, days) => ref.watch(cleaningRepositoryProvider).history(days),
    );
