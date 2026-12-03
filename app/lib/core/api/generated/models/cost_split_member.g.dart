// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cost_split_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CostSplitMember _$CostSplitMemberFromJson(Map<String, dynamic> json) =>
    _CostSplitMember(
      memberId: json['member_id'] as String,
      factor: json['factor'] as num? ?? 1,
      roomM2: json['room_m2'] as num?,
      percent: json['percent'] as num?,
      netIncomeCents: (json['net_income_cents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CostSplitMemberToJson(_CostSplitMember instance) =>
    <String, dynamic>{
      'member_id': instance.memberId,
      'factor': instance.factor,
      'room_m2': instance.roomM2,
      'percent': instance.percent,
      'net_income_cents': instance.netIncomeCents,
    };
