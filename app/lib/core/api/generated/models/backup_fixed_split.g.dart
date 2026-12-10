// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_fixed_split.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupFixedSplit _$BackupFixedSplitFromJson(Map<String, dynamic> json) =>
    _BackupFixedSplit(
      split: json['split'] == null
          ? null
          : CostSplit.fromJson(json['split'] as Map<String, dynamic>),
      bufferCents: (json['buffer_cents'] as num?)?.toInt(),
    );

Map<String, dynamic> _$BackupFixedSplitToJson(_BackupFixedSplit instance) =>
    <String, dynamic>{
      'split': instance.split?.toJson(),
      'buffer_cents': instance.bufferCents,
    };
