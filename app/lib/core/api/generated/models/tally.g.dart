// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tally.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Tally _$TallyFromJson(Map<String, dynamic> json) => _Tally(
  id: json['id'] as String,
  name: json['name'] as String,
  period: TallyPeriod.fromJson(json['period'] as String),
  rolling: json['rolling'] as bool,
  periodStart: json['period_start'] as String,
  periodEnd: json['period_end'] as String,
  counts: (json['counts'] as List<dynamic>)
      .map((e) => TallyCount.fromJson(e as Map<String, dynamic>))
      .toList(),
  previousCounts: (json['previous_counts'] as List<dynamic>)
      .map((e) => TallyCount.fromJson(e as Map<String, dynamic>))
      .toList(),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num).toInt(),
  resetOn: json['reset_on'] as String?,
);

Map<String, dynamic> _$TallyToJson(_Tally instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'period': instance.period.toJson(),
  'rolling': instance.rolling,
  'period_start': instance.periodStart,
  'period_end': instance.periodEnd,
  'counts': instance.counts.map((e) => e.toJson()).toList(),
  'previous_counts': instance.previousCounts.map((e) => e.toJson()).toList(),
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'version': instance.version,
  'reset_on': instance.resetOn,
};
