import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../cleaning/data/cleaning_repository.dart';
import '../../flat/application/session_controller.dart';
import '../../info/application/vault_controller.dart';
import '../../money/data/money_repository.dart';
import '../../todos/data/todo_repository.dart';

/// Keeps the cache fresh: asks the cheap `GET /v1/flat/changes?since=<cursor>`
/// what changed and refetches only those parts. The first call (no cursor yet)
/// refetches everything, so opening the app always shows fresh data.
class SyncController {
  SyncController(this._ref);

  final Ref _ref;
  int? _cursor;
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
      final changed = changes.changed.toSet();
      await Future.wait([
        if (changed.contains(ChangeScope.flat))
          _ref.read(sessionControllerProvider.notifier).refresh(),
        if (changed.contains(ChangeScope.todos))
          _ref.read(todoRepositoryProvider).refresh(),
        if (changed.contains(ChangeScope.money))
          _ref.read(moneyRepositoryProvider).refresh(),
        if (changed.contains(ChangeScope.cleaning))
          _ref.read(cleaningRepositoryProvider).refresh(),
        if (changed.contains(ChangeScope.vault))
          _ref.read(vaultControllerProvider.notifier).refresh(),
      ]);
      // Only move on once everything is in: a failed fetch is retried next time.
      _cursor = changes.cursor;
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.unauthorized) {
        _cursor = null;
        await _ref.read(sessionControllerProvider.notifier).expire(e);
      }
      rethrow;
    }
  }
}

final syncControllerProvider = Provider<SyncController>(SyncController.new);
