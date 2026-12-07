// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:freezed_annotation/freezed_annotation.dart';

import 'vault_device.dart';

part 'vault_devices.freezed.dart';
part 'vault_devices.g.dart';

@Freezed()
abstract class VaultDevices with _$VaultDevices {
  const factory VaultDevices({required List<VaultDevice> devices}) =
      _VaultDevices;

  factory VaultDevices.fromJson(Map<String, Object?> json) =>
      _$VaultDevicesFromJson(json);
}
