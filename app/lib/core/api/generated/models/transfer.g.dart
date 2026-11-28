// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Transfer _$TransferFromJson(Map<String, dynamic> json) => _Transfer(
  fromId: json['from_id'] as String,
  toId: json['to_id'] as String,
  amountCents: (json['amount_cents'] as num).toInt(),
);

Map<String, dynamic> _$TransferToJson(_Transfer instance) => <String, dynamic>{
  'from_id': instance.fromId,
  'to_id': instance.toId,
  'amount_cents': instance.amountCents,
};
