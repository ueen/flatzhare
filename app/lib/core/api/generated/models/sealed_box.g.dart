// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sealed_box.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SealedBox _$SealedBoxFromJson(Map<String, dynamic> json) => _SealedBox(
  deviceId: json['device_id'] as String,
  ephemeral: json['ephemeral'] as String,
  box: json['box'] as String,
);

Map<String, dynamic> _$SealedBoxToJson(_SealedBox instance) =>
    <String, dynamic>{
      'device_id': instance.deviceId,
      'ephemeral': instance.ephemeral,
      'box': instance.box,
    };
