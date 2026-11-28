// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Settlement _$SettlementFromJson(Map<String, dynamic> json) => _Settlement(
  id: json['id'] as String,
  fromId: json['from_id'] as String,
  toId: json['to_id'] as String,
  amountCents: (json['amount_cents'] as num).toInt(),
  createdBy: json['created_by'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$SettlementToJson(_Settlement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'from_id': instance.fromId,
      'to_id': instance.toId,
      'amount_cents': instance.amountCents,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'version': instance.version,
    };
