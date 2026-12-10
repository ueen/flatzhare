// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_tally.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BackupTally _$BackupTallyFromJson(Map<String, dynamic> json) => _BackupTally(
  name: json['name'] as String,
  period: TallyPeriod.fromJson(json['period'] as String),
  rolling: json['rolling'] as bool? ?? true,
);

Map<String, dynamic> _$BackupTallyToJson(_BackupTally instance) =>
    <String, dynamic>{
      'name': instance.name,
      'period': instance.period.toJson(),
      'rolling': instance.rolling,
    };
