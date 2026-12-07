// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_key.dart';

part 'vault_device.freezed.dart';
part 'vault_device.g.dart';

@Freezed()
abstract class VaultDevice with _$VaultDevice {
  const factory VaultDevice({
    @JsonKey(name: 'device_id') required String deviceId,
    @JsonKey(name: 'member_id') required String memberId,
    required VaultKey pubkey,
  }) = _VaultDevice;

  factory VaultDevice.fromJson(Map<String, Object?> json) =>
      _$VaultDeviceFromJson(json);
}
