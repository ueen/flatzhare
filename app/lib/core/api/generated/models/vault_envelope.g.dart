// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_envelope.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultEnvelope _$VaultEnvelopeFromJson(Map<String, dynamic> json) =>
    _VaultEnvelope(
      id: json['id'] as String,
      fromMemberId: json['from_member_id'] as String,
      ephemeral: json['ephemeral'] as String,
      box: json['box'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$VaultEnvelopeToJson(_VaultEnvelope instance) =>
    <String, dynamic>{
      'id': instance.id,
      'from_member_id': instance.fromMemberId,
      'ephemeral': instance.ephemeral,
      'box': instance.box,
      'created_at': instance.createdAt.toIso8601String(),
    };
