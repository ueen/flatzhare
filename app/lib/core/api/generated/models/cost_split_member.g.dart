// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cost_split_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CostSplitMember _$CostSplitMemberFromJson(Map<String, dynamic> json) =>
    _CostSplitMember(
      memberId: json['member_id'] as String,
      roomM2: json['room_m2'] as num?,
      percent: json['percent'] as num?,
      amountCents: (json['amount_cents'] as num?)?.toInt(),
      netIncomeCents: (json['net_income_cents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CostSplitMemberToJson(_CostSplitMember instance) =>
    <String, dynamic>{
      'member_id': instance.memberId,
      'room_m2': instance.roomM2,
      'percent': instance.percent,
      'amount_cents': instance.amountCents,
      'net_income_cents': instance.netIncomeCents,
    };
