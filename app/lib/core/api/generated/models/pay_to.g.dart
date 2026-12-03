// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_to.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PayTo _$PayToFromJson(Map<String, dynamic> json) => _PayTo(
  memberId: json['member_id'] as String,
  amountCents: (json['amount_cents'] as num).toInt(),
);

Map<String, dynamic> _$PayToToJson(_PayTo instance) => <String, dynamic>{
  'member_id': instance.memberId,
  'amount_cents': instance.amountCents,
};
