// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_devices.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultDevices _$VaultDevicesFromJson(Map<String, dynamic> json) =>
    _VaultDevices(
      devices: (json['devices'] as List<dynamic>)
          .map((e) => VaultDevice.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$VaultDevicesToJson(_VaultDevices instance) =>
    <String, dynamic>{
      'devices': instance.devices.map((e) => e.toJson()).toList(),
    };
