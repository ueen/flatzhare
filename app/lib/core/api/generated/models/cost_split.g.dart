// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cost_split.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CostSplit _$CostSplitFromJson(Map<String, dynamic> json) => _CostSplit(
  mode: CostSplitMode.fromJson(json['mode'] as String),
  members: (json['members'] as List<dynamic>)
      .map((e) => CostSplitMember.fromJson(e as Map<String, dynamic>))
      .toList(),
  equalSharePct: (json['equal_share_pct'] as num?)?.toInt() ?? 50,
);

Map<String, dynamic> _$CostSplitToJson(_CostSplit instance) =>
    <String, dynamic>{
      'mode': instance.mode.toJson(),
      'members': instance.members.map((e) => e.toJson()).toList(),
      'equal_share_pct': instance.equalSharePct,
    };
