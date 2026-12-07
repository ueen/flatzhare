// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_request_created.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultRequestCreated _$VaultRequestCreatedFromJson(Map<String, dynamic> json) =>
    _VaultRequestCreated(
      id: json['id'] as String,
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$VaultRequestCreatedToJson(
  _VaultRequestCreated instance,
) => <String, dynamic>{
  'id': instance.id,
  'expires_at': instance.expiresAt.toIso8601String(),
};
