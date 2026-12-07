// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultRequest _$VaultRequestFromJson(Map<String, dynamic> json) =>
    _VaultRequest(
      id: json['id'] as String,
      memberId: json['member_id'] as String,
      deviceId: json['device_id'] as String,
      pubkey: json['pubkey'] as String,
      status: VaultRequestStatus.fromJson(json['status'] as String),
      closedBy: json['closed_by'] as String?,
      ephemeral: json['ephemeral'] as String?,
      box: json['box'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );

Map<String, dynamic> _$VaultRequestToJson(_VaultRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'member_id': instance.memberId,
      'device_id': instance.deviceId,
      'pubkey': instance.pubkey,
      'status': instance.status.toJson(),
      'closed_by': instance.closedBy,
      'ephemeral': instance.ephemeral,
      'box': instance.box,
      'created_at': instance.createdAt.toIso8601String(),
      'expires_at': instance.expiresAt.toIso8601String(),
    };
