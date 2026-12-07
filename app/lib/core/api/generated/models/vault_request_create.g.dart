// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_request_create.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultRequestCreate _$VaultRequestCreateFromJson(Map<String, dynamic> json) =>
    _VaultRequestCreate(
      boxes: (json['boxes'] as List<dynamic>?)
          ?.map((e) => SealedBox.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$VaultRequestCreateToJson(_VaultRequestCreate instance) =>
    <String, dynamic>{'boxes': instance.boxes?.map((e) => e.toJson()).toList()};
