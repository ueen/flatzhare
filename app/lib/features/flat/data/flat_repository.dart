import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/db/app_database.dart';
import '../../../core/storage/session_storage.dart';

/// Flat, members and the device's membership. The only place that talks to the
/// flat/members API; every error comes out as an [ApiException].
class FlatRepository {
  FlatRepository(this._api, this._storage, this._db);

  final FlatzhareApi _api;
  final SessionStorage _storage;
  final AppDatabase _db;

  Future<bool> hasSession() async => await _storage.readToken() != null;

  Future<FlatState?> cachedState() => _storage.readState();

  /// Asks the server for a fresh 4-word code, held for this device for a while.
  /// The code is the invite; the user sees it before creating the flat.
  Future<CodeReservation> reserveCode() =>
      _guard(() => _api.flat.reserveFlatCode());

  /// Creates a flat with a [code] from [reserveCode] and a display [name].
  /// An expired reservation throws a conflict with code `code_expired`.
  Future<FlatState> create({
    required String code,
    required String name,
    required String memberName,
  }) async {
    final session = await _guard(
      () => _api.flat.createFlat(
        body: CreateFlatRequest(code: code, name: name, memberName: memberName),
      ),
    );
    return _start(session);
  }

  Future<FlatState> join({
    required String code,
    required String memberName,
  }) async {
    final session = await _guard(
      () => _api.flat.joinFlat(
        body: JoinFlatRequest(code: code, memberName: memberName),
      ),
    );
    return _start(session);
  }

  Future<FlatState> fetch() async {
    final state = await _guard(() => _api.flat.getFlat());
    await _storage.saveState(state);
    return state;
  }

  /// Renames the flat (display only; the invite code stays).
  Future<Flat> rename(String name, {required int version}) => _guard(
    () => _api.flat.updateFlat(
      body: UpdateFlatRequest(name: name),
      ifMatch: '$version',
    ),
  );

  Future<FlatCode> rotateCode() => _guard(() => _api.flat.rotateFlatCode());

  Future<Member> updateMember(
    String memberId,
    UpdateMemberRequest body, {
    required int version,
  }) => _guard(
    () => _api.members.updateMember(
      memberId: memberId,
      body: body,
      ifMatch: '$version',
    ),
  );

  Future<void> removeMember(String memberId) =>
      _guard(() => _api.members.removeMember(memberId: memberId));

  Future<void> saveState(FlatState state) => _storage.saveState(state);

  /// Forgets the flat on this device (after leaving, or when the token was
  /// revoked), including everything cached from it.
  Future<void> forget() async {
    await _storage.clear();
    await _db.clearAll();
  }

  Future<FlatState> _start(Session session) async {
    // Nothing from an earlier flat may leak into this one.
    await _db.clearAll();
    await _storage.saveToken(session.token);
    await _storage.saveState(session.state);
    return session.state;
  }

  static Future<T> _guard<T>(Future<T> Function() call) => guardApi(call);
}

final flatRepositoryProvider = Provider<FlatRepository>(
  (ref) => FlatRepository(
    ref.watch(apiProvider),
    ref.watch(sessionStorageProvider),
    ref.watch(appDatabaseProvider),
  ),
);
