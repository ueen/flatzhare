import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../cleaning/data/cleaning_repository.dart';
import '../../flat/application/session_controller.dart';
import '../../info/application/vault_controller.dart';
import '../../money/data/money_repository.dart';
import '../../todos/data/todo_repository.dart';

/// Keeps the app fresh: asks the cheap `GET /v1/flat/changes?since=<cursor>`
/// what changed and refetches only those parts. The first call (no cursor yet)
/// refetches everything, so opening the app always shows fresh data.
///
/// Each part is fetched on its own, so one failing part does not hold back the
/// others. A part that failed is fetched again on the next sync, and so is a
/// tab that still shows nothing (its local cache may not have answered), even
/// if the server says it did not change.
class SyncController {
  SyncController(this._ref);

  final Ref _ref;
  int? _cursor;
  Set<ChangeScope> _failed = {};
  Future<void>? _running;

  /// One sync at a time: callers during a running sync share it.
  Future<void> sync() => _running ??= _sync().whenComplete(() {
    _running = null;
  });

  /// Pull-to-refresh: forget the cursor and refetch everything.
  Future<void> syncAll() async {
    try {
      await _running;
    } on Object {
      // Whatever it was, the full sync below tries again.
    }
    _cursor = null;
    await sync();
  }

  Future<void> _sync() async {
    try {
      final api = _ref.read(apiProvider);
      final changes = await guardApi(() => api.sync.getChanges(since: _cursor));
      final todos = _ref.read(todoRepositoryProvider);
      final money = _ref.read(moneyRepositoryProvider);
      final cleaning = _ref.read(cleaningRepositoryProvider);
      final empty = {
        if (todos.isEmpty) ChangeScope.todos,
        if (money.isEmpty) ChangeScope.money,
        if (cleaning.isEmpty) ChangeScope.cleaning,
      };
      final due = {...changes.changed, ..._failed, ...empty};

      final failed = <ChangeScope>{};
      (Object, StackTrace)? firstError;
      Future<void> fetch(ChangeScope scope, Future<void> Function() refresh) =>
          Future<void>.sync(refresh).catchError((Object e, StackTrace s) {
            failed.add(scope);
            // A revoked token wins: it ends the session below.
            final revoked =
                e is ApiException && e.kind == ApiErrorKind.unauthorized;
            if (firstError == null || revoked) firstError = (e, s);
          });

      await Future.wait([
        for (final scope in due)
          switch (scope) {
            ChangeScope.flat => fetch(
              scope,
              _ref.read(sessionControllerProvider.notifier).refresh,
            ),
            ChangeScope.todos => fetch(scope, todos.refresh),
            ChangeScope.money => fetch(scope, money.refresh),
            ChangeScope.cleaning => fetch(scope, cleaning.refresh),
            ChangeScope.vault => fetch(
              scope,
              _ref.read(vaultControllerProvider.notifier).refresh,
            ),
            ChangeScope.$unknown => Future<void>.value(),
          },
      ]);
      _cursor = changes.cursor;
      _failed = failed;
      if (firstError case (final error, final stack)) {
        Error.throwWithStackTrace(error, stack);
      }
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.unauthorized) {
        _cursor = null;
        _failed = {};
        await _ref.read(sessionControllerProvider.notifier).expire(e);
      }
      rethrow;
    }
  }
}

final syncControllerProvider = Provider<SyncController>(SyncController.new);
