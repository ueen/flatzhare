// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SettlementRequest _$SettlementRequestFromJson(Map<String, dynamic> json) =>
    _SettlementRequest(
      fromId: json['from_id'] as String,
      toId: json['to_id'] as String,
      amountCents: (json['amount_cents'] as num).toInt(),
    );

Map<String, dynamic> _$SettlementRequestToJson(_SettlementRequest instance) =>
    <String, dynamic>{
      'from_id': instance.fromId,
      'to_id': instance.toId,
      'amount_cents': instance.amountCents,
    };
