// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultDevice _$VaultDeviceFromJson(Map<String, dynamic> json) => _VaultDevice(
  deviceId: json['device_id'] as String,
  memberId: json['member_id'] as String,
  pubkey: json['pubkey'] as String,
);

Map<String, dynamic> _$VaultDeviceToJson(_VaultDevice instance) =>
    <String, dynamic>{
      'device_id': instance.deviceId,
      'member_id': instance.memberId,
      'pubkey': instance.pubkey,
    };
