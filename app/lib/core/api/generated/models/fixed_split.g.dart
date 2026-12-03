// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fixed_split.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FixedSplit _$FixedSplitFromJson(Map<String, dynamic> json) => _FixedSplit(
  split: CostSplit.fromJson(json['split'] as Map<String, dynamic>),
  bufferCents: (json['buffer_cents'] as num).toInt(),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  version: (json['version'] as num).toInt(),
);

Map<String, dynamic> _$FixedSplitToJson(_FixedSplit instance) =>
    <String, dynamic>{
      'split': instance.split.toJson(),
      'buffer_cents': instance.bufferCents,
      'updated_at': instance.updatedAt?.toIso8601String(),
      'version': instance.version,
    };
