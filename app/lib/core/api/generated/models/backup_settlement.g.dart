// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_settlement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupSettlement _$BackupSettlementFromJson(Map<String, dynamic> json) =>
    _BackupSettlement(
      fromId: json['from_id'] as String,
      toId: json['to_id'] as String,
      amountCents: (json['amount_cents'] as num).toInt(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$BackupSettlementToJson(_BackupSettlement instance) =>
    <String, dynamic>{
      'from_id': instance.fromId,
      'to_id': instance.toId,
      'amount_cents': instance.amountCents,
      'created_at': instance.createdAt?.toIso8601String(),
    };
