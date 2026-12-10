import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/session_storage.dart';
import '../../flat/application/session_controller.dart';
import '../../flat/data/invite_key_deriver.dart';
import '../data/vault_repository.dart';
import '../domain/flat_info.dart';
import 'flat_info_controller.dart';
import 'vault_sync.dart';

/// The flat info transfer for the Flat info tab: requests to approve, this
/// device's own request, and what came in from flatmates.
class VaultController extends Notifier<VaultView> {
  VaultSync? _current;
  String? _currentFlat;

  @override
  VaultView build() => const VaultView();

  /// The transfer for the current flat; a new flat (or none) starts a new
  /// one. Read lazily rather than watched: the session controller calls
  /// into this one, so watching it back would be a cycle.
  VaultSync get _sync {
    final flatId = ref.read(sessionControllerProvider).value?.flat.id;
    if (_current != null && flatId == _currentFlat) return _current!;
    if (_current != null) state = const VaultView();
    _currentFlat = flatId;
    return _current = VaultSync(
      repo: ref.read(vaultRepositoryProvider),
      local: _RiverpodVaultLocal(ref),
      context: () {
        final s = ref.read(sessionControllerProvider).value;
        return s == null
            ? null
            : VaultContext(
                flatId: s.flat.id,
                meId: s.meId,
                codeRev: s.flat.codeRev,
              );
      },
      flatKeyOf: (code) async =>
          (await ref.read(inviteKeyDeriverProvider).derive(code)).flatKey,
    );
  }

  /// Fetches what flatmates sent and asked (on sync and after every action).
  Future<void> refresh() async {
    final view = await _sync.refresh();
    state = VaultView(
      asks: view.asks,
      offers: view.offers,
      mine: view.mine,
      myFingerprint: view.myFingerprint,
      received: view.received ?? state.received,
      trusted: view.trusted,
      linked: view.linked,
    );
  }

  /// Asks the flatmates' devices for the flat info; see [VaultSync.request].
  Future<int> request(String address) async {
    final asked = await _sync.request(address);
    await refresh();
    return asked;
  }

  Future<void> getLatest() async {
    await _sync.getLatest();
    await refresh();
  }

  Future<void> approve(VaultAsk ask) async {
    await _sync.approve(ask);
    await refresh();
  }

  Future<void> decline(VaultAsk ask) async {
    await _sync.decline(ask);
    await refresh();
  }

  /// The person confirmed the sender of [offer] is a flatmate.
  Future<void> takeOffer(VaultOffer offer) async {
    final merge = await _sync.takeOffer(offer);
    await refresh();
    if (merge != null && !merge.isEmpty) {
      state = state.copyWith(received: () => merge);
    }
  }

  Future<void> refuseOffer(VaultOffer offer) async {
    await _sync.refuseOffer(offer);
    await refresh();
  }

  Future<void> cancelMine() async {
    final mine = state.mine;
    if (mine == null) return;
    await _sync.cancelMine(mine.id);
    await refresh();
  }

  /// Hides the "updated from flatmates" note.
  void dismissReceived() => state = state.copyWith(received: () => null);

  /// The flat info changed here. Best effort: a push that fails is tried
  /// again on the next refresh.
  Future<void> changed() => _quietly(_sync.changed);

  Future<StoredInvite?> currentInvite() => _sync.currentInvite();

  Future<void> afterRotation(StoredInvite? old) =>
      _quietly(() => _sync.afterRotation(old));

  Future<void> memberRemoved(String memberId) =>
      _quietly(() => _sync.memberRemoved(memberId));

  static Future<void> _quietly(Future<void> Function() step) async {
    try {
      await step();
    } on Object {
      // Remembered as pending inside VaultSync; nothing to show.
    }
  }
}

final vaultControllerProvider = NotifierProvider<VaultController, VaultView>(
  VaultController.new,
);

class _RiverpodVaultLocal implements VaultLocal {
  _RiverpodVaultLocal(this._ref);

  final Ref _ref;

  SessionStorage get _storage => _ref.read(sessionStorageProvider);

  @override
  Future<FlatInfo> read() => _ref.read(flatInfoProvider.future);

  @override
  Future<FlatInfo> update(FlatInfo Function(FlatInfo) change) =>
      _ref.read(flatInfoProvider.notifier).receive(change);

  @override
  Future<VaultDeviceState?> readDevice() async {
    final json = await _storage.readVaultDevice();
    return json == null ? null : VaultDeviceState.fromJson(json);
  }

  @override
  Future<void> saveDevice(VaultDeviceState device) =>
      _storage.saveVaultDevice(device.toJson());

  @override
  Future<StoredInvite?> readInvite() => _storage.readInvite();

  @override
  Future<void> saveInvite(StoredInvite invite) async {
    await _storage.saveInvite(invite);
    _ref.invalidate(currentInviteProvider);
  }
}
