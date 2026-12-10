// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/send_vault_envelopes.dart';
import '../models/vault_device_id.dart';
import '../models/vault_device_request.dart';
import '../models/vault_devices.dart';
import '../models/vault_envelopes.dart';
import '../models/vault_request_create.dart';
import '../models/vault_request_created.dart';
import '../models/vault_requests.dart';

part 'vault_client.g.dart';

@RestApi()
abstract class VaultClient {
  factory VaultClient(Dio dio, {String? baseUrl}) = _VaultClient;

  /// Register this device's key.
  ///
  /// Registers the X25519 public key of the caller's device (one per member token). The same key.
  /// again returns the same `device_id`. A new key is a new device: whatever was sealed to the.
  /// old one is dropped.
  @PUT('/vault/device')
  Future<VaultDeviceId> putVaultDevice({
    @Body() required VaultDeviceRequest body,
  });

  /// The flatmates' devices.
  ///
  /// Registered devices of current members, without the caller's own.
  @GET('/vault/devices')
  Future<VaultDevices> listVaultDevices();

  /// Open requests for the flat info.
  ///
  /// Open requests of other devices, each with the address box sealed to the caller's device.
  /// (or null), plus the caller's own request in any status. Expired requests are gone.
  @GET('/vault/requests')
  Future<VaultRequests> listVaultRequests();

  /// Ask for the flat info.
  ///
  /// A new device sends the typed address sealed to each flatmate's device (`boxes`); a device.
  /// that is already trusted sends no boxes ("Get latest"). A new request replaces the device's.
  /// last one. Lasts 1 day. Rate-limited per member.
  @POST('/vault/requests')
  Future<VaultRequestCreated> createVaultRequest({
    @Body() VaultRequestCreate? body,
  });

  /// Cancel or clear your own request
  @DELETE('/vault/requests/{requestId}')
  Future<void> cancelVaultRequest({
    @Path('requestId') required String requestId,
  });

  /// Decline a flatmate's request.
  ///
  /// The requester sees `declined` and who declined. 409 for your own or a closed request.
  @POST('/vault/requests/{requestId}/decline')
  Future<void> declineVaultRequest({
    @Path('requestId') required String requestId,
  });

  /// Flat info sent to this device.
  ///
  /// Envelopes addressed to the caller's device, oldest first. Delete each once opened.
  @GET('/vault/envelopes')
  Future<VaultEnvelopes> listVaultEnvelopes();

  /// Send the flat info to devices.
  ///
  /// One sealed envelope per device: a push after a change, or the answer to `request_id`.
  /// (which closes it as `answered`). Envelopes last 1 day at most, and the server keeps.
  /// only the newest 5 per sender and recipient device. `ephemeral` is the sender's.
  /// device key.
  @POST('/vault/envelopes')
  Future<void> sendVaultEnvelopes({@Body() required SendVaultEnvelopes body});

  /// Delete an opened envelope
  @DELETE('/vault/envelopes/{envelopeId}')
  Future<void> deleteVaultEnvelope({
    @Path('envelopeId') required String envelopeId,
  });
}
