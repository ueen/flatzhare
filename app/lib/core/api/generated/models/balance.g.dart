// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'balance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Balance _$BalanceFromJson(Map<String, dynamic> json) => _Balance(
  memberId: json['member_id'] as String,
  balanceCents: (json['balance_cents'] as num).toInt(),
);

Map<String, dynamic> _$BalanceToJson(_Balance instance) => <String, dynamic>{
  'member_id': instance.memberId,
  'balance_cents': instance.balanceCents,
};
