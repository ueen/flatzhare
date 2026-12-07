import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/generated/export.dart';

/// The relay for the flat info between devices (docs/PROTOCOL-vault.md).
/// It only ever carries sealed boxes; every error comes out as an
/// [ApiException].
class VaultRepository {
  VaultRepository(this._api);

  final FlatzhareApi _api;

  /// Registers this device's public key; returns its device id. Registering
  /// the same key again returns the same id.
  Future<String> register(String pubkey) async => (await guardApi(
    () => _api.vault.putVaultDevice(body: VaultDeviceRequest(pubkey: pubkey)),
  )).deviceId;

  /// The flatmates' other devices.
  Future<List<VaultDevice>> devices() async =>
      (await guardApi(() => _api.vault.listVaultDevices())).devices;

  /// Open requests of other devices, and this device's own one.
  Future<List<VaultRequest>> requests() async =>
      (await guardApi(() => _api.vault.listVaultRequests())).requests;

  Future<void> createRequest(List<SealedBox> boxes) => guardApi(
    () => _api.vault.createVaultRequest(body: VaultRequestCreate(boxes: boxes)),
  );

  /// Cancels this device's request, or clears it once it was closed.
  Future<void> cancelRequest(String id) =>
      guardApi(() => _api.vault.cancelVaultRequest(requestId: id));

  Future<void> declineRequest(String id) =>
      guardApi(() => _api.vault.declineVaultRequest(requestId: id));

  Future<List<VaultEnvelope>> envelopes() async =>
      (await guardApi(() => _api.vault.listVaultEnvelopes())).envelopes;

  Future<void> send(List<SealedBox> envelopes, {String? requestId}) => guardApi(
    () => _api.vault.sendVaultEnvelopes(
      body: SendVaultEnvelopes(envelopes: envelopes, requestId: requestId),
    ),
  );

  Future<void> deleteEnvelope(String id) =>
      guardApi(() => _api.vault.deleteVaultEnvelope(envelopeId: id));
}

final vaultRepositoryProvider = Provider<VaultRepository>(
  (ref) => VaultRepository(ref.watch(apiProvider)),
);
