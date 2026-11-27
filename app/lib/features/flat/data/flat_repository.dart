import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/storage/session_storage.dart';

/// Flat, members and the device's membership. The only place that talks to the
/// flat/members API; every error comes out as an [ApiException].
class FlatRepository {
  FlatRepository(this._api, this._storage);

  final FlatzhareApi _api;
  final SessionStorage _storage;

  Future<bool> hasSession() async => await _storage.readToken() != null;

  Future<FlatState?> cachedState() => _storage.readState();

  Future<FlatState> create({
    required String flatName,
    required String memberName,
  }) async {
    final session = await _guard(
      () => _api.flat.createFlat(
        body: CreateFlatRequest(flatName: flatName, memberName: memberName),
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

  Future<Flat> rename(String name, {required int version}) => _guard(
    () => _api.flat.updateFlat(
      body: UpdateFlatRequest(name: name),
      ifMatch: '$version',
    ),
  );

  Future<FlatCode> rotateCode() => _guard(() => _api.flat.rotateFlatCode());

  Future<Member> updateMe(UpdateMeRequest body, {required int version}) =>
      _guard(() => _api.members.updateMe(body: body, ifMatch: '$version'));

  Future<void> removeMember(String memberId) =>
      _guard(() => _api.members.removeMember(memberId: memberId));

  Future<void> saveState(FlatState state) => _storage.saveState(state);

  /// Forgets the flat on this device (after leaving, or when the token was revoked).
  Future<void> forget() => _storage.clear();

  Future<FlatState> _start(Session session) async {
    await _storage.saveToken(session.token);
    await _storage.saveState(session.state);
    return session.state;
  }

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (e) {
      throw ApiException.from(e);
    }
  }
}

final flatRepositoryProvider = Provider<FlatRepository>(
  (ref) =>
      FlatRepository(ref.watch(apiProvider), ref.watch(sessionStorageProvider)),
);
