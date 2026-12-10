import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/db/app_database.dart';
import '../../../core/storage/session_storage.dart';
import '../domain/flat_code.dart';
import '../domain/invite_keys.dart';
import 'invite_key_deriver.dart';

/// Flat, members and the device's membership. The only place that talks to the
/// flat/members API; every error comes out as an [ApiException].
class FlatRepository {
  FlatRepository(this._api, this._storage, this._db, this._deriver);

  final FlatzhareApi _api;
  final InviteKeyDeriver _deriver;
  final SessionStorage _storage;
  final AppDatabase _db;

  Future<bool> hasSession() async => await _storage.readToken() != null;

  Future<FlatState?> cachedState() => _storage.readState();

  /// The invitation code this device knows, if any. It is stale when its
  /// `codeRev` differs from the flat's (someone made a new code since).
  Future<StoredInvite?> readInvite() => _storage.readInvite();

  /// Creates a flat whose invitation is [code] (made on this device with
  /// FlatCodeFormat.generate) and display [name]. [flatmates] are added by
  /// name; they pick themselves when they join. If another flat has the same
  /// code, this throws a conflict with code `code_taken`: pick new words.
  Future<FlatState> create({
    required String code,
    required String name,
    required String memberName,
    List<String> flatmates = const [],
  }) async {
    final keys = await _deriver.derive(code);
    final session = await _guard(
      () => _api.flat.createFlat(
        body: CreateFlatRequest(
          join: keys.join,
          name: name,
          memberName: memberName,
          flatmates: flatmates.isEmpty ? null : flatmates,
        ),
      ),
    );
    return _start(session, code, keys);
  }

  /// The flat's name and the flatmates who haven't joined yet. [code] must be
  /// normalised; the slow part (deriving) is remembered for [join].
  Future<JoinPreview> previewJoin(String code) async {
    final keys = await _deriver.derive(code);
    return _guard(
      () => _api.flat.previewJoin(body: JoinPreviewRequest(join: keys.join)),
    );
  }

  /// Takes [code] (normalised) as this flat's current invitation code, after
  /// a flatmate made a new one and told it. False if it isn't the current
  /// code of the flat called [flatName].
  Future<bool> adoptCode(
    String code, {
    required String flatName,
    required int codeRev,
  }) async {
    final JoinPreview preview;
    try {
      preview = await previewJoin(code);
    } on ApiException catch (e) {
      if (e.kind == ApiErrorKind.notFound) return false;
      rethrow;
    }
    if (preview.flatName != flatName) return false;
    final keys = await _deriver.derive(code);
    await _storage.saveInvite(
      StoredInvite(code: code, codeRev: codeRev, flatKey: keys.flatKey),
    );
    return true;
  }

  /// Joins as the flatmate [memberId] (from [previewJoin]) or, without it, as
  /// someone new called [memberName].
  Future<FlatState> join({
    required String code,
    String? memberName,
    String? memberId,
  }) async {
    final keys = await _deriver.derive(code);
    final session = await _guard(
      () => _api.flat.joinFlat(
        body: JoinFlatRequest(
          join: keys.join,
          memberName: memberName,
          memberId: memberId,
        ),
      ),
    );
    return _start(session, code, keys);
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

  /// The flat's data as a backup: what members typed in, no history.
  Future<FlatBackup> exportBackup() => _guard(() => _api.flat.getFlatBackup());

  /// Replaces the to-dos, cleaning and money with [backup]. Members are
  /// matched by name; nobody is removed.
  Future<BackupRestoreResult> restoreBackup(FlatBackup backup) =>
      _guard(() => _api.flat.restoreFlatBackup(body: backup));

  /// Makes a new invitation code on this device and gives the server only its
  /// `join` value. Old codes and links stop working; members stay. Returns
  /// the new code.
  Future<String> rotateCode() async {
    for (var attempt = 1; ; attempt++) {
      final code = FlatCodeFormat.generate();
      final keys = await _deriver.derive(code);
      try {
        final rev = await _guard(
          () => _api.flat.rotateFlatCode(body: JoinValue(join: keys.join)),
        );
        await _storage.saveInvite(
          StoredInvite(code: code, codeRev: rev.codeRev, flatKey: keys.flatKey),
        );
        return code;
      } on ApiException catch (e) {
        // Another flat has these words (rare): try others.
        if (!e.isCodeTaken || attempt == 3) rethrow;
      }
    }
  }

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

  /// Adds a flatmate by name who doesn't have the app yet.
  Future<Member> addMember(String name) =>
      _guard(() => _api.members.addMember(body: AddMemberRequest(name: name)));

  Future<void> removeMember(String memberId) =>
      _guard(() => _api.members.removeMember(memberId: memberId));

  /// Signs this device out; the member stays in the flat and on their other
  /// devices.
  Future<void> signOut() => _guard(() => _api.members.signOut());

  /// Deletes the flat for everyone (alone, or confirming a flatmate's request).
  Future<void> deleteFlat() => _guard(() => _api.flat.deleteFlat());

  /// Asks the flatmates to delete the flat; the first who confirms deletes it.
  Future<Flat> requestDeletion() =>
      _guard(() => _api.flat.requestFlatDeletion());

  /// Withdraws (own) or declines (someone else's) request to delete the flat.
  Future<Flat> cancelDeletion() => _guard(() => _api.flat.cancelFlatDeletion());

  Future<void> saveState(FlatState state) => _storage.saveState(state);

  /// Forgets the flat on this device (after leaving, or when the token was
  /// revoked), including everything cached from it.
  Future<void> forget() async {
    await _storage.clear();
    await _db.clearAll();
  }

  Future<FlatState> _start(
    Session session,
    String code,
    InviteKeys keys,
  ) async {
    // Nothing from an earlier flat may leak into this one, except the server
    // this flat was made on or joined from.
    final server = await _storage.readServer();
    await _db.clearAll();
    await _storage.clear();
    await _storage.saveServer(server);
    await _storage.saveToken(session.token);
    await _storage.saveState(session.state);
    await _storage.saveInvite(
      StoredInvite(
        code: code,
        codeRev: session.state.flat.codeRev,
        flatKey: keys.flatKey,
      ),
    );
    return session.state;
  }

  static Future<T> _guard<T>(Future<T> Function() call) => guardApi(call);
}

final flatRepositoryProvider = Provider<FlatRepository>(
  (ref) => FlatRepository(
    ref.watch(apiProvider),
    ref.watch(sessionStorageProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(inviteKeyDeriverProvider),
  ),
);
