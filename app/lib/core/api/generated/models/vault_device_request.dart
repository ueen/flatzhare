// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_key.dart';

part 'vault_device_request.freezed.dart';
part 'vault_device_request.g.dart';

@Freezed()
abstract class VaultDeviceRequest with _$VaultDeviceRequest {
  const factory VaultDeviceRequest({required VaultKey pubkey}) =
      _VaultDeviceRequest;

  factory VaultDeviceRequest.fromJson(Map<String, Object?> json) =>
      _$VaultDeviceRequestFromJson(json);
}
