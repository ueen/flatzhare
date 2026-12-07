// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

part 'vault_device_id.freezed.dart';
part 'vault_device_id.g.dart';

@Freezed()
abstract class VaultDeviceId with _$VaultDeviceId {
  const factory VaultDeviceId({
    @JsonKey(name: 'device_id') required String deviceId,
  }) = _VaultDeviceId;

  factory VaultDeviceId.fromJson(Map<String, Object?> json) =>
      _$VaultDeviceIdFromJson(json);
}
