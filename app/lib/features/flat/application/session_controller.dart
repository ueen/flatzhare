import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/storage/session_storage.dart';
import '../../info/application/vault_controller.dart';
import '../data/flat_repository.dart';

/// The flat this device belongs to: `null` = not in a flat yet.
///
/// Starts from the cached state right away (fast start, works offline) and
/// refreshes from the API in the background; without a cache it waits for
/// the API. A revoked token (someone removed this member) drops the session.
class SessionController extends AsyncNotifier<FlatState?> {
  FlatRepository get _repo => ref.read(flatRepositoryProvider);

  @override
  Future<FlatState?> build() async {
    final repo = ref.watch(flatRepositoryProvider);
    if (!await repo.hasSession()) return null;
    final cached = await repo.cachedState();
    if (cached != null) {
      // A slow or unreachable server must not keep the app on a spinner.
      unawaited(_refreshAfterStart(repo));
      return cached;
    }
    try {
      return await repo.fetch();
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.unauthorized) {
        await repo.forget();
        ref.read(sessionEndProvider.notifier).set(SessionEnd.of(e));
        return null;
      }
      rethrow;
    }
  }

  /// Replaces the cached state shown at the start with the API's. Offline
  /// the cache stays (the sync tries again); a revoked token ends the
  /// session, and an app that is too old says so instead of the cache.
  Future<void> _refreshAfterStart(FlatRepository repo) async {
    // Let build() hand out the cached state first.
    await Future<void>.delayed(Duration.zero);
    if (!ref.mounted) return;
    try {
      final fresh = await repo.fetch();
      if (ref.mounted && state.value != null) state = AsyncData(fresh);
    } on ApiException catch (e, stack) {
      if (!ref.mounted) return;
      if (e.kind == ApiErrorKind.unauthorized) {
        await expire(e);
      } else if (e.kind == ApiErrorKind.updateRequired) {
        state = AsyncError(e, stack);
      }
    } on Object {
      // Offline or the server is down: the cache stays.
    }
  }

  FlatState? get _current => state.value;

  Future<void> create({
    required String code,
    required String name,
    required String memberName,
    List<String> flatmates = const [],
  }) async {
    final next = await _repo.create(
      code: code,
      name: name,
      memberName: memberName,
      flatmates: flatmates,
    );
    ref.read(sessionEndProvider.notifier).set(null);
    state = AsyncData(next);
  }

  /// Joins as the flatmate [memberId] or as someone new called [memberName].
  Future<void> join({
    required String code,
    String? memberName,
    String? memberId,
  }) async {
    final next = await _repo.join(
      code: code,
      memberName: memberName,
      memberId: memberId,
    );
    ref.read(sessionEndProvider.notifier).set(null);
    state = AsyncData(next);
  }

  /// Adds a flatmate by name; they count in splits and cleaning right away.
  Future<void> addMember(String name) => _run(() async {
    final member = await _repo.addMember(name);
    final current = _current!;
    await _apply(current.copyWith(members: [...current.members, member]));
  });

  /// Reloads from the API. Errors are thrown to the caller; the current state stays.
  Future<void> refresh() => _run(() async {
    state = AsyncData(await _repo.fetch());
  });

  /// Makes a new invitation code on this device (old links stop working) and
  /// returns it.
  Future<String> rotateCode() async {
    final vault = ref.read(vaultControllerProvider.notifier);
    // Flatmates still have the old K: the new code goes to them sealed with it.
    final old = await vault.currentInvite();
    late String code;
    await _run(() async {
      code = await _repo.rotateCode();
      state = AsyncData(await _repo.fetch());
    });
    unawaited(vault.afterRotation(old));
    return code;
  }

  /// Takes [code] as the flat's current invitation code (a flatmate made a
  /// new one). False if it isn't.
  Future<bool> adoptCode(String code) async {
    await refresh();
    final flat = _current!.flat;
    final ok = await _repo.adoptCode(
      code,
      flatName: flat.name,
      codeRev: flat.codeRev,
    );
    if (ok) ref.invalidate(currentInviteProvider);
    return ok;
  }

  /// Renames the flat; the 4-word invite code does not change.
  Future<void> renameFlat(String name) => _run(() async {
    final current = _current!;
    final flat = await _repo.rename(name, version: current.flat.version);
    await _apply(current.copyWith(flat: flat));
  });

  Future<void> renameMe(String name) => renameMember(_current!.meId, name);

  /// Renames any member (everyone may edit everyone, the audit log keeps track).
  Future<void> renameMember(String memberId, String name) =>
      _updateMember(memberId, UpdateMemberRequest(name: name));

  /// Marks [memberId] away (anyone may pause anyone), optionally for a date
  /// range (inclusive, `YYYY-MM-DD`).
  Future<void> setAway(String memberId, {String? from, String? until}) =>
      _updateMember(
        memberId,
        UpdateMemberRequest(
          status: MemberStatus.away,
          awayFrom: from,
          awayUntil: until,
        ),
      );

  Future<void> setPresent(String memberId) => _updateMember(
    memberId,
    const UpdateMemberRequest(status: MemberStatus.present),
  );

  Future<void> removeMember(String memberId) => _run(() async {
    await _repo.removeMember(memberId);
    unawaited(
      ref.read(vaultControllerProvider.notifier).memberRemoved(memberId),
    );
    final current = _current!;
    await _apply(
      current.copyWith(
        members: [
          for (final m in current.members)
            if (m.id != memberId) m,
        ],
      ),
    );
  });

  /// Signs this device out and forgets the flat here; the member stays in the
  /// flat and signed in on their other devices.
  Future<void> signOut() async {
    try {
      await _repo.signOut();
    } on ApiException catch (e) {
      if (e.kind != ApiErrorKind.unauthorized) rethrow;
    }
    await _repo.forget();
    state = const AsyncData(null);
  }

  /// Leaves the flat: removes this member, which signs out all their devices,
  /// and forgets the flat here.
  Future<void> leave() async {
    final me = _current?.meId;
    if (me != null) {
      try {
        await _repo.removeMember(me);
      } on ApiException catch (e) {
        if (e.kind != ApiErrorKind.unauthorized) rethrow;
      }
    }
    await _repo.forget();
    state = const AsyncData(null);
  }

  /// This device was removed from the flat, or the flat was deleted (a call
  /// came back 401/410, the [cause]): forget it and say why on the welcome
  /// screen.
  Future<void> expire([Object? cause]) =>
      _end(cause == null ? SessionEnd.removed : SessionEnd.of(cause));

  Future<void>? _ending;

  /// Forgets the flat on this device, once: errors from requests that were
  /// still running end up here too, and must not change why it ended.
  Future<void> _end(SessionEnd why) => _ending ??= () async {
    if (state.value == null) return;
    try {
      await _repo.forget();
    } finally {
      ref.read(sessionEndProvider.notifier).set(why);
      state = const AsyncData(null);
    }
  }().whenComplete(() => _ending = null);

  /// Asks the flatmates to delete the flat (or renews this device's request).
  Future<void> requestDeletion() => _run(() async {
    await _applyFlat(await _repo.requestDeletion());
  });

  /// Withdraws this member's request, or declines a flatmate's.
  Future<void> cancelDeletion() => _run(() async {
    await _applyFlat(await _repo.cancelDeletion());
  });

  /// Deletes the flat for everyone: when this member is the only one who
  /// joined, or to confirm a flatmate's request.
  Future<void> deleteFlat() => _run(() async {
    await _repo.deleteFlat();
    await _end(SessionEnd.flatDeleted);
  });

  Future<void> _applyFlat(Flat flat) async {
    final current = _current!;
    await _apply(current.copyWith(flat: flat));
  }

  Future<void> _updateMember(String memberId, UpdateMemberRequest body) =>
      _run(() async {
        final current = _current!;
        final member = current.members.firstWhere((m) => m.id == memberId);
        final updated = await _repo.updateMember(
          memberId,
          body,
          version: member.version,
        );
        await _apply(
          current.copyWith(
            members: [
              for (final m in current.members) m.id == updated.id ? updated : m,
            ],
          ),
        );
      });

  Future<void> _apply(FlatState next) async {
    state = AsyncData(next);
    await _repo.saveState(next);
  }

  /// Runs a mutation. On 409 it refreshes before rethrowing (so a retry works);
  /// on 401 this member was removed, so the session ends.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.unauthorized) {
        await expire(e);
      } else if (e.kind == ApiErrorKind.conflict) {
        try {
          state = AsyncData(await _repo.fetch());
        } on ApiException {
          // Keep the current state; the conflict is what the user needs to see.
        }
      }
      rethrow;
    } on Object {
      // The session ended while this ran (e.g. the flat was deleted): the
      // welcome screen explains that, the half-done action doesn't matter.
      if (_current == null) return;
      rethrow;
    }
  }
}

/// Why this device is no longer in a flat, for the welcome screen. `null`
/// when it never was or the user left on purpose.
enum SessionEnd {
  removed,
  flatDeleted;

  static SessionEnd of(Object error) => ApiException.from(error).isFlatDeleted
      ? SessionEnd.flatDeleted
      : SessionEnd.removed;
}

class SessionEndNotifier extends Notifier<SessionEnd?> {
  DateTime? _endedAt;

  @override
  SessionEnd? build() => null;

  void set(SessionEnd? value) {
    if (value != null) _endedAt = DateTime.now();
    state = value;
  }

  /// The session ended a moment ago: errors from the flat's screens that
  /// arrive now are fallout, not news.
  bool get justEnded =>
      _endedAt != null &&
      DateTime.now().difference(_endedAt!) < const Duration(seconds: 10);
}

final sessionEndProvider = NotifierProvider<SessionEndNotifier, SessionEnd?>(
  SessionEndNotifier.new,
);

final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, FlatState?>(SessionController.new);

/// The invitation code this device knows, re-read whenever the flat or its
/// code revision changes. `null`: not known here (stale codes count as such).
final currentInviteProvider = FutureProvider<StoredInvite?>((ref) async {
  final key = ref.watch(
    sessionControllerProvider.select(
      (s) => (s.value?.flat.id, s.value?.flat.codeRev),
    ),
  );
  if (key.$1 == null) return null;
  final invite = await ref.watch(flatRepositoryProvider).readInvite();
  return invite?.codeRev == key.$2 ? invite : null;
});
