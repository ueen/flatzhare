// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_total.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FixedTotal _$FixedTotalFromJson(Map<String, dynamic> json) => _FixedTotal(
  memberId: json['member_id'] as String,
  totalCents: (json['total_cents'] as num).toInt(),
  bufferCents: (json['buffer_cents'] as num).toInt(),
  payTo: (json['pay_to'] as List<dynamic>)
      .map((e) => PayTo.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FixedTotalToJson(_FixedTotal instance) =>
    <String, dynamic>{
      'member_id': instance.memberId,
      'total_cents': instance.totalCents,
      'buffer_cents': instance.bufferCents,
      'pay_to': instance.payTo.map((e) => e.toJson()).toList(),
    };
